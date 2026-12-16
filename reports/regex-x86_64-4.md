# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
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
| literal: a word | 217 | 48667.18 ± 1.2% | 11955.34 ± 0.4% | 34.56 ± 2.1% | 38988.76 ± 1.1% | 12171.02 ± 20.2% | 12.94 ± 0.5% | 103.52 ± 0.3% | 49284.87 ± 0.4% | 4.07 | 0.99 | 1.25 | 4.00 |
| literal: a word that is not there | 0 | 63447.33 ± 1.5% | 11162.48 ± 9.3% | 34.39 ± 10.8% | 45674.32 ± 11.1% | 43484.57 ± 18.2% | 12.80 ± 0.5% | 101.09 ± 1.2% | 63585.10 ± 6.5% | 5.68 | 1.00 | 1.39 | 1.46 |
| literal: one of four words | 661 | 15668.25 ± 0.3% | 1665.72 ± 0.6% | 18.36 ± 0.1% | 11183.05 ± 0.7% | 24.92 ± 1.1% | 4.47 ± 0.7% | 7.59 ± 5.6% | 15668.43 ± 0.7% | 9.41 | 1.00 | 1.40 | 628.80 |
| literal: a word in any case | 217 | 43538.05 ± 2.8% | 1795.71 ± 0.5% | 25.76 ± 0.5% | 11381.08 ± 1.2% | 47.22 ± 0.9% | refused | differs | 43507.26 ± 7.9% | 24.25 | 1.00 | 3.83 | 922.00 |
| literal: an href attribute | 33 | 41042.23 ± 0.7% | 616.59 ± 0.1% | 33.35 ± 0.4% | 34763.75 ± 2.6% | 2999.79 ± 3.2% | 9.70 ± 0.3% | 93.36 ± 0.6% | 41275.83 ± 0.7% | 66.56 | 0.99 | 1.18 | 13.68 |
| literal: a word, second text | 123 | 53056.13 ± 0.7% | 6340.35 ± 1.5% | 34.16 ± 0.3% | 39597.00 ± 1.0% | 11252.43 ± 3.1% | 14.56 ± 0.6% | 90.86 ± 0.4% | 53207.15 ± 0.4% | 8.37 | 1.00 | 1.34 | 4.72 |
| class: two capitalized words | 1331 | 1132.67 ± 0.8% | 612.42 ± 0.3% | 32.20 ± 0.6% | 577.21 ± 0.2% | 40.47 ± 12.3% | 11.05 ± 0.1% | 79.94 ± 0.7% | 1128.77 ± 0.1% | 1.85 | 1.00 | 1.96 | 27.99 |
| class: a word that ends in ing | 3399 | 583.48 ± 0.4% | 583.56 ± 0.4% | 21.88 ± 4.9% | 540.61 ± 0.2% | 32.88 ± 11.8% | 6.23 ± 0.5% | 20.37 ± 0.6% | 583.60 ± 0.7% | 1.00 | 1.00 | 1.08 | 17.75 |
| class: a word in capitals | 2332 | 1572.82 ± 1.6% | 617.39 ± 0.4% | 33.71 ± 1.3% | 566.21 ± 0.1% | 47.88 ± 2.1% | 12.56 ± 0.2% | 101.69 ± 0.2% | 1580.68 ± 1.0% | 2.55 | 1.00 | 2.78 | 32.85 |
| class: a number | 8288 | 3053.39 ± 1.2% | 848.46 ± 0.6% | 34.09 ± 0.9% | 1793.20 ± 1.1% | 47.65 ± 20.0% | 0.39 ± 0.8% | 74.83 ± 0.7% | 3056.91 ± 1.3% | 3.60 | 1.00 | 1.70 | 64.08 |
| class: two capitalized words, second text | 5359 | 520.23 ± 0.6% | 523.49 ± 0.2% | 29.18 ± 1.7% | 478.25 ± 0.1% | 38.69 ± 18.9% | 12.84 ± 0.2% | 74.38 ± 0.2% | 520.70 ± 0.3% | 0.99 | 1.00 | 1.09 | 13.45 |
| other: a word between two words | 6104 | 860.65 ± 0.3% | 601.78 ± 0.3% | 28.83 ± 1.2% | 806.70 ± 0.7% | 118.53 ± 19.0% | 8.31 ± 5.6% | 83.21 ± 0.2% | 863.38 ± 0.6% | 1.43 | 1.00 | 1.07 | 7.26 |
| other: a number before a unit, second text | 1481 | 10631.79 ± 0.5% | 1167.66 ± 0.6% | 32.51 ± 1.1% | 8241.05 ± 10.3% | 44.86 ± 19.5% | 13.36 ± 0.3% | 78.10 ± 1.9% | 10630.66 ± 5.0% | 9.11 | 1.00 | 1.29 | 237.02 |
| other: a heading's start tag | 110 | 24787.81 ± 0.8% | 748.16 ± 0.4% | 34.30 ± 0.8% | 2569.98 ± 0.5% | 1972.41 ± 5.6% | 11.85 ± 1.0% | 110.29 ± 5.9% | 24750.76 ± 0.4% | 33.13 | 1.00 | 9.65 | 12.57 |
| other: a whole word | 217 | 31240.95 ± 0.6% | 608.95 ± 0.2% | 33.40 ± 0.5% | 28243.62 ± 0.9% | 54.26 ± 17.0% | 11.20 ± 0.3% | 62.74 ± 1.9% | 31256.09 ± 0.2% | 51.30 | 1.00 | 1.11 | 575.72 |
| other: a line's first word, second text | 3716 | 3054.73 ± 2.1% | 598.72 ± 0.1% | 36.54 ± 0.4% | 2337.42 ± 2.5% | 70.17 ± 2.2% | refused | refused | 3047.53 ± 5.8% | 5.10 | 1.00 | 1.31 | 43.53 |
| other: fourteen octets before an x | 87 | 35082.51 ± 0.4% | 259.73 ± 1.6% | 9.41 ± 0.3% | 3508.92 ± 0.3% | 11.59 ± 1.4% | differs | 19.78 ± 0.4% | 34735.85 ± 0.7% | 135.07 | 1.01 | 10.00 | 3026.53 |
| other: a Greek word | 21815 | 567.55 ± 0.7% | 437.76 ± 0.6% | 44.69 ± 0.4% | 304.54 ± 0.4% | 56.44 ± 9.4% | differs | refused | 569.18 ± 0.3% | 1.30 | 1.00 | 1.86 | 10.06 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.69 ± 11.0% | 32.69 ± 1.9% | 1.14 ± 0.4% | 19.90 ± 0.4% | 2.71 ± 0.8% | differs | 4.04 ± 1.3% | 32.74 ± 1.6% | 1.00 | 1.00 | 1.64 | 12.06 |
| a UUID | 32895 | 27.17 ± 0.5% | 27.94 ± 2.4% | 0.91 ± 0.5% | 15.13 ± 0.2% | 3.07 ± 3.9% | 0.52 ± 0.4% | 3.60 ± 2.1% | 27.93 ± 0.6% | 0.97 | 0.97 | 1.80 | 8.86 |
| an IPv4 address | 33176 | 40.94 ± 5.5% | 40.99 ± 0.3% | 2.47 ± 0.7% | 28.48 ± 0.3% | 6.93 ± 1.4% | differs | 4.09 ± 10.6% | 40.78 ± 4.0% | 1.00 | 1.00 | 1.44 | 5.91 |
| a date and time | 32954 | 37.82 ± 2.0% | 37.60 ± 1.1% | 1.87 ± 5.6% | 21.65 ± 0.6% | 7.98 ± 2.4% | 0.91 ± 0.3% | 7.15 ± 0.4% | 36.66 ± 1.7% | 1.01 | 1.03 | 1.75 | 4.74 |
| a field path | 32606 | 35.38 ± 0.6% | 35.20 ± 2.8% | 1.23 ± 3.5% | 23.01 ± 0.6% | 3.45 ± 3.9% | differs | 3.02 ± 1.1% | 35.43 ± 0.2% | 1.00 | 1.00 | 1.54 | 10.27 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.85 ± 0.5% | 10.85 ± 1.5% | 10.86 ± 0.4% | 13.14 ± 0.6% | 5.76 ± 2.4% | 0.76 ± 0.3% | none | 10.90 ± 0.2% | 1.00 | 1.00 | 0.83 | 1.89 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 241.46 ± 0.5% | 241.63 ± 12.3% | 288.34 ± 0.7% | 102.32 ± 2.0% | 241.35 ± 57.6% | 710.26 ± 2.7% | 4855.32 ± 1.0% | 241.35 ± 4.7% | 1.00 | 1.00 | 2.36 | 1.00 |
| a UUID | 62 | 157.23 ± 4.2% | 157.35 ± 0.2% | 176.49 ± 0.3% | 57.95 ± 6.5% | 119.12 ± 1.6% | 250.47 ± 3.0% | 5228.43 ± 0.5% | 157.21 ± 1.4% | 1.00 | 1.00 | 2.71 | 1.32 |
| an IPv4 address | 29 | 454.81 ± 0.7% | 455.37 ± 0.4% | 655.17 ± 1.0% | 87.95 ± 3.9% | 147.25 ± 16.9% | 420.21 ± 0.7% | 8869.64 ± 1.9% | 455.68 ± 1.1% | 1.00 | 1.00 | 5.17 | 3.09 |
| a date and time | 56 | 341.21 ± 0.6% | 341.05 ± 4.7% | 439.38 ± 0.7% | 86.44 ± 0.6% | 159.06 ± 2.7% | 472.15 ± 1.1% | 5292.71 ± 0.4% | 343.04 ± 2.8% | 1.00 | 0.99 | 3.95 | 2.15 |
| a field path | 39 | 239.97 ± 1.8% | 240.03 ± 0.3% | 285.85 ± 0.5% | 94.66 ± 20.0% | 221.09 ± 21.5% | 733.38 ± 4.7% | 5837.03 ± 7.6% | 239.95 ± 0.4% | 1.00 | 1.00 | 2.54 | 1.09 |
| literal: a word | 7 | 679.75 ± 0.6% | 725.86 ± 0.6% | 1377.26 ± 0.9% | 633.42 ± 2.3% | 784.17 ± 13.6% | 1621.60 ± 3.8% | 34167.30 ± 0.3% | 678.82 ± 6.0% | 0.94 | 1.00 | 1.07 | 0.87 |
| literal: a word that is not there | 8 | 655.50 ± 0.3% | 705.72 ± 1.7% | 1291.84 ± 20.8% | 585.46 ± 12.6% | 757.68 ± 21.8% | 1461.36 ± 0.6% | 33083.38 ± 1.1% | 656.69 ± 5.1% | 0.93 | 1.00 | 1.12 | 0.87 |
| literal: one of four words | 26 | 258.96 ± 1.8% | 425.79 ± 0.1% | 589.67 ± 0.4% | 53.66 ± 0.5% | 294.94 ± 3.3% | 591.02 ± 15.2% | 15967.00 ± 1.3% | 259.17 ± 0.8% | 0.61 | 1.00 | 4.83 | 0.88 |
| literal: a word in any case | 11 | 477.38 ± 0.2% | 508.50 ± 0.4% | 767.55 ± 0.3% | 18.80 ± 0.4% | 823.58 ± 0.9% | refused | 21607.84 ± 2.2% | 477.54 ± 0.6% | 0.94 | 1.00 | 25.39 | 0.58 |
| literal: an href attribute | 12 | 376.25 ± 0.2% | 388.99 ± 0.2% | 525.60 ± 14.5% | 50.58 ± 10.5% | 561.00 ± 4.5% | 1271.66 ± 0.5% | 24380.32 ± 2.4% | 376.24 ± 0.4% | 0.97 | 1.00 | 7.44 | 0.67 |
| literal: a word, second text | 10 | 609.96 ± 0.2% | 665.45 ± 0.1% | 1165.97 ± 0.3% | 532.26 ± 1.0% | 646.76 ± 21.8% | 1339.23 ± 1.3% | 29841.60 ± 1.6% | 610.77 ± 0.3% | 0.92 | 1.00 | 1.15 | 0.94 |
| class: two capitalized words | 23 | 483.39 ± 0.8% | 528.99 ± 1.2% | 804.20 ± 1.5% | 123.18 ± 0.6% | 582.37 ± 7.5% | 1213.83 ± 0.5% | 7873.66 ± 0.2% | 485.03 ± 1.1% | 0.91 | 1.00 | 3.92 | 0.83 |
| class: a word that ends in ing | 9 | 577.13 ± 0.2% | 671.62 ± 0.4% | 1235.93 ± 1.1% | 150.71 ± 0.9% | 850.20 ± 0.7% | 1813.38 ± 0.6% | 19182.98 ± 0.4% | 571.73 ± 0.5% | 0.86 | 1.01 | 3.83 | 0.68 |
| class: a word in capitals | 16 | 530.75 ± 2.6% | 590.67 ± 0.9% | 1015.01 ± 9.9% | 153.39 ± 13.4% | 864.44 ± 11.5% | 1735.11 ± 1.7% | 10490.90 ± 1.0% | 533.92 ± 0.4% | 0.90 | 0.99 | 3.46 | 0.61 |
| class: a number | 6 | 641.52 ± 1.2% | 729.24 ± 0.4% | 1460.23 ± 0.5% | 47.03 ± 0.8% | 1624.81 ± 1.3% | 2984.48 ± 2.8% | 25550.95 ± 0.8% | 645.72 ± 0.2% | 0.88 | 0.99 | 13.64 | 0.39 |
| class: two capitalized words, second text | 23 | 484.39 ± 0.9% | 532.59 ± 0.7% | 812.01 ± 0.5% | 122.88 ± 0.8% | 586.83 ± 12.6% | 1277.84 ± 1.6% | 7858.25 ± 1.4% | 480.79 ± 1.4% | 0.91 | 1.01 | 3.94 | 0.83 |
| other: a word between two words | 13 | 580.55 ± 0.9% | 606.11 ± 0.4% | 1001.82 ± 1.0% | 155.32 ± 2.8% | 575.68 ± 2.1% | 1338.27 ± 9.2% | 17241.40 ± 0.5% | 582.18 ± 0.2% | 0.96 | 1.00 | 3.74 | 1.01 |
| other: a number before a unit, second text | 15 | 413.95 ± 1.9% | 471.76 ± 0.3% | 703.81 ± 0.4% | 44.07 ± 0.4% | 723.42 ± 2.0% | 1423.65 ± 11.6% | 16898.89 ± 0.6% | 414.17 ± 1.2% | 0.88 | 1.00 | 9.39 | 0.57 |
| other: a heading's start tag | 13 | 385.83 ± 0.5% | 392.83 ± 0.3% | 533.33 ± 0.8% | 49.03 ± 1.3% | 699.39 ± 11.4% | 1358.18 ± 0.3% | 20732.25 ± 0.4% | 385.91 ± 0.7% | 0.98 | 1.00 | 7.87 | 0.55 |
| other: a whole word | 11 | 599.47 ± 0.6% | 634.16 ± 0.8% | 1068.39 ± 1.1% | 141.79 ± 0.5% | 675.07 ± 1.9% | 1334.62 ± 1.2% | 29143.50 ± 1.7% | 600.76 ± 1.1% | 0.95 | 1.00 | 4.23 | 0.89 |
| other: a line's first word, second text | 17 | 548.64 ± 0.2% | 594.66 ± 0.3% | 1007.82 ± 0.7% | 147.35 ± 12.5% | 798.03 ± 2.2% | refused | refused | 549.29 ± 1.3% | 0.92 | 1.00 | 3.72 | 0.69 |
| other: fourteen octets before an x | 16 | 108.56 ± 10.4% | 154.09 ± 23.8% | 180.97 ± 1.9% | 18.01 ± 19.6% | 515.88 ± 16.8% | 562.95 ± 0.8% | 15600.51 ± 7.0% | 107.57 ± 2.0% | 0.70 | 1.01 | 6.03 | 0.21 |
| other: a Greek word | 8 | 427.99 ± 2.9% | 613.13 ± 0.7% | 1110.76 ± 3.1% | 63.33 ± 7.1% | 1597.13 ± 1.3% | 2813.40 ± 0.5% | refused | 428.42 ± 0.7% | 0.70 | 1.00 | 6.76 | 0.27 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 52878.56 ± 0.5% | not timed | not timed | 33689.52 ± 2.5% | 2879.10 ± 5.9% | not timed | not timed | 52895.31 ± 3.4% | | 1.00 | 1.57 | 18.37 |
| 01-literal/sherlock-casei-en | 522 | 45147.08 ± 32.7% | not timed | not timed | 9030.11 ± 0.2% | 34.01 ± 1.6% | not timed | not timed | 45139.26 ± 0.4% | | 1.00 | 5.00 | 1327.55 |
| 01-literal/sherlock-ru | 724 | 54403.76 ± 4.3% | not timed | not timed | 34316.08 ± 1.0% | 1277.65 ± 17.7% | not timed | not timed | 53705.23 ± 18.4% | | 1.01 | 1.59 | 42.58 |
| 01-literal/sherlock-casei-ru | 746 | 12019.53 ± 15.2% | not timed | not timed | 7803.74 ± 0.8% | 37.56 ± 2.6% | not timed | not timed | 12022.98 ± 0.9% | | 1.00 | 1.54 | 320.01 |
| 01-literal/sherlock-zh | 30 | 60498.19 ± 0.5% | not timed | not timed | 43147.83 ± 0.7% | 1648.91 ± 4.5% | not timed | not timed | 60603.06 ± 0.8% | | 1.00 | 1.40 | 36.69 |
| 02-literal-alternate/sherlock-en | 714 | 14104.47 ± 0.4% | not timed | not timed | 10927.87 ± 0.4% | 17.89 ± 0.2% | not timed | not timed | 14119.21 ± 0.7% | | 1.00 | 1.29 | 788.50 |
| 02-literal-alternate/sherlock-casei-en | 725 | 5070.06 ± 28.4% | not timed | not timed | 2304.43 ± 2.3% | 11.99 ± 4.4% | not timed | not timed | 5127.14 ± 9.9% | | 0.99 | 2.20 | 422.81 |
| 02-literal-alternate/sherlock-ru | 899 | 10539.67 ± 0.7% | not timed | not timed | 9819.56 ± 1.4% | 25.26 ± 0.5% | not timed | not timed | 10564.64 ± 0.5% | | 1.00 | 1.07 | 417.23 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2493.76 ± 1.5% | not timed | not timed | 1191.98 ± 0.3% | 10.54 ± 1.0% | not timed | not timed | 2504.52 ± 2.5% | | 1.00 | 2.09 | 236.55 |
| 02-literal-alternate/sherlock-zh | 207 | 19929.97 ± 0.6% | not timed | not timed | 12637.29 ± 1.0% | 35.34 ± 7.0% | not timed | not timed | 19931.59 ± 0.2% | | 1.00 | 1.58 | 564.00 |
| 03-date/ascii | 111817 | 143.66 ± 0.9% | not timed | not timed | 101.23 ± 0.2% | 0.23 ± 2.2% | not timed | not timed | 143.19 ± 0.9% | | 1.00 | 1.42 | 625.77 |
| 04-ruff-noqa/real | 84 | 505.03 ± 0.8% | not timed | not timed | 500.43 ± 0.6% | 20.83 ± 3.2% | not timed | not timed | 505.49 ± 0.8% | | 1.00 | 1.01 | 24.24 |
| 04-ruff-noqa/tweaked | 44 | 918.24 ± 0.5% | not timed | not timed | 517.07 ± 0.3% | 367.98 ± 0.4% | not timed | not timed | 917.42 ± 12.6% | | 1.00 | 1.78 | 2.50 |
| 05-lexer-veryl/single | 124800 | 4.56 ± 3.5% | not timed | not timed | 5.48 ± 1.4% | 0.26 ± 6.5% | not timed | not timed | 4.52 ± 16.8% | | 1.01 | 0.83 | 17.64 |
| 06-cloud-flare-redos/original | 107 | 458.00 ± 0.7% | not timed | not timed | 227.39 ± 1.0% | 25.78 ± 0.3% | not timed | not timed | 458.05 ± 0.2% | | 1.00 | 2.01 | 17.76 |
| 06-cloud-flare-redos/simplified-short | 102 | 444.88 ± 0.7% | not timed | not timed | 236.37 ± 0.2% | 27.74 ± 1.7% | not timed | not timed | 455.57 ± 0.5% | | 0.98 | 1.88 | 16.04 |
| 06-cloud-flare-redos/simplified-long | 10000 | 584.09 ± 2.5% | not timed | not timed | 259.71 ± 13.2% | 29.85 ± 1.0% | not timed | not timed | 584.06 ± 0.3% | | 1.00 | 2.25 | 19.57 |
| 07-unicode-character-data/parse-line | 558784 | 249.05 ± 2.3% | not timed | not timed | 199.62 ± 0.6% | 47.45 ± 3.7% | not timed | not timed | 249.21 ± 0.7% | | 1.00 | 1.25 | 5.25 |
| 08-words/all-english | 56691 | 129.23 ± 17.9% | not timed | not timed | 83.26 ± 0.5% | 12.59 ± 3.6% | not timed | not timed | 126.55 ± 0.5% | | 1.02 | 1.55 | 10.27 |
| 08-words/long-english | 839 | 619.89 ± 1.0% | not timed | not timed | 584.32 ± 0.5% | 35.29 ± 0.8% | not timed | not timed | 619.64 ± 0.3% | | 1.00 | 1.06 | 17.56 |
| 09-aws-keys/full | 0 | 1083.53 ± 0.4% | not timed | not timed | 552.47 ± 12.7% | 67.43 ± 7.9% | not timed | not timed | 1080.85 ± 0.6% | | 1.00 | 1.96 | 16.07 |
| 09-aws-keys/quick | 0 | 1216.43 ± 0.2% | not timed | not timed | 962.31 ± 1.2% | 418.21 ± 0.7% | not timed | not timed | 1219.10 ± 0.5% | | 1.00 | 1.26 | 2.91 |
| 10-bounded-repeat/letters-en | 1833 | 678.04 ± 1.1% | not timed | not timed | 557.14 ± 2.7% | 22.88 ± 16.6% | not timed | not timed | 681.21 ± 5.8% | | 1.00 | 1.22 | 29.63 |
| 10-bounded-repeat/letters-ru | 3475 | 522.08 ± 4.1% | not timed | not timed | 482.70 ± 0.2% | 26.20 ± 13.3% | not timed | not timed | 525.41 ± 2.3% | | 0.99 | 1.08 | 19.92 |
| 10-bounded-repeat/context | 53 | 108.03 ± 4.9% | not timed | not timed | 70.33 ± 0.9% | 21.97 ± 2.5% | not timed | not timed | 109.07 ± 3.5% | | 0.99 | 1.54 | 4.92 |
| 10-bounded-repeat/capitals | 11 | 643.00 ± 7.5% | not timed | not timed | 604.65 ± 0.4% | 40.13 ± 5.3% | not timed | not timed | 643.83 ± 7.2% | | 1.00 | 1.06 | 16.02 |
| 11-unstructured-to-json/extract | 600 | 70.82 ± 3.0% | not timed | not timed | 79.97 ± 19.7% | 51.42 ± 1.5% | not timed | not timed | 72.91 ± 3.7% | | 0.97 | 0.89 | 1.38 |
| 12-dictionary/single | 1 | 512.18 ± 1.3% | not timed | not timed | 481.62 ± 0.5% | 0.39 ± 3.7% | not timed | not timed | 513.38 ± 3.2% | | 1.00 | 1.06 | 1320.71 |
| 14-quadratic/1x | 100 | 28.00 ± 1.4% | not timed | not timed | 12.17 ± 0.7% | 1.04 ± 3.6% | not timed | not timed | 28.10 ± 1.1% | | 1.00 | 2.30 | 27.00 |
| 14-quadratic/2x | 200 | 25.18 ± 0.4% | not timed | not timed | 6.13 ± 1.5% | 0.56 ± 26.2% | not timed | not timed | 25.31 ± 1.0% | | 0.99 | 4.11 | 45.36 |
| 14-quadratic/10x | 1000 | 14.95 ± 0.6% | not timed | not timed | 1.22 ± 2.6% | 0.12 ± 1.5% | not timed | not timed | 14.97 ± 0.4% | | 1.00 | 12.29 | 125.92 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.26 ± 0.7% | not timed | not timed | 0.48 ± 0.8% | 0.64 ± 1.2% | not timed | not timed | 1.24 ± 1.5% | | 1.01 | 2.63 | 1.96 |
| 04-ruff-noqa/compile-real | 1 | 120.57 ± 2.0% | not timed | not timed | 17.23 ± 0.7% | 159.80 ± 21.9% | not timed | not timed | 121.49 ± 0.5% | | 0.99 | 7.00 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 15.81 ± 1.0% | not timed | not timed | 2.99 ± 0.1% | 7.91 ± 1.9% | not timed | not timed | 15.88 ± 0.5% | | 1.00 | 5.28 | 2.00 |
| 07-unicode-character-data/compile | 1 | 130.41 ± 0.8% | not timed | not timed | 30.37 ± 1.2% | 44.42 ± 3.1% | not timed | not timed | 130.33 ± 0.7% | | 1.00 | 4.29 | 2.94 |
| 09-aws-keys/compile-full | 1 | 55.04 ± 0.3% | not timed | not timed | 9.97 ± 3.0% | 27.95 ± 0.9% | not timed | not timed | 54.83 ± 1.2% | | 1.00 | 5.52 | 1.97 |
| 09-aws-keys/compile-quick | 1 | 189.78 ± 0.3% | not timed | not timed | 57.08 ± 3.2% | 157.80 ± 2.7% | not timed | not timed | 191.37 ± 19.1% | | 0.99 | 3.32 | 1.20 |
| 10-bounded-repeat/compile-context | 1 | 57.76 ± 1.7% | not timed | not timed | 14.49 ± 0.4% | 20.39 ± 3.5% | not timed | not timed | 57.75 ± 1.0% | | 1.00 | 3.99 | 2.83 |
| 10-bounded-repeat/compile-capitals | 1 | 86.63 ± 5.6% | not timed | not timed | 10.78 ± 0.9% | 29.43 ± 1.4% | not timed | not timed | 86.51 ± 0.5% | | 1.00 | 8.04 | 2.94 |
| 11-unstructured-to-json/compile | 1 | 196.46 ± 0.6% | not timed | not timed | 47.64 ± 0.7% | 79.89 ± 4.7% | not timed | not timed | 197.69 ± 0.7% | | 0.99 | 4.12 | 2.46 |
| 12-dictionary/compile-single | 1 | 0.34 ± 0.7% | not timed | not timed | 0.08 ± 0.9% | 0.11 ± 14.0% | not timed | not timed | 0.34 ± 1.0% | | 1.00 | 4.07 | 3.20 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.14 ± 0.4% | not timed | not timed | 6.72 ± 1.3% | 0.62 ± 15.5% | not timed | not timed | 7.32 ± 1.0% | | 0.98 | 1.06 | 11.53 |
| dictionary/search/english-10 | 690 | 370.53 ± 6.5% | not timed | not timed | 152.69 ± 1.8% | 0.01 ± 0.3% | not timed | not timed | 370.89 ± 6.2% | | 1.00 | 2.43 | 53628.42 |
| dictionary/search/english-15 | 15 | 511.39 ± 1.3% | not timed | not timed | 480.11 ± 0.4% | 0.37 ± 0.4% | not timed | not timed | 512.31 ± 1.3% | | 1.00 | 1.07 | 1383.95 |
| folly/awyer-inn-busted | 1 | 24080.62 ± 0.5% | not timed | not timed | 129.44 ± 0.1% | 48.28 ± 2.5% | not timed | not timed | 24136.74 ± 0.7% | | 1.00 | 186.03 | 498.73 |
| folly/literal-never-match-rare | 0 | 67367.12 ± 0.4% | not timed | not timed | 46396.51 ± 0.6% | 69304.33 ± 0.2% | not timed | not timed | 67246.94 ± 11.5% | | 1.00 | 1.45 | 0.97 |
| folly/literal-never-match-frequent | 0 | 52655.78 ± 5.8% | not timed | not timed | 46128.29 ± 45.5% | 2588.59 ± 0.2% | not timed | not timed | 53230.01 ± 1.3% | | 0.99 | 1.14 | 20.34 |
| folly/literal-never-match-tricksy | 1 | 26454.15 ± 16.5% | not timed | not timed | 6155.32 ± 1.1% | 1723.11 ± 11.0% | not timed | not timed | 26510.20 ± 4.2% | | 1.00 | 4.30 | 15.35 |
| grep/every-line | 239963 | 1448.38 ± 0.6% | not timed | not timed | 967.16 ± 1.5% | 390.59 ± 16.8% | not timed | not timed | 1451.47 ± 2.1% | | 1.00 | 1.50 | 3.71 |
| grep/long-words-ascii | 5073 | 557.82 ± 3.5% | not timed | not timed | 494.04 ± 0.6% | 52.56 ± 9.8% | not timed | not timed | 557.90 ± 6.8% | | 1.00 | 1.13 | 10.61 |
| imported/leipzig/twain | 811 | 57204.12 ± 4.4% | not timed | not timed | 43237.74 ± 1.0% | 13109.21 ± 12.0% | not timed | not timed | 57099.31 ± 1.1% | | 1.00 | 1.32 | 4.36 |
| imported/leipzig/twain-insensitive | 965 | 16486.82 ± 1.5% | not timed | not timed | 13439.39 ± 2.1% | 43.02 ± 4.9% | not timed | not timed | 16646.34 ± 1.0% | | 0.99 | 1.23 | 383.23 |
| imported/leipzig/shing | 1540 | 29484.30 ± 1.3% | not timed | not timed | 22167.16 ± 0.9% | 37.30 ± 4.3% | not timed | not timed | 29576.12 ± 0.9% | | 1.00 | 1.33 | 790.37 |
| imported/leipzig/huck-saw | 262 | 24826.94 ± 1.9% | not timed | not timed | 18628.00 ± 2.9% | 35.24 ± 3.8% | not timed | not timed | 24784.75 ± 0.5% | | 1.00 | 1.33 | 704.53 |
| imported/leipzig/word-ending-nn | 262 | 608.42 ± 1.2% | not timed | not timed | 603.12 ± 2.4% | 27.46 ± 0.8% | not timed | not timed | 609.16 ± 2.0% | | 1.00 | 1.01 | 22.16 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11362.69 ± 1.7% | not timed | not timed | 3875.60 ± 2.1% | 12.13 ± 1.6% | not timed | not timed | 11336.01 ± 0.7% | | 1.00 | 2.93 | 936.80 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21353.46 ± 1.1% | not timed | not timed | 17544.84 ± 0.4% | 19.31 ± 3.3% | not timed | not timed | 21395.48 ± 2.5% | | 1.00 | 1.22 | 1105.61 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5471.66 ± 0.6% | not timed | not timed | 819.67 ± 10.8% | 12.28 ± 2.5% | not timed | not timed | 5473.98 ± 1.1% | | 1.00 | 6.68 | 445.57 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17789.01 ± 0.7% | not timed | not timed | 602.40 ± 0.1% | 12.47 ± 0.2% | not timed | not timed | 17870.69 ± 3.9% | | 1.00 | 29.53 | 1425.98 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16767.75 ± 1.2% | not timed | not timed | 602.81 ± 1.7% | 10.71 ± 1.9% | not timed | not timed | 16843.39 ± 1.9% | | 1.00 | 27.82 | 1566.33 |
| imported/leipzig/tom-river | 2 | 12734.69 ± 2.9% | not timed | not timed | 13269.10 ± 1.6% | 34.79 ± 4.5% | not timed | not timed | 12719.58 ± 5.0% | | 1.00 | 0.96 | 366.10 |
| imported/leipzig/ing | 78424 | 596.61 ± 6.5% | not timed | not timed | 561.11 ± 0.5% | 30.59 ± 4.2% | not timed | not timed | 586.38 ± 1.5% | | 1.02 | 1.06 | 19.50 |
| imported/leipzig/ing-whitespace | 55248 | 1903.94 ± 0.5% | not timed | not timed | 2123.07 ± 0.9% | 22.82 ± 2.6% | not timed | not timed | 1908.09 ± 0.2% | | 1.00 | 0.90 | 83.42 |
| imported/leipzig/awyer-inn | 209 | 10903.72 ± 0.3% | not timed | not timed | 13743.95 ± 0.5% | 24.47 ± 2.4% | not timed | not timed | 10912.92 ± 28.7% | | 1.00 | 0.79 | 445.60 |
| imported/leipzig/quotes-bounded | 8886 | 2313.48 ± 0.5% | not timed | not timed | 3283.57 ± 0.8% | 40.72 ± 4.3% | not timed | not timed | 2313.94 ± 1.3% | | 1.00 | 0.70 | 56.81 |
| imported/leipzig/non-ascii-alternate | 2 | 40320.61 ± 3.8% | not timed | not timed | 19554.24 ± 0.3% | 56.93 ± 6.9% | not timed | not timed | 40497.36 ± 0.8% | | 1.00 | 2.06 | 708.22 |
| imported/leipzig/math-symbols | 69 | 2430.57 ± 29.6% | not timed | not timed | 604.45 ± 0.5% | 39.33 ± 4.2% | not timed | not timed | 2432.71 ± 0.1% | | 1.00 | 4.02 | 61.80 |
| imported/leipzig/bounded-strings-ending-z | 0 | 609.66 ± 0.6% | not timed | not timed | 604.73 ± 0.2% | 25.73 ± 2.7% | not timed | not timed | 609.39 ± 0.6% | | 1.00 | 1.01 | 23.69 |
| imported/lh3lh3-reb/uri | 17549 | 983.88 ± 0.3% | not timed | not timed | 1135.34 ± 0.8% | 30.66 ± 4.7% | not timed | not timed | 981.51 ± 0.4% | | 1.00 | 0.87 | 32.09 |
| imported/lh3lh3-reb/email | 15057 | 1507.17 ± 0.4% | not timed | not timed | 1125.57 ± 0.5% | 33.65 ± 5.0% | not timed | not timed | 1503.56 ± 0.9% | | 1.00 | 1.34 | 44.79 |
| imported/lh3lh3-reb/date | 668 | 1202.04 ± 8.5% | not timed | not timed | 1017.57 ± 1.3% | 55.17 ± 5.5% | not timed | not timed | 1202.37 ± 0.6% | | 1.00 | 1.18 | 21.79 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 761.88 ± 1.1% | not timed | not timed | 443.70 ± 0.5% | 16.75 ± 2.4% | not timed | not timed | 762.31 ± 1.9% | | 1.00 | 1.72 | 45.48 |
| imported/mariomka/email | 92 | 39797.49 ± 2.1% | not timed | not timed | 59733.09 ± 1.5% | 35.67 ± 6.9% | not timed | not timed | 39761.20 ± 0.6% | | 1.00 | 0.67 | 1115.68 |
| imported/mariomka/uri | 5301 | 6494.66 ± 0.8% | not timed | not timed | 7939.14 ± 0.3% | 35.82 ± 0.1% | not timed | not timed | 6518.99 ± 1.1% | | 1.00 | 0.82 | 181.33 |
| imported/mariomka/ip | 5 | 2531.79 ± 9.4% | not timed | not timed | 2323.98 ± 0.6% | 23.11 ± 0.6% | not timed | not timed | 2539.88 ± 3.0% | | 1.00 | 1.09 | 109.55 |
| imported/rsc/no-exponential | 0 | 874.75 ± 2.1% | not timed | not timed | 420.86 ± 0.7% | 26.22 ± 0.7% | not timed | not timed | 840.98 ± 2.4% | | 1.04 | 2.08 | 33.36 |
| imported/rsc/literal | 1 | 2680.55 ± 12.7% | not timed | not timed | 2199.07 ± 1.4% | 262.29 ± 18.4% | not timed | not timed | 2694.09 ± 2.1% | | 0.99 | 1.22 | 10.22 |
| imported/rsc/not-literal | 2 | 1063.47 ± 2.9% | not timed | not timed | 849.71 ± 2.1% | 54.14 ± 18.6% | not timed | not timed | 1066.59 ± 0.8% | | 1.00 | 1.25 | 19.64 |
| imported/rsc/match-class | 1 | 2047.52 ± 1.4% | not timed | not timed | 1814.97 ± 10.7% | 68.06 ± 6.4% | not timed | not timed | 2041.73 ± 0.7% | | 1.00 | 1.13 | 30.08 |
| imported/rsc/match-class-in-range | 1 | 2028.63 ± 1.2% | not timed | not timed | 3324.01 ± 1.7% | 69.77 ± 6.2% | not timed | not timed | 2033.08 ± 2.2% | | 1.00 | 0.61 | 29.07 |
| imported/rsc/match-class-unicode | 1 | 570.80 ± 17.6% | not timed | not timed | 521.95 ± 11.0% | 82.35 ± 19.3% | not timed | not timed | 573.00 ± 3.5% | | 1.00 | 1.09 | 6.93 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1532.75 ± 0.7% | not timed | not timed | 1145.26 ± 22.5% | 341.10 ± 2.5% | not timed | not timed | 1533.64 ± 5.1% | | 1.00 | 1.34 | 4.49 |
| imported/rsc/anchored-literal-long-non-match | 0 | 22630.42 ± 5.5% | not timed | not timed | 17197.25 ± 0.2% | 5073.22 ± 1.7% | not timed | not timed | 22957.89 ± 5.3% | | 0.99 | 1.32 | 4.46 |
| imported/rsc/anchored-literal-short-match | 4 | 806.10 ± 30.9% | not timed | not timed | 574.03 ± 1.1% | 106.15 ± 8.8% | not timed | not timed | 804.93 ± 2.5% | | 1.00 | 1.40 | 7.59 |
| imported/rsc/anchored-literal-long-match | 4 | 12035.01 ± 19.5% | not timed | not timed | 8589.13 ± 1.0% | 1618.70 ± 3.8% | not timed | not timed | 12181.70 ± 2.7% | | 0.99 | 1.40 | 7.43 |
| imported/rsc/one-pass-short | 17 | 510.80 ± 2.1% | not timed | not timed | 257.75 ± 0.9% | 37.94 ± 12.7% | not timed | not timed | 487.30 ± 9.5% | | 1.05 | 1.98 | 13.47 |
| imported/rsc/one-pass-short-not | 17 | 329.57 ± 2.5% | not timed | not timed | 271.85 ± 0.3% | 34.27 ± 35.4% | not timed | not timed | 326.61 ± 21.1% | | 1.01 | 1.21 | 9.62 |
| imported/rsc/one-pass-long-prefix | 26 | 415.33 ± 6.0% | not timed | not timed | 322.23 ± 0.4% | 126.38 ± 10.1% | not timed | not timed | 447.41 ± 1.6% | | 0.93 | 1.29 | 3.29 |
| imported/rsc/one-pass-long-prefix-not | 26 | 449.73 ± 3.6% | not timed | not timed | 324.26 ± 0.2% | 83.38 ± 11.4% | not timed | not timed | 452.15 ± 2.8% | | 0.99 | 1.39 | 5.39 |
| imported/rsc/long-needle1 | 31 | 68828.87 ± 0.3% | not timed | not timed | 45941.54 ± 0.1% | 4.20 ± 1.3% | not timed | not timed | 68892.91 ± 0.4% | | 1.00 | 1.50 | 16379.79 |
| imported/rsc/long-needle2 | 31 | 68742.61 ± 0.7% | not timed | not timed | 227.80 ± 1.1% | 4.21 ± 0.5% | not timed | not timed | 68713.26 ± 16.1% | | 1.00 | 301.77 | 16341.72 |
| imported/rsc/easy0-32 | 26 | 1836.12 ± 7.9% | not timed | not timed | 1786.63 ± 0.3% | 163.35 ± 16.9% | not timed | not timed | 1861.56 ± 3.1% | | 0.99 | 1.03 | 11.24 |
| imported/rsc/easy0-1k | 26 | 21143.15 ± 1.7% | not timed | not timed | 20638.48 ± 0.3% | 2638.47 ± 16.0% | not timed | not timed | 21652.51 ± 3.9% | | 0.98 | 1.02 | 8.01 |
| imported/rsc/easy0-32k | 26 | 65694.22 ± 2.2% | not timed | not timed | 43788.57 ± 0.7% | 26344.75 ± 38.7% | not timed | not timed | 65186.42 ± 0.3% | | 1.01 | 1.50 | 2.49 |
| imported/rsc/easy0-1mb | 26 | 72874.89 ± 9.6% | not timed | not timed | 45739.49 ± 0.4% | 67674.92 ± 0.4% | not timed | not timed | 72968.98 ± 12.6% | | 1.00 | 1.59 | 1.08 |
| imported/rsc/easy1-32 | 19 | 907.58 ± 6.5% | not timed | not timed | 760.85 ± 0.7% | 152.66 ± 8.3% | not timed | not timed | 918.41 ± 3.2% | | 0.99 | 1.19 | 5.95 |
| imported/rsc/easy1-1k | 19 | 18715.09 ± 3.5% | not timed | not timed | 15623.14 ± 0.6% | 2565.91 ± 13.6% | not timed | not timed | 18812.11 ± 2.2% | | 0.99 | 1.20 | 7.29 |
| imported/rsc/easy1-32k | 19 | 588288.67 ± 1.4% | not timed | not timed | 489253.25 ± 0.4% | 28861.73 ± 38.7% | not timed | not timed | 590233.65 ± 2.1% | | 1.00 | 1.20 | 20.38 |
| imported/rsc/easy1-1mb | 19 | 18682190.94 ± 1.1% | not timed | not timed | 15848273.69 ± 8.3% | 67947.98 ± 0.3% | not timed | not timed | 18814233.80 ± 0.6% | | 0.99 | 1.18 | 274.95 |
| imported/rsc/medium-32 | 27 | 850.10 ± 1.7% | not timed | not timed | 723.64 ± 0.2% | 83.11 ± 13.3% | not timed | not timed | 862.76 ± 1.0% | | 0.99 | 1.17 | 10.23 |
| imported/rsc/medium-1k | 27 | 15284.19 ± 1.4% | not timed | not timed | 13251.25 ± 0.4% | 82.84 ± 1.1% | not timed | not timed | 15355.30 ± 1.3% | | 1.00 | 1.15 | 184.51 |
| imported/rsc/medium-32k | 27 | 475741.41 ± 1.3% | not timed | not timed | 413753.25 ± 3.5% | 53.47 ± 8.8% | not timed | not timed | 479504.37 ± 2.1% | | 0.99 | 1.15 | 8897.40 |
| imported/rsc/medium-1mb | 27 | 15244117.21 ± 0.3% | not timed | not timed | 13006012.58 ± 0.8% | 54.05 ± 1.5% | not timed | not timed | 15347538.63 ± 0.4% | | 0.99 | 1.17 | 282053.22 |
| imported/rsc/hard-32 | 58 | 451.03 ± 2.3% | not timed | not timed | 392.73 ± 0.3% | 53.32 ± 8.2% | not timed | not timed | 450.52 ± 1.1% | | 1.00 | 1.15 | 8.46 |
| imported/rsc/hard-1k | 27 | 14720.56 ± 0.8% | not timed | not timed | 13069.31 ± 0.6% | 44.97 ± 1.3% | not timed | not timed | 14730.45 ± 0.5% | | 1.00 | 1.13 | 327.34 |
| imported/rsc/hard-32k | 27 | 460768.79 ± 0.8% | not timed | not timed | 409171.73 ± 0.5% | 33.02 ± 0.5% | not timed | not timed | 461098.92 ± 0.9% | | 1.00 | 1.13 | 13952.56 |
| imported/rsc/hard-1mb | 51 | 8971534.84 ± 0.6% | not timed | not timed | 7840952.12 ± 0.3% | 33.18 ± 0.3% | not timed | not timed | 8973372.59 ± 0.1% | | 1.00 | 1.14 | 270415.57 |
| imported/rsc/reallyhard0-32 | 58 | 285.95 ± 2.6% | not timed | not timed | 246.32 ± 0.2% | 53.27 ± 8.3% | not timed | not timed | 286.44 ± 0.4% | | 1.00 | 1.16 | 5.37 |
| imported/rsc/reallyhard0-1k | 27 | 591.86 ± 0.2% | not timed | not timed | 581.85 ± 0.6% | 45.07 ± 0.6% | not timed | not timed | 592.37 ± 1.4% | | 1.00 | 1.02 | 13.13 |
| imported/rsc/reallyhard0-32k | 27 | 608.42 ± 0.1% | not timed | not timed | 604.16 ± 0.5% | 32.74 ± 1.0% | not timed | not timed | 608.73 ± 0.1% | | 1.00 | 1.01 | 18.58 |
| imported/rsc/reallyhard0-1mb | 51 | 609.43 ± 0.0% | not timed | not timed | 604.57 ± 1.4% | 32.98 ± 0.2% | not timed | not timed | 609.35 ± 10.5% | | 1.00 | 1.01 | 18.48 |
| imported/rsc/reallyreallyhard0-32 | 47 | 338.69 ± 1.7% | not timed | not timed | 209.85 ± 0.3% | 64.00 ± 10.8% | not timed | not timed | 339.28 ± 1.9% | | 1.00 | 1.61 | 5.29 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7823.60 ± 0.4% | not timed | not timed | 7749.12 ± 0.3% | 36.95 ± 10.5% | not timed | not timed | 7809.06 ± 0.4% | | 1.00 | 1.01 | 211.71 |
| imported/rsc/reallyreallyhard0-32k | 16 | 52382.17 ± 0.2% | not timed | not timed | 36834.24 ± 0.2% | 26.78 ± 12.3% | not timed | not timed | 52084.38 ± 0.6% | | 1.01 | 1.42 | 1956.08 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 65836.23 ± 0.3% | not timed | not timed | 45425.32 ± 0.2% | 27.17 ± 0.9% | not timed | not timed | 65977.93 ± 0.4% | | 1.00 | 1.45 | 2423.49 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 328.02 ± 1.9% | not timed | not timed | 208.47 ± 1.0% | 66.31 ± 9.6% | not timed | not timed | 328.93 ± 4.9% | | 1.00 | 1.57 | 4.95 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6268.44 ± 0.3% | not timed | not timed | 7514.68 ± 0.2% | 37.00 ± 0.4% | not timed | not timed | 6285.99 ± 0.4% | | 1.00 | 0.83 | 169.43 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 48122.06 ± 0.4% | not timed | not timed | 37161.13 ± 0.7% | 27.08 ± 0.3% | not timed | not timed | 48066.61 ± 0.3% | | 1.00 | 1.29 | 1777.08 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 66550.00 ± 0.5% | not timed | not timed | 45819.13 ± 0.8% | 27.14 ± 0.3% | not timed | not timed | 66166.04 ± 20.5% | | 1.01 | 1.45 | 2452.03 |
| imported/sherlock/name-sherlock | 776 | 51934.53 ± 11.3% | not timed | not timed | 40160.85 ± 0.6% | 12879.12 ± 21.9% | not timed | not timed | 52522.11 ± 10.7% | | 0.99 | 1.29 | 4.03 |
| imported/sherlock/name-holmes | 2766 | 28568.23 ± 10.9% | not timed | not timed | 30242.72 ± 0.6% | 4007.92 ± 5.8% | not timed | not timed | 29467.80 ± 9.8% | | 0.97 | 0.94 | 7.13 |
| imported/sherlock/name-sherlock-holmes | 1365 | 52684.12 ± 10.1% | not timed | not timed | 40251.21 ± 0.3% | 10561.02 ± 28.8% | not timed | not timed | 52795.07 ± 2.0% | | 1.00 | 1.31 | 4.99 |
| imported/sherlock/name-sherlock-casei | 816 | 46745.31 ± 0.6% | not timed | not timed | 11578.88 ± 0.4% | 33.59 ± 3.0% | not timed | not timed | 46834.94 ± 0.4% | | 1.00 | 4.04 | 1391.47 |
| imported/sherlock/name-holmes-casei | 2802 | 23515.21 ± 1.1% | not timed | not timed | 7679.50 ± 0.2% | 44.59 ± 1.1% | not timed | not timed | 23514.75 ± 1.2% | | 1.00 | 3.06 | 527.39 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 37526.58 ± 0.4% | not timed | not timed | 11180.78 ± 15.3% | 33.58 ± 20.3% | not timed | not timed | 37675.12 ± 0.8% | | 1.00 | 3.36 | 1117.51 |
| imported/sherlock/name-whitespace | 1461 | 28209.58 ± 1.5% | not timed | not timed | 28230.74 ± 1.0% | 8556.13 ± 15.5% | not timed | not timed | 28247.22 ± 1.7% | | 1.00 | 1.00 | 3.30 |
| imported/sherlock/name-alt1 | 1142 | 28981.65 ± 1.1% | not timed | not timed | 29391.49 ± 3.8% | 5615.51 ± 25.1% | not timed | not timed | 28873.19 ± 1.3% | | 1.00 | 0.99 | 5.16 |
| imported/sherlock/name-alt2 | 3542 | 17761.19 ± 1.6% | not timed | not timed | 10088.25 ± 0.1% | 35.59 ± 1.5% | not timed | not timed | 17747.86 ± 0.6% | | 1.00 | 1.76 | 499.01 |
| imported/sherlock/name-alt3 | 4507 | 11756.84 ± 0.5% | not timed | not timed | 9206.21 ± 0.1% | 11.29 ± 18.7% | not timed | not timed | 11756.60 ± 0.3% | | 1.00 | 1.28 | 1041.78 |
| imported/sherlock/name-alt3-casei | 4593 | 3526.17 ± 3.4% | not timed | not timed | 1310.14 ± 0.4% | 7.42 ± 2.5% | not timed | not timed | 3556.93 ± 1.9% | | 0.99 | 2.69 | 475.01 |
| imported/sherlock/name-alt4 | 3686 | 9747.55 ± 0.4% | not timed | not timed | 8074.89 ± 0.2% | 35.94 ± 1.5% | not timed | not timed | 9906.95 ± 0.9% | | 0.98 | 1.21 | 271.21 |
| imported/sherlock/name-alt4-casei | 4254 | 5373.36 ± 1.3% | not timed | not timed | 4469.09 ± 0.8% | 20.60 ± 2.2% | not timed | not timed | 5429.18 ± 2.6% | | 0.99 | 1.20 | 260.86 |
| imported/sherlock/name-alt5 | 4028 | 14852.37 ± 0.8% | not timed | not timed | 9690.02 ± 0.1% | 24.83 ± 0.8% | not timed | not timed | 14843.91 ± 0.5% | | 1.00 | 1.53 | 598.19 |
| imported/sherlock/name-alt5-casei | 4104 | 6905.95 ± 0.7% | not timed | not timed | 3001.03 ± 11.0% | 15.50 ± 0.7% | not timed | not timed | 6930.39 ± 1.2% | | 1.00 | 2.30 | 445.48 |
| imported/sherlock/no-match-uncommon | 0 | 67679.45 ± 0.7% | not timed | not timed | 57863.65 ± 0.1% | 57402.59 ± 0.8% | not timed | not timed | 67776.78 ± 0.4% | | 1.00 | 1.17 | 1.18 |
| imported/sherlock/no-match-common | 0 | 66202.14 ± 2.5% | not timed | not timed | 57858.25 ± 0.2% | 2144.44 ± 1.2% | not timed | not timed | 66255.27 ± 0.3% | | 1.00 | 1.14 | 30.87 |
| imported/sherlock/no-match-really-common | 0 | 51840.33 ± 0.4% | not timed | not timed | 49741.20 ± 14.8% | 2139.15 ± 12.9% | not timed | not timed | 51896.98 ± 0.4% | | 1.00 | 1.04 | 24.23 |
| imported/sherlock/the-lower | 21654 | 3291.40 ± 10.9% | not timed | not timed | 4568.63 ± 6.8% | 271.58 ± 23.2% | not timed | not timed | 3320.89 ± 0.8% | | 0.99 | 0.72 | 12.12 |
| imported/sherlock/the-upper | 2223 | 22108.45 ± 1.6% | not timed | not timed | 28867.93 ± 0.2% | 3003.09 ± 26.6% | not timed | not timed | 22315.34 ± 1.3% | | 0.99 | 0.77 | 7.36 |
| imported/sherlock/the-casei | 23961 | 2962.50 ± 9.3% | not timed | not timed | 1368.15 ± 1.3% | 40.50 ± 44.6% | not timed | not timed | 2997.67 ± 16.5% | | 0.99 | 2.17 | 73.15 |
| imported/sherlock/everything-greedy | 581881 | 291.51 ± 1.7% | not timed | not timed | 172.34 ± 0.9% | 30.69 ± 32.0% | not timed | not timed | 291.31 ± 0.2% | | 1.00 | 1.69 | 9.50 |
| imported/sherlock/everything-greedy-nl | 594933 | 510.08 ± 2.3% | not timed | not timed | 224.68 ± 0.8% | 34.54 ± 3.0% | not timed | not timed | 510.16 ± 3.2% | | 1.00 | 2.27 | 14.77 |
| imported/sherlock/letters | 447175 | 58.44 ± 7.1% | not timed | not timed | 34.06 ± 0.2% | 6.35 ± 18.2% | not timed | not timed | 62.98 ± 8.8% | | 0.93 | 1.72 | 9.20 |
| imported/sherlock/letters-upper | 14180 | 446.44 ± 4.7% | not timed | not timed | 370.31 ± 0.3% | 31.17 ± 11.4% | not timed | not timed | 446.40 ± 0.6% | | 1.00 | 1.21 | 14.32 |
| imported/sherlock/letters-lower | 432995 | 63.90 ± 1.4% | not timed | not timed | 34.80 ± 0.6% | 6.58 ± 45.2% | not timed | not timed | 64.02 ± 1.3% | | 1.00 | 1.84 | 9.71 |
| imported/sherlock/words | 447639 | 121.55 ± 18.4% | not timed | not timed | 83.96 ± 1.2% | 14.87 ± 11.6% | not timed | not timed | 120.00 ± 16.3% | | 1.01 | 1.45 | 8.17 |
| imported/sherlock/before-holmes | 4073 | 13517.82 ± 0.2% | not timed | not timed | 13367.51 ± 0.1% | 25.86 ± 0.4% | not timed | not timed | 13490.69 ± 0.3% | | 1.00 | 1.01 | 522.64 |
| imported/sherlock/before-after-holmes | 2593 | 12990.97 ± 0.3% | not timed | not timed | 14926.35 ± 0.3% | 25.85 ± 0.4% | not timed | not timed | 13075.85 ± 0.3% | | 0.99 | 0.87 | 502.53 |
| imported/sherlock/holmes-cochar-watson | 150 | 10011.18 ± 0.4% | not timed | not timed | 7709.55 ± 0.1% | 35.21 ± 2.2% | not timed | not timed | 10076.77 ± 0.5% | | 0.99 | 1.30 | 284.32 |
| imported/sherlock/holmes-coword-watson | 14309 | 1267.91 ± 2.5% | not timed | not timed | 1228.29 ± 6.8% | 7.54 ± 11.7% | not timed | not timed | 1268.67 ± 16.0% | | 1.00 | 1.03 | 168.21 |
| imported/sherlock/quotes | 14437 | 1534.66 ± 5.7% | not timed | not timed | 2273.91 ± 2.9% | 37.54 ± 0.5% | not timed | not timed | 1534.10 ± 2.6% | | 1.00 | 0.67 | 40.88 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 34849.32 ± 15.4% | not timed | not timed | 31371.50 ± 0.7% | 40.37 ± 0.2% | not timed | not timed | 35040.88 ± 0.5% | | 0.99 | 1.11 | 863.33 |
| imported/sherlock/word-ending-n | 35297 | 471.80 ± 0.8% | not timed | not timed | 404.89 ± 0.2% | 25.80 ± 1.3% | not timed | not timed | 471.36 ± 1.7% | | 1.00 | 1.17 | 18.29 |
| imported/sherlock/repeated-class-negation | 2130 | 16643.27 ± 0.3% | not timed | not timed | 16450.71 ± 0.9% | 12.39 ± 1.5% | not timed | not timed | 16702.63 ± 0.4% | | 1.00 | 1.01 | 1343.75 |
| imported/sherlock/ing-suffix | 20547 | 570.92 ± 3.2% | not timed | not timed | 512.74 ± 0.3% | 30.55 ± 19.6% | not timed | not timed | 565.44 ± 0.5% | | 1.01 | 1.11 | 18.69 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1709.88 ± 1.2% | not timed | not timed | 2910.06 ± 1.1% | 22.83 ± 1.0% | not timed | not timed | 1716.92 ± 1.2% | | 1.00 | 0.59 | 74.90 |
| opt/accelerate/whole-line | 239963 | 500.88 ± 0.5% | not timed | not timed | 415.09 ± 0.1% | 90.40 ± 17.1% | not timed | not timed | 501.82 ± 10.3% | | 1.00 | 1.21 | 5.54 |
| opt/accelerate/non-dna | 16745 | 449.00 ± 4.9% | not timed | not timed | 438.48 ± 0.2% | 29.32 ± 19.0% | not timed | not timed | 448.95 ± 5.2% | | 1.00 | 1.02 | 15.32 |
| opt/backtrack/words-english | 40536 | 126.90 ± 23.5% | not timed | not timed | 111.71 ± 42.2% | 22.68 ± 8.8% | not timed | not timed | 133.03 ± 2.8% | | 0.95 | 1.14 | 5.59 |
| opt/fixed-length/too-small-ascii | 0 | 1291.57 ± 0.5% | not timed | not timed | 708.53 ± 0.3% | 121.37 ± 1.5% | not timed | not timed | 1293.23 ± 1.1% | | 1.00 | 1.82 | 10.64 |
| opt/fixed-length/too-big-ascii | 0 | 11179.32 ± 2.2% | not timed | not timed | 6352.86 ± 9.5% | 150.83 ± 0.9% | not timed | not timed | 11195.79 ± 1.5% | | 1.00 | 1.76 | 74.12 |
| opt/fixed-length/go33484-1 | 0 | 2155261.27 ± 0.4% | not timed | not timed | 1220331.02 ± 1.0% | 89403.03 ± 1.3% | not timed | not timed | 2152366.80 ± 1.6% | | 1.00 | 1.77 | 24.11 |
| opt/fixed-length/go33484-2 | 0 | 2141496.65 ± 46.7% | not timed | not timed | 1208232.43 ± 1.2% | 29850.54 ± 1.2% | not timed | not timed | 2151452.04 ± 9.0% | | 1.00 | 1.77 | 71.74 |
| opt/fixed-length/go33484-3 | 0 | 215337.72 ± 0.7% | not timed | not timed | 122161.76 ± 31.8% | 892.40 ± 6.8% | not timed | not timed | 215233.66 ± 0.8% | | 1.00 | 1.76 | 241.30 |
| opt/literal-alt/one-pattern | 1 | 565.79 ± 2.0% | not timed | not timed | 568.58 ± 3.0% | 0.39 ± 1.6% | not timed | not timed | 606.94 ± 2.3% | | 0.93 | 1.00 | 1461.05 |
| opt/onepass/fn-predicate | 916 | 427.75 ± 0.7% | not timed | not timed | 396.65 ± 0.2% | 211.21 ± 12.9% | not timed | not timed | 429.49 ± 0.5% | | 1.00 | 1.08 | 2.03 |
| opt/onepass/first-three-words-english | 35128 | 173.27 ± 5.2% | not timed | not timed | 231.52 ± 1.1% | 84.50 ± 14.8% | not timed | not timed | 173.28 ± 2.1% | | 1.00 | 0.75 | 2.05 |
| opt/prefilter/literal-english | 1 | 68400.99 ± 0.3% | not timed | not timed | 46417.56 ± 1.7% | 26771.36 ± 0.4% | not timed | not timed | 68437.04 ± 0.4% | | 1.00 | 1.47 | 2.56 |
| opt/prefilter/literal-casei-english | 1 | 49112.82 ± 0.4% | not timed | not timed | 14297.19 ± 1.1% | 33.90 ± 1.0% | not timed | not timed | 49215.04 ± 1.0% | | 1.00 | 3.44 | 1448.71 |
| opt/prefilter/literal-russian | 1 | 68724.16 ± 0.5% | not timed | not timed | 46365.39 ± 1.6% | 1809.04 ± 0.2% | not timed | not timed | 68812.80 ± 0.8% | | 1.00 | 1.48 | 37.99 |
| opt/prefilter/literal-casei-russian | 1 | 26012.67 ± 0.3% | not timed | not timed | 11022.87 ± 0.2% | 37.32 ± 1.9% | not timed | not timed | 26030.87 ± 0.7% | | 1.00 | 2.36 | 697.03 |
| opt/prefilter/rust-functions | 948 | 14517.48 ± 1.6% | not timed | not timed | 12972.53 ± 0.4% | 1958.72 ± 15.0% | not timed | not timed | 14509.82 ± 1.3% | | 1.00 | 1.12 | 7.41 |
| opt/reverse-anchored/word-end | 1 | 35858310.43 ± 1.1% | not timed | not timed | 27244036.70 ± 0.3% | 56.58 ± 0.7% | not timed | not timed | 35919230.30 ± 0.8% | | 1.00 | 1.32 | 633748.46 |
| opt/reverse-inner/holmes | 2593 | 13005.51 ± 0.5% | not timed | not timed | 14967.10 ± 0.7% | 25.68 ± 0.2% | not timed | not timed | 13103.30 ± 0.2% | | 0.99 | 0.87 | 506.48 |
| opt/reverse-inner/email | 47 | 82691.84 ± 0.5% | not timed | not timed | 92317.08 ± 0.6% | 35.04 ± 0.6% | not timed | not timed | 82714.78 ± 0.6% | | 1.00 | 0.90 | 2359.77 |
| opt/reverse-inner/factored-prefix | 3542 | 599.51 ± 0.2% | not timed | not timed | 586.03 ± 0.1% | 13.29 ± 0.2% | not timed | not timed | 599.19 ± 1.6% | | 1.00 | 1.02 | 45.11 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23286.48 ± 0.2% | not timed | not timed | 603.67 ± 0.7% | 84.22 ± 0.9% | not timed | not timed | 23253.05 ± 0.1% | | 1.00 | 38.57 | 276.50 |
| opt/reverse-inner/no-quadratic-forward | 0 | 709.34 ± 2.2% | not timed | not timed | 279.71 ± 0.3% | 27.00 ± 1.4% | not timed | not timed | 709.57 ± 2.1% | | 1.00 | 2.54 | 26.28 |
| opt/reverse-suffix/holmes | 4073 | 13514.24 ± 0.4% | not timed | not timed | 13287.13 ± 10.2% | 25.61 ± 18.3% | not timed | not timed | 13531.78 ± 0.2% | | 1.00 | 1.02 | 527.68 |
| opt/reverse-suffix/no-quadratic | 0 | 23241.03 ± 19.0% | not timed | not timed | 603.90 ± 0.6% | 84.04 ± 0.7% | not timed | not timed | 23265.48 ± 0.1% | | 1.00 | 38.48 | 276.56 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 181.82 ± 16.9% | not timed | not timed | 179.61 ± 1.3% | 15.93 ± 15.4% | not timed | not timed | 180.70 ± 5.9% | | 1.01 | 1.01 | 11.41 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 182.10 ± 33.9% | not timed | not timed | 182.69 ± 0.5% | 16.19 ± 14.6% | not timed | not timed | 181.05 ± 4.9% | | 1.01 | 1.00 | 11.25 |
| reported/i1095-word-repetition/unicode-search | 512 | 145.33 ± 28.8% | not timed | not timed | 0.49 ± 0.7% | 119.60 ± 7.4% | not timed | not timed | 147.95 ± 31.0% | | 0.98 | 299.43 | 1.22 |
| reported/i1095-word-repetition/ascii-search | 256 | 302.56 ± 0.7% | not timed | not timed | 283.38 ± 0.3% | 108.84 ± 4.0% | not timed | not timed | 301.00 ± 0.7% | | 1.01 | 1.07 | 2.78 |
| reported/i13-subset-regex/original-ascii | 4094 | 11339.95 ± 0.5% | not timed | not timed | 3917.35 ± 2.9% | 12.19 ± 1.6% | not timed | not timed | 11334.55 ± 0.6% | | 1.00 | 2.89 | 930.09 |
| reported/i13-subset-regex/original-unicode | 4094 | 11329.94 ± 0.9% | not timed | not timed | 210.82 ± 2.2% | 12.20 ± 1.3% | not timed | not timed | 11340.65 ± 0.5% | | 1.00 | 53.74 | 928.98 |
| reported/i13-subset-regex/big-ascii | 1955 | 10712.86 ± 0.7% | not timed | not timed | 54.80 ± 1.9% | 10.54 ± 0.2% | not timed | not timed | 10671.57 ± 0.9% | | 1.00 | 195.51 | 1016.81 |
| reported/i13-subset-regex/big-unicode | 1955 | 10595.22 ± 1.4% | not timed | not timed | 9.82 ± 55.4% | 10.44 ± 1.6% | not timed | not timed | 10686.61 ± 1.7% | | 0.99 | 1078.98 | 1014.46 |
| reported/i13-subset-regex/huge-ascii | 55 | 9809.79 ± 13.9% | not timed | not timed | 9.00 ± 3.0% | 9.55 ± 1.5% | not timed | not timed | 9815.47 ± 2.4% | | 1.00 | 1090.48 | 1026.74 |
| reported/i13-subset-regex/huge-unicode | 55 | 9713.38 ± 2.6% | not timed | not timed | 8.97 ± 0.9% | 9.51 ± 2.2% | not timed | not timed | 9728.49 ± 3.3% | | 1.00 | 1083.08 | 1020.92 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.25 ± 2.0% | not timed | not timed | 8.97 ± 0.7% | 9.49 ± 1.4% | not timed | not timed | 7.32 ± 0.4% | | 0.99 | 0.81 | 0.76 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.04 ± 1.5% | not timed | not timed | 8.82 ± 0.6% | 9.53 ± 0.5% | not timed | not timed | 7.34 ± 0.4% | | 0.96 | 0.80 | 0.74 |
| reported/i787-keywords/ascii | 5674 | 552.23 ± 3.5% | not timed | not timed | 170.60 ± 1.9% | 7.22 ± 2.3% | not timed | not timed | 551.67 ± 5.0% | | 1.00 | 3.24 | 76.48 |
| reported/i787-keywords/opt-ascii | 5674 | 555.65 ± 0.8% | not timed | not timed | 273.78 ± 0.7% | 11.68 ± 0.4% | not timed | not timed | 555.60 ± 1.3% | | 1.00 | 2.03 | 47.55 |
| slow/quadratic-regex-1x | 100 | 7.94 ± 0.6% | not timed | not timed | 6.01 ± 0.2% | 0.05 ± 1.0% | not timed | not timed | 7.94 ± 0.4% | | 1.00 | 1.32 | 152.80 |
| slow/quadratic-regex-2x | 199 | 3.64 ± 0.1% | not timed | not timed | 3.04 ± 0.1% | 0.01 ± 0.7% | not timed | not timed | 3.55 ± 0.9% | | 1.03 | 1.20 | 271.40 |
| slow/quadratic-haystack-1x | 100 | 27.95 ± 7.0% | not timed | not timed | 12.18 ± 0.5% | 1.04 ± 14.7% | not timed | not timed | 28.06 ± 2.0% | | 1.00 | 2.30 | 26.98 |
| slow/quadratic-haystack-2x | 200 | 24.94 ± 27.8% | not timed | not timed | 6.12 ± 0.7% | 0.57 ± 12.9% | not timed | not timed | 25.30 ± 0.6% | | 0.99 | 4.07 | 43.87 |
| unicode/codepoints/any-one | 1112064 | 321.38 ± 0.5% | not timed | not timed | 242.01 ± 0.2% | 21.27 ± 9.4% | not timed | not timed | 323.56 ± 0.3% | | 0.99 | 1.33 | 15.11 |
| unicode/codepoints/any-all | 4382592 | 285.98 ± 3.6% | not timed | not timed | 259.27 ± 1.9% | 125.21 ± 0.4% | not timed | not timed | 285.97 ± 0.5% | | 1.00 | 1.10 | 2.28 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.92 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 609.02 ± 1.9% | not timed | not timed | 603.50 ± 0.2% | 153.51 ± 1.8% | not timed | not timed | 608.88 ± 0.5% | | 1.00 | 1.01 | 3.97 |
| unicode/overlapping-words/ascii | 6156 | 40.62 ± 7.7% | not timed | not timed | 43.32 ± 2.1% | 4.46 ± 4.7% | not timed | not timed | 40.75 ± 2.5% | | 1.00 | 0.94 | 9.12 |
| unicode/overlapping-words/english | 6156 | 14.69 ± 0.5% | not timed | not timed | 3.50 ± 0.5% | 2.89 ± 2.0% | not timed | not timed | 12.95 ± 1.0% | | 1.13 | 4.19 | 5.08 |
| unicode/overlapping-words/russian | 5710 | 7.10 ± 6.9% | not timed | not timed | 3.03 ± 0.9% | 7.30 ± 11.6% | not timed | not timed | 6.21 ± 0.4% | | 1.14 | 2.34 | 0.97 |
| unicode/word/boundary-any-english | 450561 | 132.89 ± 4.8% | not timed | not timed | 85.49 ± 0.5% | 11.91 ± 17.7% | not timed | not timed | 132.75 ± 8.9% | | 1.00 | 1.55 | 11.16 |
| unicode/word/boundary-long-english | 3466 | 612.67 ± 0.5% | not timed | not timed | 593.98 ± 0.4% | 35.41 ± 0.7% | not timed | not timed | 612.55 ± 0.2% | | 1.00 | 1.03 | 17.30 |
| unicode/word/around-holmes-english | 27 | 63013.87 ± 0.7% | not timed | not timed | 45117.76 ± 0.4% | 23.75 ± 0.6% | not timed | not timed | 62890.49 ± 0.9% | | 1.00 | 1.40 | 2652.84 |
| wild/bibleref/long | 874 | 572.10 ± 0.8% | not timed | not timed | 574.29 ± 0.4% | 7.98 ± 0.4% | not timed | not timed | 572.68 ± 0.7% | | 1.00 | 1.00 | 71.72 |
| wild/bibleref/short | 30 | 25.32 ± 7.2% | not timed | not timed | 31.93 ± 3.5% | 13.91 ± 14.6% | not timed | not timed | 25.31 ± 2.5% | | 1.00 | 0.79 | 1.82 |
| wild/bibleref/line | 874 | 499.51 ± 2.0% | not timed | not timed | 272.53 ± 0.4% | 10.03 ± 8.9% | not timed | not timed | 498.23 ± 0.5% | | 1.00 | 1.83 | 49.81 |
| wild/caddy/caddy | 6 | 445.06 ± 8.7% | not timed | not timed | 292.65 ± 7.6% | 75.48 ± 16.1% | not timed | not timed | 449.79 ± 17.2% | | 0.99 | 1.52 | 5.90 |
| wild/dot-star-capture/rust-src-tools | 6 | 1455.73 ± 2.0% | not timed | not timed | 401.84 ± 1.3% | 15.75 ± 0.3% | not timed | not timed | 1455.70 ± 0.5% | | 1.00 | 3.62 | 92.43 |
| wild/ruff/noqa | 84 | 499.90 ± 0.3% | not timed | not timed | 504.33 ± 13.3% | 21.20 ± 2.3% | not timed | not timed | 505.39 ± 14.5% | | 0.99 | 0.99 | 23.58 |
| wild/ruff/unnecessary-coding-comment | 16 | 1085.28 ± 0.4% | not timed | not timed | 723.22 ± 0.9% | 138.43 ± 12.8% | not timed | not timed | 1085.99 ± 4.6% | | 1.00 | 1.50 | 7.84 |
| wild/ruff/string-quote-prefix | 2972 | 1553.95 ± 0.9% | not timed | not timed | 484.00 ± 6.8% | 323.61 ± 29.7% | not timed | not timed | 1553.66 ± 0.6% | | 1.00 | 3.21 | 4.80 |
| wild/ruff/space-around-operator | 1224378 | 234.20 ± 2.1% | not timed | not timed | 227.58 ± 12.7% | 19.10 ± 2.3% | not timed | not timed | 232.09 ± 1.8% | | 1.01 | 1.03 | 12.26 |
| wild/ruff/shebang | 282 | 1107.97 ± 1.1% | not timed | not timed | 393.75 ± 0.6% | 110.38 ± 13.7% | not timed | not timed | 1106.62 ± 1.8% | | 1.00 | 2.81 | 10.04 |
| wild/rustsec-cargo-audit/original-unix | 471 | 23346.45 ± 2.1% | not timed | not timed | 23896.64 ± 0.2% | 8906.64 ± 1.9% | not timed | not timed | 23372.70 ± 0.4% | | 1.00 | 0.98 | 2.62 |
| wild/rustsec-cargo-audit/original-windows | 462 | 21624.73 ± 1.6% | not timed | not timed | 22264.36 ± 0.6% | 8393.92 ± 2.1% | not timed | not timed | 21747.75 ± 1.0% | | 0.99 | 0.97 | 2.58 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 22627.60 ± 2.5% | not timed | not timed | 23305.35 ± 0.3% | 8626.86 ± 27.8% | not timed | not timed | 22676.70 ± 0.7% | | 1.00 | 0.97 | 2.62 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18775.00 ± 13.4% | not timed | not timed | 23308.86 ± 1.9% | 7878.35 ± 24.3% | not timed | not timed | 18309.63 ± 4.5% | | 1.03 | 0.81 | 2.38 |
| wild/url/search | 234965 | 425.23 ± 1.9% | not timed | not timed | 59.47 ± 3.3% | 2.45 ± 3.3% | not timed | not timed | 425.57 ± 0.7% | | 1.00 | 7.15 | 173.47 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 55.2% | not timed | not timed | 0.01 ± 1.7% | 0.01 ± 18.3% | not timed | not timed | 0.03 ± 51.0% | | 0.97 | 2.41 | 4.09 |
| dictionary/compile/english-15 | 1 | 0.34 ± 1.4% | not timed | not timed | 0.09 ± 2.6% | 0.12 ± 23.1% | not timed | not timed | 0.34 ± 2.2% | | 1.00 | 3.83 | 2.90 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.25 ± 10.7% | not timed | not timed | 0.02 ± 22.7% | 37.59 ± 6.1% | not timed | not timed | 0.25 ± 4.0% | | 0.97 | 11.05 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 43.45 ± 8.9% | not timed | not timed | 16.96 ± 3.7% | 63.23 ± 15.9% | not timed | not timed | 43.71 ± 12.7% | | 0.99 | 2.56 | 0.69 |
| reported/i787-keywords/compile | 1 | 39.14 ± 3.9% | not timed | not timed | 2.40 ± 0.5% | 19.32 ± 26.6% | not timed | not timed | 39.04 ± 4.1% | | 1.00 | 16.33 | 2.03 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 352.43 ± 9.2% | not timed | not timed | 149.77 ± 21.6% | 539.98 ± 19.5% | not timed | not timed | 354.96 ± 16.6% | | 0.99 | 2.35 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.52 ± 3.6% | not timed | not timed | 5.60 ± 0.8% | 48.19 ± 2.1% | not timed | not timed | 51.67 ± 3.7% | | 0.98 | 9.03 | 1.05 |
| unicode/compile/one-letter | 53 | 6.91 ± 14.4% | not timed | not timed | 5.75 ± 13.8% | 63.59 ± 6.3% | not timed | not timed | 6.94 ± 13.9% | | 1.00 | 1.20 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.13 ± 17.5% | not timed | not timed | 0.12 ± 3.3% | 64.55 ± 7.5% | not timed | not timed | 1.12 ± 15.9% | | 1.01 | 9.09 | 0.0175 |
| unicode/compile/fifty-letters-ascii | 1 | 197.16 ± 7.8% | not timed | not timed | 67.99 ± 0.3% | 208.79 ± 14.0% | not timed | not timed | 196.65 ± 24.3% | | 1.00 | 2.90 | 0.94 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 413.78 ± 4.4% | not timed | not timed | 51.48 ± 0.5% | 735.10 ± 15.8% | not timed | not timed | 426.62 ± 3.2% | | 0.97 | 8.04 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 645.56 ± 16.1% | not timed | not timed | 166.88 ± 0.3% | 708.40 ± 14.7% | not timed | not timed | 669.92 ± 4.5% | | 0.96 | 3.87 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 339.25 ± 17.9% | not timed | not timed | 56.29 ± 1.8% | 1303.93 ± 16.3% | not timed | not timed | 346.31 ± 1.5% | | 0.98 | 6.03 | 0.26 |
| wild/bibleref/compile | 3 | 6.05 ± 27.9% | not timed | not timed | 2.46 ± 1.8% | 33.78 ± 21.8% | not timed | not timed | 6.01 ± 10.7% | | 1.01 | 2.46 | 0.18 |
| wild/url/compile | 1 | 0.65 ± 18.0% | not timed | not timed | 0.20 ± 2.6% | 0.46 ± 19.1% | not timed | not timed | 0.64 ± 0.7% | | 1.01 | 3.22 | 1.42 |

