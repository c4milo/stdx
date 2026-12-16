# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 18658.04 ± 5.0% | 10664.48 ± 0.4% | 29.19 ± 0.2% | 17879.12 ± 3.2% | 9104.29 ± 8.5% | 17.66 ± 0.3% | 86.03 ± 0.5% | 18817.85 ± 4.1% | 1.75 | 0.99 | 1.04 | 2.05 |
| literal: a word that is not there | 0 | 21390.38 ± 4.2% | 9787.52 ± 0.9% | 29.34 ± 0.4% | 19491.36 ± 2.1% | 27098.61 ± 2.9% | 17.39 ± 0.3% | 81.56 ± 1.1% | 21201.31 ± 0.9% | 2.19 | 1.01 | 1.10 | 0.79 |
| literal: one of four words | 661 | 6439.87 ± 0.5% | 1775.66 ± 0.2% | 15.66 ± 0.1% | 3947.96 ± 0.2% | 21.71 ± 0.2% | 5.30 ± 0.2% | 6.74 ± 0.1% | 6442.70 ± 0.5% | 3.63 | 1.00 | 1.63 | 296.61 |
| literal: a word in any case | 217 | 14204.75 ± 0.5% | 1905.97 ± 0.2% | 21.84 ± 0.3% | 3954.88 ± 0.5% | 37.89 ± 0.4% | refused | differs | 14243.09 ± 0.8% | 7.45 | 1.00 | 3.59 | 374.94 |
| literal: an href attribute | 33 | 15545.06 ± 1.4% | 612.12 ± 0.8% | 27.31 ± 0.2% | 16909.89 ± 2.8% | 2253.46 ± 0.3% | 13.12 ± 0.4% | 75.07 ± 0.3% | 15569.10 ± 2.2% | 25.40 | 1.00 | 0.92 | 6.90 |
| literal: a word, second text | 123 | 19363.35 ± 2.9% | 4525.36 ± 0.3% | 28.90 ± 0.2% | 17830.24 ± 1.7% | 7603.36 ± 6.2% | 19.68 ± 0.6% | 68.87 ± 0.2% | 19057.97 ± 1.7% | 4.28 | 1.02 | 1.09 | 2.55 |
| class: two capitalized words | 1331 | 1151.16 ± 0.5% | 603.03 ± 0.9% | 27.23 ± 0.4% | 582.32 ± 0.1% | 40.67 ± 8.4% | 15.11 ± 0.3% | 68.32 ± 0.6% | 1151.48 ± 0.3% | 1.91 | 1.00 | 1.98 | 28.31 |
| class: a word that ends in ing | 3399 | 575.72 ± 0.7% | 571.64 ± 0.6% | 18.68 ± 0.2% | 540.41 ± 0.1% | 29.60 ± 10.2% | 8.21 ± 0.3% | 18.19 ± 0.4% | 575.79 ± 0.5% | 1.01 | 1.00 | 1.07 | 19.45 |
| class: a word in capitals | 2332 | 1535.26 ± 0.5% | 607.29 ± 0.4% | 28.75 ± 0.2% | 573.01 ± 0.1% | 43.51 ± 10.2% | 17.31 ± 0.4% | 83.05 ± 0.3% | 1535.24 ± 0.4% | 2.53 | 1.00 | 2.68 | 35.28 |
| class: a number | 8288 | 2590.58 ± 0.2% | 847.57 ± 0.0% | 28.43 ± 0.3% | 1531.85 ± 0.1% | 39.37 ± 15.2% | 0.52 ± 0.5% | 56.75 ± 0.5% | 2594.27 ± 0.4% | 3.06 | 1.00 | 1.69 | 65.80 |
| class: two capitalized words, second text | 5359 | 521.99 ± 0.4% | 528.19 ± 0.4% | 24.62 ± 0.1% | 486.64 ± 0.1% | 34.30 ± 14.4% | 16.98 ± 0.1% | 63.53 ± 0.4% | 522.17 ± 0.3% | 0.99 | 1.00 | 1.07 | 15.22 |
| other: a word between two words | 6104 | 779.69 ± 0.2% | 601.82 ± 0.2% | 24.67 ± 0.3% | 737.18 ± 0.2% | 104.99 ± 21.7% | 11.50 ± 0.2% | 69.18 ± 0.2% | 780.50 ± 0.1% | 1.30 | 1.00 | 1.06 | 7.43 |
| other: a number before a unit, second text | 1481 | 6143.83 ± 0.7% | 1133.84 ± 0.1% | 27.48 ± 0.2% | 5642.51 ± 0.3% | 40.88 ± 8.1% | 17.92 ± 0.2% | 66.88 ± 0.2% | 6115.08 ± 1.0% | 5.42 | 1.00 | 1.09 | 150.29 |
| other: a heading's start tag | 110 | 13930.33 ± 0.9% | 743.74 ± 0.2% | 28.39 ± 0.3% | 1714.30 ± 0.6% | 1579.48 ± 4.0% | 16.36 ± 0.4% | 88.29 ± 1.3% | 13949.12 ± 1.8% | 18.73 | 1.00 | 8.13 | 8.82 |
| other: a whole word | 217 | 15841.62 ± 1.8% | 602.16 ± 0.4% | 29.33 ± 0.3% | 14346.24 ± 3.5% | 49.23 ± 0.3% | 13.77 ± 0.3% | 55.43 ± 0.1% | 16154.03 ± 3.7% | 26.31 | 0.98 | 1.10 | 321.80 |
| other: a line's first word, second text | 3716 | 2594.03 ± 0.6% | 593.56 ± 0.4% | 31.36 ± 0.2% | 1722.34 ± 0.6% | 63.24 ± 7.3% | refused | refused | 2603.55 ± 0.3% | 4.37 | 1.00 | 1.51 | 41.02 |
| other: fourteen octets before an x | 87 | 20876.37 ± 6.6% | 258.43 ± 0.4% | 7.55 ± 0.2% | 4033.26 ± 0.7% | 10.64 ± 0.2% | differs | 17.69 ± 0.2% | 20634.26 ± 6.0% | 80.78 | 1.01 | 5.18 | 1962.80 |
| other: a Greek word | 21815 | 530.60 ± 1.0% | 425.14 ± 0.2% | 39.00 ± 0.1% | 290.45 ± 0.2% | 47.72 ± 10.9% | differs | refused | 530.00 ± 0.4% | 1.25 | 1.00 | 1.83 | 11.12 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.59 ± 0.2% | 29.64 ± 0.3% | 1.01 ± 0.3% | 19.48 ± 0.4% | 2.77 ± 0.5% | differs | 4.00 ± 0.3% | 29.62 ± 0.2% | 1.00 | 1.00 | 1.52 | 10.67 |
| a UUID | 32895 | 24.82 ± 0.3% | 24.63 ± 0.2% | 0.83 ± 0.1% | 15.09 ± 0.5% | 3.10 ± 0.1% | 0.72 ± 0.4% | 3.59 ± 0.3% | 24.68 ± 0.4% | 1.01 | 1.01 | 1.64 | 8.01 |
| an IPv4 address | 33176 | 39.05 ± 0.6% | 39.05 ± 0.7% | 2.31 ± 0.2% | 28.89 ± 0.5% | 6.66 ± 0.1% | differs | 4.16 ± 0.3% | 39.02 ± 0.7% | 1.00 | 1.00 | 1.35 | 5.87 |
| a date and time | 32954 | 34.05 ± 0.1% | 34.26 ± 0.2% | 1.61 ± 0.2% | 21.30 ± 0.9% | 7.04 ± 0.3% | 1.19 ± 0.1% | 7.04 ± 0.3% | 34.07 ± 0.2% | 0.99 | 1.00 | 1.60 | 4.84 |
| a field path | 32606 | 33.06 ± 0.1% | 33.05 ± 0.1% | 1.14 ± 0.2% | 23.12 ± 0.3% | 3.51 ± 1.0% | differs | 2.90 ± 0.3% | 33.08 ± 0.1% | 1.00 | 1.00 | 1.43 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.11 ± 0.2% | 11.15 ± 0.2% | 11.11 ± 0.5% | 11.49 ± 0.2% | 4.97 ± 2.0% | 0.91 ± 0.4% | none | 11.15 ± 0.4% | 1.00 | 1.00 | 0.97 | 2.24 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 223.44 ± 0.5% | 223.34 ± 0.5% | 270.64 ± 0.8% | 87.25 ± 0.4% | 220.57 ± 1.8% | 475.41 ± 1.0% | 3747.09 ± 3.1% | 223.75 ± 0.8% | 1.00 | 1.00 | 2.56 | 1.01 |
| a UUID | 62 | 152.81 ± 0.6% | 153.08 ± 0.7% | 174.94 ± 0.6% | 46.00 ± 0.4% | 98.28 ± 0.3% | 181.27 ± 1.4% | 4480.37 ± 2.0% | 153.80 ± 0.9% | 1.00 | 0.99 | 3.32 | 1.55 |
| an IPv4 address | 29 | 397.56 ± 0.2% | 398.46 ± 0.1% | 578.29 ± 0.3% | 77.12 ± 1.0% | 130.81 ± 2.5% | 291.06 ± 0.5% | 7632.86 ± 0.2% | 397.96 ± 0.3% | 1.00 | 1.00 | 5.16 | 3.04 |
| a date and time | 56 | 273.82 ± 0.3% | 273.88 ± 0.2% | 349.00 ± 0.1% | 72.67 ± 0.5% | 137.36 ± 1.1% | 315.74 ± 2.9% | 4956.81 ± 0.3% | 273.96 ± 0.3% | 1.00 | 1.00 | 3.77 | 1.99 |
| a field path | 39 | 226.07 ± 0.3% | 226.00 ± 0.7% | 274.15 ± 0.4% | 79.51 ± 0.1% | 206.44 ± 1.4% | 491.83 ± 1.8% | 4826.58 ± 0.2% | 225.33 ± 1.0% | 1.00 | 1.00 | 2.84 | 1.10 |
| literal: a word | 7 | 538.63 ± 0.6% | 572.41 ± 0.5% | 1033.93 ± 0.8% | 522.77 ± 0.1% | 630.13 ± 2.5% | 920.17 ± 0.4% | 29678.11 ± 0.3% | 538.37 ± 0.9% | 0.94 | 1.00 | 1.03 | 0.85 |
| literal: a word that is not there | 8 | 512.73 ± 0.2% | 547.75 ± 0.1% | 961.97 ± 0.1% | 469.54 ± 0.4% | 607.26 ± 1.9% | 870.29 ± 0.5% | 28509.55 ± 0.1% | 512.84 ± 0.1% | 0.94 | 1.00 | 1.09 | 0.84 |
| literal: one of four words | 26 | 220.64 ± 0.5% | 336.66 ± 0.3% | 461.21 ± 0.4% | 49.40 ± 1.3% | 243.69 ± 2.5% | 353.16 ± 2.1% | 15448.60 ± 0.3% | 220.46 ± 0.5% | 0.66 | 1.00 | 4.47 | 0.91 |
| literal: a word in any case | 11 | 414.02 ± 0.1% | 439.60 ± 0.3% | 667.41 ± 0.0% | 15.40 ± 0.2% | 655.24 ± 2.1% | refused | 23347.46 ± 0.1% | 414.18 ± 0.3% | 0.94 | 1.00 | 26.88 | 0.63 |
| literal: an href attribute | 12 | 291.23 ± 0.5% | 300.27 ± 0.2% | 393.83 ± 0.6% | 45.12 ± 1.2% | 502.23 ± 1.0% | 769.02 ± 0.1% | 21620.92 ± 0.7% | 291.40 ± 0.3% | 0.97 | 1.00 | 6.45 | 0.58 |
| literal: a word, second text | 10 | 469.35 ± 0.4% | 508.17 ± 0.4% | 847.23 ± 0.7% | 416.12 ± 4.0% | 539.49 ± 1.4% | 790.08 ± 0.3% | 26543.53 ± 0.3% | 470.43 ± 0.3% | 0.92 | 1.00 | 1.13 | 0.87 |
| class: two capitalized words | 23 | 408.04 ± 0.5% | 438.04 ± 0.3% | 661.68 ± 0.7% | 101.40 ± 0.2% | 505.08 ± 1.0% | 733.61 ± 0.3% | 6342.06 ± 0.1% | 408.53 ± 0.4% | 0.93 | 1.00 | 4.02 | 0.81 |
| class: a word that ends in ing | 9 | 492.14 ± 0.5% | 555.30 ± 0.4% | 1006.32 ± 0.1% | 133.51 ± 0.6% | 762.40 ± 2.9% | 1091.60 ± 0.4% | 15728.35 ± 0.0% | 492.54 ± 0.4% | 0.89 | 1.00 | 3.69 | 0.65 |
| class: a word in capitals | 16 | 462.34 ± 0.1% | 504.41 ± 0.1% | 869.30 ± 0.1% | 137.72 ± 1.2% | 754.46 ± 1.8% | 1007.39 ± 0.4% | 8329.86 ± 0.0% | 462.01 ± 0.2% | 0.92 | 1.00 | 3.36 | 0.61 |
| class: a number | 6 | 578.19 ± 0.2% | 643.71 ± 0.6% | 1320.00 ± 0.2% | 42.02 ± 0.7% | 1399.89 ± 2.2% | 1869.73 ± 0.9% | 22433.13 ± 0.1% | 578.17 ± 0.2% | 0.90 | 1.00 | 13.76 | 0.41 |
| class: two capitalized words, second text | 23 | 408.69 ± 0.4% | 438.50 ± 0.3% | 663.35 ± 0.4% | 101.23 ± 2.2% | 503.55 ± 2.2% | 759.11 ± 0.5% | 6343.55 ± 0.2% | 408.88 ± 0.3% | 0.93 | 1.00 | 4.04 | 0.81 |
| other: a word between two words | 13 | 466.33 ± 0.1% | 482.14 ± 0.1% | 769.45 ± 0.1% | 136.05 ± 0.5% | 506.33 ± 0.6% | 808.82 ± 0.5% | 14574.70 ± 0.1% | 465.61 ± 0.2% | 0.97 | 1.00 | 3.43 | 0.92 |
| other: a number before a unit, second text | 15 | 374.17 ± 0.3% | 413.83 ± 0.5% | 623.12 ± 0.2% | 39.64 ± 1.1% | 640.23 ± 0.6% | 887.37 ± 0.5% | 15161.24 ± 0.1% | 373.86 ± 0.3% | 0.90 | 1.00 | 9.44 | 0.58 |
| other: a heading's start tag | 13 | 306.40 ± 0.4% | 312.38 ± 0.2% | 414.65 ± 0.5% | 42.96 ± 0.4% | 636.31 ± 0.3% | 861.72 ± 0.4% | 17955.23 ± 0.2% | 306.81 ± 0.4% | 0.98 | 1.00 | 7.13 | 0.48 |
| other: a whole word | 11 | 486.31 ± 0.2% | 513.74 ± 0.3% | 855.38 ± 0.3% | 120.54 ± 1.2% | 567.27 ± 1.5% | 826.84 ± 0.7% | 26530.48 ± 0.3% | 486.19 ± 0.3% | 0.95 | 1.00 | 4.03 | 0.86 |
| other: a line's first word, second text | 17 | 473.98 ± 0.5% | 503.13 ± 0.1% | 847.60 ± 0.5% | 129.68 ± 0.5% | 707.36 ± 1.1% | refused | refused | 474.39 ± 0.7% | 0.94 | 1.00 | 3.65 | 0.67 |
| other: fourteen octets before an x | 16 | 100.37 ± 0.6% | 142.37 ± 1.1% | 165.02 ± 1.2% | 15.11 ± 0.3% | 457.38 ± 1.6% | 410.24 ± 0.5% | 12759.72 ± 0.3% | 100.39 ± 0.9% | 0.70 | 1.00 | 6.64 | 0.22 |
| other: a Greek word | 8 | 409.44 ± 0.2% | 550.50 ± 0.3% | 1035.92 ± 0.1% | 59.16 ± 0.6% | 1386.24 ± 1.3% | 1829.59 ± 0.3% | refused | 409.03 ± 0.2% | 0.74 | 1.00 | 6.92 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17123.16 ± 0.9% | not timed | not timed | 15968.60 ± 0.5% | 1908.60 ± 15.3% | not timed | not timed | 17231.04 ± 1.5% | | 0.99 | 1.07 | 8.97 |
| 01-literal/sherlock-casei-en | 522 | 11715.27 ± 2.3% | not timed | not timed | 3584.32 ± 0.1% | 32.50 ± 0.6% | not timed | not timed | 11791.82 ± 1.4% | | 0.99 | 3.27 | 360.52 |
| 01-literal/sherlock-ru | 724 | 17964.65 ± 0.5% | not timed | not timed | 17273.86 ± 0.6% | 1511.32 ± 5.7% | not timed | not timed | 17993.50 ± 0.4% | | 1.00 | 1.04 | 11.89 |
| 01-literal/sherlock-casei-ru | 746 | 6171.53 ± 0.5% | not timed | not timed | 3330.55 ± 0.2% | 31.83 ± 0.8% | not timed | not timed | 6167.16 ± 0.1% | | 1.00 | 1.85 | 193.86 |
| 01-literal/sherlock-zh | 30 | 18229.68 ± 1.2% | not timed | not timed | 18451.16 ± 0.4% | 2687.49 ± 19.7% | not timed | not timed | 18141.67 ± 1.0% | | 1.00 | 0.99 | 6.78 |
| 02-literal-alternate/sherlock-en | 714 | 6129.39 ± 0.7% | not timed | not timed | 3927.66 ± 0.3% | 16.63 ± 2.8% | not timed | not timed | 6130.09 ± 0.3% | | 1.00 | 1.56 | 368.51 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1972.87 ± 1.2% | not timed | not timed | 698.82 ± 0.2% | 11.05 ± 0.3% | not timed | not timed | 1983.20 ± 0.9% | | 0.99 | 2.82 | 178.59 |
| 02-literal-alternate/sherlock-ru | 899 | 5565.01 ± 0.1% | not timed | not timed | 3251.72 ± 0.1% | 22.64 ± 0.1% | not timed | not timed | 5565.04 ± 0.2% | | 1.00 | 1.71 | 245.80 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2056.68 ± 0.5% | not timed | not timed | 1233.83 ± 0.1% | 9.15 ± 0.1% | not timed | not timed | 2059.79 ± 0.5% | | 1.00 | 1.67 | 224.77 |
| 02-literal-alternate/sherlock-zh | 207 | 7340.42 ± 0.7% | not timed | not timed | 4159.84 ± 0.1% | 31.53 ± 0.1% | not timed | not timed | 7353.16 ± 0.7% | | 1.00 | 1.76 | 232.83 |
| 03-date/ascii | 111817 | 132.73 ± 1.0% | not timed | not timed | 96.07 ± 0.1% | 0.20 ± 3.9% | not timed | not timed | 133.44 ± 0.6% | | 0.99 | 1.38 | 654.59 |
| 04-ruff-noqa/real | 84 | 444.16 ± 0.1% | not timed | not timed | 464.61 ± 0.0% | 19.33 ± 2.6% | not timed | not timed | 445.17 ± 0.2% | | 1.00 | 0.96 | 22.98 |
| 04-ruff-noqa/tweaked | 44 | 842.98 ± 0.2% | not timed | not timed | 460.61 ± 0.1% | 367.47 ± 0.8% | not timed | not timed | 842.58 ± 0.1% | | 1.00 | 1.83 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.52 ± 0.4% | not timed | not timed | 4.94 ± 0.1% | 0.21 ± 1.2% | not timed | not timed | 5.54 ± 3.0% | | 1.00 | 1.12 | 26.68 |
| 06-cloud-flare-redos/original | 107 | 445.40 ± 0.2% | not timed | not timed | 214.50 ± 0.3% | 24.91 ± 0.1% | not timed | not timed | 445.53 ± 0.1% | | 1.00 | 2.08 | 17.88 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.38 ± 0.2% | not timed | not timed | 227.75 ± 0.0% | 26.76 ± 0.1% | not timed | not timed | 445.49 ± 0.2% | | 1.00 | 1.96 | 16.68 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.77 ± 0.3% | not timed | not timed | 255.06 ± 0.4% | 28.91 ± 0.2% | not timed | not timed | 627.94 ± 0.1% | | 1.00 | 2.46 | 21.71 |
| 07-unicode-character-data/parse-line | 558784 | 236.96 ± 5.5% | not timed | not timed | 173.91 ± 0.2% | 43.27 ± 7.5% | not timed | not timed | 237.66 ± 0.9% | | 1.00 | 1.36 | 5.48 |
| 08-words/all-english | 56691 | 124.78 ± 0.7% | not timed | not timed | 83.24 ± 0.1% | 12.73 ± 15.4% | not timed | not timed | 125.53 ± 0.7% | | 0.99 | 1.50 | 9.80 |
| 08-words/long-english | 839 | 617.70 ± 1.2% | not timed | not timed | 595.68 ± 0.0% | 32.62 ± 0.2% | not timed | not timed | 619.06 ± 1.2% | | 1.00 | 1.04 | 18.94 |
| 09-aws-keys/full | 0 | 1002.59 ± 0.1% | not timed | not timed | 462.49 ± 0.1% | 64.51 ± 0.3% | not timed | not timed | 1003.35 ± 0.2% | | 1.00 | 2.17 | 15.54 |
| 09-aws-keys/quick | 0 | 960.18 ± 1.3% | not timed | not timed | 986.57 ± 0.3% | 424.18 ± 0.8% | not timed | not timed | 961.16 ± 0.1% | | 1.00 | 0.97 | 2.26 |
| 10-bounded-repeat/letters-en | 1833 | 580.39 ± 2.8% | not timed | not timed | 518.01 ± 1.1% | 19.56 ± 0.4% | not timed | not timed | 580.61 ± 1.4% | | 1.00 | 1.12 | 29.67 |
| 10-bounded-repeat/letters-ru | 3475 | 506.67 ± 1.1% | not timed | not timed | 481.05 ± 0.2% | 23.69 ± 4.2% | not timed | not timed | 505.11 ± 1.2% | | 1.00 | 1.05 | 21.38 |
| 10-bounded-repeat/context | 53 | 108.08 ± 2.3% | not timed | not timed | 65.86 ± 0.7% | 19.79 ± 0.2% | not timed | not timed | 108.56 ± 1.9% | | 1.00 | 1.64 | 5.46 |
| 10-bounded-repeat/capitals | 11 | 636.73 ± 8.5% | not timed | not timed | 618.67 ± 0.1% | 36.57 ± 0.1% | not timed | not timed | 636.57 ± 8.4% | | 1.00 | 1.03 | 17.41 |
| 11-unstructured-to-json/extract | 600 | 89.52 ± 0.2% | not timed | not timed | 77.28 ± 0.2% | 49.05 ± 2.5% | not timed | not timed | 90.17 ± 0.2% | | 0.99 | 1.16 | 1.83 |
| 12-dictionary/single | 1 | 559.54 ± 1.4% | not timed | not timed | 562.04 ± 0.2% | 0.41 ± 0.1% | not timed | not timed | 560.64 ± 1.1% | | 1.00 | 1.00 | 1376.85 |
| 14-quadratic/1x | 100 | 22.39 ± 1.3% | not timed | not timed | 10.01 ± 0.4% | 0.98 ± 3.6% | not timed | not timed | 22.64 ± 0.3% | | 0.99 | 2.24 | 22.86 |
| 14-quadratic/2x | 200 | 20.08 ± 0.7% | not timed | not timed | 5.54 ± 0.4% | 0.53 ± 0.7% | not timed | not timed | 20.18 ± 0.8% | | 1.00 | 3.63 | 37.74 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.6% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.44 ± 0.4% | | 1.00 | 10.25 | 107.59 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 1.4% | not timed | not timed | 0.34 ± 0.6% | 0.55 ± 1.5% | not timed | not timed | 1.12 ± 0.9% | | 1.00 | 3.23 | 2.03 |
| 04-ruff-noqa/compile-real | 1 | 104.66 ± 0.3% | not timed | not timed | 13.70 ± 0.8% | 141.80 ± 3.1% | not timed | not timed | 104.70 ± 0.2% | | 1.00 | 7.64 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 14.60 ± 0.6% | not timed | not timed | 2.54 ± 1.3% | 6.46 ± 4.3% | not timed | not timed | 14.54 ± 1.1% | | 1.00 | 5.75 | 2.26 |
| 07-unicode-character-data/compile | 1 | 116.97 ± 1.6% | not timed | not timed | 25.79 ± 0.2% | 36.62 ± 3.3% | not timed | not timed | 116.92 ± 1.4% | | 1.00 | 4.54 | 3.19 |
| 09-aws-keys/compile-full | 1 | 54.07 ± 0.5% | not timed | not timed | 8.31 ± 0.5% | 23.36 ± 1.0% | not timed | not timed | 54.15 ± 1.3% | | 1.00 | 6.50 | 2.31 |
| 09-aws-keys/compile-quick | 1 | 183.81 ± 0.2% | not timed | not timed | 47.39 ± 0.5% | 133.94 ± 2.3% | not timed | not timed | 183.89 ± 0.4% | | 1.00 | 3.88 | 1.37 |
| 10-bounded-repeat/compile-context | 1 | 64.15 ± 0.4% | not timed | not timed | 11.22 ± 0.2% | 16.24 ± 2.3% | not timed | not timed | 63.95 ± 1.2% | | 1.00 | 5.72 | 3.95 |
| 10-bounded-repeat/compile-capitals | 1 | 78.33 ± 1.5% | not timed | not timed | 8.10 ± 0.7% | 24.00 ± 1.9% | not timed | not timed | 78.39 ± 2.9% | | 1.00 | 9.67 | 3.26 |
| 11-unstructured-to-json/compile | 1 | 179.75 ± 1.4% | not timed | not timed | 40.77 ± 0.5% | 67.95 ± 7.0% | not timed | not timed | 180.76 ± 1.0% | | 0.99 | 4.41 | 2.65 |
| 12-dictionary/compile-single | 1 | 0.35 ± 2.7% | not timed | not timed | 0.07 ± 13.9% | 0.09 ± 18.8% | not timed | not timed | 0.35 ± 1.5% | | 1.00 | 4.98 | 3.70 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.55 ± 2.4% | not timed | not timed | 6.51 ± 0.1% | 0.57 ± 23.7% | not timed | not timed | 7.65 ± 0.3% | | 0.99 | 1.16 | 13.13 |
| dictionary/search/english-10 | 690 | 422.33 ± 6.4% | not timed | not timed | 164.34 ± 0.8% | 0.00 ± 1.5% | not timed | not timed | 388.05 ± 15.0% | | 1.09 | 2.57 | 154769.47 |
| dictionary/search/english-15 | 15 | 561.06 ± 1.7% | not timed | not timed | 562.55 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 561.51 ± 1.3% | | 1.00 | 1.00 | 1523.38 |
| folly/awyer-inn-busted | 1 | 21100.48 ± 0.1% | not timed | not timed | 142.31 ± 0.1% | 43.83 ± 0.2% | not timed | not timed | 21159.93 ± 0.0% | | 1.00 | 148.27 | 481.41 |
| folly/literal-never-match-rare | 0 | 21115.52 ± 0.8% | not timed | not timed | 19919.03 ± 0.3% | 40912.86 ± 0.1% | not timed | not timed | 21144.63 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12828.98 ± 1.0% | not timed | not timed | 19888.74 ± 0.2% | 2195.10 ± 0.7% | not timed | not timed | 12828.82 ± 0.8% | | 1.00 | 0.65 | 5.84 |
| folly/literal-never-match-tricksy | 1 | 8945.47 ± 0.1% | not timed | not timed | 4415.41 ± 0.2% | 3052.33 ± 0.1% | not timed | not timed | 8966.75 ± 0.0% | | 1.00 | 2.03 | 2.93 |
| grep/every-line | 239963 | 1310.34 ± 0.4% | not timed | not timed | 949.23 ± 0.3% | 383.94 ± 19.1% | not timed | not timed | 1312.90 ± 0.6% | | 1.00 | 1.38 | 3.41 |
| grep/long-words-ascii | 5073 | 527.42 ± 0.0% | not timed | not timed | 469.29 ± 0.1% | 46.42 ± 8.3% | not timed | not timed | 526.48 ± 0.4% | | 1.00 | 1.12 | 11.36 |
| imported/leipzig/twain | 811 | 19021.52 ± 1.8% | not timed | not timed | 19599.72 ± 0.5% | 11923.27 ± 10.8% | not timed | not timed | 19034.00 ± 0.6% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9600.87 ± 1.7% | not timed | not timed | 4246.08 ± 0.2% | 37.64 ± 0.4% | not timed | not timed | 9694.19 ± 2.5% | | 0.99 | 2.26 | 255.10 |
| imported/leipzig/shing | 1540 | 14268.18 ± 4.7% | not timed | not timed | 13527.34 ± 0.2% | 34.04 ± 0.0% | not timed | not timed | 14769.36 ± 3.6% | | 0.97 | 1.05 | 419.11 |
| imported/leipzig/huck-saw | 262 | 8234.63 ± 3.1% | not timed | not timed | 5603.92 ± 0.3% | 31.83 ± 0.1% | not timed | not timed | 8450.32 ± 3.2% | | 0.97 | 1.47 | 258.73 |
| imported/leipzig/word-ending-nn | 262 | 603.57 ± 0.4% | not timed | not timed | 615.84 ± 0.1% | 24.79 ± 0.2% | not timed | not timed | 604.44 ± 0.1% | | 1.00 | 0.98 | 24.35 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10214.78 ± 1.0% | not timed | not timed | 4518.11 ± 1.3% | 11.49 ± 0.1% | not timed | not timed | 10295.19 ± 1.4% | | 0.99 | 2.26 | 888.81 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7822.09 ± 2.2% | not timed | not timed | 5488.99 ± 0.2% | 16.84 ± 0.1% | not timed | not timed | 7937.26 ± 2.2% | | 0.99 | 1.43 | 464.57 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4194.28 ± 1.3% | not timed | not timed | 425.57 ± 0.3% | 11.08 ± 0.0% | not timed | not timed | 4210.38 ± 0.8% | | 1.00 | 9.86 | 378.38 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7349.55 ± 2.8% | not timed | not timed | 615.47 ± 0.1% | 11.14 ± 0.1% | not timed | not timed | 7497.04 ± 3.0% | | 0.98 | 11.94 | 660.02 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7200.28 ± 3.0% | not timed | not timed | 615.70 ± 0.1% | 9.72 ± 0.1% | not timed | not timed | 7334.67 ± 3.2% | | 0.98 | 11.69 | 740.58 |
| imported/leipzig/tom-river | 2 | 6546.91 ± 1.9% | not timed | not timed | 5157.11 ± 0.2% | 30.90 ± 0.0% | not timed | not timed | 6601.24 ± 1.9% | | 0.99 | 1.27 | 211.88 |
| imported/leipzig/ing | 78424 | 603.25 ± 0.6% | not timed | not timed | 572.30 ± 0.1% | 28.05 ± 3.3% | not timed | not timed | 602.62 ± 0.7% | | 1.00 | 1.05 | 21.50 |
| imported/leipzig/ing-whitespace | 55248 | 1937.01 ± 1.6% | not timed | not timed | 2072.66 ± 0.7% | 20.49 ± 2.8% | not timed | not timed | 1944.47 ± 0.6% | | 1.00 | 0.93 | 94.53 |
| imported/leipzig/awyer-inn | 209 | 6348.61 ± 1.2% | not timed | not timed | 4278.62 ± 0.1% | 22.52 ± 0.1% | not timed | not timed | 6412.26 ± 1.4% | | 0.99 | 1.48 | 281.87 |
| imported/leipzig/quotes-bounded | 8886 | 2395.44 ± 1.3% | not timed | not timed | 3023.96 ± 0.6% | 38.23 ± 0.1% | not timed | not timed | 2395.06 ± 1.2% | | 1.00 | 0.79 | 62.65 |
| imported/leipzig/non-ascii-alternate | 2 | 12806.51 ± 2.4% | not timed | not timed | 5668.21 ± 0.1% | 50.93 ± 0.1% | not timed | not timed | 13065.27 ± 2.4% | | 0.98 | 2.26 | 251.45 |
| imported/leipzig/math-symbols | 69 | 1976.30 ± 0.4% | not timed | not timed | 618.46 ± 0.1% | 36.55 ± 0.3% | not timed | not timed | 1975.09 ± 0.6% | | 1.00 | 3.20 | 54.07 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.04 ± 0.3% | not timed | not timed | 616.29 ± 0.1% | 22.47 ± 0.1% | not timed | not timed | 570.82 ± 0.3% | | 1.00 | 0.93 | 25.50 |
| imported/lh3lh3-reb/uri | 17549 | 916.39 ± 0.1% | not timed | not timed | 1061.71 ± 0.2% | 27.97 ± 2.3% | not timed | not timed | 918.23 ± 0.2% | | 1.00 | 0.86 | 32.77 |
| imported/lh3lh3-reb/email | 15057 | 1319.24 ± 0.1% | not timed | not timed | 1156.74 ± 0.3% | 31.03 ± 3.2% | not timed | not timed | 1322.54 ± 0.1% | | 1.00 | 1.14 | 42.52 |
| imported/lh3lh3-reb/date | 668 | 1099.75 ± 0.2% | not timed | not timed | 1034.68 ± 0.2% | 50.23 ± 3.8% | not timed | not timed | 1101.95 ± 0.2% | | 1.00 | 1.06 | 21.90 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.19 ± 0.2% | not timed | not timed | 422.78 ± 0.1% | 15.79 ± 1.3% | not timed | not timed | 657.58 ± 0.1% | | 1.00 | 1.55 | 41.61 |
| imported/mariomka/email | 92 | 23584.01 ± 1.1% | not timed | not timed | 29553.57 ± 0.7% | 32.84 ± 0.1% | not timed | not timed | 23751.68 ± 2.1% | | 0.99 | 0.80 | 718.16 |
| imported/mariomka/uri | 5301 | 5577.25 ± 1.6% | not timed | not timed | 6112.27 ± 0.1% | 32.69 ± 0.5% | not timed | not timed | 5595.92 ± 0.9% | | 1.00 | 0.91 | 170.63 |
| imported/mariomka/ip | 5 | 2573.42 ± 2.7% | not timed | not timed | 2967.78 ± 0.2% | 20.97 ± 0.1% | not timed | not timed | 2570.42 ± 3.4% | | 1.00 | 0.87 | 122.74 |
| imported/rsc/no-exponential | 0 | 602.31 ± 0.2% | not timed | not timed | 320.94 ± 0.3% | 23.83 ± 0.2% | not timed | not timed | 606.55 ± 0.1% | | 0.99 | 1.88 | 25.27 |
| imported/rsc/literal | 1 | 2411.28 ± 2.0% | not timed | not timed | 1572.80 ± 6.8% | 187.09 ± 16.6% | not timed | not timed | 2410.40 ± 5.4% | | 1.00 | 1.53 | 12.89 |
| imported/rsc/not-literal | 2 | 876.39 ± 0.2% | not timed | not timed | 735.60 ± 0.6% | 46.32 ± 2.8% | not timed | not timed | 878.79 ± 9.7% | | 1.00 | 1.19 | 18.92 |
| imported/rsc/match-class | 1 | 1726.65 ± 0.5% | not timed | not timed | 1622.24 ± 0.5% | 58.41 ± 13.7% | not timed | not timed | 1726.59 ± 3.0% | | 1.00 | 1.06 | 29.56 |
| imported/rsc/match-class-in-range | 1 | 1718.90 ± 0.2% | not timed | not timed | 2291.29 ± 3.2% | 59.63 ± 12.6% | not timed | not timed | 1716.76 ± 2.8% | | 1.00 | 0.75 | 28.82 |
| imported/rsc/match-class-unicode | 1 | 552.61 ± 0.2% | not timed | not timed | 513.64 ± 0.0% | 72.58 ± 0.3% | not timed | not timed | 551.29 ± 0.5% | | 1.00 | 1.08 | 7.61 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1449.49 ± 0.3% | not timed | not timed | 944.36 ± 0.1% | 229.40 ± 0.4% | not timed | not timed | 1451.68 ± 0.2% | | 1.00 | 1.53 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21615.96 ± 0.1% | not timed | not timed | 14329.91 ± 0.1% | 3450.20 ± 0.6% | not timed | not timed | 21729.41 ± 0.1% | | 0.99 | 1.51 | 6.27 |
| imported/rsc/anchored-literal-short-match | 4 | 718.86 ± 2.0% | not timed | not timed | 488.86 ± 0.2% | 85.95 ± 7.7% | not timed | not timed | 721.99 ± 3.2% | | 1.00 | 1.47 | 8.36 |
| imported/rsc/anchored-literal-long-match | 4 | 10637.11 ± 2.1% | not timed | not timed | 7304.97 ± 0.2% | 1230.48 ± 13.5% | not timed | not timed | 10840.71 ± 3.2% | | 0.98 | 1.46 | 8.64 |
| imported/rsc/one-pass-short | 17 | 428.49 ± 1.7% | not timed | not timed | 217.54 ± 0.4% | 29.77 ± 10.5% | not timed | not timed | 430.46 ± 2.5% | | 1.00 | 1.97 | 14.39 |
| imported/rsc/one-pass-short-not | 17 | 281.23 ± 2.3% | not timed | not timed | 223.57 ± 0.3% | 29.81 ± 10.5% | not timed | not timed | 279.81 ± 2.1% | | 1.01 | 1.26 | 9.43 |
| imported/rsc/one-pass-long-prefix | 26 | 374.36 ± 7.8% | not timed | not timed | 278.93 ± 0.1% | 97.71 ± 15.1% | not timed | not timed | 384.77 ± 1.8% | | 0.97 | 1.34 | 3.83 |
| imported/rsc/one-pass-long-prefix-not | 26 | 380.79 ± 2.0% | not timed | not timed | 282.37 ± 0.2% | 62.28 ± 18.7% | not timed | not timed | 381.06 ± 2.2% | | 1.00 | 1.35 | 6.11 |
| imported/rsc/long-needle1 | 31 | 21928.44 ± 0.3% | not timed | not timed | 20113.54 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 21920.06 ± 0.2% | | 1.00 | 1.09 | 5841.06 |
| imported/rsc/long-needle2 | 31 | 22080.78 ± 0.2% | not timed | not timed | 216.47 ± 0.3% | 3.75 ± 0.2% | not timed | not timed | 22082.54 ± 0.2% | | 1.00 | 102.00 | 5896.03 |
| imported/rsc/easy0-32 | 26 | 1405.35 ± 2.1% | not timed | not timed | 1579.14 ± 1.9% | 147.91 ± 20.1% | not timed | not timed | 1410.58 ± 0.2% | | 1.00 | 0.89 | 9.50 |
| imported/rsc/easy0-1k | 26 | 12950.06 ± 7.0% | not timed | not timed | 12497.63 ± 1.0% | 2315.99 ± 11.1% | not timed | not timed | 12943.49 ± 0.2% | | 1.00 | 1.04 | 5.59 |
| imported/rsc/easy0-32k | 26 | 22677.20 ± 0.1% | not timed | not timed | 20335.95 ± 0.1% | 18783.46 ± 0.1% | not timed | not timed | 22677.14 ± 0.2% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21758.32 ± 2.0% | not timed | not timed | 19949.98 ± 2.6% | 37918.90 ± 2.8% | not timed | not timed | 21745.92 ± 1.5% | | 1.00 | 1.09 | 0.57 |
| imported/rsc/easy1-32 | 19 | 810.27 ± 2.3% | not timed | not timed | 642.17 ± 1.0% | 130.41 ± 16.0% | not timed | not timed | 813.37 ± 2.5% | | 1.00 | 1.26 | 6.21 |
| imported/rsc/easy1-1k | 19 | 16614.60 ± 2.3% | not timed | not timed | 13034.86 ± 0.4% | 2467.64 ± 15.1% | not timed | not timed | 16658.39 ± 2.0% | | 1.00 | 1.27 | 6.73 |
| imported/rsc/easy1-32k | 19 | 519590.01 ± 2.5% | not timed | not timed | 410141.14 ± 0.5% | 20622.41 ± 30.8% | not timed | not timed | 522648.40 ± 0.1% | | 0.99 | 1.27 | 25.20 |
| imported/rsc/easy1-1mb | 19 | 16703467.24 ± 0.4% | not timed | not timed | 12978186.15 ± 0.4% | 38099.73 ± 4.5% | not timed | not timed | 16746758.51 ± 0.1% | | 1.00 | 1.29 | 438.41 |
| imported/rsc/medium-32 | 27 | 784.02 ± 3.2% | not timed | not timed | 639.35 ± 0.3% | 69.87 ± 7.5% | not timed | not timed | 788.64 ± 0.1% | | 0.99 | 1.23 | 11.22 |
| imported/rsc/medium-1k | 27 | 13993.16 ± 0.1% | not timed | not timed | 11283.28 ± 0.1% | 72.11 ± 0.1% | not timed | not timed | 14066.05 ± 0.1% | | 0.99 | 1.24 | 194.06 |
| imported/rsc/medium-32k | 27 | 436530.59 ± 0.6% | not timed | not timed | 350661.87 ± 0.2% | 48.84 ± 0.1% | not timed | not timed | 438222.49 ± 0.1% | | 1.00 | 1.24 | 8938.79 |
| imported/rsc/medium-1mb | 27 | 13921468.43 ± 0.4% | not timed | not timed | 11361586.47 ± 0.1% | 48.84 ± 0.1% | not timed | not timed | 14020975.13 ± 0.2% | | 0.99 | 1.23 | 285062.68 |
| imported/rsc/hard-32 | 58 | 424.37 ± 1.9% | not timed | not timed | 366.22 ± 0.1% | 49.15 ± 20.4% | not timed | not timed | 422.34 ± 0.1% | | 1.00 | 1.16 | 8.64 |
| imported/rsc/hard-1k | 27 | 13601.95 ± 0.1% | not timed | not timed | 11516.33 ± 0.1% | 40.68 ± 0.1% | not timed | not timed | 13554.31 ± 0.2% | | 1.00 | 1.18 | 334.37 |
| imported/rsc/hard-32k | 27 | 424959.18 ± 0.1% | not timed | not timed | 353989.09 ± 0.6% | 29.41 ± 0.1% | not timed | not timed | 423761.49 ± 0.3% | | 1.00 | 1.20 | 14450.55 |
| imported/rsc/hard-1mb | 51 | 8465293.39 ± 0.2% | not timed | not timed | 7277055.54 ± 0.2% | 29.37 ± 0.1% | not timed | not timed | 8447501.86 ± 0.4% | | 1.00 | 1.16 | 288270.38 |
| imported/rsc/reallyhard0-32 | 58 | 268.89 ± 2.6% | not timed | not timed | 225.03 ± 0.2% | 49.38 ± 7.5% | not timed | not timed | 268.11 ± 0.2% | | 1.00 | 1.19 | 5.45 |
| imported/rsc/reallyhard0-1k | 27 | 582.84 ± 0.4% | not timed | not timed | 584.15 ± 0.1% | 40.76 ± 0.1% | not timed | not timed | 578.42 ± 0.2% | | 1.01 | 1.00 | 14.30 |
| imported/rsc/reallyhard0-32k | 27 | 605.36 ± 0.3% | not timed | not timed | 617.40 ± 0.1% | 29.40 ± 0.1% | not timed | not timed | 599.88 ± 0.4% | | 1.01 | 0.98 | 20.59 |
| imported/rsc/reallyhard0-1mb | 51 | 570.77 ± 1.0% | not timed | not timed | 617.89 ± 0.2% | 29.33 ± 0.2% | not timed | not timed | 569.61 ± 0.5% | | 1.00 | 0.92 | 19.46 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.13 ± 2.0% | not timed | not timed | 195.11 ± 0.1% | 60.21 ± 11.4% | not timed | not timed | 292.48 ± 2.0% | | 1.00 | 1.50 | 4.85 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6926.94 ± 0.1% | not timed | not timed | 5940.37 ± 0.2% | 34.43 ± 0.1% | not timed | not timed | 6965.60 ± 0.1% | | 0.99 | 1.17 | 201.20 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21748.90 ± 0.1% | not timed | not timed | 19226.20 ± 0.1% | 25.06 ± 0.3% | not timed | not timed | 21765.52 ± 0.1% | | 1.00 | 1.13 | 867.98 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21648.92 ± 0.4% | not timed | not timed | 19836.76 ± 0.7% | 25.05 ± 1.5% | not timed | not timed | 21611.72 ± 1.5% | | 1.00 | 1.09 | 864.10 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.37 ± 2.0% | not timed | not timed | 214.79 ± 0.1% | 60.79 ± 12.6% | not timed | not timed | 285.92 ± 1.9% | | 1.00 | 1.33 | 4.69 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5865.82 ± 0.1% | not timed | not timed | 6199.31 ± 0.1% | 34.63 ± 0.2% | not timed | not timed | 5870.57 ± 0.0% | | 1.00 | 0.95 | 169.41 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21203.42 ± 0.2% | not timed | not timed | 19316.58 ± 0.5% | 24.92 ± 3.3% | not timed | not timed | 21198.49 ± 0.1% | | 1.00 | 1.10 | 850.87 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21535.72 ± 1.4% | not timed | not timed | 19749.88 ± 2.5% | 25.05 ± 3.5% | not timed | not timed | 21503.94 ± 2.5% | | 1.00 | 1.09 | 859.65 |
| imported/sherlock/name-sherlock | 776 | 19951.41 ± 1.7% | not timed | not timed | 18794.55 ± 0.2% | 10209.07 ± 22.5% | not timed | not timed | 19988.68 ± 1.9% | | 1.00 | 1.06 | 1.95 |
| imported/sherlock/name-holmes | 2766 | 14771.62 ± 1.5% | not timed | not timed | 15709.79 ± 0.4% | 3067.78 ± 17.0% | not timed | not timed | 14959.29 ± 1.5% | | 0.99 | 0.94 | 4.82 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19943.43 ± 1.8% | not timed | not timed | 18706.66 ± 0.2% | 8130.21 ± 23.0% | not timed | not timed | 19994.62 ± 2.3% | | 1.00 | 1.07 | 2.45 |
| imported/sherlock/name-sherlock-casei | 816 | 15521.64 ± 0.1% | not timed | not timed | 4012.85 ± 0.2% | 32.55 ± 0.4% | not timed | not timed | 15520.40 ± 0.1% | | 1.00 | 3.87 | 476.87 |
| imported/sherlock/name-holmes-casei | 2802 | 9371.08 ± 3.3% | not timed | not timed | 3320.12 ± 0.1% | 37.40 ± 0.0% | not timed | not timed | 9394.72 ± 1.5% | | 1.00 | 2.82 | 250.58 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12327.34 ± 0.4% | not timed | not timed | 3954.69 ± 0.1% | 32.42 ± 0.3% | not timed | not timed | 12327.49 ± 0.1% | | 1.00 | 3.12 | 380.23 |
| imported/sherlock/name-whitespace | 1461 | 15511.63 ± 7.2% | not timed | not timed | 14652.65 ± 0.4% | 7177.55 ± 33.1% | not timed | not timed | 15566.70 ± 5.4% | | 1.00 | 1.06 | 2.16 |
| imported/sherlock/name-alt1 | 1142 | 11591.89 ± 0.3% | not timed | not timed | 16571.66 ± 1.4% | 4104.40 ± 17.7% | not timed | not timed | 11603.00 ± 2.5% | | 1.00 | 0.70 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8861.32 ± 0.3% | not timed | not timed | 3830.19 ± 0.1% | 30.96 ± 0.0% | not timed | not timed | 8864.60 ± 0.3% | | 1.00 | 2.31 | 286.22 |
| imported/sherlock/name-alt3 | 4507 | 5550.45 ± 0.3% | not timed | not timed | 3633.12 ± 0.1% | 9.85 ± 4.1% | not timed | not timed | 5554.82 ± 0.4% | | 1.00 | 1.53 | 563.26 |
| imported/sherlock/name-alt3-casei | 4593 | 1514.41 ± 2.3% | not timed | not timed | 286.18 ± 0.2% | 6.33 ± 0.3% | not timed | not timed | 1524.73 ± 1.4% | | 0.99 | 5.29 | 239.19 |
| imported/sherlock/name-alt4 | 3686 | 6418.36 ± 0.2% | not timed | not timed | 3782.50 ± 0.1% | 30.91 ± 0.1% | not timed | not timed | 6415.89 ± 0.1% | | 1.00 | 1.70 | 207.62 |
| imported/sherlock/name-alt4-casei | 4254 | 2783.45 ± 2.1% | not timed | not timed | 2586.11 ± 0.1% | 19.61 ± 0.2% | not timed | not timed | 2797.48 ± 1.7% | | 0.99 | 1.08 | 141.97 |
| imported/sherlock/name-alt5 | 4028 | 6347.70 ± 0.3% | not timed | not timed | 3744.15 ± 0.1% | 21.53 ± 0.1% | not timed | not timed | 6357.85 ± 0.2% | | 1.00 | 1.70 | 294.89 |
| imported/sherlock/name-alt5-casei | 4104 | 3492.68 ± 1.5% | not timed | not timed | 2209.15 ± 0.1% | 14.10 ± 0.1% | not timed | not timed | 3504.57 ± 0.9% | | 1.00 | 1.58 | 247.69 |
| imported/sherlock/no-match-uncommon | 0 | 22031.58 ± 0.2% | not timed | not timed | 19920.18 ± 0.1% | 37888.48 ± 0.5% | not timed | not timed | 22024.44 ± 0.1% | | 1.00 | 1.11 | 0.58 |
| imported/sherlock/no-match-common | 0 | 19886.13 ± 0.1% | not timed | not timed | 19908.90 ± 0.2% | 1242.06 ± 0.7% | not timed | not timed | 19882.54 ± 0.2% | | 1.00 | 1.00 | 16.01 |
| imported/sherlock/no-match-really-common | 0 | 15425.03 ± 0.2% | not timed | not timed | 19044.42 ± 0.3% | 1234.07 ± 1.0% | not timed | not timed | 15406.04 ± 0.2% | | 1.00 | 0.81 | 12.50 |
| imported/sherlock/the-lower | 21654 | 2225.32 ± 1.0% | not timed | not timed | 2343.19 ± 0.7% | 240.11 ± 14.1% | not timed | not timed | 2230.39 ± 1.3% | | 1.00 | 0.95 | 9.27 |
| imported/sherlock/the-upper | 2223 | 12290.85 ± 10.8% | not timed | not timed | 13621.70 ± 0.4% | 2632.01 ± 23.6% | not timed | not timed | 12328.20 ± 2.2% | | 1.00 | 0.90 | 4.67 |
| imported/sherlock/the-casei | 23961 | 1930.33 ± 1.1% | not timed | not timed | 1323.38 ± 0.4% | 34.73 ± 0.7% | not timed | not timed | 1933.94 ± 0.4% | | 1.00 | 1.46 | 55.58 |
| imported/sherlock/everything-greedy | 581881 | 279.24 ± 0.5% | not timed | not timed | 165.31 ± 0.4% | 28.69 ± 32.2% | not timed | not timed | 279.42 ± 0.8% | | 1.00 | 1.69 | 9.73 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.47 ± 0.2% | not timed | not timed | 213.66 ± 0.3% | 32.99 ± 0.1% | not timed | not timed | 491.28 ± 0.2% | | 1.00 | 2.30 | 14.93 |
| imported/sherlock/letters | 447175 | 60.06 ± 0.3% | not timed | not timed | 33.07 ± 0.2% | 6.68 ± 3.3% | not timed | not timed | 60.34 ± 0.3% | | 1.00 | 1.82 | 8.99 |
| imported/sherlock/letters-upper | 14180 | 442.89 ± 1.5% | not timed | not timed | 371.67 ± 0.1% | 29.69 ± 20.8% | not timed | not timed | 445.67 ± 0.2% | | 0.99 | 1.19 | 14.92 |
| imported/sherlock/letters-lower | 432995 | 61.28 ± 0.6% | not timed | not timed | 33.85 ± 0.3% | 5.34 ± 34.4% | not timed | not timed | 61.51 ± 1.1% | | 1.00 | 1.81 | 11.47 |
| imported/sherlock/words | 447639 | 113.37 ± 0.5% | not timed | not timed | 82.89 ± 0.5% | 13.83 ± 30.0% | not timed | not timed | 113.20 ± 1.4% | | 1.00 | 1.37 | 8.20 |
| imported/sherlock/before-holmes | 4073 | 10368.95 ± 0.4% | not timed | not timed | 8494.43 ± 0.4% | 24.07 ± 0.6% | not timed | not timed | 10393.79 ± 0.3% | | 1.00 | 1.22 | 430.83 |
| imported/sherlock/before-after-holmes | 2593 | 9780.11 ± 0.6% | not timed | not timed | 9597.00 ± 0.4% | 23.74 ± 2.0% | not timed | not timed | 9792.67 ± 0.7% | | 1.00 | 1.02 | 411.90 |
| imported/sherlock/holmes-cochar-watson | 150 | 5236.91 ± 0.1% | not timed | not timed | 3430.71 ± 0.1% | 30.96 ± 0.1% | not timed | not timed | 5236.95 ± 0.3% | | 1.00 | 1.53 | 169.17 |
| imported/sherlock/holmes-coword-watson | 14309 | 1268.17 ± 0.4% | not timed | not timed | 1119.27 ± 0.2% | 6.78 ± 0.1% | not timed | not timed | 1266.07 ± 1.7% | | 1.00 | 1.13 | 186.94 |
| imported/sherlock/quotes | 14437 | 1460.34 ± 0.2% | not timed | not timed | 1755.85 ± 0.6% | 35.17 ± 0.4% | not timed | not timed | 1452.54 ± 0.2% | | 1.01 | 0.83 | 41.53 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17548.07 ± 0.3% | not timed | not timed | 16333.90 ± 0.2% | 36.79 ± 0.1% | not timed | not timed | 17554.19 ± 0.1% | | 1.00 | 1.07 | 476.95 |
| imported/sherlock/word-ending-n | 35297 | 472.52 ± 0.9% | not timed | not timed | 409.77 ± 0.2% | 23.45 ± 20.9% | not timed | not timed | 474.40 ± 0.2% | | 1.00 | 1.15 | 20.15 |
| imported/sherlock/repeated-class-negation | 2130 | 12677.54 ± 1.3% | not timed | not timed | 10896.49 ± 0.4% | 11.58 ± 0.1% | not timed | not timed | 12643.12 ± 0.8% | | 1.00 | 1.16 | 1094.95 |
| imported/sherlock/ing-suffix | 20547 | 561.20 ± 0.5% | not timed | not timed | 517.82 ± 0.1% | 28.78 ± 0.1% | not timed | not timed | 560.11 ± 0.4% | | 1.00 | 1.08 | 19.50 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1660.41 ± 0.3% | not timed | not timed | 2078.32 ± 0.4% | 20.49 ± 0.2% | not timed | not timed | 1659.48 ± 0.2% | | 1.00 | 0.80 | 81.04 |
| opt/accelerate/whole-line | 239963 | 458.04 ± 0.3% | not timed | not timed | 371.94 ± 0.1% | 92.53 ± 15.9% | not timed | not timed | 457.81 ± 0.1% | | 1.00 | 1.23 | 4.95 |
| opt/accelerate/non-dna | 16745 | 428.43 ± 0.2% | not timed | not timed | 398.59 ± 0.1% | 29.47 ± 19.1% | not timed | not timed | 429.56 ± 0.6% | | 1.00 | 1.07 | 14.54 |
| opt/backtrack/words-english | 40536 | 130.86 ± 0.1% | not timed | not timed | 94.80 ± 0.2% | 19.88 ± 7.4% | not timed | not timed | 130.79 ± 1.5% | | 1.00 | 1.38 | 6.58 |
| opt/fixed-length/too-small-ascii | 0 | 1322.07 ± 0.3% | not timed | not timed | 690.91 ± 1.8% | 80.44 ± 0.6% | not timed | not timed | 1334.84 ± 0.8% | | 0.99 | 1.91 | 16.44 |
| opt/fixed-length/too-big-ascii | 0 | 10309.45 ± 0.6% | not timed | not timed | 5736.58 ± 0.4% | 126.38 ± 0.2% | not timed | not timed | 10349.42 ± 0.4% | | 1.00 | 1.80 | 81.57 |
| opt/fixed-length/go33484-1 | 0 | 1985916.41 ± 0.7% | not timed | not timed | 1094906.09 ± 0.3% | 61495.40 ± 0.3% | not timed | not timed | 1981440.88 ± 0.5% | | 1.00 | 1.81 | 32.29 |
| opt/fixed-length/go33484-2 | 0 | 1986738.83 ± 0.3% | not timed | not timed | 1099871.63 ± 0.4% | 32195.20 ± 1.6% | not timed | not timed | 1982231.83 ± 0.7% | | 1.00 | 1.81 | 61.71 |
| opt/fixed-length/go33484-3 | 0 | 198441.55 ± 0.8% | not timed | not timed | 109591.19 ± 0.2% | 763.91 ± 0.3% | not timed | not timed | 197920.41 ± 0.7% | | 1.00 | 1.81 | 259.77 |
| opt/literal-alt/one-pattern | 1 | 560.50 ± 3.2% | not timed | not timed | 532.15 ± 0.0% | 0.40 ± 0.2% | not timed | not timed | 561.24 ± 1.5% | | 1.00 | 1.05 | 1412.31 |
| opt/onepass/fn-predicate | 916 | 377.76 ± 0.7% | not timed | not timed | 333.08 ± 0.1% | 201.94 ± 14.2% | not timed | not timed | 376.76 ± 0.7% | | 1.00 | 1.13 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 181.28 ± 10.5% | not timed | not timed | 203.10 ± 0.1% | 81.59 ± 7.9% | not timed | not timed | 184.10 ± 1.9% | | 0.98 | 0.89 | 2.22 |
| opt/prefilter/literal-english | 1 | 19348.93 ± 0.4% | not timed | not timed | 19517.01 ± 0.5% | 17319.63 ± 0.5% | not timed | not timed | 19333.86 ± 0.4% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13495.43 ± 0.3% | not timed | not timed | 4312.96 ± 0.3% | 32.57 ± 0.7% | not timed | not timed | 13460.71 ± 0.5% | | 1.00 | 3.13 | 414.40 |
| opt/prefilter/literal-russian | 1 | 21175.81 ± 0.6% | not timed | not timed | 19665.44 ± 0.5% | 3333.05 ± 0.1% | not timed | not timed | 21154.49 ± 0.7% | | 1.00 | 1.08 | 6.35 |
| opt/prefilter/literal-casei-russian | 1 | 8519.03 ± 0.6% | not timed | not timed | 3890.38 ± 0.2% | 31.88 ± 0.3% | not timed | not timed | 8524.26 ± 0.7% | | 1.00 | 2.19 | 267.22 |
| opt/prefilter/rust-functions | 948 | 6812.27 ± 0.2% | not timed | not timed | 8917.61 ± 0.4% | 1867.00 ± 0.2% | not timed | not timed | 6823.04 ± 0.4% | | 1.00 | 0.76 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29664831.92 ± 0.0% | not timed | not timed | 21506798.85 ± 0.4% | 50.30 ± 0.3% | not timed | not timed | 29475906.15 ± 0.0% | | 1.01 | 1.38 | 589743.62 |
| opt/reverse-inner/holmes | 2593 | 9799.04 ± 0.6% | not timed | not timed | 9580.24 ± 0.7% | 24.07 ± 2.5% | not timed | not timed | 9804.69 ± 0.7% | | 1.00 | 1.02 | 407.11 |
| opt/reverse-inner/email | 47 | 35679.23 ± 2.1% | not timed | not timed | 45107.78 ± 1.3% | 32.29 ± 0.3% | not timed | not timed | 36249.43 ± 2.2% | | 0.98 | 0.79 | 1104.89 |
| opt/reverse-inner/factored-prefix | 3542 | 595.25 ± 0.7% | not timed | not timed | 597.87 ± 0.0% | 12.55 ± 0.4% | not timed | not timed | 594.78 ± 0.6% | | 1.00 | 1.00 | 47.43 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20372.78 ± 0.1% | not timed | not timed | 619.27 ± 0.1% | 74.98 ± 0.1% | not timed | not timed | 20604.50 ± 0.1% | | 0.99 | 32.90 | 271.72 |
| opt/reverse-inner/no-quadratic-forward | 0 | 674.31 ± 3.9% | not timed | not timed | 288.96 ± 0.2% | 24.87 ± 0.1% | not timed | not timed | 669.85 ± 4.5% | | 1.01 | 2.33 | 27.12 |
| opt/reverse-suffix/holmes | 4073 | 10385.34 ± 0.4% | not timed | not timed | 8487.57 ± 0.2% | 23.92 ± 1.2% | not timed | not timed | 10412.32 ± 0.2% | | 1.00 | 1.22 | 434.25 |
| opt/reverse-suffix/no-quadratic | 0 | 20456.45 ± 0.1% | not timed | not timed | 614.33 ± 0.1% | 74.92 ± 0.1% | not timed | not timed | 20602.91 ± 0.1% | | 0.99 | 33.30 | 273.06 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.81 ± 2.3% | not timed | not timed | 131.47 ± 0.1% | 13.14 ± 15.0% | not timed | not timed | 158.64 ± 3.2% | | 1.01 | 1.22 | 12.16 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.46 ± 3.6% | not timed | not timed | 131.77 ± 0.1% | 13.10 ± 15.9% | not timed | not timed | 160.35 ± 3.1% | | 0.99 | 1.21 | 12.17 |
| reported/i1095-word-repetition/unicode-search | 512 | 199.11 ± 19.6% | not timed | not timed | 0.55 ± 0.2% | 113.15 ± 1.4% | not timed | not timed | 207.69 ± 22.6% | | 0.96 | 361.50 | 1.76 |
| reported/i1095-word-repetition/ascii-search | 256 | 320.97 ± 0.2% | not timed | not timed | 295.00 ± 0.2% | 103.47 ± 1.0% | not timed | not timed | 321.79 ± 0.2% | | 1.00 | 1.09 | 3.10 |
| reported/i13-subset-regex/original-ascii | 4094 | 10231.35 ± 11.2% | not timed | not timed | 4504.25 ± 0.7% | 11.51 ± 0.1% | not timed | not timed | 10213.21 ± 54.3% | | 1.00 | 2.27 | 888.61 |
| reported/i13-subset-regex/original-unicode | 4094 | 10201.07 ± 5.1% | not timed | not timed | 251.88 ± 2.9% | 11.51 ± 1.5% | not timed | not timed | 10216.26 ± 1.1% | | 1.00 | 40.50 | 886.15 |
| reported/i13-subset-regex/big-ascii | 1955 | 9709.65 ± 1.9% | not timed | not timed | 67.07 ± 3.5% | 9.86 ± 0.2% | not timed | not timed | 9709.56 ± 3.4% | | 1.00 | 144.76 | 984.61 |
| reported/i13-subset-regex/big-unicode | 1955 | 9690.91 ± 2.3% | not timed | not timed | 12.31 ± 54.9% | 9.88 ± 0.2% | not timed | not timed | 9752.31 ± 2.5% | | 0.99 | 787.24 | 980.81 |
| reported/i13-subset-regex/huge-ascii | 55 | 9243.12 ± 2.5% | not timed | not timed | 11.04 ± 0.1% | 8.78 ± 0.1% | not timed | not timed | 9288.05 ± 2.4% | | 1.00 | 837.03 | 1053.11 |
| reported/i13-subset-regex/huge-unicode | 55 | 9226.36 ± 2.7% | not timed | not timed | 11.04 ± 0.3% | 8.78 ± 0.1% | not timed | not timed | 9282.08 ± 2.2% | | 0.99 | 836.03 | 1050.76 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.04 ± 0.1% | 8.76 ± 1.6% | not timed | not timed | 5.85 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.85 ± 0.1% | not timed | not timed | 10.98 ± 0.4% | 8.78 ± 0.2% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.04 ± 0.3% | not timed | not timed | 104.76 ± 0.1% | 6.66 ± 0.1% | not timed | not timed | 480.54 ± 0.4% | | 1.00 | 4.60 | 72.37 |
| reported/i787-keywords/opt-ascii | 5674 | 482.28 ± 0.2% | not timed | not timed | 273.39 ± 0.3% | 10.30 ± 0.5% | not timed | not timed | 481.93 ± 0.2% | | 1.00 | 1.76 | 46.82 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.3% | not timed | not timed | 4.95 ± 0.2% | 0.05 ± 0.5% | not timed | not timed | 7.11 ± 0.3% | | 1.01 | 1.45 | 145.89 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.2% | 0.01 ± 0.3% | not timed | not timed | 3.42 ± 0.2% | | 1.01 | 1.25 | 270.02 |
| slow/quadratic-haystack-1x | 100 | 22.50 ± 6.5% | not timed | not timed | 10.07 ± 0.1% | 1.01 ± 13.1% | not timed | not timed | 22.56 ± 2.0% | | 1.00 | 2.23 | 22.26 |
| slow/quadratic-haystack-2x | 200 | 20.15 ± 1.2% | not timed | not timed | 5.55 ± 0.4% | 0.54 ± 0.6% | not timed | not timed | 20.13 ± 7.7% | | 1.00 | 3.63 | 36.99 |
| unicode/codepoints/any-one | 1112064 | 293.24 ± 0.7% | not timed | not timed | 175.72 ± 0.1% | 18.36 ± 4.2% | not timed | not timed | 293.23 ± 0.4% | | 1.00 | 1.67 | 15.98 |
| unicode/codepoints/any-all | 4382592 | 292.14 ± 0.4% | not timed | not timed | 246.70 ± 0.2% | 117.67 ± 0.3% | not timed | not timed | 291.81 ± 0.2% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.79 ± 1.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.76 ± 0.2% | not timed | not timed | 615.98 ± 1.0% | 135.59 ± 0.2% | not timed | not timed | 603.80 ± 0.3% | | 1.00 | 0.98 | 4.45 |
| unicode/overlapping-words/ascii | 6156 | 44.57 ± 0.3% | not timed | not timed | 39.01 ± 0.1% | 3.94 ± 1.1% | not timed | not timed | 44.66 ± 0.1% | | 1.00 | 1.14 | 11.30 |
| unicode/overlapping-words/english | 6156 | 18.12 ± 0.2% | not timed | not timed | 4.47 ± 0.1% | 2.34 ± 0.3% | not timed | not timed | 17.29 ± 0.3% | | 1.05 | 4.05 | 7.74 |
| unicode/overlapping-words/russian | 5710 | 9.01 ± 10.5% | not timed | not timed | 3.87 ± 0.3% | 6.31 ± 9.4% | not timed | not timed | 6.82 ± 0.9% | | 1.32 | 2.33 | 1.43 |
| unicode/word/boundary-any-english | 450561 | 125.75 ± 9.0% | not timed | not timed | 82.81 ± 0.2% | 11.78 ± 22.3% | not timed | not timed | 126.57 ± 0.4% | | 0.99 | 1.52 | 10.67 |
| unicode/word/boundary-long-english | 3466 | 608.95 ± 0.6% | not timed | not timed | 604.84 ± 0.1% | 32.51 ± 0.8% | not timed | not timed | 608.86 ± 0.9% | | 1.00 | 1.01 | 18.73 |
| unicode/word/around-holmes-english | 27 | 18056.86 ± 0.3% | not timed | not timed | 19241.46 ± 0.2% | 22.17 ± 0.7% | not timed | not timed | 17938.83 ± 0.2% | | 1.01 | 0.94 | 814.34 |
| wild/bibleref/long | 874 | 568.30 ± 0.1% | not timed | not timed | 585.04 ± 0.1% | 6.82 ± 0.3% | not timed | not timed | 566.76 ± 0.2% | | 1.00 | 0.97 | 83.28 |
| wild/bibleref/short | 30 | 28.99 ± 0.6% | not timed | not timed | 30.66 ± 0.2% | 14.08 ± 10.7% | not timed | not timed | 28.86 ± 3.8% | | 1.00 | 0.95 | 2.06 |
| wild/bibleref/line | 874 | 396.29 ± 1.9% | not timed | not timed | 212.68 ± 0.1% | 9.28 ± 8.4% | not timed | not timed | 396.16 ± 0.1% | | 1.00 | 1.86 | 42.73 |
| wild/caddy/caddy | 6 | 415.48 ± 4.8% | not timed | not timed | 246.18 ± 0.1% | 67.61 ± 12.2% | not timed | not timed | 416.24 ± 0.2% | | 1.00 | 1.69 | 6.15 |
| wild/dot-star-capture/rust-src-tools | 6 | 1057.73 ± 1.0% | not timed | not timed | 344.56 ± 0.2% | 13.53 ± 0.2% | not timed | not timed | 1062.21 ± 0.1% | | 1.00 | 3.07 | 78.20 |
| wild/ruff/noqa | 84 | 444.06 ± 0.2% | not timed | not timed | 461.16 ± 0.1% | 19.62 ± 2.2% | not timed | not timed | 444.18 ± 2.4% | | 1.00 | 0.96 | 22.64 |
| wild/ruff/unnecessary-coding-comment | 16 | 980.95 ± 0.5% | not timed | not timed | 701.23 ± 0.0% | 136.57 ± 10.8% | not timed | not timed | 979.63 ± 0.5% | | 1.00 | 1.40 | 7.18 |
| wild/ruff/string-quote-prefix | 2972 | 1423.06 ± 0.7% | not timed | not timed | 440.39 ± 0.1% | 317.42 ± 25.4% | not timed | not timed | 1422.20 ± 0.7% | | 1.00 | 3.23 | 4.48 |
| wild/ruff/space-around-operator | 1224378 | 222.23 ± 1.8% | not timed | not timed | 186.86 ± 0.1% | 18.49 ± 1.6% | not timed | not timed | 222.53 ± 1.8% | | 1.00 | 1.19 | 12.02 |
| wild/ruff/shebang | 282 | 1021.14 ± 0.6% | not timed | not timed | 317.84 ± 0.2% | 116.58 ± 11.4% | not timed | not timed | 1023.14 ± 0.5% | | 1.00 | 3.21 | 8.76 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13532.65 ± 0.3% | not timed | not timed | 13851.84 ± 0.2% | 6941.12 ± 1.3% | not timed | not timed | 13540.05 ± 0.2% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12895.04 ± 0.5% | not timed | not timed | 13512.10 ± 0.5% | 6416.16 ± 0.2% | not timed | not timed | 12886.88 ± 0.3% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12662.14 ± 0.5% | not timed | not timed | 13692.67 ± 0.3% | 6616.46 ± 1.4% | not timed | not timed | 12670.28 ± 0.3% | | 1.00 | 0.92 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9746.37 ± 0.3% | not timed | not timed | 13613.60 ± 0.6% | 6687.65 ± 0.6% | not timed | not timed | 9753.11 ± 0.2% | | 1.00 | 0.72 | 1.46 |
| wild/url/search | 234965 | 463.87 ± 0.5% | not timed | not timed | 65.68 ± 0.7% | 2.23 ± 0.7% | not timed | not timed | 464.65 ± 0.6% | | 1.00 | 7.06 | 207.91 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.9% | not timed | not timed | 0.01 ± 1.0% | 0.01 ± 18.1% | not timed | not timed | 0.03 ± 61.6% | | 0.99 | 3.01 | 3.77 |
| dictionary/compile/english-15 | 1 | 0.35 ± 24.5% | not timed | not timed | 0.07 ± 0.1% | 0.10 ± 23.0% | not timed | not timed | 0.35 ± 1.5% | | 1.00 | 4.97 | 3.51 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 8.7% | not timed | not timed | 0.02 ± 0.8% | 36.65 ± 9.8% | not timed | not timed | 0.22 ± 3.5% | | 0.98 | 11.70 | 0.0060 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.68 ± 14.0% | not timed | not timed | 11.53 ± 0.5% | 59.37 ± 20.7% | not timed | not timed | 46.49 ± 1.2% | | 0.98 | 3.96 | 0.77 |
| reported/i787-keywords/compile | 1 | 36.34 ± 2.8% | not timed | not timed | 2.13 ± 0.4% | 17.11 ± 21.5% | not timed | not timed | 36.37 ± 15.4% | | 1.00 | 17.07 | 2.12 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 346.21 ± 2.7% | not timed | not timed | 117.25 ± 0.2% | 584.72 ± 25.4% | not timed | not timed | 352.29 ± 1.4% | | 0.98 | 2.95 | 0.59 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.84 ± 2.5% | not timed | not timed | 4.11 ± 0.9% | 42.44 ± 14.3% | not timed | not timed | 45.87 ± 2.2% | | 1.00 | 11.15 | 1.08 |
| unicode/compile/one-letter | 53 | 6.48 ± 12.8% | not timed | not timed | 4.53 ± 0.7% | 65.95 ± 2.1% | not timed | not timed | 6.49 ± 12.2% | | 1.00 | 1.43 | 0.0983 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 14.5% | not timed | not timed | 0.10 ± 0.5% | 66.42 ± 9.1% | not timed | not timed | 1.03 ± 11.3% | | 0.98 | 10.16 | 0.0152 |
| unicode/compile/fifty-letters-ascii | 1 | 212.65 ± 6.9% | not timed | not timed | 52.82 ± 0.4% | 186.24 ± 28.6% | not timed | not timed | 218.85 ± 4.9% | | 0.97 | 4.03 | 1.14 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 343.00 ± 15.9% | not timed | not timed | 47.25 ± 1.0% | 691.34 ± 21.5% | not timed | not timed | 346.15 ± 1.6% | | 0.99 | 7.26 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 604.88 ± 12.1% | not timed | not timed | 146.28 ± 0.1% | 688.22 ± 24.3% | not timed | not timed | 610.00 ± 4.1% | | 0.99 | 4.13 | 0.88 |
| unicode/compile/negated-class-matches-codepoint | 1 | 286.45 ± 4.0% | not timed | not timed | 50.59 ± 0.2% | 1221.43 ± 5.2% | not timed | not timed | 294.79 ± 4.9% | | 0.97 | 5.66 | 0.23 |
| wild/bibleref/compile | 3 | 5.69 ± 2.5% | not timed | not timed | 1.91 ± 0.7% | 31.87 ± 3.7% | not timed | not timed | 5.76 ± 2.2% | | 0.99 | 2.98 | 0.18 |
| wild/url/compile | 1 | 0.56 ± 6.4% | not timed | not timed | 0.15 ± 0.6% | 0.41 ± 30.1% | not timed | not timed | 0.56 ± 5.9% | | 0.99 | 3.83 | 1.37 |

