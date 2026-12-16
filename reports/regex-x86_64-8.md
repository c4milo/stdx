# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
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
| literal: a word | 217 | 25550.98 ± 1.6% | 9457.67 ± 3.6% | 30.23 ± 3.0% | 23226.87 ± 5.4% | 9205.61 ± 10.1% | 12.03 ± 4.1% | 86.47 ± 3.1% | 25354.70 ± 2.4% | 2.70 | 1.01 | 1.10 | 2.78 |
| literal: a word that is not there | 0 | 29154.83 ± 13.4% | 8522.16 ± 2.8% | 30.23 ± 4.5% | 25814.43 ± 1.5% | 28600.57 ± 4.3% | 11.75 ± 3.7% | 81.36 ± 4.3% | 29153.79 ± 1.0% | 3.42 | 1.00 | 1.13 | 1.02 |
| literal: one of four words | 661 | 10244.74 ± 4.0% | 1415.27 ± 3.1% | 15.93 ± 3.5% | 7599.58 ± 3.6% | 23.32 ± 2.7% | 3.52 ± 1.2% | 6.54 ± 1.7% | 10061.76 ± 4.3% | 7.24 | 1.02 | 1.35 | 439.29 |
| literal: a word in any case | 217 | 22192.10 ± 2.1% | 1518.59 ± 2.0% | 21.15 ± 2.3% | 7791.97 ± 3.0% | 43.55 ± 4.7% | refused | differs | 22038.17 ± 2.6% | 14.61 | 1.01 | 2.85 | 509.61 |
| literal: an href attribute | 33 | 21221.06 ± 2.2% | 507.03 ± 2.0% | 26.61 ± 3.4% | 21271.96 ± 5.9% | 2013.73 ± 4.9% | 8.40 ± 3.6% | 70.79 ± 1.8% | 21058.90 ± 2.2% | 41.85 | 1.01 | 1.00 | 10.54 |
| literal: a word, second text | 123 | 27033.82 ± 1.7% | 3998.73 ± 2.4% | 29.17 ± 1.7% | 23460.94 ± 3.3% | 6855.09 ± 6.2% | 15.61 ± 3.0% | 75.11 ± 1.9% | 26960.41 ± 1.4% | 6.76 | 1.00 | 1.15 | 3.94 |
| class: two capitalized words | 1331 | 860.89 ± 2.2% | 506.42 ± 1.8% | 27.99 ± 1.3% | 480.03 ± 1.7% | 38.35 ± 1.7% | 10.17 ± 1.1% | 62.91 ± 0.7% | 862.13 ± 2.5% | 1.70 | 1.00 | 1.79 | 22.45 |
| class: a word that ends in ing | 3399 | 485.29 ± 2.9% | 485.74 ± 1.7% | 19.05 ± 6.1% | 458.64 ± 2.0% | 27.03 ± 10.1% | 5.76 ± 5.3% | 17.11 ± 2.0% | 486.45 ± 1.1% | 1.00 | 1.00 | 1.06 | 17.95 |
| class: a word in capitals | 2332 | 1256.93 ± 3.7% | 512.40 ± 5.3% | 29.53 ± 2.1% | 473.80 ± 7.5% | 41.03 ± 10.1% | 12.17 ± 3.1% | 81.68 ± 3.6% | 1238.12 ± 18.6% | 2.45 | 1.02 | 2.65 | 30.64 |
| class: a number | 8288 | 2418.07 ± 6.9% | 702.27 ± 1.9% | 29.00 ± 4.0% | 1654.60 ± 0.9% | 42.96 ± 15.7% | 0.34 ± 0.9% | 56.04 ± 2.4% | 2425.02 ± 1.0% | 3.44 | 1.00 | 1.46 | 56.28 |
| class: two capitalized words, second text | 5359 | 429.11 ± 1.3% | 441.98 ± 1.8% | 25.26 ± 2.1% | 406.47 ± 2.2% | 32.96 ± 10.2% | 13.40 ± 1.5% | 57.96 ± 2.4% | 431.69 ± 1.4% | 0.97 | 0.99 | 1.06 | 13.02 |
| other: a word between two words | 6104 | 734.72 ± 2.8% | 509.52 ± 12.8% | 25.75 ± 3.0% | 701.03 ± 3.3% | 108.30 ± 8.1% | 7.87 ± 2.7% | 64.78 ± 2.7% | 742.38 ± 4.9% | 1.44 | 0.99 | 1.05 | 6.78 |
| other: a number before a unit, second text | 1481 | 7507.49 ± 3.1% | 962.71 ± 2.3% | 28.22 ± 2.7% | 7239.55 ± 6.0% | 39.10 ± 1.5% | 14.01 ± 2.3% | 61.39 ± 3.7% | 7412.41 ± 3.5% | 7.80 | 1.01 | 1.04 | 191.99 |
| other: a heading's start tag | 110 | 16015.21 ± 3.7% | 625.29 ± 2.1% | 29.23 ± 2.8% | 2088.78 ± 0.9% | 1499.17 ± 8.6% | 10.61 ± 1.5% | 90.50 ± 1.2% | 16004.28 ± 1.9% | 25.61 | 1.00 | 7.67 | 10.68 |
| other: a whole word | 217 | 19815.95 ± 7.7% | 511.11 ± 3.2% | 28.16 ± 1.1% | 18858.59 ± 1.9% | 46.11 ± 3.8% | 10.21 ± 4.3% | 50.65 ± 7.0% | 19782.79 ± 3.4% | 38.77 | 1.00 | 1.05 | 429.77 |
| other: a line's first word, second text | 3716 | 2122.60 ± 5.8% | 501.80 ± 2.4% | 29.12 ± 3.0% | 1926.29 ± 4.8% | 64.35 ± 4.5% | refused | refused | 2078.47 ± 5.7% | 4.23 | 1.02 | 1.10 | 32.98 |
| other: fourteen octets before an x | 87 | 24410.31 ± 2.8% | 248.96 ± 2.6% | 7.49 ± 1.7% | 3320.27 ± 2.8% | 8.87 ± 2.1% | differs | 15.09 ± 1.1% | 24508.56 ± 4.4% | 98.05 | 1.00 | 7.35 | 2753.36 |
| other: a Greek word | 21815 | 495.99 ± 2.3% | 378.58 ± 2.9% | 39.32 ± 4.2% | 248.99 ± 2.6% | 50.01 ± 10.1% | differs | refused | 501.91 ± 2.5% | 1.31 | 0.99 | 1.99 | 9.92 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 25.20 ± 2.9% | 25.14 ± 12.0% | 0.94 ± 2.3% | 16.93 ± 2.7% | 2.49 ± 3.1% | differs | 3.73 ± 1.3% | 25.21 ± 2.0% | 1.00 | 1.00 | 1.49 | 10.11 |
| a UUID | 32895 | 23.57 ± 1.4% | 23.56 ± 2.2% | 0.71 ± 1.9% | 12.90 ± 3.1% | 2.50 ± 2.8% | 0.56 ± 2.5% | 2.99 ± 2.9% | 23.58 ± 2.0% | 1.00 | 1.00 | 1.83 | 9.41 |
| an IPv4 address | 33176 | 30.79 ± 1.6% | 31.00 ± 2.1% | 1.97 ± 2.0% | 24.53 ± 2.3% | 6.00 ± 1.9% | differs | 3.53 ± 1.7% | 30.66 ± 2.7% | 0.99 | 1.00 | 1.26 | 5.13 |
| a date and time | 32954 | 31.89 ± 1.7% | 31.66 ± 1.2% | 1.41 ± 1.9% | 18.71 ± 1.6% | 7.74 ± 1.7% | 1.03 ± 2.0% | 6.67 ± 1.3% | 31.65 ± 1.9% | 1.01 | 1.01 | 1.70 | 4.12 |
| a field path | 32606 | 26.48 ± 3.3% | 26.61 ± 2.5% | 1.05 ± 2.3% | 19.48 ± 2.6% | 2.80 ± 1.8% | differs | 2.32 ± 2.0% | 26.50 ± 1.7% | 1.00 | 1.00 | 1.36 | 9.44 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.46 ± 3.9% | 9.78 ± 2.3% | 9.60 ± 1.4% | 11.79 ± 2.2% | 5.14 ± 3.0% | 0.84 ± 2.9% | none | 9.84 ± 2.7% | 0.97 | 0.96 | 0.80 | 1.84 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 237.56 ± 4.3% | 239.28 ± 13.2% | 287.25 ± 4.5% | 87.80 ± 3.8% | 199.05 ± 12.3% | 555.57 ± 9.4% | 3036.55 ± 3.7% | 237.90 ± 2.1% | 0.99 | 1.00 | 2.71 | 1.19 |
| a UUID | 62 | 155.92 ± 2.0% | 156.71 ± 3.5% | 176.42 ± 2.2% | 47.65 ± 2.4% | 85.87 ± 26.4% | 198.44 ± 3.6% | 3361.33 ± 2.3% | 156.15 ± 2.6% | 0.99 | 1.00 | 3.27 | 1.82 |
| an IPv4 address | 29 | 427.44 ± 5.7% | 426.28 ± 3.1% | 602.34 ± 3.6% | 75.49 ± 2.1% | 121.46 ± 1.5% | 344.45 ± 2.6% | 5940.58 ± 3.3% | 427.38 ± 2.6% | 1.00 | 1.00 | 5.66 | 3.52 |
| a date and time | 56 | 320.82 ± 2.5% | 318.99 ± 2.9% | 410.09 ± 1.5% | 72.60 ± 0.7% | 125.40 ± 3.9% | 360.11 ± 1.8% | 3652.87 ± 0.8% | 321.98 ± 1.5% | 1.01 | 1.00 | 4.42 | 2.56 |
| a field path | 39 | 238.38 ± 1.6% | 239.54 ± 1.9% | 289.26 ± 2.8% | 79.86 ± 2.7% | 188.19 ± 2.6% | 568.10 ± 1.7% | 3773.78 ± 1.6% | 240.74 ± 4.2% | 1.00 | 0.99 | 2.99 | 1.27 |
| literal: a word | 7 | 617.84 ± 8.9% | 670.15 ± 2.5% | 1220.03 ± 4.3% | 524.29 ± 2.6% | 619.86 ± 3.6% | 1179.49 ± 2.1% | 23900.67 ± 2.8% | 623.96 ± 2.3% | 0.92 | 0.99 | 1.18 | 1.00 |
| literal: a word that is not there | 8 | 594.23 ± 5.9% | 638.78 ± 12.0% | 1141.28 ± 1.7% | 478.26 ± 2.8% | 586.79 ± 2.3% | 1077.79 ± 2.6% | 22693.98 ± 3.5% | 591.45 ± 2.2% | 0.93 | 1.00 | 1.24 | 1.01 |
| literal: one of four words | 26 | 245.97 ± 3.0% | 396.19 ± 3.1% | 541.78 ± 2.6% | 38.50 ± 2.6% | 230.46 ± 17.8% | 399.23 ± 2.8% | 11402.24 ± 3.6% | 246.74 ± 0.6% | 0.62 | 1.00 | 6.39 | 1.07 |
| literal: a word in any case | 11 | 434.51 ± 2.9% | 467.77 ± 2.4% | 684.71 ± 12.0% | 13.13 ± 6.1% | 641.79 ± 2.8% | refused | 18627.04 ± 2.7% | 435.90 ± 3.7% | 0.93 | 1.00 | 33.10 | 0.68 |
| literal: an href attribute | 12 | 341.56 ± 2.4% | 351.52 ± 5.9% | 471.07 ± 3.4% | 39.06 ± 3.4% | 479.03 ± 4.0% | 938.87 ± 2.2% | 16980.88 ± 3.5% | 340.02 ± 2.7% | 0.97 | 1.00 | 8.74 | 0.71 |
| literal: a word, second text | 10 | 556.58 ± 9.6% | 606.43 ± 1.9% | 1025.12 ± 2.7% | 435.34 ± 1.7% | 509.83 ± 19.5% | 953.73 ± 1.7% | 20519.66 ± 2.2% | 550.84 ± 2.2% | 0.92 | 1.01 | 1.28 | 1.09 |
| class: two capitalized words | 23 | 464.35 ± 1.7% | 505.78 ± 3.6% | 768.77 ± 5.2% | 100.72 ± 6.5% | 474.29 ± 27.3% | 862.99 ± 1.9% | 5582.83 ± 4.2% | 459.22 ± 4.9% | 0.92 | 1.01 | 4.61 | 0.98 |
| class: a word that ends in ing | 9 | 533.33 ± 2.2% | 623.22 ± 1.5% | 1143.69 ± 1.7% | 133.40 ± 2.6% | 699.16 ± 13.7% | 1345.34 ± 0.7% | 13627.61 ± 1.4% | 532.29 ± 1.5% | 0.86 | 1.00 | 4.00 | 0.76 |
| class: a word in capitals | 16 | 501.04 ± 2.2% | 547.71 ± 5.2% | 955.94 ± 1.5% | 137.43 ± 2.1% | 705.42 ± 2.7% | 1258.45 ± 2.2% | 7434.25 ± 2.6% | 493.87 ± 3.5% | 0.91 | 1.01 | 3.65 | 0.71 |
| class: a number | 6 | 603.98 ± 20.5% | 697.48 ± 3.5% | 1347.69 ± 3.0% | 34.90 ± 1.9% | 1302.95 ± 4.8% | 2300.54 ± 9.8% | 18327.34 ± 8.4% | 609.04 ± 3.9% | 0.87 | 0.99 | 17.30 | 0.46 |
| class: two capitalized words, second text | 23 | 464.03 ± 7.0% | 514.32 ± 3.5% | 783.39 ± 5.6% | 103.23 ± 2.4% | 480.17 ± 21.4% | 894.91 ± 4.8% | 5723.60 ± 2.7% | 470.56 ± 4.0% | 0.90 | 0.99 | 4.49 | 0.97 |
| other: a word between two words | 13 | 542.58 ± 1.3% | 567.23 ± 1.2% | 916.26 ± 6.5% | 139.69 ± 5.0% | 474.78 ± 2.5% | 961.52 ± 2.6% | 12015.20 ± 1.7% | 539.61 ± 3.2% | 0.96 | 1.01 | 3.88 | 1.14 |
| other: a number before a unit, second text | 15 | 399.54 ± 4.8% | 460.79 ± 1.8% | 700.64 ± 3.3% | 33.02 ± 2.2% | 583.38 ± 5.1% | 1065.34 ± 5.3% | 11650.80 ± 1.1% | 403.36 ± 7.7% | 0.87 | 0.99 | 12.10 | 0.68 |
| other: a heading's start tag | 13 | 353.81 ± 1.9% | 358.96 ± 2.8% | 482.05 ± 2.6% | 37.55 ± 2.0% | 583.80 ± 1.4% | 1047.13 ± 2.6% | 14471.84 ± 3.0% | 352.42 ± 2.5% | 0.99 | 1.00 | 9.42 | 0.61 |
| other: a whole word | 11 | 567.83 ± 8.5% | 600.96 ± 2.2% | 1020.83 ± 1.4% | 121.72 ± 1.8% | 546.28 ± 3.3% | 999.98 ± 1.0% | 20214.13 ± 3.5% | 565.67 ± 1.5% | 0.94 | 1.00 | 4.67 | 1.04 |
| other: a line's first word, second text | 17 | 521.65 ± 1.0% | 564.24 ± 1.6% | 947.59 ± 2.2% | 132.38 ± 2.0% | 643.49 ± 22.7% | refused | refused | 524.35 ± 2.7% | 0.92 | 0.99 | 3.94 | 0.81 |
| other: fourteen octets before an x | 16 | 91.83 ± 1.3% | 130.27 ± 2.7% | 151.91 ± 1.7% | 14.42 ± 1.8% | 419.21 ± 3.1% | 471.38 ± 2.6% | 10820.00 ± 1.4% | 91.50 ± 2.2% | 0.70 | 1.00 | 6.37 | 0.22 |
| other: a Greek word | 8 | 404.95 ± 2.7% | 570.04 ± 2.1% | 1078.71 ± 2.2% | 47.67 ± 1.3% | 1278.07 ± 21.4% | 2260.29 ± 2.9% | refused | 407.96 ± 2.8% | 0.71 | 0.99 | 8.49 | 0.32 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 27098.61 ± 3.1% | not timed | not timed | 20489.26 ± 0.7% | 1967.82 ± 17.3% | not timed | not timed | 27028.10 ± 1.6% | | 1.00 | 1.32 | 13.77 |
| 01-literal/sherlock-casei-en | 522 | 22279.58 ± 5.1% | not timed | not timed | 6646.41 ± 0.8% | 29.41 ± 1.3% | not timed | not timed | 22291.35 ± 1.8% | | 1.00 | 3.35 | 757.57 |
| 01-literal/sherlock-ru | 724 | 26323.05 ± 1.6% | not timed | not timed | 20811.92 ± 2.4% | 1098.09 ± 3.1% | not timed | not timed | 26414.25 ± 2.6% | | 1.00 | 1.26 | 23.97 |
| 01-literal/sherlock-casei-ru | 746 | 8838.59 ± 1.1% | not timed | not timed | 5220.71 ± 2.7% | 32.10 ± 4.6% | not timed | not timed | 8853.44 ± 1.7% | | 1.00 | 1.69 | 275.35 |
| 01-literal/sherlock-zh | 30 | 28053.52 ± 1.3% | not timed | not timed | 24770.26 ± 0.9% | 1240.88 ± 2.2% | not timed | not timed | 27961.88 ± 1.3% | | 1.00 | 1.13 | 22.61 |
| 02-literal-alternate/sherlock-en | 714 | 9515.49 ± 1.1% | not timed | not timed | 7319.99 ± 2.0% | 17.47 ± 2.0% | not timed | not timed | 9572.34 ± 1.3% | | 0.99 | 1.30 | 544.58 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1791.08 ± 2.7% | not timed | not timed | 1879.91 ± 1.4% | 10.16 ± 2.5% | not timed | not timed | 1792.84 ± 2.4% | | 1.00 | 0.95 | 176.26 |
| 02-literal-alternate/sherlock-ru | 899 | 7640.76 ± 2.5% | not timed | not timed | 3967.00 ± 2.5% | 22.55 ± 2.9% | not timed | not timed | 7709.51 ± 2.3% | | 0.99 | 1.93 | 338.84 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1827.04 ± 3.6% | not timed | not timed | 963.70 ± 16.8% | 8.79 ± 4.1% | not timed | not timed | 1849.06 ± 9.0% | | 0.99 | 1.90 | 207.83 |
| 02-literal-alternate/sherlock-zh | 207 | 13197.34 ± 2.3% | not timed | not timed | 8533.68 ± 1.0% | 33.31 ± 1.3% | not timed | not timed | 13118.15 ± 1.3% | | 1.01 | 1.55 | 396.16 |
| 03-date/ascii | 111817 | 112.25 ± 1.9% | not timed | not timed | 87.07 ± 1.4% | 0.19 ± 1.5% | not timed | not timed | 112.64 ± 1.7% | | 1.00 | 1.29 | 582.72 |
| 04-ruff-noqa/real | 84 | 440.50 ± 1.9% | not timed | not timed | 439.01 ± 1.4% | 19.34 ± 1.3% | not timed | not timed | 445.15 ± 2.8% | | 0.99 | 1.00 | 22.78 |
| 04-ruff-noqa/tweaked | 44 | 776.30 ± 0.6% | not timed | not timed | 443.74 ± 2.1% | 311.52 ± 12.9% | not timed | not timed | 769.55 ± 0.6% | | 1.01 | 1.75 | 2.49 |
| 05-lexer-veryl/single | 124800 | 4.16 ± 2.8% | not timed | not timed | 4.55 ± 2.3% | 0.20 ± 5.0% | not timed | not timed | 4.15 ± 7.1% | | 1.00 | 0.92 | 20.39 |
| 06-cloud-flare-redos/original | 107 | 405.56 ± 1.3% | not timed | not timed | 195.77 ± 2.1% | 24.06 ± 3.0% | not timed | not timed | 406.37 ± 3.5% | | 1.00 | 2.07 | 16.86 |
| 06-cloud-flare-redos/simplified-short | 102 | 399.93 ± 3.3% | not timed | not timed | 176.88 ± 1.6% | 25.89 ± 2.6% | not timed | not timed | 401.30 ± 4.8% | | 1.00 | 2.26 | 15.45 |
| 06-cloud-flare-redos/simplified-long | 10000 | 489.17 ± 14.0% | not timed | not timed | 213.94 ± 6.0% | 28.86 ± 1.8% | not timed | not timed | 486.43 ± 1.7% | | 1.01 | 2.29 | 16.95 |
| 07-unicode-character-data/parse-line | 558784 | 213.47 ± 3.3% | not timed | not timed | 167.63 ± 2.0% | 39.71 ± 14.9% | not timed | not timed | 212.25 ± 6.9% | | 1.01 | 1.27 | 5.38 |
| 08-words/all-english | 56691 | 105.99 ± 2.2% | not timed | not timed | 72.86 ± 3.3% | 10.71 ± 6.7% | not timed | not timed | 105.32 ± 2.9% | | 1.01 | 1.45 | 9.90 |
| 08-words/long-english | 839 | 515.47 ± 1.5% | not timed | not timed | 491.90 ± 1.6% | 29.15 ± 16.2% | not timed | not timed | 514.93 ± 2.8% | | 1.00 | 1.05 | 17.68 |
| 09-aws-keys/full | 0 | 923.94 ± 1.5% | not timed | not timed | 447.06 ± 0.9% | 57.43 ± 1.3% | not timed | not timed | 919.64 ± 4.8% | | 1.00 | 2.07 | 16.09 |
| 09-aws-keys/quick | 0 | 1005.81 ± 1.7% | not timed | not timed | 735.70 ± 2.2% | 358.19 ± 2.0% | not timed | not timed | 1009.92 ± 0.9% | | 1.00 | 1.37 | 2.81 |
| 10-bounded-repeat/letters-en | 1833 | 515.31 ± 4.5% | not timed | not timed | 446.77 ± 2.6% | 18.96 ± 2.0% | not timed | not timed | 512.75 ± 6.2% | | 1.00 | 1.15 | 27.18 |
| 10-bounded-repeat/letters-ru | 3475 | 424.31 ± 1.5% | not timed | not timed | 396.68 ± 1.1% | 20.40 ± 15.2% | not timed | not timed | 426.44 ± 3.2% | | 1.00 | 1.07 | 20.80 |
| 10-bounded-repeat/context | 53 | 94.16 ± 1.9% | not timed | not timed | 59.99 ± 9.3% | 19.31 ± 2.3% | not timed | not timed | 95.18 ± 5.6% | | 0.99 | 1.57 | 4.88 |
| 10-bounded-repeat/capitals | 11 | 526.91 ± 8.7% | not timed | not timed | 505.45 ± 2.5% | 34.94 ± 1.1% | not timed | not timed | 526.47 ± 8.8% | | 1.00 | 1.04 | 15.08 |
| 11-unstructured-to-json/extract | 600 | 67.76 ± 1.2% | not timed | not timed | 63.26 ± 1.2% | 49.20 ± 3.5% | not timed | not timed | 67.59 ± 2.8% | | 1.00 | 1.07 | 1.38 |
| 12-dictionary/single | 1 | 452.26 ± 4.8% | not timed | not timed | 432.68 ± 2.7% | 0.37 ± 2.7% | not timed | not timed | 450.27 ± 3.7% | | 1.00 | 1.05 | 1227.20 |
| 14-quadratic/1x | 100 | 24.46 ± 3.9% | not timed | not timed | 10.80 ± 2.7% | 0.98 ± 4.5% | not timed | not timed | 24.57 ± 4.6% | | 1.00 | 2.27 | 24.88 |
| 14-quadratic/2x | 200 | 22.48 ± 3.7% | not timed | not timed | 5.27 ± 1.9% | 0.54 ± 2.3% | not timed | not timed | 22.09 ± 2.2% | | 1.02 | 4.27 | 41.41 |
| 14-quadratic/10x | 1000 | 11.15 ± 12.0% | not timed | not timed | 1.01 ± 3.3% | 0.12 ± 2.8% | not timed | not timed | 11.15 ± 3.0% | | 1.00 | 11.00 | 95.60 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 5.5% | not timed | not timed | 0.33 ± 7.9% | 0.51 ± 7.6% | not timed | not timed | 1.08 ± 5.4% | | 1.01 | 3.24 | 2.14 |
| 04-ruff-noqa/compile-real | 1 | 113.00 ± 5.0% | not timed | not timed | 11.99 ± 1.9% | 132.98 ± 4.9% | not timed | not timed | 113.17 ± 2.9% | | 1.00 | 9.42 | 0.85 |
| 05-lexer-veryl/compile-single | 1 | 14.32 ± 2.9% | not timed | not timed | 2.31 ± 3.5% | 6.09 ± 2.9% | not timed | not timed | 14.40 ± 3.5% | | 0.99 | 6.21 | 2.35 |
| 07-unicode-character-data/compile | 1 | 120.26 ± 1.3% | not timed | not timed | 24.15 ± 1.3% | 33.82 ± 2.9% | not timed | not timed | 120.00 ± 0.6% | | 1.00 | 4.98 | 3.56 |
| 09-aws-keys/compile-full | 1 | 45.07 ± 1.0% | not timed | not timed | 6.77 ± 0.9% | 21.95 ± 2.4% | not timed | not timed | 44.96 ± 2.8% | | 1.00 | 6.66 | 2.05 |
| 09-aws-keys/compile-quick | 1 | 175.80 ± 2.8% | not timed | not timed | 45.34 ± 6.5% | 126.23 ± 1.3% | not timed | not timed | 174.94 ± 2.9% | | 1.00 | 3.88 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 47.68 ± 5.8% | not timed | not timed | 10.67 ± 1.7% | 16.00 ± 5.9% | not timed | not timed | 47.18 ± 1.5% | | 1.01 | 4.47 | 2.98 |
| 10-bounded-repeat/compile-capitals | 1 | 64.69 ± 2.5% | not timed | not timed | 8.06 ± 0.9% | 23.55 ± 2.4% | not timed | not timed | 63.47 ± 0.4% | | 1.02 | 8.03 | 2.75 |
| 11-unstructured-to-json/compile | 1 | 181.66 ± 2.4% | not timed | not timed | 38.96 ± 3.2% | 64.47 ± 3.1% | not timed | not timed | 181.96 ± 1.6% | | 1.00 | 4.66 | 2.82 |
| 12-dictionary/compile-single | 1 | 0.29 ± 6.8% | not timed | not timed | 0.06 ± 10.4% | 0.09 ± 20.3% | not timed | not timed | 0.29 ± 2.9% | | 1.01 | 4.69 | 3.17 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.07 ± 7.3% | not timed | not timed | 6.14 ± 3.3% | 0.55 ± 7.3% | not timed | not timed | 6.09 ± 1.5% | | 1.00 | 0.99 | 10.95 |
| dictionary/search/english-10 | 690 | 337.77 ± 14.1% | not timed | not timed | 98.99 ± 2.2% | 0.01 ± 0.3% | not timed | not timed | 337.48 ± 12.2% | | 1.00 | 3.41 | 53859.30 |
| dictionary/search/english-15 | 15 | 460.20 ± 2.9% | not timed | not timed | 438.18 ± 1.8% | 0.35 ± 5.2% | not timed | not timed | 455.21 ± 2.9% | | 1.01 | 1.05 | 1301.89 |
| folly/awyer-inn-busted | 1 | 18207.00 ± 9.9% | not timed | not timed | 107.03 ± 2.4% | 41.97 ± 2.1% | not timed | not timed | 18266.40 ± 1.9% | | 1.00 | 170.10 | 433.85 |
| folly/literal-never-match-rare | 0 | 24678.64 ± 15.6% | not timed | not timed | 22605.53 ± 26.9% | 29462.88 ± 4.6% | not timed | not timed | 24537.49 ± 6.2% | | 1.01 | 1.09 | 0.84 |
| folly/literal-never-match-frequent | 0 | 15868.45 ± 2.7% | not timed | not timed | 23213.51 ± 2.8% | 2148.14 ± 2.0% | not timed | not timed | 15810.52 ± 2.6% | | 1.00 | 0.68 | 7.39 |
| folly/literal-never-match-tricksy | 1 | 17428.42 ± 3.1% | not timed | not timed | 3526.11 ± 22.3% | 1298.26 ± 10.7% | not timed | not timed | 17264.64 ± 4.2% | | 1.01 | 4.94 | 13.42 |
| grep/every-line | 239963 | 1176.90 ± 2.6% | not timed | not timed | 738.48 ± 1.6% | 326.18 ± 27.2% | not timed | not timed | 1186.02 ± 2.2% | | 0.99 | 1.59 | 3.61 |
| grep/long-words-ascii | 5073 | 500.20 ± 1.8% | not timed | not timed | 415.97 ± 2.3% | 41.40 ± 8.5% | not timed | not timed | 499.23 ± 1.3% | | 1.00 | 1.20 | 12.08 |
| imported/leipzig/twain | 811 | 23767.51 ± 5.4% | not timed | not timed | 22214.59 ± 2.6% | 10277.42 ± 12.8% | not timed | not timed | 23840.19 ± 1.8% | | 1.00 | 1.07 | 2.31 |
| imported/leipzig/twain-insensitive | 965 | 11271.11 ± 2.7% | not timed | not timed | 9056.22 ± 1.5% | 40.17 ± 5.1% | not timed | not timed | 11427.65 ± 3.0% | | 0.99 | 1.24 | 280.61 |
| imported/leipzig/shing | 1540 | 17102.04 ± 4.0% | not timed | not timed | 14285.59 ± 2.7% | 32.64 ± 0.9% | not timed | not timed | 17351.54 ± 6.5% | | 0.99 | 1.20 | 523.89 |
| imported/leipzig/huck-saw | 262 | 15049.02 ± 10.6% | not timed | not timed | 14323.88 ± 9.7% | 34.42 ± 2.2% | not timed | not timed | 15408.86 ± 5.5% | | 0.98 | 1.05 | 437.18 |
| imported/leipzig/word-ending-nn | 262 | 514.33 ± 2.0% | not timed | not timed | 515.83 ± 2.1% | 23.27 ± 1.6% | not timed | not timed | 510.30 ± 1.9% | | 1.01 | 1.00 | 22.10 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 8362.68 ± 4.3% | not timed | not timed | 3630.21 ± 2.6% | 10.02 ± 2.1% | not timed | not timed | 8429.82 ± 1.5% | | 0.99 | 2.30 | 834.27 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 13376.83 ± 4.4% | not timed | not timed | 13070.73 ± 3.6% | 18.60 ± 1.4% | not timed | not timed | 13501.59 ± 1.2% | | 0.99 | 1.02 | 719.32 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4687.84 ± 7.5% | not timed | not timed | 787.61 ± 5.3% | 10.43 ± 2.5% | not timed | not timed | 4783.89 ± 3.9% | | 0.98 | 5.95 | 449.33 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 12040.86 ± 7.0% | not timed | not timed | 523.82 ± 2.9% | 11.72 ± 1.2% | not timed | not timed | 12247.60 ± 5.3% | | 0.98 | 22.99 | 1027.38 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 11641.60 ± 3.6% | not timed | not timed | 527.57 ± 2.7% | 9.83 ± 1.2% | not timed | not timed | 11685.98 ± 5.8% | | 1.00 | 22.07 | 1184.16 |
| imported/leipzig/tom-river | 2 | 9616.67 ± 5.6% | not timed | not timed | 10664.45 ± 2.8% | 33.40 ± 3.9% | not timed | not timed | 9804.88 ± 10.1% | | 0.98 | 0.90 | 287.89 |
| imported/leipzig/ing | 78424 | 508.03 ± 3.2% | not timed | not timed | 483.67 ± 4.0% | 26.71 ± 5.5% | not timed | not timed | 510.69 ± 2.7% | | 0.99 | 1.05 | 19.02 |
| imported/leipzig/ing-whitespace | 55248 | 1620.56 ± 5.0% | not timed | not timed | 1880.32 ± 5.5% | 19.82 ± 2.9% | not timed | not timed | 1673.88 ± 4.9% | | 0.97 | 0.86 | 81.76 |
| imported/leipzig/awyer-inn | 209 | 7590.80 ± 3.5% | not timed | not timed | 9393.91 ± 1.5% | 22.10 ± 1.8% | not timed | not timed | 7586.55 ± 3.1% | | 1.00 | 0.81 | 343.50 |
| imported/leipzig/quotes-bounded | 8886 | 2050.28 ± 2.7% | not timed | not timed | 2844.88 ± 2.7% | 36.79 ± 2.6% | not timed | not timed | 2097.24 ± 4.8% | | 0.98 | 0.72 | 55.73 |
| imported/leipzig/non-ascii-alternate | 2 | 18398.15 ± 2.0% | not timed | not timed | 14592.38 ± 0.5% | 48.58 ± 2.4% | not timed | not timed | 18665.04 ± 5.4% | | 0.99 | 1.26 | 378.69 |
| imported/leipzig/math-symbols | 69 | 2102.80 ± 2.4% | not timed | not timed | 526.54 ± 2.7% | 35.48 ± 1.9% | not timed | not timed | 2067.87 ± 1.7% | | 1.02 | 3.99 | 59.26 |
| imported/leipzig/bounded-strings-ending-z | 0 | 525.90 ± 2.3% | not timed | not timed | 522.03 ± 3.9% | 24.78 ± 3.7% | not timed | not timed | 529.26 ± 2.8% | | 0.99 | 1.01 | 21.22 |
| imported/lh3lh3-reb/uri | 17549 | 886.69 ± 2.7% | not timed | not timed | 867.98 ± 1.4% | 25.79 ± 2.6% | not timed | not timed | 876.51 ± 2.1% | | 1.01 | 1.02 | 34.38 |
| imported/lh3lh3-reb/email | 15057 | 1307.97 ± 2.4% | not timed | not timed | 888.78 ± 2.2% | 26.65 ± 3.0% | not timed | not timed | 1296.65 ± 6.4% | | 1.01 | 1.47 | 49.08 |
| imported/lh3lh3-reb/date | 668 | 1017.84 ± 1.6% | not timed | not timed | 783.28 ± 0.9% | 45.36 ± 5.0% | not timed | not timed | 1020.76 ± 1.4% | | 1.00 | 1.30 | 22.44 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 672.24 ± 2.4% | not timed | not timed | 385.16 ± 3.8% | 13.16 ± 2.0% | not timed | not timed | 671.62 ± 6.1% | | 1.00 | 1.75 | 51.09 |
| imported/mariomka/email | 92 | 20385.04 ± 3.1% | not timed | not timed | 25489.29 ± 1.7% | 30.79 ± 3.4% | not timed | not timed | 20424.15 ± 4.6% | | 1.00 | 0.80 | 662.00 |
| imported/mariomka/uri | 5301 | 4924.60 ± 4.1% | not timed | not timed | 5795.53 ± 4.9% | 30.25 ± 2.9% | not timed | not timed | 4991.17 ± 2.8% | | 0.99 | 0.85 | 162.82 |
| imported/mariomka/ip | 5 | 1985.49 ± 5.5% | not timed | not timed | 1949.77 ± 9.5% | 20.75 ± 3.6% | not timed | not timed | 2000.97 ± 6.7% | | 0.99 | 1.02 | 95.71 |
| imported/rsc/no-exponential | 0 | 736.54 ± 7.7% | not timed | not timed | 522.04 ± 3.6% | 21.81 ± 3.3% | not timed | not timed | 722.58 ± 2.1% | | 1.02 | 1.41 | 33.78 |
| imported/rsc/literal | 1 | 1874.48 ± 14.9% | not timed | not timed | 2202.99 ± 2.8% | 220.61 ± 17.0% | not timed | not timed | 2045.03 ± 13.4% | | 0.92 | 0.85 | 8.50 |
| imported/rsc/not-literal | 2 | 928.05 ± 4.3% | not timed | not timed | 1090.31 ± 3.1% | 46.27 ± 4.0% | not timed | not timed | 908.88 ± 14.0% | | 1.02 | 0.85 | 20.06 |
| imported/rsc/match-class | 1 | 1789.00 ± 4.1% | not timed | not timed | 2301.21 ± 4.1% | 54.41 ± 10.0% | not timed | not timed | 1796.49 ± 2.8% | | 1.00 | 0.78 | 32.88 |
| imported/rsc/match-class-in-range | 1 | 1788.94 ± 2.4% | not timed | not timed | 3548.77 ± 1.3% | 59.13 ± 2.5% | not timed | not timed | 1794.37 ± 1.6% | | 1.00 | 0.50 | 30.26 |
| imported/rsc/match-class-unicode | 1 | 516.50 ± 2.2% | not timed | not timed | 482.28 ± 1.2% | 64.20 ± 8.8% | not timed | not timed | 516.92 ± 2.6% | | 1.00 | 1.07 | 8.05 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1198.62 ± 1.8% | not timed | not timed | 1114.46 ± 3.9% | 297.03 ± 3.6% | not timed | not timed | 1196.46 ± 1.9% | | 1.00 | 1.08 | 4.04 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17572.22 ± 3.0% | not timed | not timed | 16547.58 ± 3.2% | 4386.75 ± 3.4% | not timed | not timed | 17527.67 ± 3.4% | | 1.00 | 1.06 | 4.01 |
| imported/rsc/anchored-literal-short-match | 4 | 653.32 ± 4.1% | not timed | not timed | 819.10 ± 2.1% | 87.57 ± 12.1% | not timed | not timed | 665.42 ± 3.3% | | 0.98 | 0.80 | 7.46 |
| imported/rsc/anchored-literal-long-match | 4 | 9988.64 ± 2.4% | not timed | not timed | 12018.86 ± 2.8% | 1291.20 ± 6.6% | not timed | not timed | 10017.77 ± 5.3% | | 1.00 | 0.83 | 7.74 |
| imported/rsc/one-pass-short | 17 | 536.16 ± 7.2% | not timed | not timed | 376.65 ± 0.9% | 30.96 ± 11.3% | not timed | not timed | 536.29 ± 6.6% | | 1.00 | 1.42 | 17.32 |
| imported/rsc/one-pass-short-not | 17 | 365.69 ± 3.1% | not timed | not timed | 365.78 ± 1.4% | 32.12 ± 14.0% | not timed | not timed | 366.40 ± 3.1% | | 1.00 | 1.00 | 11.39 |
| imported/rsc/one-pass-long-prefix | 26 | 523.80 ± 4.3% | not timed | not timed | 443.44 ± 1.7% | 98.63 ± 22.4% | not timed | not timed | 531.02 ± 3.3% | | 0.99 | 1.18 | 5.31 |
| imported/rsc/one-pass-long-prefix-not | 26 | 533.53 ± 4.1% | not timed | not timed | 439.72 ± 8.2% | 71.97 ± 24.1% | not timed | not timed | 530.51 ± 12.4% | | 1.01 | 1.21 | 7.41 |
| imported/rsc/long-needle1 | 31 | 30180.02 ± 3.3% | not timed | not timed | 26711.08 ± 1.6% | 3.97 ± 3.0% | not timed | not timed | 29868.71 ± 2.4% | | 1.01 | 1.13 | 7608.02 |
| imported/rsc/long-needle2 | 31 | 30014.51 ± 3.1% | not timed | not timed | 174.63 ± 2.0% | 4.01 ± 3.6% | not timed | not timed | 30064.55 ± 4.3% | | 1.00 | 171.87 | 7489.36 |
| imported/rsc/easy0-32 | 26 | 1763.83 ± 9.6% | not timed | not timed | 2075.16 ± 2.6% | 157.65 ± 18.1% | not timed | not timed | 1755.86 ± 3.4% | | 1.00 | 0.85 | 11.19 |
| imported/rsc/easy0-1k | 26 | 18435.47 ± 10.9% | not timed | not timed | 18578.79 ± 2.2% | 2579.49 ± 22.7% | not timed | not timed | 19021.30 ± 2.5% | | 0.97 | 0.99 | 7.15 |
| imported/rsc/easy0-32k | 26 | 38355.59 ± 3.8% | not timed | not timed | 31995.30 ± 1.0% | 20472.16 ± 24.6% | not timed | not timed | 38054.71 ± 2.3% | | 1.01 | 1.20 | 1.87 |
| imported/rsc/easy0-1mb | 26 | 35375.31 ± 2.3% | not timed | not timed | 27123.26 ± 2.0% | 41024.13 ± 5.1% | not timed | not timed | 34922.51 ± 1.8% | | 1.01 | 1.30 | 0.86 |
| imported/rsc/easy1-32 | 19 | 1065.51 ± 5.0% | not timed | not timed | 1080.05 ± 2.4% | 135.54 ± 19.1% | not timed | not timed | 1054.24 ± 1.1% | | 1.01 | 0.99 | 7.86 |
| imported/rsc/easy1-1k | 19 | 21791.27 ± 14.9% | not timed | not timed | 22311.06 ± 1.1% | 2561.09 ± 13.5% | not timed | not timed | 21930.93 ± 4.4% | | 0.99 | 0.98 | 8.51 |
| imported/rsc/easy1-32k | 19 | 682404.62 ± 2.0% | not timed | not timed | 699905.24 ± 2.7% | 22728.33 ± 35.0% | not timed | not timed | 681159.25 ± 1.5% | | 1.00 | 0.97 | 30.02 |
| imported/rsc/easy1-1mb | 19 | 21925812.25 ± 1.4% | not timed | not timed | 22132577.11 ± 7.4% | 43597.85 ± 1.7% | not timed | not timed | 22046813.23 ± 1.5% | | 0.99 | 0.99 | 502.91 |
| imported/rsc/medium-32 | 27 | 985.13 ± 3.4% | not timed | not timed | 1019.31 ± 3.3% | 68.86 ± 13.0% | not timed | not timed | 989.62 ± 4.5% | | 1.00 | 0.97 | 14.31 |
| imported/rsc/medium-1k | 27 | 17720.86 ± 2.6% | not timed | not timed | 18054.93 ± 5.3% | 74.95 ± 5.8% | not timed | not timed | 17790.89 ± 2.9% | | 1.00 | 0.98 | 236.43 |
| imported/rsc/medium-32k | 27 | 548348.20 ± 2.4% | not timed | not timed | 568598.92 ± 1.3% | 53.61 ± 1.7% | not timed | not timed | 550986.64 ± 2.9% | | 1.00 | 0.96 | 10228.16 |
| imported/rsc/medium-1mb | 27 | 17707474.92 ± 5.1% | not timed | not timed | 17806488.43 ± 2.4% | 54.32 ± 4.0% | not timed | not timed | 17633475.77 ± 2.9% | | 1.00 | 0.99 | 325986.99 |
| imported/rsc/hard-32 | 58 | 468.25 ± 2.0% | not timed | not timed | 406.98 ± 3.1% | 50.29 ± 12.5% | not timed | not timed | 471.69 ± 1.6% | | 0.99 | 1.15 | 9.31 |
| imported/rsc/hard-1k | 27 | 17240.31 ± 5.9% | not timed | not timed | 15721.69 ± 1.3% | 42.54 ± 3.3% | not timed | not timed | 16973.65 ± 1.6% | | 1.02 | 1.10 | 405.24 |
| imported/rsc/hard-32k | 27 | 535504.94 ± 10.0% | not timed | not timed | 501044.86 ± 1.1% | 30.04 ± 3.2% | not timed | not timed | 533028.48 ± 2.4% | | 1.00 | 1.07 | 17826.05 |
| imported/rsc/hard-1mb | 51 | 9575008.33 ± 2.7% | not timed | not timed | 8372699.14 ± 1.9% | 30.21 ± 1.5% | not timed | not timed | 9498549.30 ± 0.7% | | 1.01 | 1.14 | 316941.43 |
| imported/rsc/reallyhard0-32 | 58 | 287.97 ± 2.7% | not timed | not timed | 242.36 ± 1.0% | 52.33 ± 2.5% | not timed | not timed | 288.51 ± 2.4% | | 1.00 | 1.19 | 5.50 |
| imported/rsc/reallyhard0-1k | 27 | 511.89 ± 6.0% | not timed | not timed | 509.60 ± 1.7% | 41.87 ± 17.5% | not timed | not timed | 511.47 ± 0.8% | | 1.00 | 1.00 | 12.23 |
| imported/rsc/reallyhard0-32k | 27 | 517.94 ± 1.7% | not timed | not timed | 512.17 ± 2.0% | 29.28 ± 4.0% | not timed | not timed | 517.56 ± 1.2% | | 1.00 | 1.01 | 17.69 |
| imported/rsc/reallyhard0-1mb | 51 | 517.87 ± 2.0% | not timed | not timed | 519.04 ± 3.6% | 29.98 ± 1.3% | not timed | not timed | 516.22 ± 2.1% | | 1.00 | 1.00 | 17.27 |
| imported/rsc/reallyreallyhard0-32 | 47 | 318.61 ± 5.1% | not timed | not timed | 222.02 ± 3.2% | 60.61 ± 2.1% | not timed | not timed | 320.23 ± 2.8% | | 0.99 | 1.44 | 5.26 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7479.51 ± 14.9% | not timed | not timed | 8611.01 ± 3.8% | 33.41 ± 1.9% | not timed | not timed | 7480.89 ± 3.2% | | 1.00 | 0.87 | 223.84 |
| imported/rsc/reallyreallyhard0-32k | 16 | 35446.21 ± 2.9% | not timed | not timed | 30333.69 ± 12.0% | 25.14 ± 1.8% | not timed | not timed | 35731.34 ± 3.1% | | 0.99 | 1.17 | 1410.12 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 30951.71 ± 3.0% | not timed | not timed | 26746.20 ± 2.5% | 25.06 ± 3.9% | not timed | not timed | 30738.92 ± 3.1% | | 1.01 | 1.16 | 1235.17 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 306.58 ± 7.3% | not timed | not timed | 226.23 ± 0.4% | 61.14 ± 16.6% | not timed | not timed | 308.23 ± 3.0% | | 0.99 | 1.36 | 5.01 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5900.73 ± 2.9% | not timed | not timed | 8058.19 ± 2.7% | 33.22 ± 3.3% | not timed | not timed | 5944.82 ± 2.8% | | 0.99 | 0.73 | 177.61 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 34076.25 ± 2.5% | not timed | not timed | 30153.16 ± 1.9% | 24.80 ± 1.4% | not timed | not timed | 33889.66 ± 4.0% | | 1.01 | 1.13 | 1374.13 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 30535.03 ± 4.3% | not timed | not timed | 26789.99 ± 1.7% | 25.00 ± 1.4% | not timed | not timed | 30460.24 ± 2.3% | | 1.00 | 1.14 | 1221.46 |
| imported/sherlock/name-sherlock | 776 | 26674.40 ± 11.2% | not timed | not timed | 24834.61 ± 1.2% | 9964.21 ± 13.3% | not timed | not timed | 27035.06 ± 1.2% | | 0.99 | 1.07 | 2.68 |
| imported/sherlock/name-holmes | 2766 | 19513.18 ± 1.4% | not timed | not timed | 18658.85 ± 3.0% | 3321.01 ± 16.3% | not timed | not timed | 19424.95 ± 3.0% | | 1.00 | 1.05 | 5.88 |
| imported/sherlock/name-sherlock-holmes | 1365 | 27244.30 ± 2.7% | not timed | not timed | 24322.89 ± 9.2% | 8275.73 ± 17.9% | not timed | not timed | 27133.10 ± 2.5% | | 1.00 | 1.12 | 3.29 |
| imported/sherlock/name-sherlock-casei | 816 | 24269.21 ± 3.1% | not timed | not timed | 8326.57 ± 5.8% | 30.24 ± 6.5% | not timed | not timed | 24203.28 ± 3.1% | | 1.00 | 2.91 | 802.47 |
| imported/sherlock/name-holmes-casei | 2802 | 15365.41 ± 2.4% | not timed | not timed | 5800.93 ± 3.9% | 42.37 ± 2.0% | not timed | not timed | 15534.73 ± 2.0% | | 0.99 | 2.65 | 362.65 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 21178.01 ± 1.4% | not timed | not timed | 8159.74 ± 0.8% | 30.42 ± 3.7% | not timed | not timed | 21079.50 ± 9.5% | | 1.00 | 2.60 | 696.26 |
| imported/sherlock/name-whitespace | 1461 | 18976.87 ± 5.0% | not timed | not timed | 19821.62 ± 2.5% | 6487.32 ± 42.4% | not timed | not timed | 19256.22 ± 4.6% | | 0.99 | 0.96 | 2.93 |
| imported/sherlock/name-alt1 | 1142 | 17895.34 ± 4.7% | not timed | not timed | 28475.56 ± 2.5% | 4113.58 ± 24.5% | not timed | not timed | 17629.48 ± 1.7% | | 1.02 | 0.63 | 4.35 |
| imported/sherlock/name-alt2 | 3542 | 11831.22 ± 2.2% | not timed | not timed | 7292.23 ± 2.8% | 33.55 ± 11.7% | not timed | not timed | 11897.70 ± 2.5% | | 0.99 | 1.62 | 352.61 |
| imported/sherlock/name-alt3 | 4507 | 8902.09 ± 3.3% | not timed | not timed | 6558.91 ± 2.4% | 10.78 ± 2.6% | not timed | not timed | 8923.61 ± 2.5% | | 1.00 | 1.36 | 826.06 |
| imported/sherlock/name-alt3-casei | 4593 | 1436.00 ± 5.7% | not timed | not timed | 1173.47 ± 6.6% | 6.52 ± 7.4% | not timed | not timed | 1449.51 ± 8.3% | | 0.99 | 1.22 | 220.08 |
| imported/sherlock/name-alt4 | 3686 | 8196.84 ± 5.3% | not timed | not timed | 6837.41 ± 6.6% | 33.96 ± 3.6% | not timed | not timed | 8258.90 ± 2.6% | | 0.99 | 1.20 | 241.40 |
| imported/sherlock/name-alt4-casei | 4254 | 3345.03 ± 4.6% | not timed | not timed | 3446.57 ± 4.7% | 18.03 ± 2.3% | not timed | not timed | 3335.19 ± 5.0% | | 1.00 | 0.97 | 185.50 |
| imported/sherlock/name-alt5 | 4028 | 10319.06 ± 3.7% | not timed | not timed | 7103.04 ± 4.3% | 23.61 ± 2.9% | not timed | not timed | 10392.61 ± 3.1% | | 0.99 | 1.45 | 437.10 |
| imported/sherlock/name-alt5-casei | 4104 | 4959.50 ± 13.9% | not timed | not timed | 2462.44 ± 14.4% | 13.58 ± 1.7% | not timed | not timed | 5293.73 ± 9.2% | | 0.94 | 2.01 | 365.31 |
| imported/sherlock/no-match-uncommon | 0 | 31138.81 ± 2.9% | not timed | not timed | 26583.72 ± 3.8% | 39095.00 ± 8.5% | not timed | not timed | 31527.02 ± 4.0% | | 0.99 | 1.17 | 0.80 |
| imported/sherlock/no-match-common | 0 | 30513.30 ± 5.4% | not timed | not timed | 26650.93 ± 1.4% | 1657.61 ± 2.2% | not timed | not timed | 30566.78 ± 1.1% | | 1.00 | 1.14 | 18.41 |
| imported/sherlock/no-match-really-common | 0 | 23600.25 ± 4.8% | not timed | not timed | 25758.45 ± 5.7% | 1658.90 ± 1.9% | not timed | not timed | 23735.51 ± 4.9% | | 0.99 | 0.92 | 14.23 |
| imported/sherlock/the-lower | 21654 | 2327.67 ± 5.5% | not timed | not timed | 2010.14 ± 5.7% | 231.73 ± 18.6% | not timed | not timed | 2298.88 ± 2.0% | | 1.01 | 1.16 | 10.04 |
| imported/sherlock/the-upper | 2223 | 15508.21 ± 10.1% | not timed | not timed | 17161.94 ± 1.3% | 2815.37 ± 20.2% | not timed | not timed | 15536.64 ± 9.0% | | 1.00 | 0.90 | 5.51 |
| imported/sherlock/the-casei | 23961 | 2109.93 ± 4.6% | not timed | not timed | 1182.29 ± 2.6% | 38.12 ± 19.1% | not timed | not timed | 2143.06 ± 2.5% | | 0.98 | 1.78 | 55.34 |
| imported/sherlock/everything-greedy | 581881 | 267.30 ± 2.8% | not timed | not timed | 153.93 ± 2.3% | 25.76 ± 33.0% | not timed | not timed | 267.98 ± 2.0% | | 1.00 | 1.74 | 10.38 |
| imported/sherlock/everything-greedy-nl | 594933 | 436.53 ± 3.7% | not timed | not timed | 196.90 ± 9.2% | 27.41 ± 17.0% | not timed | not timed | 444.50 ± 3.7% | | 0.98 | 2.22 | 15.93 |
| imported/sherlock/letters | 447175 | 56.13 ± 3.1% | not timed | not timed | 35.40 ± 1.5% | 5.98 ± 20.4% | not timed | not timed | 56.82 ± 3.2% | | 0.99 | 1.59 | 9.39 |
| imported/sherlock/letters-upper | 14180 | 391.36 ± 2.3% | not timed | not timed | 335.11 ± 4.1% | 27.02 ± 27.9% | not timed | not timed | 390.72 ± 7.7% | | 1.00 | 1.17 | 14.48 |
| imported/sherlock/letters-lower | 432995 | 57.75 ± 9.1% | not timed | not timed | 35.82 ± 7.7% | 6.18 ± 40.1% | not timed | not timed | 57.43 ± 4.5% | | 1.01 | 1.61 | 9.35 |
| imported/sherlock/words | 447639 | 106.85 ± 1.7% | not timed | not timed | 76.80 ± 2.2% | 12.76 ± 25.9% | not timed | not timed | 108.02 ± 6.5% | | 0.99 | 1.39 | 8.37 |
| imported/sherlock/before-holmes | 4073 | 10469.59 ± 3.5% | not timed | not timed | 12013.61 ± 2.1% | 23.02 ± 5.5% | not timed | not timed | 10518.25 ± 5.0% | | 1.00 | 0.87 | 454.72 |
| imported/sherlock/before-after-holmes | 2593 | 10307.03 ± 2.4% | not timed | not timed | 12568.27 ± 8.2% | 22.85 ± 1.8% | not timed | not timed | 10175.45 ± 3.1% | | 1.01 | 0.82 | 451.00 |
| imported/sherlock/holmes-cochar-watson | 150 | 7873.11 ± 2.4% | not timed | not timed | 6063.76 ± 2.5% | 34.02 ± 3.0% | not timed | not timed | 7822.59 ± 6.6% | | 1.01 | 1.30 | 231.45 |
| imported/sherlock/holmes-coword-watson | 14309 | 1076.06 ± 2.8% | not timed | not timed | 1077.90 ± 4.3% | 6.77 ± 2.4% | not timed | not timed | 1071.53 ± 2.7% | | 1.00 | 1.00 | 159.01 |
| imported/sherlock/quotes | 14437 | 1256.29 ± 2.0% | not timed | not timed | 1691.88 ± 5.1% | 34.08 ± 3.9% | not timed | not timed | 1252.18 ± 2.4% | | 1.00 | 0.74 | 36.86 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 22016.18 ± 4.2% | not timed | not timed | 21158.45 ± 4.9% | 39.32 ± 3.5% | not timed | not timed | 22244.70 ± 3.4% | | 0.99 | 1.04 | 559.86 |
| imported/sherlock/word-ending-n | 35297 | 401.58 ± 2.1% | not timed | not timed | 353.06 ± 1.3% | 21.82 ± 20.8% | not timed | not timed | 399.85 ± 2.3% | | 1.00 | 1.14 | 18.41 |
| imported/sherlock/repeated-class-negation | 2130 | 12624.96 ± 3.3% | not timed | not timed | 14942.69 ± 2.7% | 10.20 ± 3.7% | not timed | not timed | 12425.50 ± 5.7% | | 1.02 | 0.84 | 1237.53 |
| imported/sherlock/ing-suffix | 20547 | 485.88 ± 4.6% | not timed | not timed | 446.78 ± 1.2% | 27.33 ± 2.5% | not timed | not timed | 485.38 ± 2.0% | | 1.00 | 1.09 | 17.78 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1424.24 ± 2.4% | not timed | not timed | 2248.67 ± 4.3% | 20.03 ± 2.6% | not timed | not timed | 1417.47 ± 3.9% | | 1.00 | 0.63 | 71.09 |
| opt/accelerate/whole-line | 239963 | 457.18 ± 2.1% | not timed | not timed | 361.66 ± 3.7% | 91.82 ± 16.1% | not timed | not timed | 453.85 ± 4.3% | | 1.01 | 1.26 | 4.98 |
| opt/accelerate/non-dna | 16745 | 442.01 ± 10.6% | not timed | not timed | 413.74 ± 2.0% | 30.30 ± 25.7% | not timed | not timed | 434.29 ± 3.6% | | 1.02 | 1.07 | 14.59 |
| opt/backtrack/words-english | 40536 | 118.96 ± 1.4% | not timed | not timed | 102.22 ± 1.8% | 19.71 ± 10.0% | not timed | not timed | 119.57 ± 2.3% | | 0.99 | 1.16 | 6.04 |
| opt/fixed-length/too-small-ascii | 0 | 1117.24 ± 4.7% | not timed | not timed | 776.19 ± 2.3% | 110.98 ± 2.8% | not timed | not timed | 1118.41 ± 2.8% | | 1.00 | 1.44 | 10.07 |
| opt/fixed-length/too-big-ascii | 0 | 10138.05 ± 4.5% | not timed | not timed | 6312.76 ± 2.9% | 138.65 ± 1.4% | not timed | not timed | 10173.81 ± 2.4% | | 1.00 | 1.61 | 73.12 |
| opt/fixed-length/go33484-1 | 0 | 1997873.51 ± 3.3% | not timed | not timed | 1234332.05 ± 4.8% | 72606.68 ± 5.0% | not timed | not timed | 1978909.17 ± 3.9% | | 1.01 | 1.62 | 27.52 |
| opt/fixed-length/go33484-2 | 0 | 1952998.88 ± 4.1% | not timed | not timed | 1235094.37 ± 4.0% | 38518.26 ± 3.7% | not timed | not timed | 1955961.03 ± 2.4% | | 1.00 | 1.58 | 50.70 |
| opt/fixed-length/go33484-3 | 0 | 194350.35 ± 4.3% | not timed | not timed | 124058.87 ± 1.3% | 901.66 ± 2.5% | not timed | not timed | 193083.79 ± 2.5% | | 1.01 | 1.57 | 215.55 |
| opt/literal-alt/one-pattern | 1 | 537.22 ± 16.2% | not timed | not timed | 536.69 ± 2.9% | 0.38 ± 4.4% | not timed | not timed | 547.94 ± 5.7% | | 0.98 | 1.00 | 1404.73 |
| opt/onepass/fn-predicate | 916 | 383.27 ± 2.7% | not timed | not timed | 357.38 ± 2.2% | 192.26 ± 14.4% | not timed | not timed | 382.76 ± 4.6% | | 1.00 | 1.07 | 1.99 |
| opt/onepass/first-three-words-english | 35128 | 155.57 ± 3.9% | not timed | not timed | 202.02 ± 31.0% | 74.26 ± 11.8% | not timed | not timed | 159.73 ± 10.7% | | 0.97 | 0.77 | 2.09 |
| opt/prefilter/literal-english | 1 | 30976.53 ± 2.4% | not timed | not timed | 27522.26 ± 4.1% | 20251.41 ± 3.9% | not timed | not timed | 31137.67 ± 2.0% | | 0.99 | 1.13 | 1.53 |
| opt/prefilter/literal-casei-english | 1 | 24341.99 ± 5.6% | not timed | not timed | 9869.72 ± 5.0% | 31.04 ± 5.6% | not timed | not timed | 24574.22 ± 5.7% | | 0.99 | 2.47 | 784.24 |
| opt/prefilter/literal-russian | 1 | 31274.85 ± 7.0% | not timed | not timed | 27671.62 ± 3.4% | 1602.01 ± 4.4% | not timed | not timed | 31473.68 ± 7.5% | | 0.99 | 1.13 | 19.52 |
| opt/prefilter/literal-casei-russian | 1 | 17870.39 ± 3.4% | not timed | not timed | 7677.96 ± 2.8% | 33.66 ± 3.9% | not timed | not timed | 17893.66 ± 8.2% | | 1.00 | 2.33 | 530.94 |
| opt/prefilter/rust-functions | 948 | 10538.84 ± 2.8% | not timed | not timed | 9280.28 ± 1.7% | 1719.12 ± 3.1% | not timed | not timed | 10482.30 ± 2.9% | | 1.01 | 1.14 | 6.13 |
| opt/reverse-anchored/word-end | 1 | 30771259.08 ± 7.9% | not timed | not timed | 31276217.79 ± 9.5% | 50.15 ± 19.8% | not timed | not timed | 30273083.22 ± 2.2% | | 1.02 | 0.98 | 613565.51 |
| opt/reverse-inner/holmes | 2593 | 10247.79 ± 4.0% | not timed | not timed | 13082.79 ± 3.7% | 23.05 ± 1.2% | not timed | not timed | 10309.61 ± 4.2% | | 0.99 | 0.78 | 444.57 |
| opt/reverse-inner/email | 47 | 30099.57 ± 2.4% | not timed | not timed | 30820.66 ± 2.0% | 31.59 ± 2.0% | not timed | not timed | 29669.28 ± 7.0% | | 1.01 | 0.98 | 952.97 |
| opt/reverse-inner/factored-prefix | 3542 | 514.17 ± 1.5% | not timed | not timed | 513.46 ± 4.1% | 12.10 ± 4.8% | not timed | not timed | 512.34 ± 2.7% | | 1.00 | 1.00 | 42.51 |
| opt/reverse-inner/no-quadratic-backward | 0 | 18020.19 ± 1.9% | not timed | not timed | 522.27 ± 3.1% | 70.30 ± 3.4% | not timed | not timed | 17950.63 ± 2.6% | | 1.00 | 34.50 | 256.32 |
| opt/reverse-inner/no-quadratic-forward | 0 | 609.29 ± 4.3% | not timed | not timed | 239.94 ± 0.7% | 26.46 ± 3.3% | not timed | not timed | 611.83 ± 10.6% | | 1.00 | 2.54 | 23.03 |
| opt/reverse-suffix/holmes | 4073 | 10690.06 ± 4.0% | not timed | not timed | 12072.84 ± 4.5% | 23.04 ± 2.8% | not timed | not timed | 10591.34 ± 4.8% | | 1.01 | 0.89 | 463.99 |
| opt/reverse-suffix/no-quadratic | 0 | 18188.96 ± 1.4% | not timed | not timed | 525.89 ± 3.0% | 70.17 ± 8.0% | not timed | not timed | 18259.38 ± 1.9% | | 1.00 | 34.59 | 259.23 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.98 ± 13.9% | not timed | not timed | 144.64 ± 3.9% | 13.92 ± 22.9% | not timed | not timed | 164.97 ± 1.3% | | 0.98 | 1.12 | 11.63 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 163.27 ± 4.8% | not timed | not timed | 167.31 ± 12.8% | 15.35 ± 13.6% | not timed | not timed | 161.83 ± 11.6% | | 1.01 | 0.98 | 10.63 |
| reported/i1095-word-repetition/unicode-search | 512 | 125.31 ± 65.1% | not timed | not timed | 0.50 ± 1.9% | 113.21 ± 9.2% | not timed | not timed | 127.22 ± 64.7% | | 0.98 | 251.51 | 1.11 |
| reported/i1095-word-repetition/ascii-search | 256 | 282.44 ± 0.6% | not timed | not timed | 266.37 ± 2.6% | 97.35 ± 1.7% | not timed | not timed | 283.25 ± 3.0% | | 1.00 | 1.06 | 2.90 |
| reported/i13-subset-regex/original-ascii | 4094 | 8400.45 ± 6.8% | not timed | not timed | 3644.13 ± 5.0% | 10.06 ± 1.4% | not timed | not timed | 8452.09 ± 3.4% | | 0.99 | 2.31 | 835.01 |
| reported/i13-subset-regex/original-unicode | 4094 | 8419.76 ± 7.2% | not timed | not timed | 199.01 ± 3.1% | 10.06 ± 1.9% | not timed | not timed | 8339.93 ± 3.7% | | 1.01 | 42.31 | 837.14 |
| reported/i13-subset-regex/big-ascii | 1955 | 7981.77 ± 3.3% | not timed | not timed | 52.79 ± 8.3% | 8.78 ± 1.3% | not timed | not timed | 7954.67 ± 5.8% | | 1.00 | 151.20 | 909.04 |
| reported/i13-subset-regex/big-unicode | 1955 | 7940.51 ± 3.1% | not timed | not timed | 9.64 ± 54.8% | 8.80 ± 1.1% | not timed | not timed | 7899.43 ± 2.8% | | 1.01 | 823.28 | 902.07 |
| reported/i13-subset-regex/huge-ascii | 55 | 7419.99 ± 3.7% | not timed | not timed | 9.10 ± 0.5% | 8.34 ± 0.4% | not timed | not timed | 7403.72 ± 2.0% | | 1.00 | 815.81 | 889.37 |
| reported/i13-subset-regex/huge-unicode | 55 | 7337.66 ± 1.2% | not timed | not timed | 9.02 ± 0.8% | 8.36 ± 1.7% | not timed | not timed | 7444.68 ± 4.2% | | 0.99 | 813.58 | 878.13 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.01 ± 1.4% | not timed | not timed | 9.02 ± 1.7% | 8.28 ± 2.9% | not timed | not timed | 6.47 ± 1.9% | | 0.93 | 0.67 | 0.73 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.45 ± 1.3% | not timed | not timed | 9.12 ± 0.6% | 8.34 ± 1.4% | not timed | not timed | 6.43 ± 0.9% | | 1.00 | 0.71 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 464.57 ± 3.2% | not timed | not timed | 119.12 ± 2.4% | 6.81 ± 2.3% | not timed | not timed | 462.55 ± 1.6% | | 1.00 | 3.90 | 68.22 |
| reported/i787-keywords/opt-ascii | 5674 | 460.64 ± 4.7% | not timed | not timed | 243.19 ± 3.1% | 10.72 ± 4.2% | not timed | not timed | 457.49 ± 4.7% | | 1.01 | 1.89 | 42.97 |
| slow/quadratic-regex-1x | 100 | 7.39 ± 2.5% | not timed | not timed | 5.59 ± 11.2% | 0.05 ± 10.6% | not timed | not timed | 7.28 ± 1.5% | | 1.01 | 1.32 | 145.52 |
| slow/quadratic-regex-2x | 199 | 3.24 ± 2.2% | not timed | not timed | 2.71 ± 2.3% | 0.01 ± 2.1% | not timed | not timed | 3.21 ± 3.6% | | 1.01 | 1.19 | 242.17 |
| slow/quadratic-haystack-1x | 100 | 24.76 ± 2.4% | not timed | not timed | 11.04 ± 4.3% | 1.01 ± 15.5% | not timed | not timed | 25.02 ± 11.6% | | 0.99 | 2.24 | 24.64 |
| slow/quadratic-haystack-2x | 200 | 22.65 ± 3.3% | not timed | not timed | 5.38 ± 1.6% | 0.56 ± 13.9% | not timed | not timed | 22.78 ± 3.7% | | 0.99 | 4.21 | 40.28 |
| unicode/codepoints/any-one | 1112064 | 306.02 ± 3.3% | not timed | not timed | 248.76 ± 4.8% | 15.62 ± 18.8% | not timed | not timed | 306.68 ± 3.2% | | 1.00 | 1.23 | 19.59 |
| unicode/codepoints/any-all | 4382592 | 238.47 ± 2.3% | not timed | not timed | 238.05 ± 0.9% | 103.39 ± 2.5% | not timed | not timed | 238.46 ± 3.1% | | 1.00 | 1.00 | 2.31 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.79 ± 1.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 512.84 ± 1.8% | not timed | not timed | 516.45 ± 2.4% | 142.78 ± 1.7% | not timed | not timed | 516.29 ± 1.9% | | 0.99 | 0.99 | 3.59 |
| unicode/overlapping-words/ascii | 6156 | 37.15 ± 2.8% | not timed | not timed | 40.86 ± 2.2% | 4.14 ± 6.2% | not timed | not timed | 36.92 ± 1.9% | | 1.01 | 0.91 | 8.97 |
| unicode/overlapping-words/english | 6156 | 13.60 ± 3.4% | not timed | not timed | 1.94 ± 12.0% | 2.37 ± 3.2% | not timed | not timed | 12.10 ± 7.0% | | 1.12 | 7.02 | 5.73 |
| unicode/overlapping-words/russian | 5710 | 4.16 ± 3.8% | not timed | not timed | 1.95 ± 3.4% | 6.19 ± 15.9% | not timed | not timed | 3.98 ± 13.4% | | 1.04 | 2.13 | 0.67 |
| unicode/word/boundary-any-english | 450561 | 107.28 ± 2.6% | not timed | not timed | 75.28 ± 2.5% | 11.05 ± 20.8% | not timed | not timed | 108.16 ± 1.9% | | 0.99 | 1.43 | 9.71 |
| unicode/word/boundary-long-english | 3466 | 525.31 ± 0.7% | not timed | not timed | 514.75 ± 3.2% | 30.68 ± 1.7% | not timed | not timed | 524.00 ± 3.1% | | 1.00 | 1.02 | 17.12 |
| unicode/word/around-holmes-english | 27 | 28770.67 ± 1.8% | not timed | not timed | 26846.11 ± 2.3% | 20.21 ± 3.5% | not timed | not timed | 28680.94 ± 2.8% | | 1.00 | 1.07 | 1423.26 |
| wild/bibleref/long | 874 | 493.99 ± 0.9% | not timed | not timed | 500.33 ± 2.0% | 7.62 ± 6.7% | not timed | not timed | 495.01 ± 14.0% | | 1.00 | 0.99 | 64.83 |
| wild/bibleref/short | 30 | 24.06 ± 1.2% | not timed | not timed | 31.69 ± 1.8% | 14.22 ± 9.1% | not timed | not timed | 24.09 ± 11.4% | | 1.00 | 0.76 | 1.69 |
| wild/bibleref/line | 874 | 428.40 ± 1.9% | not timed | not timed | 231.22 ± 1.4% | 8.45 ± 10.3% | not timed | not timed | 425.94 ± 15.7% | | 1.01 | 1.85 | 50.70 |
| wild/caddy/caddy | 6 | 408.77 ± 11.5% | not timed | not timed | 242.49 ± 3.5% | 69.59 ± 14.1% | not timed | not timed | 410.06 ± 1.2% | | 1.00 | 1.69 | 5.87 |
| wild/dot-star-capture/rust-src-tools | 6 | 1050.50 ± 7.7% | not timed | not timed | 299.86 ± 5.0% | 14.31 ± 8.7% | not timed | not timed | 1055.69 ± 1.9% | | 1.00 | 3.50 | 73.41 |
| wild/ruff/noqa | 84 | 455.66 ± 1.7% | not timed | not timed | 453.82 ± 3.2% | 20.15 ± 2.0% | not timed | not timed | 455.20 ± 2.1% | | 1.00 | 1.00 | 22.62 |
| wild/ruff/unnecessary-coding-comment | 16 | 900.73 ± 5.4% | not timed | not timed | 592.58 ± 2.2% | 124.77 ± 14.7% | not timed | not timed | 907.96 ± 1.4% | | 0.99 | 1.52 | 7.22 |
| wild/ruff/string-quote-prefix | 2972 | 1332.07 ± 10.5% | not timed | not timed | 410.97 ± 10.3% | 341.84 ± 31.0% | not timed | not timed | 1328.40 ± 2.1% | | 1.00 | 3.24 | 3.90 |
| wild/ruff/space-around-operator | 1224378 | 206.95 ± 2.1% | not timed | not timed | 200.31 ± 2.4% | 17.25 ± 2.0% | not timed | not timed | 208.76 ± 3.4% | | 0.99 | 1.03 | 11.99 |
| wild/ruff/shebang | 282 | 928.96 ± 4.8% | not timed | not timed | 355.64 ± 1.4% | 115.89 ± 11.5% | not timed | not timed | 924.55 ± 1.4% | | 1.00 | 2.61 | 8.02 |
| wild/rustsec-cargo-audit/original-unix | 471 | 14063.25 ± 3.4% | not timed | not timed | 14952.23 ± 2.5% | 6430.14 ± 2.4% | not timed | not timed | 14134.56 ± 3.6% | | 0.99 | 0.94 | 2.19 |
| wild/rustsec-cargo-audit/original-windows | 462 | 13261.26 ± 4.4% | not timed | not timed | 14584.04 ± 2.0% | 5984.03 ± 10.5% | not timed | not timed | 13337.71 ± 2.3% | | 0.99 | 0.91 | 2.22 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 13563.85 ± 2.9% | not timed | not timed | 14673.60 ± 3.5% | 6151.28 ± 4.1% | not timed | not timed | 13490.90 ± 3.6% | | 1.01 | 0.92 | 2.21 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 12000.68 ± 4.2% | not timed | not timed | 14774.60 ± 1.0% | 6409.27 ± 3.9% | not timed | not timed | 12233.96 ± 3.5% | | 0.98 | 0.81 | 1.87 |
| wild/url/search | 234965 | 393.03 ± 7.2% | not timed | not timed | 59.88 ± 2.2% | 2.15 ± 1.4% | not timed | not timed | 396.01 ± 1.5% | | 0.99 | 6.56 | 182.55 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 2.3% | not timed | not timed | 0.01 ± 2.7% | 0.01 ± 15.3% | not timed | not timed | 0.02 ± 49.7% | | 1.00 | 3.36 | 3.75 |
| dictionary/compile/english-15 | 1 | 0.30 ± 23.7% | not timed | not timed | 0.07 ± 2.6% | 0.10 ± 26.2% | not timed | not timed | 0.30 ± 1.7% | | 1.01 | 4.38 | 2.99 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.19 ± 2.2% | not timed | not timed | 0.02 ± 2.3% | 31.79 ± 3.6% | not timed | not timed | 0.19 ± 3.8% | | 1.00 | 10.34 | 0.0060 |
| reported/i1095-word-repetition/ascii-compile | 1 | 35.13 ± 5.1% | not timed | not timed | 12.30 ± 3.2% | 47.60 ± 36.4% | not timed | not timed | 35.06 ± 6.9% | | 1.00 | 2.86 | 0.74 |
| reported/i787-keywords/compile | 1 | 34.68 ± 19.3% | not timed | not timed | 1.79 ± 4.7% | 16.56 ± 37.9% | not timed | not timed | 35.31 ± 2.8% | | 0.98 | 19.39 | 2.09 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 380.02 ± 4.8% | not timed | not timed | 129.61 ± 3.7% | 541.18 ± 13.0% | not timed | not timed | 376.12 ± 3.7% | | 1.01 | 2.93 | 0.70 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 47.80 ± 3.6% | not timed | not timed | 3.79 ± 3.9% | 40.20 ± 8.1% | not timed | not timed | 47.17 ± 4.7% | | 1.01 | 12.60 | 1.19 |
| unicode/compile/one-letter | 53 | 6.21 ± 18.4% | not timed | not timed | 4.84 ± 2.8% | 53.70 ± 9.4% | not timed | not timed | 6.42 ± 13.7% | | 0.97 | 1.28 | 0.12 |
| unicode/compile/fifty-letters | 1 | 0.87 ± 11.1% | not timed | not timed | 0.11 ± 3.4% | 58.39 ± 12.2% | not timed | not timed | 0.88 ± 11.4% | | 0.99 | 8.16 | 0.0150 |
| unicode/compile/fifty-letters-ascii | 1 | 182.26 ± 6.0% | not timed | not timed | 55.49 ± 3.0% | 182.01 ± 23.9% | not timed | not timed | 185.80 ± 5.1% | | 0.98 | 3.28 | 1.00 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 401.24 ± 11.7% | not timed | not timed | 40.55 ± 2.5% | 653.08 ± 31.0% | not timed | not timed | 414.48 ± 9.1% | | 0.97 | 9.89 | 0.61 |
| unicode/compile/match-every-line-ascii | 4 | 684.29 ± 23.5% | not timed | not timed | 151.17 ± 4.4% | 618.83 ± 17.9% | not timed | not timed | 694.95 ± 1.3% | | 0.98 | 4.53 | 1.11 |
| unicode/compile/negated-class-matches-codepoint | 1 | 349.96 ± 9.7% | not timed | not timed | 44.48 ± 2.2% | 1159.35 ± 14.3% | not timed | not timed | 353.54 ± 3.6% | | 0.99 | 7.87 | 0.30 |
| wild/bibleref/compile | 3 | 5.41 ± 26.2% | not timed | not timed | 1.89 ± 3.7% | 28.83 ± 10.5% | not timed | not timed | 5.43 ± 9.5% | | 1.00 | 2.86 | 0.19 |
| wild/url/compile | 1 | 0.59 ± 11.5% | not timed | not timed | 0.15 ± 3.0% | 0.39 ± 12.7% | not timed | not timed | 0.58 ± 11.9% | | 1.01 | 4.05 | 1.50 |

