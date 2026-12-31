# bench-regex

| Field | Value |
|---|---|
| Commit | e80c806c |
| Version | v0.14.0+39 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969244507 |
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
| literal: a word | 217 | 21866.72 ± 0.0% | 12528.66 ± 0.2% | 41.60 ± 0.3% | 19123.52 ± 0.1% | 12280.83 ± 3.9% | 20.43 ± 0.3% | 127.40 ± 0.1% | 21866.06 ± 0.0% | 1.75 | 1.00 | 1.14 | 1.78 |
| literal: a word that is not there | 0 | 24698.66 ± 0.1% | 11776.88 ± 0.2% | 41.60 ± 0.4% | 20382.55 ± 0.1% | 28723.76 ± 0.1% | 20.20 ± 0.0% | 122.05 ± 1.1% | 24693.82 ± 0.0% | 2.10 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7103.94 ± 1.1% | 2170.87 ± 1.7% | 19.90 ± 0.3% | 3834.34 ± 0.2% | 29.69 ± 6.4% | 6.28 ± 0.0% | 10.11 ± 3.9% | 7096.01 ± 0.7% | 3.27 | 1.00 | 1.85 | 239.29 |
| literal: a word in any case | 217 | 14274.79 ± 0.0% | 2315.09 ± 1.3% | 29.49 ± 0.4% | 3838.03 ± 0.0% | 56.04 ± 1.0% | refused | differs | 14273.94 ± 0.2% | 6.17 | 1.00 | 3.72 | 254.72 |
| literal: an href attribute | 33 | 19029.10 ± 0.4% | 627.59 ± 0.5% | 38.93 ± 0.2% | 18040.32 ± 0.6% | 2259.13 ± 1.1% | 15.46 ± 0.3% | 112.73 ± 0.8% | 19024.39 ± 0.3% | 30.32 | 1.00 | 1.05 | 8.42 |
| literal: a word, second text | 123 | 22773.85 ± 0.3% | 6536.51 ± 3.7% | 40.70 ± 0.2% | 18949.31 ± 0.2% | 9512.42 ± 1.5% | 23.99 ± 0.4% | 109.35 ± 1.1% | 22759.41 ± 0.4% | 3.48 | 1.00 | 1.20 | 2.39 |
| class: two capitalized words | 1331 | 1270.88 ± 1.3% | 624.88 ± 0.1% | 38.76 ± 0.2% | 565.75 ± 0.3% | 51.58 ± 15.8% | 17.26 ± 0.3% | 97.44 ± 0.1% | 1269.69 ± 1.3% | 2.03 | 1.00 | 2.25 | 24.64 |
| class: a word that ends in ing | 3399 | 592.44 ± 0.3% | 591.46 ± 0.2% | 26.73 ± 0.1% | 531.35 ± 0.3% | 37.58 ± 11.0% | 9.51 ± 0.1% | 28.12 ± 0.5% | 593.86 ± 0.5% | 1.00 | 1.00 | 1.11 | 15.76 |
| class: a word in capitals | 2332 | 1793.45 ± 0.9% | 621.61 ± 0.7% | 40.83 ± 0.2% | 556.74 ± 0.9% | 55.02 ± 6.7% | 19.80 ± 0.2% | 120.61 ± 0.6% | 1798.03 ± 1.6% | 2.89 | 1.00 | 3.22 | 32.60 |
| class: a number | 8288 | 3568.34 ± 0.2% | 838.34 ± 0.1% | 40.57 ± 0.2% | 1944.01 ± 0.4% | 51.52 ± 16.8% | 0.65 ± 0.0% | 83.28 ± 1.5% | 3582.63 ± 1.5% | 4.26 | 1.00 | 1.84 | 69.26 |
| class: two capitalized words, second text | 5359 | 537.04 ± 0.7% | 540.76 ± 0.2% | 34.96 ± 0.2% | 475.16 ± 0.2% | 45.14 ± 9.1% | 19.94 ± 0.3% | 90.00 ± 0.4% | 539.13 ± 1.5% | 0.99 | 1.00 | 1.13 | 11.90 |
| other: a word between two words | 6104 | 794.52 ± 0.6% | 625.63 ± 0.5% | 34.77 ± 0.1% | 777.29 ± 0.7% | 141.23 ± 13.7% | 13.23 ± 0.1% | 100.59 ± 0.8% | 796.31 ± 0.7% | 1.27 | 1.00 | 1.02 | 5.63 |
| other: a number before a unit, second text | 1481 | 7826.64 ± 0.2% | 1383.83 ± 0.4% | 38.89 ± 0.4% | 7492.45 ± 0.2% | 52.49 ± 0.3% | 21.28 ± 0.1% | 94.85 ± 0.3% | 7807.20 ± 3.0% | 5.66 | 1.00 | 1.04 | 149.12 |
| other: a heading's start tag | 110 | 16139.71 ± 0.1% | 746.57 ± 0.5% | 40.90 ± 0.2% | 1781.01 ± 0.6% | 1625.26 ± 3.3% | 18.94 ± 0.2% | 128.65 ± 0.1% | 16146.63 ± 0.2% | 21.62 | 1.00 | 9.06 | 9.93 |
| other: a whole word | 217 | 18766.14 ± 0.3% | 617.22 ± 0.9% | 40.55 ± 0.8% | 16144.06 ± 0.5% | 65.53 ± 0.1% | 17.69 ± 0.1% | 76.75 ± 0.3% | 18835.97 ± 0.3% | 30.40 | 1.00 | 1.16 | 286.36 |
| other: a line's first word, second text | 3716 | 3480.09 ± 6.6% | 619.62 ± 0.3% | 44.76 ± 0.3% | 2226.96 ± 0.4% | 85.30 ± 4.4% | refused | refused | 3493.44 ± 3.0% | 5.62 | 1.00 | 1.56 | 40.80 |
| other: fourteen octets before an x | 87 | 28741.72 ± 0.1% | 336.03 ± 0.5% | 10.69 ± 0.1% | 4454.75 ± 0.1% | 13.21 ± 0.3% | differs | 25.83 ± 0.2% | 28726.60 ± 0.2% | 85.53 | 1.00 | 6.45 | 2176.13 |
| other: a Greek word | 21815 | 545.50 ± 0.1% | 413.19 ± 0.3% | 53.16 ± 0.3% | 300.36 ± 0.1% | 68.24 ± 5.7% | differs | refused | 545.50 ± 0.2% | 1.32 | 1.00 | 1.82 | 7.99 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.18 ± 0.2% | 33.11 ± 0.3% | 1.33 ± 0.2% | 19.08 ± 0.4% | 3.44 ± 0.2% | differs | 5.77 ± 0.4% | 33.19 ± 0.2% | 1.00 | 1.00 | 1.74 | 9.64 |
| a UUID | 32895 | 27.58 ± 0.4% | 28.15 ± 0.1% | 1.08 ± 0.4% | 14.68 ± 0.1% | 3.48 ± 0.3% | 0.86 ± 0.2% | 4.69 ± 0.9% | 28.06 ± 0.2% | 0.98 | 0.98 | 1.88 | 7.93 |
| an IPv4 address | 33176 | 43.99 ± 0.3% | 44.09 ± 0.2% | 2.98 ± 0.3% | 28.54 ± 0.1% | 8.30 ± 0.2% | differs | 5.90 ± 0.5% | 44.00 ± 0.7% | 1.00 | 1.00 | 1.54 | 5.30 |
| a date and time | 32954 | 38.69 ± 0.5% | 38.85 ± 0.2% | 2.23 ± 0.4% | 21.07 ± 0.2% | 9.35 ± 0.1% | 1.54 ± 0.1% | 9.73 ± 0.3% | 38.71 ± 0.3% | 1.00 | 1.00 | 1.84 | 4.14 |
| a field path | 32606 | 36.95 ± 0.1% | 37.13 ± 0.1% | 1.52 ± 0.3% | 22.63 ± 0.1% | 4.31 ± 0.3% | differs | 3.98 ± 1.0% | 37.03 ± 0.5% | 1.00 | 1.00 | 1.63 | 8.57 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.85 ± 0.3% | 13.92 ± 0.2% | 13.89 ± 0.4% | 13.38 ± 0.0% | 6.59 ± 1.6% | 1.17 ± 0.3% | none | 13.78 ± 0.2% | 0.99 | 1.00 | 1.03 | 2.10 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 292.56 ± 0.3% | 292.97 ± 0.3% | 340.93 ± 0.2% | 110.40 ± 0.2% | 286.48 ± 1.0% | 602.13 ± 0.3% | 4514.36 ± 0.3% | 292.88 ± 0.4% | 1.00 | 1.00 | 2.65 | 1.02 |
| a UUID | 62 | 209.43 ± 0.4% | 209.61 ± 0.3% | 233.65 ± 0.2% | 55.79 ± 1.0% | 133.49 ± 1.8% | 229.16 ± 0.8% | 5765.41 ± 0.5% | 209.10 ± 0.4% | 1.00 | 1.00 | 3.75 | 1.57 |
| an IPv4 address | 29 | 516.17 ± 0.7% | 518.67 ± 0.6% | 689.75 ± 0.1% | 95.48 ± 0.3% | 179.23 ± 0.8% | 388.83 ± 0.4% | 9980.63 ± 2.8% | 517.46 ± 0.4% | 1.00 | 1.00 | 5.41 | 2.88 |
| a date and time | 56 | 323.38 ± 0.6% | 323.61 ± 0.6% | 383.40 ± 0.4% | 90.95 ± 0.1% | 186.53 ± 2.6% | 390.31 ± 1.6% | 6854.81 ± 0.6% | 323.58 ± 0.4% | 1.00 | 1.00 | 3.56 | 1.73 |
| a field path | 39 | 314.20 ± 0.5% | 313.84 ± 0.4% | 369.98 ± 0.2% | 100.99 ± 0.1% | 265.94 ± 1.7% | 626.17 ± 1.2% | 5822.38 ± 0.8% | 314.17 ± 0.6% | 1.00 | 1.00 | 3.11 | 1.18 |
| literal: a word | 7 | 720.58 ± 1.1% | 770.13 ± 1.1% | 1215.42 ± 0.2% | 641.80 ± 0.3% | 834.80 ± 1.2% | 1198.45 ± 0.4% | 33962.07 ± 0.1% | 719.83 ± 0.6% | 0.94 | 1.00 | 1.12 | 0.86 |
| literal: a word that is not there | 8 | 680.75 ± 0.5% | 731.52 ± 1.1% | 1126.58 ± 0.3% | 582.95 ± 0.1% | 794.91 ± 1.0% | 1130.55 ± 0.2% | 33648.17 ± 0.2% | 680.43 ± 0.2% | 0.93 | 1.00 | 1.17 | 0.86 |
| literal: one of four words | 26 | 285.32 ± 0.1% | 428.97 ± 0.1% | 539.85 ± 0.2% | 55.71 ± 0.4% | 318.35 ± 1.8% | 439.41 ± 0.3% | 21787.11 ± 1.5% | 285.02 ± 0.4% | 0.67 | 1.00 | 5.12 | 0.90 |
| literal: a word in any case | 11 | 544.05 ± 0.2% | 579.40 ± 0.2% | 802.11 ± 0.2% | 18.31 ± 0.1% | 868.40 ± 3.9% | refused | 29480.21 ± 0.8% | 543.94 ± 0.1% | 0.94 | 1.00 | 29.71 | 0.63 |
| literal: an href attribute | 12 | 376.26 ± 0.4% | 389.58 ± 0.2% | 480.19 ± 0.1% | 21.83 ± 2.1% | 633.77 ± 1.3% | 1000.62 ± 2.2% | 26693.47 ± 0.1% | 377.20 ± 0.6% | 0.97 | 1.00 | 17.24 | 0.59 |
| literal: a word, second text | 10 | 614.02 ± 0.5% | 668.07 ± 0.4% | 982.41 ± 0.1% | 532.23 ± 0.2% | 703.63 ± 3.3% | 1013.37 ± 0.9% | 32837.90 ± 0.1% | 614.48 ± 0.4% | 0.92 | 1.00 | 1.15 | 0.87 |
| class: two capitalized words | 23 | 532.14 ± 0.1% | 559.43 ± 0.4% | 763.07 ± 0.1% | 127.73 ± 0.6% | 653.39 ± 2.7% | 941.49 ± 1.1% | 7823.39 ± 1.5% | 532.35 ± 0.1% | 0.95 | 1.00 | 4.17 | 0.81 |
| class: a word that ends in ing | 9 | 689.75 ± 0.0% | 761.68 ± 0.6% | 1199.19 ± 0.3% | 169.89 ± 1.3% | 966.25 ± 2.1% | 1483.63 ± 0.5% | 20459.20 ± 2.4% | 690.08 ± 0.2% | 0.91 | 1.00 | 4.06 | 0.71 |
| class: a word in capitals | 16 | 645.78 ± 0.5% | 683.86 ± 0.4% | 1026.00 ± 0.1% | 173.52 ± 0.6% | 974.82 ± 1.8% | 1373.29 ± 1.8% | 10351.79 ± 3.4% | 646.53 ± 0.1% | 0.94 | 1.00 | 3.72 | 0.66 |
| class: a number | 6 | 843.28 ± 0.1% | 912.15 ± 0.6% | 1624.58 ± 0.3% | 47.20 ± 0.8% | 1762.34 ± 1.8% | 2562.76 ± 1.1% | 29527.34 ± 0.3% | 844.20 ± 0.2% | 0.92 | 1.00 | 17.86 | 0.48 |
| class: two capitalized words, second text | 23 | 532.01 ± 0.3% | 558.10 ± 0.6% | 762.32 ± 0.1% | 127.16 ± 1.6% | 653.71 ± 1.2% | 950.42 ± 0.6% | 7806.02 ± 3.6% | 532.12 ± 0.1% | 0.95 | 1.00 | 4.18 | 0.81 |
| other: a word between two words | 13 | 607.15 ± 0.9% | 627.83 ± 0.8% | 896.38 ± 0.8% | 169.43 ± 1.7% | 646.35 ± 1.8% | 1041.46 ± 0.7% | 18193.68 ± 0.5% | 607.44 ± 0.3% | 0.97 | 1.00 | 3.58 | 0.94 |
| other: a number before a unit, second text | 15 | 530.02 ± 0.2% | 578.10 ± 0.3% | 801.97 ± 0.2% | 45.37 ± 0.5% | 823.11 ± 4.6% | 1171.49 ± 0.6% | 20208.56 ± 3.5% | 531.07 ± 0.2% | 0.92 | 1.00 | 11.68 | 0.64 |
| other: a heading's start tag | 13 | 396.42 ± 0.2% | 405.28 ± 0.3% | 503.96 ± 0.2% | 21.32 ± 4.1% | 795.14 ± 1.7% | 1139.59 ± 0.4% | 23424.58 ± 1.3% | 396.58 ± 0.2% | 0.98 | 1.00 | 18.60 | 0.50 |
| other: a whole word | 11 | 640.38 ± 0.5% | 678.97 ± 0.4% | 999.77 ± 0.2% | 151.31 ± 1.4% | 730.10 ± 2.9% | 1064.81 ± 0.9% | 33228.14 ± 0.6% | 640.54 ± 0.3% | 0.94 | 1.00 | 4.23 | 0.88 |
| other: a line's first word, second text | 17 | 638.25 ± 0.8% | 681.54 ± 0.4% | 1015.89 ± 0.2% | 163.09 ± 0.5% | 900.86 ± 6.9% | refused | refused | 640.68 ± 0.4% | 0.94 | 1.00 | 3.91 | 0.71 |
| other: fourteen octets before an x | 16 | 133.22 ± 0.2% | 181.97 ± 0.2% | 202.09 ± 0.2% | 11.67 ± 1.4% | 571.69 ± 2.5% | 531.12 ± 0.5% | 16834.68 ± 3.3% | 133.37 ± 0.2% | 0.73 | 1.00 | 11.41 | 0.23 |
| other: a Greek word | 8 | 620.13 ± 0.4% | 787.20 ± 1.0% | 1265.11 ± 0.6% | 23.54 ± 7.5% | 1755.43 ± 1.7% | 2301.19 ± 1.0% | refused | 621.71 ± 0.5% | 0.79 | 1.00 | 26.34 | 0.35 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22294.23 ± 0.3% | not timed | not timed | 17722.90 ± 0.1% | 2938.00 ± 11.6% | not timed | not timed | 22316.02 ± 0.2% | | 1.00 | 1.26 | 7.59 |
| 01-literal/sherlock-casei-en | 522 | 14017.22 ± 0.2% | not timed | not timed | 3604.63 ± 0.1% | 41.93 ± 0.3% | not timed | not timed | 14019.26 ± 0.1% | | 1.00 | 3.89 | 334.30 |
| 01-literal/sherlock-ru | 724 | 22253.33 ± 0.2% | not timed | not timed | 17909.74 ± 0.1% | 1881.83 ± 12.1% | not timed | not timed | 22270.04 ± 0.2% | | 1.00 | 1.24 | 11.83 |
| 01-literal/sherlock-casei-ru | 746 | 6174.40 ± 0.7% | not timed | not timed | 3383.11 ± 0.3% | 42.52 ± 2.9% | not timed | not timed | 6177.68 ± 0.1% | | 1.00 | 1.83 | 145.22 |
| 01-literal/sherlock-zh | 30 | 22940.71 ± 0.2% | not timed | not timed | 19818.94 ± 0.1% | 2147.47 ± 32.2% | not timed | not timed | 22940.65 ± 0.1% | | 1.00 | 1.16 | 10.68 |
| 02-literal-alternate/sherlock-en | 714 | 6882.32 ± 1.4% | not timed | not timed | 3796.72 ± 0.0% | 22.75 ± 0.1% | not timed | not timed | 6881.35 ± 0.2% | | 1.00 | 1.81 | 302.54 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2576.04 ± 14.5% | not timed | not timed | 795.37 ± 0.3% | 14.28 ± 0.4% | not timed | not timed | 2521.66 ± 8.1% | | 1.02 | 3.24 | 180.40 |
| 02-literal-alternate/sherlock-ru | 899 | 5814.26 ± 0.9% | not timed | not timed | 3204.11 ± 1.3% | 29.66 ± 0.1% | not timed | not timed | 5819.74 ± 0.4% | | 1.00 | 1.81 | 196.03 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2176.20 ± 4.8% | not timed | not timed | 1261.95 ± 0.7% | 11.86 ± 0.7% | not timed | not timed | 2215.18 ± 2.5% | | 0.98 | 1.72 | 183.44 |
| 02-literal-alternate/sherlock-zh | 207 | 7617.36 ± 0.2% | not timed | not timed | 3963.97 ± 0.1% | 41.80 ± 0.2% | not timed | not timed | 7616.03 ± 0.1% | | 1.00 | 1.92 | 182.25 |
| 03-date/ascii | 111817 | 141.41 ± 1.7% | not timed | not timed | 105.71 ± 0.2% | 0.30 ± 8.3% | not timed | not timed | 141.80 ± 0.5% | | 1.00 | 1.34 | 478.06 |
| 04-ruff-noqa/real | 84 | 546.48 ± 0.2% | not timed | not timed | 500.68 ± 0.4% | 23.80 ± 1.0% | not timed | not timed | 547.19 ± 0.2% | | 1.00 | 1.09 | 22.97 |
| 04-ruff-noqa/tweaked | 44 | 1035.87 ± 0.4% | not timed | not timed | 516.00 ± 0.1% | 459.46 ± 0.8% | not timed | not timed | 1037.42 ± 0.3% | | 1.00 | 2.01 | 2.25 |
| 05-lexer-veryl/single | 124800 | 7.30 ± 0.6% | not timed | not timed | 7.01 ± 0.5% | 0.30 ± 5.6% | not timed | not timed | 7.29 ± 1.7% | | 1.00 | 1.04 | 24.27 |
| 06-cloud-flare-redos/original | 107 | 466.65 ± 0.4% | not timed | not timed | 230.71 ± 0.0% | 29.12 ± 0.1% | not timed | not timed | 465.46 ± 0.3% | | 1.00 | 2.02 | 16.03 |
| 06-cloud-flare-redos/simplified-short | 102 | 473.34 ± 0.6% | not timed | not timed | 238.92 ± 0.1% | 31.14 ± 0.3% | not timed | not timed | 472.59 ± 0.3% | | 1.00 | 1.98 | 15.20 |
| 06-cloud-flare-redos/simplified-long | 10000 | 556.67 ± 1.6% | not timed | not timed | 265.20 ± 0.4% | 32.59 ± 0.1% | not timed | not timed | 561.04 ± 3.2% | | 0.99 | 2.10 | 17.08 |
| 07-unicode-character-data/parse-line | 558784 | 282.05 ± 1.8% | not timed | not timed | 206.25 ± 0.1% | 54.92 ± 6.3% | not timed | not timed | 282.40 ± 2.6% | | 1.00 | 1.37 | 5.14 |
| 08-words/all-english | 56691 | 142.17 ± 0.9% | not timed | not timed | 86.75 ± 0.3% | 17.52 ± 8.7% | not timed | not timed | 141.71 ± 1.5% | | 1.00 | 1.64 | 8.12 |
| 08-words/long-english | 839 | 637.11 ± 0.2% | not timed | not timed | 575.51 ± 0.3% | 42.18 ± 0.6% | not timed | not timed | 637.92 ± 0.1% | | 1.00 | 1.11 | 15.10 |
| 09-aws-keys/full | 0 | 1086.85 ± 0.2% | not timed | not timed | 558.53 ± 2.7% | 76.90 ± 0.4% | not timed | not timed | 1089.34 ± 0.2% | | 1.00 | 1.95 | 14.13 |
| 09-aws-keys/quick | 0 | 1249.68 ± 0.3% | not timed | not timed | 1083.94 ± 0.1% | 533.01 ± 14.9% | not timed | not timed | 1248.42 ± 0.3% | | 1.00 | 1.15 | 2.34 |
| 10-bounded-repeat/letters-en | 1833 | 684.36 ± 2.0% | not timed | not timed | 579.66 ± 2.0% | 26.93 ± 0.3% | not timed | not timed | 686.48 ± 0.9% | | 1.00 | 1.18 | 25.41 |
| 10-bounded-repeat/letters-ru | 3475 | 565.65 ± 4.1% | not timed | not timed | 527.73 ± 4.2% | 28.46 ± 14.8% | not timed | not timed | 569.05 ± 1.8% | | 0.99 | 1.07 | 19.88 |
| 10-bounded-repeat/context | 53 | 136.73 ± 2.8% | not timed | not timed | 80.52 ± 0.4% | 26.49 ± 0.5% | not timed | not timed | 136.53 ± 2.5% | | 1.00 | 1.70 | 5.16 |
| 10-bounded-repeat/capitals | 11 | 636.99 ± 6.7% | not timed | not timed | 582.43 ± 0.3% | 46.22 ± 0.2% | not timed | not timed | 640.76 ± 7.1% | | 0.99 | 1.09 | 13.78 |
| 11-unstructured-to-json/extract | 600 | 111.06 ± 0.6% | not timed | not timed | 89.06 ± 0.2% | 59.01 ± 1.3% | not timed | not timed | 111.47 ± 0.5% | | 1.00 | 1.25 | 1.88 |
| 12-dictionary/single | 1 | 582.50 ± 1.8% | not timed | not timed | 546.24 ± 0.1% | 0.59 ± 0.1% | not timed | not timed | 582.70 ± 1.5% | | 1.00 | 1.07 | 986.72 |
| 14-quadratic/1x | 100 | 32.66 ± 0.6% | not timed | not timed | 12.37 ± 0.1% | 1.16 ± 0.4% | not timed | not timed | 32.79 ± 0.2% | | 1.00 | 2.64 | 28.18 |
| 14-quadratic/2x | 200 | 30.16 ± 0.3% | not timed | not timed | 6.15 ± 0.0% | 0.64 ± 0.4% | not timed | not timed | 30.28 ± 0.1% | | 1.00 | 4.91 | 47.28 |
| 14-quadratic/10x | 1000 | 17.57 ± 0.3% | not timed | not timed | 1.21 ± 0.3% | 0.14 ± 2.0% | not timed | not timed | 17.58 ± 1.2% | | 1.00 | 14.55 | 128.03 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.40 ± 0.5% | not timed | not timed | 0.39 ± 0.5% | 0.73 ± 2.8% | not timed | not timed | 1.39 ± 1.2% | | 1.01 | 3.57 | 1.90 |
| 04-ruff-noqa/compile-real | 1 | 132.36 ± 1.1% | not timed | not timed | 16.10 ± 0.5% | 189.46 ± 2.6% | not timed | not timed | 133.18 ± 0.5% | | 0.99 | 8.22 | 0.70 |
| 05-lexer-veryl/compile-single | 1 | 17.01 ± 1.4% | not timed | not timed | 3.10 ± 0.6% | 8.83 ± 3.8% | not timed | not timed | 17.01 ± 0.2% | | 1.00 | 5.49 | 1.93 |
| 07-unicode-character-data/compile | 1 | 136.94 ± 0.3% | not timed | not timed | 32.32 ± 0.4% | 48.92 ± 4.8% | not timed | not timed | 137.19 ± 0.2% | | 1.00 | 4.24 | 2.80 |
| 09-aws-keys/compile-full | 1 | 68.04 ± 0.3% | not timed | not timed | 9.66 ± 0.8% | 31.31 ± 1.9% | not timed | not timed | 67.96 ± 0.5% | | 1.00 | 7.05 | 2.17 |
| 09-aws-keys/compile-quick | 1 | 233.61 ± 0.6% | not timed | not timed | 56.90 ± 0.3% | 178.15 ± 1.9% | not timed | not timed | 232.97 ± 1.3% | | 1.00 | 4.11 | 1.31 |
| 10-bounded-repeat/compile-context | 1 | 91.18 ± 0.9% | not timed | not timed | 12.59 ± 0.3% | 21.20 ± 0.9% | not timed | not timed | 90.98 ± 0.1% | | 1.00 | 7.24 | 4.30 |
| 10-bounded-repeat/compile-capitals | 1 | 105.81 ± 1.1% | not timed | not timed | 9.18 ± 0.4% | 31.13 ± 3.2% | not timed | not timed | 106.14 ± 0.5% | | 1.00 | 11.53 | 3.40 |
| 11-unstructured-to-json/compile | 1 | 213.58 ± 0.6% | not timed | not timed | 51.12 ± 0.5% | 92.40 ± 0.9% | not timed | not timed | 214.12 ± 0.4% | | 1.00 | 4.18 | 2.31 |
| 12-dictionary/compile-single | 1 | 0.40 ± 1.3% | not timed | not timed | 0.08 ± 1.9% | 0.11 ± 9.3% | not timed | not timed | 0.40 ± 3.5% | | 1.00 | 5.18 | 3.50 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.27 ± 0.7% | not timed | not timed | 7.85 ± 0.5% | 0.76 ± 12.7% | not timed | not timed | 10.31 ± 1.2% | | 1.00 | 1.31 | 13.60 |
| dictionary/search/english-10 | 690 | 464.41 ± 6.4% | not timed | not timed | 193.79 ± 1.9% | 0.01 ± 0.7% | not timed | not timed | 465.68 ± 6.6% | | 1.00 | 2.40 | 40701.33 |
| dictionary/search/english-15 | 15 | 579.18 ± 1.9% | not timed | not timed | 541.02 ± 0.1% | 0.55 ± 1.0% | not timed | not timed | 581.09 ± 1.7% | | 1.00 | 1.07 | 1058.50 |
| folly/awyer-inn-busted | 1 | 32978.09 ± 0.1% | not timed | not timed | 148.85 ± 0.1% | 58.47 ± 0.1% | not timed | not timed | 32994.51 ± 0.2% | | 1.00 | 221.55 | 564.06 |
| folly/literal-never-match-rare | 0 | 24429.31 ± 1.0% | not timed | not timed | 20343.02 ± 0.2% | 38774.69 ± 0.6% | not timed | not timed | 24528.80 ± 0.4% | | 1.00 | 1.20 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14910.95 ± 9.8% | not timed | not timed | 20296.88 ± 0.1% | 2016.68 ± 0.5% | not timed | not timed | 15067.05 ± 7.5% | | 0.99 | 0.73 | 7.39 |
| folly/literal-never-match-tricksy | 1 | 11193.83 ± 0.1% | not timed | not timed | 5875.96 ± 0.2% | 2900.20 ± 0.1% | not timed | not timed | 11207.42 ± 0.1% | | 1.00 | 1.91 | 3.86 |
| grep/every-line | 239963 | 1465.42 ± 3.4% | not timed | not timed | 1061.98 ± 0.1% | 413.52 ± 21.1% | not timed | not timed | 1472.32 ± 0.8% | | 1.00 | 1.38 | 3.54 |
| grep/long-words-ascii | 5073 | 583.56 ± 0.3% | not timed | not timed | 493.25 ± 0.3% | 59.64 ± 6.9% | not timed | not timed | 582.73 ± 0.1% | | 1.00 | 1.18 | 9.78 |
| imported/leipzig/twain | 811 | 22606.22 ± 1.2% | not timed | not timed | 19786.02 ± 4.1% | 12323.25 ± 8.8% | not timed | not timed | 22625.32 ± 0.3% | | 1.00 | 1.14 | 1.83 |
| imported/leipzig/twain-insensitive | 965 | 10118.38 ± 4.8% | not timed | not timed | 3981.66 ± 0.8% | 51.95 ± 0.2% | not timed | not timed | 10224.10 ± 1.6% | | 0.99 | 2.54 | 194.78 |
| imported/leipzig/shing | 1540 | 17432.01 ± 8.5% | not timed | not timed | 14422.36 ± 1.6% | 44.51 ± 0.4% | not timed | not timed | 17765.72 ± 4.6% | | 0.98 | 1.21 | 391.68 |
| imported/leipzig/huck-saw | 262 | 7819.91 ± 2.6% | not timed | not timed | 5225.32 ± 1.4% | 43.04 ± 8.9% | not timed | not timed | 7970.94 ± 4.0% | | 0.98 | 1.50 | 181.69 |
| imported/leipzig/word-ending-nn | 262 | 599.97 ± 0.3% | not timed | not timed | 579.22 ± 0.8% | 33.40 ± 0.2% | not timed | not timed | 601.88 ± 0.4% | | 1.00 | 1.04 | 17.96 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11578.31 ± 1.3% | not timed | not timed | 4680.67 ± 0.2% | 14.31 ± 1.9% | not timed | not timed | 11570.08 ± 2.3% | | 1.00 | 2.47 | 808.83 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7377.54 ± 4.3% | not timed | not timed | 5153.61 ± 1.0% | 22.82 ± 1.1% | not timed | not timed | 7593.16 ± 4.3% | | 0.97 | 1.43 | 323.23 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4019.26 ± 3.4% | not timed | not timed | 503.71 ± 0.5% | 14.23 ± 0.0% | not timed | not timed | 4002.66 ± 4.3% | | 1.00 | 7.98 | 282.48 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6933.34 ± 4.8% | not timed | not timed | 580.45 ± 0.8% | 14.60 ± 0.5% | not timed | not timed | 6950.59 ± 4.2% | | 1.00 | 11.94 | 474.83 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6766.29 ± 5.9% | not timed | not timed | 581.02 ± 0.9% | 12.30 ± 1.2% | not timed | not timed | 6891.98 ± 5.6% | | 0.98 | 11.65 | 550.25 |
| imported/leipzig/tom-river | 2 | 6267.68 ± 2.9% | not timed | not timed | 4964.21 ± 0.5% | 41.80 ± 0.1% | not timed | not timed | 6355.48 ± 2.3% | | 0.99 | 1.26 | 149.93 |
| imported/leipzig/ing | 78424 | 602.62 ± 1.0% | not timed | not timed | 543.36 ± 0.1% | 35.36 ± 4.2% | not timed | not timed | 600.88 ± 1.3% | | 1.00 | 1.11 | 17.04 |
| imported/leipzig/ing-whitespace | 55248 | 1892.66 ± 1.2% | not timed | not timed | 2224.77 ± 0.8% | 27.08 ± 2.7% | not timed | not timed | 1889.64 ± 1.0% | | 1.00 | 0.85 | 69.88 |
| imported/leipzig/awyer-inn | 209 | 6028.33 ± 1.9% | not timed | not timed | 3967.34 ± 1.4% | 29.91 ± 0.1% | not timed | not timed | 6078.36 ± 1.0% | | 0.99 | 1.52 | 201.53 |
| imported/leipzig/quotes-bounded | 8886 | 2442.31 ± 3.9% | not timed | not timed | 3062.19 ± 0.4% | 48.88 ± 0.0% | not timed | not timed | 2452.37 ± 0.8% | | 1.00 | 0.80 | 49.96 |
| imported/leipzig/non-ascii-alternate | 2 | 12221.77 ± 2.7% | not timed | not timed | 5293.97 ± 0.8% | 66.80 ± 0.2% | not timed | not timed | 12288.90 ± 2.7% | | 0.99 | 2.31 | 182.97 |
| imported/leipzig/math-symbols | 69 | 2726.72 ± 2.2% | not timed | not timed | 578.61 ± 1.1% | 46.79 ± 0.3% | not timed | not timed | 2762.93 ± 1.8% | | 0.99 | 4.71 | 58.28 |
| imported/leipzig/bounded-strings-ending-z | 0 | 606.82 ± 0.3% | not timed | not timed | 577.67 ± 0.9% | 30.80 ± 0.1% | not timed | not timed | 606.05 ± 1.5% | | 1.00 | 1.05 | 19.71 |
| imported/lh3lh3-reb/uri | 17549 | 1190.05 ± 0.3% | not timed | not timed | 1201.41 ± 0.6% | 35.87 ± 2.3% | not timed | not timed | 1190.85 ± 0.1% | | 1.00 | 0.99 | 33.17 |
| imported/lh3lh3-reb/email | 15057 | 1586.73 ± 0.3% | not timed | not timed | 1258.67 ± 0.7% | 39.47 ± 2.5% | not timed | not timed | 1586.90 ± 0.3% | | 1.00 | 1.26 | 40.20 |
| imported/lh3lh3-reb/date | 668 | 1304.45 ± 0.4% | not timed | not timed | 1116.28 ± 0.3% | 61.51 ± 1.2% | not timed | not timed | 1304.09 ± 0.6% | | 1.00 | 1.17 | 21.21 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 762.23 ± 0.2% | not timed | not timed | 439.70 ± 0.6% | 19.97 ± 1.3% | not timed | not timed | 761.85 ± 4.1% | | 1.00 | 1.73 | 38.17 |
| imported/mariomka/email | 92 | 31656.20 ± 3.7% | not timed | not timed | 33276.60 ± 1.4% | 42.36 ± 0.1% | not timed | not timed | 31878.50 ± 3.1% | | 0.99 | 0.95 | 747.38 |
| imported/mariomka/uri | 5301 | 6207.32 ± 0.6% | not timed | not timed | 6402.59 ± 1.4% | 42.65 ± 0.1% | not timed | not timed | 6226.60 ± 1.2% | | 1.00 | 0.97 | 145.55 |
| imported/mariomka/ip | 5 | 2911.46 ± 3.6% | not timed | not timed | 2989.62 ± 0.3% | 27.74 ± 0.3% | not timed | not timed | 2911.32 ± 5.0% | | 1.00 | 0.97 | 104.97 |
| imported/rsc/no-exponential | 0 | 827.17 ± 0.1% | not timed | not timed | 362.70 ± 0.1% | 29.51 ± 0.9% | not timed | not timed | 826.78 ± 0.1% | | 1.00 | 2.28 | 28.03 |
| imported/rsc/literal | 1 | 2998.30 ± 1.8% | not timed | not timed | 1726.43 ± 0.2% | 262.87 ± 14.2% | not timed | not timed | 3007.33 ± 5.8% | | 1.00 | 1.74 | 11.41 |
| imported/rsc/not-literal | 2 | 1167.28 ± 1.6% | not timed | not timed | 945.44 ± 0.2% | 59.26 ± 8.6% | not timed | not timed | 1169.46 ± 0.1% | | 1.00 | 1.23 | 19.70 |
| imported/rsc/match-class | 1 | 2292.80 ± 0.1% | not timed | not timed | 2087.21 ± 0.2% | 75.62 ± 6.8% | not timed | not timed | 2326.22 ± 2.5% | | 0.99 | 1.10 | 30.32 |
| imported/rsc/match-class-in-range | 1 | 2298.31 ± 0.1% | not timed | not timed | 2697.40 ± 0.2% | 77.90 ± 7.9% | not timed | not timed | 2299.15 ± 1.4% | | 1.00 | 0.85 | 29.50 |
| imported/rsc/match-class-unicode | 1 | 593.67 ± 0.1% | not timed | not timed | 512.46 ± 0.1% | 86.96 ± 0.2% | not timed | not timed | 592.90 ± 0.3% | | 1.00 | 1.16 | 6.83 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1878.88 ± 0.5% | not timed | not timed | 998.53 ± 0.2% | 309.30 ± 0.5% | not timed | not timed | 1873.84 ± 0.4% | | 1.00 | 1.88 | 6.07 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28081.88 ± 0.3% | not timed | not timed | 15100.86 ± 0.1% | 4658.20 ± 0.7% | not timed | not timed | 28197.26 ± 0.1% | | 1.00 | 1.86 | 6.03 |
| imported/rsc/anchored-literal-short-match | 4 | 930.26 ± 4.1% | not timed | not timed | 508.03 ± 0.1% | 104.77 ± 5.5% | not timed | not timed | 934.10 ± 6.8% | | 1.00 | 1.83 | 8.88 |
| imported/rsc/anchored-literal-long-match | 4 | 13681.29 ± 5.3% | not timed | not timed | 7651.16 ± 0.1% | 1589.16 ± 2.8% | not timed | not timed | 13973.44 ± 4.6% | | 0.98 | 1.79 | 8.61 |
| imported/rsc/one-pass-short | 17 | 521.71 ± 7.0% | not timed | not timed | 230.13 ± 0.1% | 39.30 ± 17.1% | not timed | not timed | 521.91 ± 0.4% | | 1.00 | 2.27 | 13.28 |
| imported/rsc/one-pass-short-not | 17 | 326.83 ± 2.1% | not timed | not timed | 250.96 ± 0.3% | 39.61 ± 15.5% | not timed | not timed | 327.02 ± 7.6% | | 1.00 | 1.30 | 8.25 |
| imported/rsc/one-pass-long-prefix | 26 | 477.98 ± 2.1% | not timed | not timed | 287.97 ± 0.0% | 128.50 ± 11.9% | not timed | not timed | 482.65 ± 9.3% | | 0.99 | 1.66 | 3.72 |
| imported/rsc/one-pass-long-prefix-not | 26 | 472.75 ± 2.5% | not timed | not timed | 287.12 ± 0.1% | 86.55 ± 14.0% | not timed | not timed | 475.93 ± 1.3% | | 0.99 | 1.65 | 5.46 |
| imported/rsc/long-needle1 | 31 | 24531.67 ± 0.1% | not timed | not timed | 20273.99 ± 0.1% | 5.09 ± 0.5% | not timed | not timed | 24539.77 ± 0.1% | | 1.00 | 1.21 | 4814.86 |
| imported/rsc/long-needle2 | 31 | 24540.32 ± 0.1% | not timed | not timed | 297.46 ± 0.4% | 5.10 ± 0.3% | not timed | not timed | 24549.83 ± 0.1% | | 1.00 | 82.50 | 4815.27 |
| imported/rsc/easy0-32 | 26 | 1803.06 ± 6.9% | not timed | not timed | 1750.63 ± 0.1% | 183.53 ± 11.0% | not timed | not timed | 1799.09 ± 1.8% | | 1.00 | 1.03 | 9.82 |
| imported/rsc/easy0-1k | 26 | 15851.95 ± 2.0% | not timed | not timed | 13481.00 ± 0.0% | 2621.70 ± 14.3% | not timed | not timed | 15854.38 ± 1.4% | | 1.00 | 1.18 | 6.05 |
| imported/rsc/easy0-32k | 26 | 24306.82 ± 5.5% | not timed | not timed | 20076.35 ± 0.1% | 21957.82 ± 4.9% | not timed | not timed | 24305.47 ± 0.0% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24642.61 ± 0.1% | not timed | not timed | 20358.95 ± 0.1% | 39324.46 ± 0.0% | not timed | not timed | 24642.35 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 940.49 ± 1.7% | not timed | not timed | 681.51 ± 0.1% | 177.87 ± 12.4% | not timed | not timed | 945.34 ± 2.1% | | 0.99 | 1.38 | 5.29 |
| imported/rsc/easy1-1k | 19 | 19172.78 ± 2.1% | not timed | not timed | 13856.73 ± 0.2% | 3009.29 ± 9.6% | not timed | not timed | 19386.05 ± 0.7% | | 0.99 | 1.38 | 6.37 |
| imported/rsc/easy1-32k | 19 | 601014.31 ± 2.2% | not timed | not timed | 442573.18 ± 0.1% | 23329.18 ± 17.8% | not timed | not timed | 602594.66 ± 0.8% | | 1.00 | 1.36 | 25.76 |
| imported/rsc/easy1-1mb | 19 | 19447584.74 ± 0.9% | not timed | not timed | 14112923.13 ± 0.1% | 39521.54 ± 0.1% | not timed | not timed | 19491800.24 ± 1.0% | | 1.00 | 1.38 | 492.08 |
| imported/rsc/medium-32 | 27 | 859.50 ± 0.2% | not timed | not timed | 666.03 ± 0.1% | 91.72 ± 8.4% | not timed | not timed | 865.50 ± 2.1% | | 0.99 | 1.29 | 9.37 |
| imported/rsc/medium-1k | 27 | 15332.30 ± 0.7% | not timed | not timed | 11883.37 ± 0.0% | 91.98 ± 0.1% | not timed | not timed | 15482.42 ± 0.7% | | 0.99 | 1.29 | 166.68 |
| imported/rsc/medium-32k | 27 | 479134.24 ± 0.9% | not timed | not timed | 370041.69 ± 0.1% | 64.37 ± 0.4% | not timed | not timed | 483556.78 ± 0.5% | | 0.99 | 1.29 | 7443.53 |
| imported/rsc/medium-1mb | 27 | 15376278.35 ± 0.3% | not timed | not timed | 11816746.50 ± 0.0% | 64.39 ± 0.3% | not timed | not timed | 15474599.68 ± 0.6% | | 0.99 | 1.30 | 238812.68 |
| imported/rsc/hard-32 | 58 | 447.88 ± 2.4% | not timed | not timed | 407.30 ± 0.0% | 62.99 ± 7.8% | not timed | not timed | 446.44 ± 0.7% | | 1.00 | 1.10 | 7.11 |
| imported/rsc/hard-1k | 27 | 14906.06 ± 0.1% | not timed | not timed | 12126.31 ± 0.2% | 52.13 ± 0.2% | not timed | not timed | 14744.82 ± 0.3% | | 1.01 | 1.23 | 285.95 |
| imported/rsc/hard-32k | 27 | 463586.56 ± 0.3% | not timed | not timed | 378182.55 ± 0.1% | 39.12 ± 0.2% | not timed | not timed | 460220.56 ± 0.4% | | 1.01 | 1.23 | 11850.78 |
| imported/rsc/hard-1mb | 51 | 8955147.93 ± 0.2% | not timed | not timed | 8068190.50 ± 0.0% | 39.17 ± 0.0% | not timed | not timed | 8887952.03 ± 0.5% | | 1.01 | 1.11 | 228622.82 |
| imported/rsc/reallyhard0-32 | 58 | 297.69 ± 2.0% | not timed | not timed | 254.22 ± 0.7% | 62.98 ± 7.3% | not timed | not timed | 296.67 ± 0.4% | | 1.00 | 1.17 | 4.73 |
| imported/rsc/reallyhard0-1k | 27 | 609.45 ± 0.3% | not timed | not timed | 570.38 ± 0.2% | 52.25 ± 0.3% | not timed | not timed | 593.20 ± 0.3% | | 1.03 | 1.07 | 11.66 |
| imported/rsc/reallyhard0-32k | 27 | 621.71 ± 0.2% | not timed | not timed | 594.60 ± 0.1% | 39.17 ± 0.2% | not timed | not timed | 611.55 ± 0.1% | | 1.02 | 1.05 | 15.87 |
| imported/rsc/reallyhard0-1mb | 51 | 624.11 ± 0.1% | not timed | not timed | 593.26 ± 0.1% | 39.15 ± 0.1% | not timed | not timed | 613.67 ± 0.1% | | 1.02 | 1.05 | 15.94 |
| imported/rsc/reallyreallyhard0-32 | 47 | 340.36 ± 1.5% | not timed | not timed | 217.35 ± 0.2% | 80.03 ± 8.2% | not timed | not timed | 339.61 ± 3.0% | | 1.00 | 1.57 | 4.25 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8064.49 ± 0.1% | not timed | not timed | 6682.40 ± 0.3% | 44.15 ± 0.1% | not timed | not timed | 8081.55 ± 0.1% | | 1.00 | 1.21 | 182.67 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23178.32 ± 0.2% | not timed | not timed | 19191.85 ± 0.1% | 33.42 ± 0.1% | not timed | not timed | 23227.21 ± 0.0% | | 1.00 | 1.21 | 693.57 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24628.43 ± 0.0% | not timed | not timed | 20307.70 ± 0.0% | 33.44 ± 0.1% | not timed | not timed | 24633.02 ± 0.1% | | 1.00 | 1.21 | 736.48 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 330.07 ± 1.0% | not timed | not timed | 240.93 ± 0.0% | 79.30 ± 6.6% | not timed | not timed | 329.42 ± 2.8% | | 1.00 | 1.37 | 4.16 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6927.46 ± 0.1% | not timed | not timed | 7209.33 ± 0.1% | 44.33 ± 0.1% | not timed | not timed | 6926.74 ± 0.1% | | 1.00 | 0.96 | 156.26 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22791.82 ± 0.0% | not timed | not timed | 19224.98 ± 0.0% | 33.45 ± 0.1% | not timed | not timed | 22861.56 ± 0.0% | | 1.00 | 1.19 | 681.34 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24601.25 ± 0.0% | not timed | not timed | 20310.46 ± 0.1% | 33.46 ± 0.1% | not timed | not timed | 24600.21 ± 0.0% | | 1.00 | 1.21 | 735.18 |
| imported/sherlock/name-sherlock | 776 | 21887.19 ± 2.8% | not timed | not timed | 19065.28 ± 0.1% | 11106.38 ± 16.6% | not timed | not timed | 22262.80 ± 2.1% | | 0.98 | 1.15 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 16056.99 ± 1.4% | not timed | not timed | 16401.39 ± 1.4% | 3889.09 ± 3.8% | not timed | not timed | 16251.80 ± 1.5% | | 0.99 | 0.98 | 4.13 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22376.78 ± 1.7% | not timed | not timed | 19136.31 ± 0.0% | 10190.58 ± 24.3% | not timed | not timed | 22375.76 ± 1.8% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15122.50 ± 0.0% | not timed | not timed | 3864.37 ± 0.0% | 41.98 ± 0.1% | not timed | not timed | 15122.91 ± 0.1% | | 1.00 | 3.91 | 360.21 |
| imported/sherlock/name-holmes-casei | 2802 | 10631.59 ± 0.1% | not timed | not timed | 3305.39 ± 0.0% | 52.65 ± 0.8% | not timed | not timed | 10631.75 ± 0.1% | | 1.00 | 3.22 | 201.92 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12894.54 ± 0.0% | not timed | not timed | 3829.69 ± 0.0% | 41.96 ± 0.2% | not timed | not timed | 12895.46 ± 0.0% | | 1.00 | 3.37 | 307.30 |
| imported/sherlock/name-whitespace | 1461 | 18001.60 ± 1.2% | not timed | not timed | 15982.46 ± 0.1% | 8342.80 ± 18.5% | not timed | not timed | 17995.92 ± 1.4% | | 1.00 | 1.13 | 2.16 |
| imported/sherlock/name-alt1 | 1142 | 11429.02 ± 2.0% | not timed | not timed | 19772.33 ± 0.0% | 5674.99 ± 16.7% | not timed | not timed | 11436.71 ± 0.1% | | 1.00 | 0.58 | 2.01 |
| imported/sherlock/name-alt2 | 3542 | 9646.00 ± 0.1% | not timed | not timed | 3691.51 ± 0.1% | 42.44 ± 0.1% | not timed | not timed | 9648.36 ± 0.1% | | 1.00 | 2.61 | 227.27 |
| imported/sherlock/name-alt3 | 4507 | 6472.25 ± 1.7% | not timed | not timed | 3591.07 ± 0.2% | 12.84 ± 4.5% | not timed | not timed | 6468.33 ± 0.6% | | 1.00 | 1.80 | 504.20 |
| imported/sherlock/name-alt3-casei | 4593 | 2042.61 ± 10.4% | not timed | not timed | 332.17 ± 0.6% | 8.59 ± 1.4% | not timed | not timed | 2049.42 ± 4.5% | | 1.00 | 6.15 | 237.92 |
| imported/sherlock/name-alt4 | 3686 | 7245.74 ± 1.7% | not timed | not timed | 3933.96 ± 0.2% | 41.07 ± 17.6% | not timed | not timed | 7250.31 ± 0.3% | | 1.00 | 1.84 | 176.44 |
| imported/sherlock/name-alt4-casei | 4254 | 4065.57 ± 2.3% | not timed | not timed | 2870.33 ± 0.4% | 25.34 ± 0.2% | not timed | not timed | 4063.43 ± 1.7% | | 1.00 | 1.42 | 160.46 |
| imported/sherlock/name-alt5 | 4028 | 6781.58 ± 0.2% | not timed | not timed | 3646.16 ± 0.1% | 29.76 ± 0.2% | not timed | not timed | 6781.67 ± 0.1% | | 1.00 | 1.86 | 227.89 |
| imported/sherlock/name-alt5-casei | 4104 | 5022.09 ± 1.7% | not timed | not timed | 2407.45 ± 0.3% | 18.34 ± 0.1% | not timed | not timed | 5023.29 ± 0.7% | | 1.00 | 2.09 | 273.90 |
| imported/sherlock/no-match-uncommon | 0 | 24697.20 ± 0.1% | not timed | not timed | 20382.12 ± 0.0% | 36065.88 ± 0.1% | not timed | not timed | 24697.09 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23261.45 ± 0.1% | not timed | not timed | 20381.40 ± 0.0% | 1210.35 ± 2.5% | not timed | not timed | 23269.38 ± 0.1% | | 1.00 | 1.14 | 19.22 |
| imported/sherlock/no-match-really-common | 0 | 18775.53 ± 0.0% | not timed | not timed | 19833.53 ± 1.7% | 1207.79 ± 0.8% | not timed | not timed | 18774.84 ± 0.1% | | 1.00 | 0.95 | 15.55 |
| imported/sherlock/the-lower | 21654 | 2394.95 ± 3.5% | not timed | not timed | 2929.55 ± 3.5% | 278.55 ± 23.0% | not timed | not timed | 2412.71 ± 5.5% | | 0.99 | 0.82 | 8.60 |
| imported/sherlock/the-upper | 2223 | 13401.80 ± 0.9% | not timed | not timed | 15193.77 ± 2.2% | 3116.55 ± 15.3% | not timed | not timed | 13428.31 ± 1.2% | | 1.00 | 0.88 | 4.30 |
| imported/sherlock/the-casei | 23961 | 1996.09 ± 3.9% | not timed | not timed | 1368.45 ± 1.3% | 47.77 ± 21.2% | not timed | not timed | 1996.60 ± 5.1% | | 1.00 | 1.46 | 41.78 |
| imported/sherlock/everything-greedy | 581881 | 312.56 ± 0.9% | not timed | not timed | 192.14 ± 0.1% | 40.21 ± 38.8% | not timed | not timed | 311.76 ± 0.7% | | 1.00 | 1.63 | 7.77 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.17 ± 0.2% | not timed | not timed | 244.09 ± 0.1% | 45.06 ± 0.3% | not timed | not timed | 507.82 ± 0.2% | | 1.00 | 2.08 | 11.28 |
| imported/sherlock/letters | 447175 | 65.25 ± 8.8% | not timed | not timed | 36.85 ± 0.4% | 6.52 ± 12.2% | not timed | not timed | 65.10 ± 0.5% | | 1.00 | 1.77 | 10.01 |
| imported/sherlock/letters-upper | 14180 | 468.07 ± 3.8% | not timed | not timed | 366.06 ± 0.2% | 34.75 ± 27.3% | not timed | not timed | 473.08 ± 0.5% | | 0.99 | 1.28 | 13.47 |
| imported/sherlock/letters-lower | 432995 | 65.92 ± 1.1% | not timed | not timed | 37.67 ± 0.2% | 7.12 ± 29.8% | not timed | not timed | 66.24 ± 0.4% | | 1.00 | 1.75 | 9.26 |
| imported/sherlock/words | 447639 | 109.46 ± 0.8% | not timed | not timed | 87.71 ± 0.4% | 17.85 ± 11.8% | not timed | not timed | 110.24 ± 0.5% | | 0.99 | 1.25 | 6.13 |
| imported/sherlock/before-holmes | 4073 | 11991.34 ± 0.1% | not timed | not timed | 10774.45 ± 0.1% | 31.15 ± 0.1% | not timed | not timed | 11999.27 ± 0.1% | | 1.00 | 1.11 | 384.95 |
| imported/sherlock/before-after-holmes | 2593 | 12022.07 ± 0.1% | not timed | not timed | 11875.22 ± 0.6% | 31.13 ± 0.2% | not timed | not timed | 12026.98 ± 0.1% | | 1.00 | 1.01 | 386.17 |
| imported/sherlock/holmes-cochar-watson | 150 | 5891.35 ± 0.9% | not timed | not timed | 3491.41 ± 0.2% | 42.06 ± 4.9% | not timed | not timed | 5889.51 ± 0.3% | | 1.00 | 1.69 | 140.08 |
| imported/sherlock/holmes-coword-watson | 14309 | 1159.55 ± 0.1% | not timed | not timed | 1120.53 ± 0.1% | 9.01 ± 0.9% | not timed | not timed | 1155.08 ± 0.1% | | 1.00 | 1.03 | 128.64 |
| imported/sherlock/quotes | 14437 | 1766.57 ± 3.8% | not timed | not timed | 1868.01 ± 1.8% | 45.12 ± 0.2% | not timed | not timed | 1778.24 ± 1.8% | | 0.99 | 0.95 | 39.15 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20180.99 ± 0.1% | not timed | not timed | 17314.46 ± 0.0% | 50.54 ± 0.1% | not timed | not timed | 19958.56 ± 0.1% | | 1.01 | 1.17 | 399.30 |
| imported/sherlock/word-ending-n | 35297 | 503.99 ± 4.6% | not timed | not timed | 406.33 ± 0.8% | 31.89 ± 17.5% | not timed | not timed | 504.27 ± 2.4% | | 1.00 | 1.24 | 15.80 |
| imported/sherlock/repeated-class-negation | 2130 | 15740.81 ± 0.2% | not timed | not timed | 14170.27 ± 0.2% | 14.45 ± 0.1% | not timed | not timed | 15640.43 ± 0.1% | | 1.01 | 1.11 | 1089.64 |
| imported/sherlock/ing-suffix | 20547 | 580.51 ± 0.6% | not timed | not timed | 508.33 ± 0.5% | 36.80 ± 0.1% | not timed | not timed | 578.54 ± 1.0% | | 1.00 | 1.14 | 15.77 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1857.99 ± 3.1% | not timed | not timed | 3170.54 ± 0.8% | 27.03 ± 1.4% | not timed | not timed | 1858.57 ± 3.0% | | 1.00 | 0.59 | 68.74 |
| opt/accelerate/whole-line | 239963 | 533.15 ± 0.5% | not timed | not timed | 406.96 ± 0.1% | 103.13 ± 19.8% | not timed | not timed | 532.85 ± 0.2% | | 1.00 | 1.31 | 5.17 |
| opt/accelerate/non-dna | 16745 | 431.75 ± 0.6% | not timed | not timed | 409.09 ± 0.0% | 40.00 ± 20.6% | not timed | not timed | 432.84 ± 0.1% | | 1.00 | 1.06 | 10.79 |
| opt/backtrack/words-english | 40536 | 197.30 ± 1.6% | not timed | not timed | 123.47 ± 0.1% | 26.67 ± 8.5% | not timed | not timed | 197.67 ± 10.1% | | 1.00 | 1.60 | 7.40 |
| opt/fixed-length/too-small-ascii | 0 | 1535.82 ± 0.3% | not timed | not timed | 686.94 ± 0.2% | 100.11 ± 0.3% | not timed | not timed | 1558.24 ± 0.3% | | 0.99 | 2.24 | 15.34 |
| opt/fixed-length/too-big-ascii | 0 | 13255.69 ± 0.2% | not timed | not timed | 5890.78 ± 0.2% | 167.81 ± 0.3% | not timed | not timed | 13246.14 ± 0.3% | | 1.00 | 2.25 | 78.99 |
| opt/fixed-length/go33484-1 | 0 | 2577770.05 ± 0.1% | not timed | not timed | 1123350.88 ± 0.1% | 83988.24 ± 0.2% | not timed | not timed | 2565592.34 ± 0.3% | | 1.00 | 2.29 | 30.69 |
| opt/fixed-length/go33484-2 | 0 | 2576416.24 ± 0.1% | not timed | not timed | 1139980.02 ± 0.2% | 39381.72 ± 0.9% | not timed | not timed | 2564152.93 ± 1.3% | | 1.00 | 2.26 | 65.42 |
| opt/fixed-length/go33484-3 | 0 | 257820.43 ± 1.2% | not timed | not timed | 113704.04 ± 0.2% | 977.08 ± 0.3% | not timed | not timed | 254860.20 ± 0.8% | | 1.01 | 2.27 | 263.87 |
| opt/literal-alt/one-pattern | 1 | 642.32 ± 1.9% | not timed | not timed | 560.32 ± 0.1% | 0.57 ± 0.1% | not timed | not timed | 645.41 ± 1.8% | | 1.00 | 1.15 | 1124.53 |
| opt/onepass/fn-predicate | 916 | 497.25 ± 0.5% | not timed | not timed | 394.42 ± 0.2% | 246.30 ± 16.0% | not timed | not timed | 499.92 ± 0.2% | | 0.99 | 1.26 | 2.02 |
| opt/onepass/first-three-words-english | 35128 | 258.47 ± 1.9% | not timed | not timed | 250.53 ± 0.4% | 102.05 ± 10.5% | not timed | not timed | 259.57 ± 2.1% | | 1.00 | 1.03 | 2.53 |
| opt/prefilter/literal-english | 1 | 23790.75 ± 0.1% | not timed | not timed | 20372.49 ± 0.1% | 17531.81 ± 0.1% | not timed | not timed | 23805.61 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13989.68 ± 0.1% | not timed | not timed | 4078.73 ± 0.1% | 42.26 ± 0.2% | not timed | not timed | 13988.58 ± 0.0% | | 1.00 | 3.43 | 331.07 |
| opt/prefilter/literal-russian | 1 | 24673.10 ± 0.1% | not timed | not timed | 20365.90 ± 0.0% | 3165.28 ± 0.1% | not timed | not timed | 24674.36 ± 0.1% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8129.78 ± 0.1% | not timed | not timed | 3796.78 ± 0.1% | 42.63 ± 0.1% | not timed | not timed | 8127.85 ± 0.2% | | 1.00 | 2.14 | 190.73 |
| opt/prefilter/rust-functions | 948 | 6912.03 ± 1.0% | not timed | not timed | 10137.74 ± 0.5% | 2125.44 ± 0.4% | not timed | not timed | 6918.58 ± 0.6% | | 1.00 | 0.68 | 3.25 |
| opt/reverse-anchored/word-end | 1 | 39451897.89 ± 0.2% | not timed | not timed | 24157146.99 ± 0.3% | 67.20 ± 0.7% | not timed | not timed | 39383762.49 ± 0.4% | | 1.00 | 1.63 | 587109.97 |
| opt/reverse-inner/holmes | 2593 | 12020.71 ± 0.1% | not timed | not timed | 11846.92 ± 0.1% | 31.11 ± 0.1% | not timed | not timed | 12023.60 ± 0.1% | | 1.00 | 1.01 | 386.41 |
| opt/reverse-inner/email | 47 | 44872.28 ± 1.2% | not timed | not timed | 43655.73 ± 0.5% | 41.32 ± 0.3% | not timed | not timed | 44993.77 ± 1.6% | | 1.00 | 1.03 | 1085.84 |
| opt/reverse-inner/factored-prefix | 3542 | 609.10 ± 0.4% | not timed | not timed | 576.57 ± 0.3% | 16.75 ± 0.2% | not timed | not timed | 609.15 ± 0.2% | | 1.00 | 1.06 | 36.36 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31374.86 ± 0.1% | not timed | not timed | 588.90 ± 0.9% | 96.77 ± 0.1% | not timed | not timed | 31373.32 ± 0.0% | | 1.00 | 53.28 | 324.21 |
| opt/reverse-inner/no-quadratic-forward | 0 | 707.70 ± 1.9% | not timed | not timed | 274.89 ± 0.3% | 31.09 ± 0.1% | not timed | not timed | 708.06 ± 1.6% | | 1.00 | 2.57 | 22.76 |
| opt/reverse-suffix/holmes | 4073 | 11990.35 ± 0.1% | not timed | not timed | 10795.72 ± 0.1% | 31.22 ± 0.2% | not timed | not timed | 11990.06 ± 0.1% | | 1.00 | 1.11 | 384.08 |
| opt/reverse-suffix/no-quadratic | 0 | 31365.16 ± 0.1% | not timed | not timed | 592.02 ± 0.4% | 96.73 ± 0.2% | not timed | not timed | 31357.19 ± 0.1% | | 1.00 | 52.98 | 324.26 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 209.03 ± 2.7% | not timed | not timed | 204.03 ± 0.1% | 17.47 ± 17.6% | not timed | not timed | 212.57 ± 0.9% | | 0.98 | 1.02 | 11.96 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 213.62 ± 7.9% | not timed | not timed | 201.54 ± 0.4% | 18.58 ± 19.5% | not timed | not timed | 209.62 ± 1.8% | | 1.02 | 1.06 | 11.50 |
| reported/i1095-word-repetition/unicode-search | 512 | 255.31 ± 26.1% | not timed | not timed | 0.77 ± 0.3% | 140.63 ± 0.7% | not timed | not timed | 252.06 ± 22.8% | | 1.01 | 333.42 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 312.58 ± 0.2% | not timed | not timed | 291.28 ± 0.1% | 132.54 ± 0.3% | not timed | not timed | 310.88 ± 0.2% | | 1.01 | 1.07 | 2.36 |
| reported/i13-subset-regex/original-ascii | 4094 | 11597.04 ± 1.5% | not timed | not timed | 4676.79 ± 0.8% | 14.29 ± 0.1% | not timed | not timed | 11593.77 ± 1.3% | | 1.00 | 2.48 | 811.32 |
| reported/i13-subset-regex/original-unicode | 4094 | 11586.39 ± 1.5% | not timed | not timed | 326.63 ± 2.3% | 14.26 ± 1.5% | not timed | not timed | 11570.83 ± 3.2% | | 1.00 | 35.47 | 812.33 |
| reported/i13-subset-regex/big-ascii | 1955 | 10964.35 ± 2.0% | not timed | not timed | 89.52 ± 3.8% | 12.29 ± 0.4% | not timed | not timed | 10933.70 ± 1.6% | | 1.00 | 122.48 | 892.28 |
| reported/i13-subset-regex/big-unicode | 1955 | 10983.59 ± 1.5% | not timed | not timed | 16.07 ± 54.8% | 12.27 ± 0.4% | not timed | not timed | 10944.66 ± 1.7% | | 1.00 | 683.34 | 895.35 |
| reported/i13-subset-regex/huge-ascii | 55 | 10305.53 ± 0.6% | not timed | not timed | 15.21 ± 0.1% | 11.28 ± 0.1% | not timed | not timed | 10293.34 ± 1.2% | | 1.00 | 677.56 | 913.97 |
| reported/i13-subset-regex/huge-unicode | 55 | 10275.68 ± 0.9% | not timed | not timed | 15.33 ± 0.3% | 11.28 ± 0.1% | not timed | not timed | 10301.37 ± 1.2% | | 1.00 | 670.50 | 911.04 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.32 ± 0.0% | not timed | not timed | 15.33 ± 0.1% | 11.28 ± 0.1% | not timed | not timed | 8.27 ± 0.0% | | 1.01 | 0.54 | 0.74 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.30 ± 0.0% | not timed | not timed | 15.13 ± 0.4% | 11.22 ± 0.2% | not timed | not timed | 8.31 ± 0.0% | | 1.00 | 0.55 | 0.74 |
| reported/i787-keywords/ascii | 5674 | 582.31 ± 1.7% | not timed | not timed | 124.85 ± 0.3% | 8.97 ± 0.3% | not timed | not timed | 584.94 ± 0.9% | | 1.00 | 4.66 | 64.89 |
| reported/i787-keywords/opt-ascii | 5674 | 586.29 ± 2.6% | not timed | not timed | 305.51 ± 0.7% | 14.66 ± 20.3% | not timed | not timed | 583.00 ± 2.1% | | 1.01 | 1.92 | 39.99 |
| slow/quadratic-regex-1x | 100 | 8.31 ± 0.2% | not timed | not timed | 6.10 ± 0.1% | 0.06 ± 0.3% | not timed | not timed | 8.30 ± 0.2% | | 1.00 | 1.36 | 141.92 |
| slow/quadratic-regex-2x | 199 | 3.75 ± 0.2% | not timed | not timed | 2.95 ± 0.1% | 0.02 ± 0.4% | not timed | not timed | 3.74 ± 0.1% | | 1.00 | 1.27 | 246.47 |
| slow/quadratic-haystack-1x | 100 | 32.48 ± 1.8% | not timed | not timed | 12.37 ± 0.0% | 1.21 ± 8.9% | not timed | not timed | 32.79 ± 2.5% | | 0.99 | 2.63 | 26.82 |
| slow/quadratic-haystack-2x | 200 | 30.02 ± 2.5% | not timed | not timed | 6.16 ± 0.1% | 0.65 ± 6.3% | not timed | not timed | 29.94 ± 0.2% | | 1.00 | 4.88 | 46.05 |
| unicode/codepoints/any-one | 1112064 | 397.93 ± 0.5% | not timed | not timed | 259.58 ± 0.2% | 23.94 ± 2.4% | not timed | not timed | 398.15 ± 0.5% | | 1.00 | 1.53 | 16.62 |
| unicode/codepoints/any-all | 4382592 | 279.77 ± 0.1% | not timed | not timed | 258.66 ± 0.3% | 163.90 ± 0.1% | not timed | not timed | 279.69 ± 0.3% | | 1.00 | 1.08 | 1.71 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.69 ± 0.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 617.08 ± 0.2% | not timed | not timed | 589.68 ± 0.3% | 175.61 ± 2.8% | not timed | not timed | 618.84 ± 1.1% | | 1.00 | 1.05 | 3.51 |
| unicode/overlapping-words/ascii | 6156 | 65.33 ± 0.4% | not timed | not timed | 49.66 ± 0.1% | 5.26 ± 1.0% | not timed | not timed | 65.48 ± 0.5% | | 1.00 | 1.32 | 12.41 |
| unicode/overlapping-words/english | 6156 | 33.12 ± 3.9% | not timed | not timed | 7.13 ± 0.1% | 3.13 ± 0.5% | not timed | not timed | 33.10 ± 4.0% | | 1.00 | 4.65 | 10.59 |
| unicode/overlapping-words/russian | 5710 | 13.84 ± 6.4% | not timed | not timed | 6.03 ± 0.2% | 8.21 ± 12.2% | not timed | not timed | 13.76 ± 0.4% | | 1.01 | 2.29 | 1.69 |
| unicode/word/boundary-any-english | 450561 | 141.30 ± 1.0% | not timed | not timed | 86.49 ± 0.2% | 17.01 ± 12.9% | not timed | not timed | 140.85 ± 2.0% | | 1.00 | 1.63 | 8.31 |
| unicode/word/boundary-long-english | 3466 | 623.96 ± 0.2% | not timed | not timed | 581.33 ± 0.3% | 42.55 ± 0.5% | not timed | not timed | 619.91 ± 0.1% | | 1.01 | 1.07 | 14.66 |
| unicode/word/around-holmes-english | 27 | 22403.94 ± 0.2% | not timed | not timed | 20164.36 ± 0.0% | 28.89 ± 0.1% | not timed | not timed | 22412.08 ± 0.1% | | 1.00 | 1.11 | 775.50 |
| wild/bibleref/long | 874 | 591.99 ± 0.8% | not timed | not timed | 567.29 ± 0.2% | 9.14 ± 1.6% | not timed | not timed | 591.83 ± 0.1% | | 1.00 | 1.04 | 64.77 |
| wild/bibleref/short | 30 | 35.93 ± 2.9% | not timed | not timed | 37.62 ± 0.6% | 17.47 ± 7.9% | not timed | not timed | 36.39 ± 8.5% | | 0.99 | 0.96 | 2.06 |
| wild/bibleref/line | 874 | 556.28 ± 0.3% | not timed | not timed | 263.80 ± 0.0% | 11.09 ± 0.4% | not timed | not timed | 556.08 ± 0.4% | | 1.00 | 2.11 | 50.18 |
| wild/caddy/caddy | 6 | 539.09 ± 6.1% | not timed | not timed | 280.19 ± 0.1% | 83.43 ± 6.1% | not timed | not timed | 553.43 ± 2.9% | | 0.97 | 1.92 | 6.46 |
| wild/dot-star-capture/rust-src-tools | 6 | 1440.55 ± 2.8% | not timed | not timed | 386.22 ± 0.1% | 17.65 ± 0.2% | not timed | not timed | 1458.54 ± 3.6% | | 0.99 | 3.73 | 81.60 |
| wild/ruff/noqa | 84 | 546.67 ± 0.3% | not timed | not timed | 510.85 ± 0.1% | 22.11 ± 2.0% | not timed | not timed | 547.23 ± 0.2% | | 1.00 | 1.07 | 24.72 |
| wild/ruff/unnecessary-coding-comment | 16 | 1101.77 ± 0.4% | not timed | not timed | 750.66 ± 0.3% | 171.73 ± 12.0% | not timed | not timed | 1103.95 ± 0.5% | | 1.00 | 1.47 | 6.42 |
| wild/ruff/string-quote-prefix | 2972 | 1680.04 ± 1.0% | not timed | not timed | 553.81 ± 0.2% | 371.40 ± 25.3% | not timed | not timed | 1681.70 ± 0.9% | | 1.00 | 3.03 | 4.52 |
| wild/ruff/space-around-operator | 1224378 | 293.13 ± 2.1% | not timed | not timed | 227.57 ± 0.1% | 22.54 ± 2.1% | not timed | not timed | 293.12 ± 2.1% | | 1.00 | 1.29 | 13.01 |
| wild/ruff/shebang | 282 | 1177.33 ± 0.5% | not timed | not timed | 399.64 ± 0.1% | 135.00 ± 11.3% | not timed | not timed | 1178.05 ± 0.6% | | 1.00 | 2.95 | 8.72 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15777.59 ± 0.9% | not timed | not timed | 14509.15 ± 0.2% | 8436.33 ± 1.3% | not timed | not timed | 15792.15 ± 0.1% | | 1.00 | 1.09 | 1.87 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15166.45 ± 0.3% | not timed | not timed | 14113.17 ± 0.0% | 8048.59 ± 1.4% | not timed | not timed | 15180.79 ± 0.2% | | 1.00 | 1.07 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15292.56 ± 2.7% | not timed | not timed | 14327.91 ± 5.1% | 8080.97 ± 7.2% | not timed | not timed | 15270.04 ± 7.0% | | 1.00 | 1.07 | 1.89 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9731.91 ± 4.8% | not timed | not timed | 14346.95 ± 1.0% | 8208.92 ± 17.6% | not timed | not timed | 9735.65 ± 1.6% | | 1.00 | 0.68 | 1.19 |
| wild/url/search | 234965 | 485.57 ± 0.5% | not timed | not timed | 77.21 ± 0.2% | 3.00 ± 1.1% | not timed | not timed | 470.19 ± 6.6% | | 1.03 | 6.29 | 161.68 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 3.9% | not timed | not timed | 0.01 ± 0.6% | 0.01 ± 27.8% | not timed | not timed | 0.03 ± 2.2% | | 0.98 | 3.14 | 3.49 |
| dictionary/compile/english-15 | 1 | 0.40 ± 10.2% | not timed | not timed | 0.08 ± 0.7% | 0.13 ± 30.4% | not timed | not timed | 0.40 ± 9.2% | | 1.00 | 5.08 | 2.99 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 12.4% | not timed | not timed | 0.02 ± 1.5% | 43.47 ± 14.2% | not timed | not timed | 0.30 ± 12.4% | | 0.95 | 13.00 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 64.18 ± 4.1% | not timed | not timed | 12.61 ± 0.2% | 67.09 ± 17.3% | not timed | not timed | 64.83 ± 9.3% | | 0.99 | 5.09 | 0.96 |
| reported/i787-keywords/compile | 1 | 41.05 ± 4.7% | not timed | not timed | 2.62 ± 0.7% | 20.93 ± 29.0% | not timed | not timed | 40.90 ± 2.9% | | 1.00 | 15.67 | 1.96 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 497.67 ± 4.3% | not timed | not timed | 147.56 ± 0.1% | 686.52 ± 22.9% | not timed | not timed | 504.50 ± 2.0% | | 0.99 | 3.37 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 55.78 ± 6.9% | not timed | not timed | 4.91 ± 0.8% | 54.85 ± 15.2% | not timed | not timed | 57.50 ± 6.8% | | 0.97 | 11.35 | 1.02 |
| unicode/compile/one-letter | 53 | 8.35 ± 13.3% | not timed | not timed | 5.52 ± 0.6% | 80.78 ± 3.2% | not timed | not timed | 8.36 ± 3.6% | | 1.00 | 1.51 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.28 ± 21.6% | not timed | not timed | 0.11 ± 0.2% | 79.93 ± 15.7% | not timed | not timed | 1.35 ± 12.5% | | 0.95 | 11.31 | 0.0161 |
| unicode/compile/fifty-letters-ascii | 1 | 301.31 ± 3.8% | not timed | not timed | 60.65 ± 0.3% | 236.92 ± 10.4% | not timed | not timed | 300.23 ± 15.1% | | 1.00 | 4.97 | 1.27 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 436.09 ± 8.5% | not timed | not timed | 44.89 ± 0.2% | 790.78 ± 14.1% | not timed | not timed | 452.31 ± 8.4% | | 0.96 | 9.71 | 0.55 |
| unicode/compile/match-every-line-ascii | 4 | 833.52 ± 4.4% | not timed | not timed | 183.88 ± 0.4% | 796.68 ± 3.1% | not timed | not timed | 840.95 ± 4.1% | | 0.99 | 4.53 | 1.05 |
| unicode/compile/negated-class-matches-codepoint | 1 | 395.10 ± 5.7% | not timed | not timed | 47.73 ± 0.2% | 1447.57 ± 13.5% | not timed | not timed | 405.20 ± 4.4% | | 0.98 | 8.28 | 0.27 |
| wild/bibleref/compile | 3 | 7.39 ± 3.3% | not timed | not timed | 2.41 ± 1.0% | 40.18 ± 5.6% | not timed | not timed | 7.49 ± 3.0% | | 0.99 | 3.07 | 0.18 |
| wild/url/compile | 1 | 0.72 ± 1.2% | not timed | not timed | 0.16 ± 1.6% | 0.53 ± 21.8% | not timed | not timed | 0.71 ± 1.9% | | 1.01 | 4.53 | 1.36 |

