# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1018-aws |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/48990963291 |
| Date | 2026-12-12 |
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
| literal: a word | 217 | 35501.45 ± 1.5% | 11850.02 ± 0.3% | 38.49 ± 1.4% | 31931.77 ± 0.9% | 12495.74 ± 3.2% | 14.81 ± 0.1% | 113.70 ± 3.1% | 35537.36 ± 0.1% | 3.00 | 1.00 | 1.11 | 2.84 |
| literal: a word that is not there | 0 | 41471.92 ± 0.1% | 10525.31 ± 1.1% | 38.90 ± 0.8% | 35358.60 ± 0.5% | 39298.94 ± 0.2% | 14.40 ± 0.3% | 109.81 ± 1.5% | 41476.55 ± 0.2% | 3.94 | 1.00 | 1.17 | 1.06 |
| literal: one of four words | 661 | 13545.96 ± 22.3% | 1788.74 ± 38.8% | 21.62 ± 86.7% | 9660.41 ± 33.2% | 29.21 ± 89.7% | 4.31 ± 8.8% | 8.63 ± 1.7% | 13563.37 ± 3.3% | 7.57 | 1.00 | 1.40 | 463.67 |
| literal: a word in any case | 217 | 30074.85 ± 0.2% | 1914.24 ± 0.4% | 28.05 ± 2.0% | 10017.75 ± 0.3% | 58.32 ± 1.1% | refused | differs | 30099.39 ± 0.4% | 15.71 | 1.00 | 3.00 | 515.67 |
| literal: an href attribute | 33 | 28107.50 ± 0.1% | 647.39 ± 1.8% | 34.42 ± 1.5% | 28621.41 ± 0.5% | 2601.19 ± 6.4% | 10.60 ± 0.6% | 101.81 ± 0.8% | 28041.30 ± 0.2% | 43.42 | 1.00 | 0.98 | 10.81 |
| literal: a word, second text | 123 | 36342.89 ± 0.3% | 4780.61 ± 0.5% | 37.80 ± 1.6% | 31902.70 ± 0.3% | 9071.97 ± 5.0% | 19.31 ± 0.2% | 98.86 ± 0.7% | 36338.56 ± 0.5% | 7.60 | 1.00 | 1.14 | 4.01 |
| class: two capitalized words | 1331 | 1096.77 ± 2.3% | 644.55 ± 0.2% | 36.43 ± 3.5% | 612.14 ± 0.9% | 49.10 ± 0.9% | 12.62 ± 0.1% | 82.83 ± 2.4% | 1097.59 ± 0.5% | 1.70 | 1.00 | 1.79 | 22.34 |
| class: a word that ends in ing | 3399 | 610.42 ± 1.0% | 609.18 ± 0.8% | 23.95 ± 2.4% | 574.45 ± 1.4% | 35.25 ± 3.7% | 7.09 ± 0.7% | 22.86 ± 1.7% | 612.12 ± 0.6% | 1.00 | 1.00 | 1.06 | 17.32 |
| class: a word in capitals | 2332 | 1573.84 ± 1.1% | 649.43 ± 0.9% | 37.82 ± 1.1% | 599.86 ± 1.1% | 52.63 ± 2.5% | 15.10 ± 0.8% | 101.56 ± 1.2% | 1582.69 ± 0.6% | 2.42 | 0.99 | 2.62 | 29.90 |
| class: a number | 8288 | 3156.04 ± 1.6% | 896.99 ± 0.4% | 36.09 ± 2.2% | 2130.62 ± 1.0% | 50.01 ± 14.9% | 0.42 ± 0.3% | 74.53 ± 0.2% | 3146.53 ± 1.4% | 3.52 | 1.00 | 1.48 | 63.11 |
| class: two capitalized words, second text | 5359 | 547.74 ± 0.2% | 554.11 ± 0.2% | 32.59 ± 1.4% | 507.06 ± 0.3% | 42.75 ± 5.9% | 16.51 ± 0.2% | 75.60 ± 0.2% | 547.43 ± 0.3% | 0.99 | 1.00 | 1.08 | 12.81 |
| other: a word between two words | 6104 | 876.00 ± 3.1% | 636.15 ± 0.8% | 32.38 ± 0.6% | 878.60 ± 0.3% | 136.96 ± 3.4% | 9.63 ± 0.2% | 88.25 ± 0.9% | 878.35 ± 0.5% | 1.38 | 1.00 | 1.00 | 6.40 |
| other: a number before a unit, second text | 1481 | 9676.64 ± 0.8% | 1215.82 ± 2.1% | 36.15 ± 1.9% | 9551.30 ± 7.1% | 49.37 ± 3.0% | 17.16 ± 0.3% | 80.34 ± 0.5% | 9635.36 ± 2.2% | 7.96 | 1.00 | 1.01 | 195.99 |
| other: a heading's start tag | 110 | 20980.04 ± 4.8% | 788.27 ± 0.5% | 37.85 ± 0.1% | 2712.22 ± 0.3% | 1915.74 ± 7.8% | 13.17 ± 0.3% | 118.21 ± 1.1% | 20992.67 ± 4.9% | 26.62 | 1.00 | 7.74 | 10.95 |
| other: a whole word | 217 | 27614.05 ± 0.1% | 641.23 ± 0.3% | 36.38 ± 0.4% | 26243.89 ± 4.9% | 60.38 ± 0.8% | 12.52 ± 1.6% | 67.61 ± 0.4% | 27626.08 ± 3.9% | 43.06 | 1.00 | 1.05 | 457.33 |
| other: a line's first word, second text | 3716 | 2683.64 ± 0.6% | 631.16 ± 0.2% | 38.79 ± 4.1% | 2468.17 ± 1.0% | 82.22 ± 2.7% | refused | refused | 2683.37 ± 3.7% | 4.25 | 1.00 | 1.09 | 32.64 |
| other: fourteen octets before an x | 87 | 32752.17 ± 1.8% | 300.02 ± 4.9% | 9.67 ± 3.6% | 4162.00 ± 0.4% | 11.60 ± 1.9% | differs | 19.26 ± 0.3% | 32797.87 ± 0.4% | 109.17 | 1.00 | 7.87 | 2822.26 |
| other: a Greek word | 21815 | 628.26 ± 1.2% | 482.92 ± 0.3% | 48.40 ± 6.2% | 312.87 ± 0.5% | 61.85 ± 11.2% | differs | refused | 629.42 ± 1.1% | 1.30 | 1.00 | 2.01 | 10.16 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.33 ± 0.6% | 32.24 ± 1.5% | 1.24 ± 2.6% | 21.55 ± 0.2% | 2.71 ± 3.4% | differs | 4.80 ± 0.5% | 32.21 ± 0.6% | 1.00 | 1.00 | 1.50 | 11.91 |
| a UUID | 32895 | 30.38 ± 0.4% | 30.39 ± 0.2% | 0.96 ± 0.4% | 16.49 ± 0.1% | 3.25 ± 1.0% | 0.70 ± 1.9% | 3.85 ± 0.5% | 30.40 ± 0.2% | 1.00 | 1.00 | 1.84 | 9.34 |
| an IPv4 address | 33176 | 40.10 ± 0.5% | 40.10 ± 0.3% | 2.65 ± 0.6% | 31.41 ± 0.3% | 8.12 ± 0.5% | differs | 4.75 ± 0.4% | 40.10 ± 0.4% | 1.00 | 1.00 | 1.28 | 4.94 |
| a date and time | 32954 | 40.54 ± 0.3% | 40.50 ± 3.0% | 1.98 ± 0.7% | 23.92 ± 0.0% | 10.20 ± 0.6% | 1.28 ± 0.2% | 8.52 ± 0.2% | 40.46 ± 0.8% | 1.00 | 1.00 | 1.69 | 3.97 |
| a field path | 32606 | 34.48 ± 0.3% | 34.54 ± 0.7% | 1.41 ± 2.1% | 24.82 ± 0.6% | 3.71 ± 0.6% | differs | 3.13 ± 0.1% | 34.53 ± 0.2% | 1.00 | 1.00 | 1.39 | 9.29 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.68 ± 1.2% | 12.79 ± 2.2% | 12.77 ± 1.0% | 14.45 ± 0.5% | 6.76 ± 1.4% | 1.00 ± 0.6% | none | 12.78 ± 1.4% | 0.99 | 0.99 | 0.88 | 1.88 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 294.14 ± 0.5% | 294.54 ± 0.3% | 345.04 ± 0.3% | 114.12 ± 1.0% | 261.31 ± 6.8% | 695.78 ± 1.4% | 3587.37 ± 2.8% | 294.14 ± 1.1% | 1.00 | 1.00 | 2.58 | 1.13 |
| a UUID | 62 | 186.05 ± 4.4% | 186.62 ± 0.4% | 207.02 ± 0.4% | 59.76 ± 1.0% | 116.29 ± 11.6% | 254.72 ± 1.6% | 4501.15 ± 1.2% | 186.39 ± 0.3% | 1.00 | 1.00 | 3.11 | 1.60 |
| an IPv4 address | 29 | 555.35 ± 0.4% | 556.54 ± 1.6% | 772.03 ± 0.4% | 100.33 ± 0.5% | 157.22 ± 2.1% | 439.87 ± 1.6% | 8708.78 ± 0.9% | 555.65 ± 0.2% | 1.00 | 1.00 | 5.54 | 3.53 |
| a date and time | 56 | 415.25 ± 0.6% | 414.72 ± 0.7% | 525.59 ± 0.6% | 96.54 ± 0.4% | 167.05 ± 4.3% | 457.48 ± 4.1% | 4842.84 ± 5.5% | 415.70 ± 0.2% | 1.00 | 1.00 | 4.30 | 2.49 |
| a field path | 39 | 293.11 ± 0.3% | 294.05 ± 0.3% | 343.82 ± 0.6% | 104.61 ± 1.5% | 245.91 ± 12.9% | 718.41 ± 1.6% | 4643.07 ± 0.8% | 293.62 ± 7.5% | 1.00 | 1.00 | 2.80 | 1.19 |
| literal: a word | 7 | 855.48 ± 0.2% | 921.75 ± 6.4% | 1628.27 ± 0.5% | 729.25 ± 5.3% | 819.46 ± 1.5% | 1484.20 ± 1.0% | 32972.55 ± 3.2% | 855.75 ± 5.4% | 0.93 | 1.00 | 1.17 | 1.04 |
| literal: a word that is not there | 8 | 818.31 ± 0.2% | 887.80 ± 0.4% | 1526.27 ± 0.4% | 670.14 ± 0.3% | 777.76 ± 2.9% | 1370.81 ± 0.8% | 31505.20 ± 1.4% | 819.35 ± 0.6% | 0.92 | 1.00 | 1.22 | 1.05 |
| literal: one of four words | 26 | 322.15 ± 7.7% | 520.53 ± 0.4% | 692.65 ± 4.2% | 51.78 ± 0.3% | 303.90 ± 2.9% | 513.88 ± 0.6% | 14983.07 ± 3.4% | 322.16 ± 0.7% | 0.62 | 1.00 | 6.22 | 1.06 |
| literal: a word in any case | 11 | 585.15 ± 6.8% | 623.50 ± 2.6% | 898.65 ± 0.1% | 17.75 ± 0.8% | 857.80 ± 2.2% | refused | 25035.27 ± 0.4% | 585.29 ± 0.4% | 0.94 | 1.00 | 32.96 | 0.68 |
| literal: an href attribute | 12 | 438.01 ± 5.0% | 452.40 ± 0.6% | 593.20 ± 0.8% | 50.38 ± 0.9% | 621.18 ± 1.7% | 1185.87 ± 0.4% | 23792.20 ± 2.0% | 438.37 ± 0.4% | 0.97 | 1.00 | 8.69 | 0.71 |
| literal: a word, second text | 10 | 754.83 ± 0.2% | 832.05 ± 0.3% | 1365.03 ± 0.4% | 603.17 ± 1.2% | 679.73 ± 17.5% | 1197.77 ± 1.0% | 28120.78 ± 2.1% | 755.91 ± 0.2% | 0.91 | 1.00 | 1.25 | 1.11 |
| class: two capitalized words | 23 | 616.72 ± 0.5% | 667.57 ± 0.2% | 986.69 ± 0.3% | 134.44 ± 0.2% | 634.29 ± 1.4% | 1131.60 ± 1.1% | 7155.57 ± 2.6% | 617.34 ± 0.3% | 0.92 | 1.00 | 4.59 | 0.97 |
| class: a word that ends in ing | 9 | 743.25 ± 4.5% | 846.57 ± 0.6% | 1499.97 ± 4.3% | 172.95 ± 0.6% | 939.57 ± 10.5% | 1708.16 ± 0.7% | 19268.47 ± 1.6% | 744.59 ± 0.2% | 0.88 | 1.00 | 4.30 | 0.79 |
| class: a word in capitals | 16 | 687.65 ± 0.8% | 746.18 ± 4.1% | 1235.89 ± 0.1% | 180.73 ± 2.4% | 942.70 ± 0.7% | 1586.70 ± 4.5% | 9233.53 ± 1.2% | 686.16 ± 0.9% | 0.92 | 1.00 | 3.80 | 0.73 |
| class: a number | 6 | 834.24 ± 0.2% | 919.71 ± 0.3% | 1745.86 ± 0.3% | 44.02 ± 2.9% | 1736.32 ± 4.0% | 2993.09 ± 2.0% | 28145.15 ± 2.3% | 834.21 ± 0.2% | 0.91 | 1.00 | 18.95 | 0.48 |
| class: two capitalized words, second text | 23 | 617.22 ± 0.4% | 664.75 ± 3.5% | 986.17 ± 3.9% | 135.30 ± 1.2% | 637.53 ± 0.4% | 1116.90 ± 1.1% | 7169.31 ± 2.1% | 616.38 ± 0.3% | 0.93 | 1.00 | 4.56 | 0.97 |
| other: a word between two words | 13 | 720.37 ± 0.2% | 751.31 ± 0.3% | 1194.19 ± 0.4% | 185.05 ± 1.4% | 632.66 ± 2.7% | 1231.80 ± 5.8% | 16519.68 ± 0.8% | 721.01 ± 0.2% | 0.96 | 1.00 | 3.89 | 1.14 |
| other: a number before a unit, second text | 15 | 528.45 ± 0.2% | 587.33 ± 0.2% | 854.01 ± 0.4% | 41.63 ± 0.1% | 794.68 ± 1.0% | 1397.65 ± 3.9% | 16847.58 ± 1.1% | 529.22 ± 0.2% | 0.90 | 1.00 | 12.70 | 0.66 |
| other: a heading's start tag | 13 | 455.11 ± 0.4% | 463.29 ± 4.0% | 612.53 ± 1.2% | 48.53 ± 0.6% | 774.06 ± 0.7% | 1350.12 ± 0.6% | 20803.30 ± 2.2% | 454.92 ± 1.9% | 0.98 | 1.00 | 9.38 | 0.59 |
| other: a whole word | 11 | 748.42 ± 4.8% | 801.22 ± 0.7% | 1322.95 ± 0.5% | 159.85 ± 0.5% | 721.03 ± 8.9% | 1253.91 ± 1.9% | 27982.52 ± 1.9% | 748.89 ± 0.3% | 0.93 | 1.00 | 4.68 | 1.04 |
| other: a line's first word, second text | 17 | 699.45 ± 0.4% | 747.73 ± 5.2% | 1226.75 ± 1.3% | 171.09 ± 3.2% | 880.50 ± 3.5% | refused | refused | 699.86 ± 0.4% | 0.94 | 1.00 | 4.09 | 0.79 |
| other: fourteen octets before an x | 16 | 111.63 ± 0.2% | 167.24 ± 8.9% | 189.71 ± 0.6% | 18.67 ± 5.8% | 557.07 ± 8.9% | 604.06 ± 0.6% | 15395.08 ± 2.0% | 112.13 ± 0.7% | 0.67 | 1.00 | 5.98 | 0.20 |
| other: a Greek word | 8 | 577.92 ± 0.8% | 797.17 ± 5.9% | 1415.05 ± 0.4% | 61.48 ± 0.3% | 1728.40 ± 0.7% | 2873.73 ± 0.9% | refused | 578.43 ± 0.3% | 0.72 | 1.00 | 9.40 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 39100.16 ± 6.7% | not timed | not timed | 28784.70 ± 0.5% | 2687.23 ± 29.7% | not timed | not timed | 39181.19 ± 0.3% | | 1.00 | 1.36 | 14.55 |
| 01-literal/sherlock-casei-en | 522 | 30773.62 ± 1.2% | not timed | not timed | 8512.44 ± 0.5% | 40.18 ± 0.3% | not timed | not timed | 31019.26 ± 1.4% | | 0.99 | 3.62 | 765.98 |
| 01-literal/sherlock-ru | 724 | 36128.13 ± 0.6% | not timed | not timed | 28309.88 ± 0.3% | 1544.65 ± 3.6% | not timed | not timed | 36222.78 ± 0.8% | | 1.00 | 1.28 | 23.39 |
| 01-literal/sherlock-casei-ru | 746 | 11437.96 ± 1.1% | not timed | not timed | 6420.45 ± 1.1% | 42.88 ± 0.2% | not timed | not timed | 11478.12 ± 0.9% | | 1.00 | 1.78 | 266.73 |
| 01-literal/sherlock-zh | 30 | 40659.45 ± 0.1% | not timed | not timed | 35286.96 ± 0.2% | 1603.92 ± 0.7% | not timed | not timed | 40699.54 ± 0.2% | | 1.00 | 1.15 | 25.35 |
| 02-literal-alternate/sherlock-en | 714 | 12526.07 ± 0.6% | not timed | not timed | 9465.72 ± 0.1% | 22.52 ± 3.8% | not timed | not timed | 12532.99 ± 0.6% | | 1.00 | 1.32 | 556.23 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2278.50 ± 1.6% | not timed | not timed | 2320.06 ± 0.4% | 13.81 ± 0.3% | not timed | not timed | 2280.05 ± 2.7% | | 1.00 | 0.98 | 164.96 |
| 02-literal-alternate/sherlock-ru | 899 | 9640.27 ± 1.5% | not timed | not timed | 5104.53 ± 0.1% | 28.99 ± 9.3% | not timed | not timed | 9671.61 ± 1.0% | | 1.00 | 1.89 | 332.51 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2350.48 ± 1.0% | not timed | not timed | 1254.11 ± 0.2% | 11.90 ± 0.2% | not timed | not timed | 2352.77 ± 2.9% | | 1.00 | 1.87 | 197.57 |
| 02-literal-alternate/sherlock-zh | 207 | 17122.81 ± 0.1% | not timed | not timed | 10794.14 ± 0.1% | 40.53 ± 0.7% | not timed | not timed | 17130.56 ± 4.3% | | 1.00 | 1.59 | 422.44 |
| 03-date/ascii | 111817 | 150.83 ± 1.1% | not timed | not timed | 110.34 ± 0.3% | 0.27 ± 7.6% | not timed | not timed | 151.38 ± 1.9% | | 1.00 | 1.37 | 556.13 |
| 04-ruff-noqa/real | 84 | 572.86 ± 0.3% | not timed | not timed | 569.31 ± 0.3% | 25.76 ± 1.7% | not timed | not timed | 573.30 ± 0.2% | | 1.00 | 1.01 | 22.24 |
| 04-ruff-noqa/tweaked | 44 | 981.68 ± 1.9% | not timed | not timed | 568.90 ± 0.1% | 384.15 ± 1.5% | not timed | not timed | 974.14 ± 5.2% | | 1.01 | 1.73 | 2.56 |
| 05-lexer-veryl/single | 124800 | 5.05 ± 4.5% | not timed | not timed | 5.59 ± 0.2% | 0.26 ± 8.3% | not timed | not timed | 5.15 ± 0.7% | | 0.98 | 0.90 | 19.17 |
| 06-cloud-flare-redos/original | 107 | 524.77 ± 0.4% | not timed | not timed | 262.22 ± 0.3% | 32.15 ± 0.3% | not timed | not timed | 527.68 ± 0.1% | | 0.99 | 2.00 | 16.32 |
| 06-cloud-flare-redos/simplified-short | 102 | 455.81 ± 0.3% | not timed | not timed | 267.84 ± 0.5% | 34.99 ± 0.5% | not timed | not timed | 456.29 ± 0.2% | | 1.00 | 1.70 | 13.03 |
| 06-cloud-flare-redos/simplified-long | 10000 | 614.68 ± 0.3% | not timed | not timed | 280.34 ± 0.1% | 38.26 ± 0.9% | not timed | not timed | 614.80 ± 0.1% | | 1.00 | 2.19 | 16.07 |
| 07-unicode-character-data/parse-line | 558784 | 270.88 ± 2.6% | not timed | not timed | 206.86 ± 0.6% | 53.90 ± 3.9% | not timed | not timed | 267.58 ± 1.4% | | 1.01 | 1.31 | 5.03 |
| 08-words/all-english | 56691 | 137.50 ± 1.3% | not timed | not timed | 93.32 ± 0.6% | 14.20 ± 8.9% | not timed | not timed | 137.71 ± 1.1% | | 1.00 | 1.47 | 9.69 |
| 08-words/long-english | 839 | 656.06 ± 0.3% | not timed | not timed | 624.22 ± 1.0% | 38.04 ± 7.2% | not timed | not timed | 656.86 ± 0.2% | | 1.00 | 1.05 | 17.25 |
| 09-aws-keys/full | 0 | 1176.35 ± 0.9% | not timed | not timed | 566.36 ± 7.7% | 81.36 ± 5.6% | not timed | not timed | 1172.56 ± 0.5% | | 1.00 | 2.08 | 14.46 |
| 09-aws-keys/quick | 0 | 1222.69 ± 6.2% | not timed | not timed | 906.09 ± 1.0% | 435.73 ± 2.9% | not timed | not timed | 1235.56 ± 6.4% | | 0.99 | 1.35 | 2.81 |
| 10-bounded-repeat/letters-en | 1833 | 637.72 ± 1.8% | not timed | not timed | 552.22 ± 0.6% | 24.31 ± 0.9% | not timed | not timed | 640.25 ± 1.2% | | 1.00 | 1.15 | 26.24 |
| 10-bounded-repeat/letters-ru | 3475 | 536.97 ± 1.5% | not timed | not timed | 495.62 ± 0.4% | 25.80 ± 20.4% | not timed | not timed | 538.99 ± 1.3% | | 1.00 | 1.08 | 20.81 |
| 10-bounded-repeat/context | 53 | 120.79 ± 3.7% | not timed | not timed | 74.29 ± 4.7% | 24.36 ± 0.1% | not timed | not timed | 119.95 ± 2.3% | | 1.01 | 1.63 | 4.96 |
| 10-bounded-repeat/capitals | 11 | 673.45 ± 8.0% | not timed | not timed | 641.68 ± 0.8% | 44.64 ± 2.6% | not timed | not timed | 672.95 ± 7.9% | | 1.00 | 1.05 | 15.09 |
| 11-unstructured-to-json/extract | 600 | 86.09 ± 0.8% | not timed | not timed | 79.59 ± 0.2% | 62.76 ± 1.0% | not timed | not timed | 86.53 ± 0.4% | | 0.99 | 1.08 | 1.37 |
| 12-dictionary/single | 1 | 571.45 ± 1.4% | not timed | not timed | 549.94 ± 0.1% | 0.52 ± 0.8% | not timed | not timed | 575.32 ± 1.4% | | 0.99 | 1.04 | 1103.13 |
| 14-quadratic/1x | 100 | 30.59 ± 9.3% | not timed | not timed | 13.55 ± 0.2% | 1.25 ± 1.2% | not timed | not timed | 30.62 ± 1.3% | | 1.00 | 2.26 | 24.55 |
| 14-quadratic/2x | 200 | 27.76 ± 5.5% | not timed | not timed | 6.62 ± 0.2% | 0.70 ± 6.6% | not timed | not timed | 27.52 ± 4.7% | | 1.01 | 4.19 | 39.92 |
| 14-quadratic/10x | 1000 | 14.57 ± 0.3% | not timed | not timed | 1.30 ± 0.1% | 0.15 ± 0.8% | not timed | not timed | 14.59 ± 0.4% | | 1.00 | 11.24 | 99.67 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.41 ± 1.2% | not timed | not timed | 0.45 ± 0.5% | 0.66 ± 2.1% | not timed | not timed | 1.41 ± 0.4% | | 1.00 | 3.11 | 2.14 |
| 04-ruff-noqa/compile-real | 1 | 147.12 ± 1.5% | not timed | not timed | 16.00 ± 0.8% | 176.62 ± 1.5% | not timed | not timed | 148.00 ± 0.9% | | 0.99 | 9.20 | 0.83 |
| 05-lexer-veryl/compile-single | 1 | 18.72 ± 0.8% | not timed | not timed | 3.07 ± 0.6% | 7.84 ± 1.7% | not timed | not timed | 18.74 ± 0.6% | | 1.00 | 6.10 | 2.39 |
| 07-unicode-character-data/compile | 1 | 157.35 ± 0.9% | not timed | not timed | 32.86 ± 0.3% | 44.01 ± 6.2% | not timed | not timed | 157.68 ± 0.8% | | 1.00 | 4.79 | 3.58 |
| 09-aws-keys/compile-full | 1 | 60.68 ± 0.6% | not timed | not timed | 9.12 ± 1.0% | 27.93 ± 2.1% | not timed | not timed | 60.83 ± 0.3% | | 1.00 | 6.66 | 2.17 |
| 09-aws-keys/compile-quick | 1 | 223.67 ± 0.9% | not timed | not timed | 61.02 ± 0.4% | 162.28 ± 3.0% | not timed | not timed | 225.11 ± 0.6% | | 0.99 | 3.67 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 64.46 ± 5.4% | not timed | not timed | 14.64 ± 0.4% | 20.87 ± 5.2% | not timed | not timed | 64.78 ± 0.4% | | 1.00 | 4.40 | 3.09 |
| 10-bounded-repeat/compile-capitals | 1 | 89.07 ± 0.6% | not timed | not timed | 10.97 ± 0.2% | 29.55 ± 1.1% | not timed | not timed | 88.77 ± 12.0% | | 1.00 | 8.12 | 3.01 |
| 11-unstructured-to-json/compile | 1 | 236.05 ± 1.0% | not timed | not timed | 50.67 ± 0.7% | 83.51 ± 2.9% | not timed | not timed | 237.62 ± 1.1% | | 0.99 | 4.66 | 2.83 |
| 12-dictionary/compile-single | 1 | 0.37 ± 5.2% | not timed | not timed | 0.08 ± 2.6% | 0.12 ± 32.8% | not timed | not timed | 0.37 ± 2.1% | | 1.00 | 4.55 | 3.10 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.77 ± 1.8% | not timed | not timed | 7.36 ± 0.1% | 0.89 ± 18.2% | not timed | not timed | 6.74 ± 2.8% | | 1.00 | 0.92 | 7.60 |
| dictionary/search/english-10 | 690 | 428.55 ± 6.7% | not timed | not timed | 132.38 ± 1.4% | 0.01 ± 0.5% | not timed | not timed | 427.28 ± 6.7% | | 1.00 | 3.24 | 67025.07 |
| dictionary/search/english-15 | 15 | 571.18 ± 1.6% | not timed | not timed | 548.48 ± 0.4% | 0.48 ± 0.3% | not timed | not timed | 575.49 ± 1.3% | | 0.99 | 1.04 | 1187.16 |
| folly/awyer-inn-busted | 1 | 23275.85 ± 0.2% | not timed | not timed | 135.70 ± 0.3% | 55.94 ± 5.5% | not timed | not timed | 23278.63 ± 0.1% | | 1.00 | 171.52 | 416.06 |
| folly/literal-never-match-rare | 0 | 29172.68 ± 4.9% | not timed | not timed | 27705.81 ± 0.2% | 28819.82 ± 0.3% | not timed | not timed | 29182.12 ± 0.2% | | 1.00 | 1.05 | 1.01 |
| folly/literal-never-match-frequent | 0 | 18841.81 ± 0.3% | not timed | not timed | 27576.54 ± 0.3% | 2585.51 ± 2.2% | not timed | not timed | 18830.69 ± 3.1% | | 1.00 | 0.68 | 7.29 |
| folly/literal-never-match-tricksy | 1 | 24811.07 ± 7.0% | not timed | not timed | 5678.47 ± 4.3% | 1631.34 ± 0.1% | not timed | not timed | 24708.76 ± 0.1% | | 1.00 | 4.37 | 15.21 |
| grep/every-line | 239963 | 1413.30 ± 3.6% | not timed | not timed | 942.95 ± 1.6% | 407.15 ± 18.8% | not timed | not timed | 1418.38 ± 2.3% | | 1.00 | 1.50 | 3.47 |
| grep/long-words-ascii | 5073 | 618.35 ± 0.6% | not timed | not timed | 519.57 ± 0.5% | 53.45 ± 6.8% | not timed | not timed | 618.43 ± 0.2% | | 1.00 | 1.19 | 11.57 |
| imported/leipzig/twain | 811 | 28108.84 ± 1.1% | not timed | not timed | 26897.22 ± 0.3% | 12338.02 ± 8.5% | not timed | not timed | 28173.12 ± 1.0% | | 1.00 | 1.05 | 2.28 |
| imported/leipzig/twain-insensitive | 965 | 13903.47 ± 2.3% | not timed | not timed | 7268.14 ± 0.6% | 53.57 ± 0.4% | not timed | not timed | 14112.42 ± 2.0% | | 0.99 | 1.91 | 259.52 |
| imported/leipzig/shing | 1540 | 20721.22 ± 1.5% | not timed | not timed | 17763.81 ± 0.5% | 41.53 ± 0.2% | not timed | not timed | 20806.34 ± 1.7% | | 1.00 | 1.17 | 498.90 |
| imported/leipzig/huck-saw | 262 | 18218.66 ± 5.5% | not timed | not timed | 15632.02 ± 0.7% | 42.43 ± 1.7% | not timed | not timed | 18958.19 ± 4.2% | | 0.96 | 1.17 | 429.41 |
| imported/leipzig/word-ending-nn | 262 | 642.27 ± 0.1% | not timed | not timed | 639.92 ± 0.7% | 30.33 ± 0.1% | not timed | not timed | 642.02 ± 0.1% | | 1.00 | 1.00 | 21.18 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10073.17 ± 1.2% | not timed | not timed | 4266.86 ± 0.4% | 12.40 ± 0.4% | not timed | not timed | 10160.11 ± 2.5% | | 0.99 | 2.36 | 812.61 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16174.14 ± 3.8% | not timed | not timed | 14541.04 ± 0.2% | 22.87 ± 0.9% | not timed | not timed | 16667.07 ± 3.7% | | 0.97 | 1.11 | 707.19 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5710.57 ± 1.5% | not timed | not timed | 963.81 ± 0.6% | 13.76 ± 0.2% | not timed | not timed | 5782.43 ± 1.5% | | 0.99 | 5.92 | 414.97 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14507.82 ± 4.3% | not timed | not timed | 640.06 ± 0.3% | 14.52 ± 0.4% | not timed | not timed | 14939.81 ± 11.3% | | 0.97 | 22.67 | 999.41 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13838.40 ± 7.2% | not timed | not timed | 640.70 ± 0.1% | 12.10 ± 0.7% | not timed | not timed | 14238.32 ± 9.4% | | 0.97 | 21.60 | 1143.53 |
| imported/leipzig/tom-river | 2 | 11030.71 ± 1.9% | not timed | not timed | 11987.49 ± 0.5% | 40.88 ± 0.2% | not timed | not timed | 11189.26 ± 1.8% | | 0.99 | 0.92 | 269.83 |
| imported/leipzig/ing | 78424 | 630.43 ± 0.5% | not timed | not timed | 594.88 ± 0.3% | 33.32 ± 4.1% | not timed | not timed | 630.75 ± 0.6% | | 1.00 | 1.06 | 18.92 |
| imported/leipzig/ing-whitespace | 55248 | 1918.82 ± 2.0% | not timed | not timed | 2323.87 ± 0.2% | 24.33 ± 3.2% | not timed | not timed | 1928.77 ± 0.9% | | 0.99 | 0.83 | 78.87 |
| imported/leipzig/awyer-inn | 209 | 9049.05 ± 2.9% | not timed | not timed | 7939.56 ± 0.9% | 27.57 ± 0.7% | not timed | not timed | 9266.48 ± 3.2% | | 0.98 | 1.14 | 328.19 |
| imported/leipzig/quotes-bounded | 8886 | 2207.57 ± 2.2% | not timed | not timed | 3432.84 ± 0.2% | 44.41 ± 0.2% | not timed | not timed | 2200.81 ± 2.9% | | 1.00 | 0.64 | 49.71 |
| imported/leipzig/non-ascii-alternate | 2 | 24049.02 ± 4.7% | not timed | not timed | 16314.97 ± 6.6% | 62.87 ± 0.6% | not timed | not timed | 24486.89 ± 2.0% | | 0.98 | 1.47 | 382.54 |
| imported/leipzig/math-symbols | 69 | 2182.47 ± 9.4% | not timed | not timed | 641.71 ± 0.5% | 44.71 ± 1.6% | not timed | not timed | 2335.67 ± 10.3% | | 0.93 | 3.40 | 48.81 |
| imported/leipzig/bounded-strings-ending-z | 0 | 642.64 ± 0.4% | not timed | not timed | 641.27 ± 1.0% | 30.16 ± 1.2% | not timed | not timed | 642.67 ± 0.1% | | 1.00 | 1.00 | 21.31 |
| imported/lh3lh3-reb/uri | 17549 | 988.64 ± 1.5% | not timed | not timed | 1024.53 ± 0.7% | 34.25 ± 2.9% | not timed | not timed | 991.75 ± 2.8% | | 1.00 | 0.96 | 28.86 |
| imported/lh3lh3-reb/email | 15057 | 1305.26 ± 1.7% | not timed | not timed | 1070.35 ± 0.2% | 33.75 ± 2.1% | not timed | not timed | 1311.91 ± 3.2% | | 0.99 | 1.22 | 38.67 |
| imported/lh3lh3-reb/date | 668 | 1064.81 ± 2.0% | not timed | not timed | 956.09 ± 1.0% | 60.44 ± 4.3% | not timed | not timed | 1067.73 ± 1.5% | | 1.00 | 1.11 | 17.62 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 809.84 ± 1.9% | not timed | not timed | 478.44 ± 0.2% | 16.77 ± 1.2% | not timed | not timed | 811.27 ± 1.7% | | 1.00 | 1.69 | 48.29 |
| imported/mariomka/email | 92 | 22281.16 ± 0.6% | not timed | not timed | 26257.80 ± 0.2% | 39.10 ± 0.6% | not timed | not timed | 22379.89 ± 0.7% | | 1.00 | 0.85 | 569.78 |
| imported/mariomka/uri | 5301 | 6286.24 ± 0.7% | not timed | not timed | 7259.10 ± 0.3% | 39.10 ± 0.2% | not timed | not timed | 6303.69 ± 0.6% | | 1.00 | 0.87 | 160.76 |
| imported/mariomka/ip | 5 | 2450.53 ± 2.6% | not timed | not timed | 2444.87 ± 2.1% | 26.53 ± 0.4% | not timed | not timed | 2454.04 ± 11.3% | | 1.00 | 1.00 | 92.36 |
| imported/rsc/no-exponential | 0 | 1009.57 ± 0.6% | not timed | not timed | 646.08 ± 0.7% | 29.39 ± 11.3% | not timed | not timed | 1011.44 ± 1.1% | | 1.00 | 1.56 | 34.35 |
| imported/rsc/literal | 1 | 2924.85 ± 3.5% | not timed | not timed | 2760.79 ± 0.3% | 260.60 ± 6.7% | not timed | not timed | 2980.39 ± 8.0% | | 0.98 | 1.06 | 11.22 |
| imported/rsc/not-literal | 2 | 1220.97 ± 1.1% | not timed | not timed | 1440.59 ± 0.8% | 64.32 ± 14.7% | not timed | not timed | 1211.55 ± 2.3% | | 1.01 | 0.85 | 18.98 |
| imported/rsc/match-class | 1 | 2228.95 ± 7.6% | not timed | not timed | 2824.26 ± 0.8% | 75.47 ± 2.6% | not timed | not timed | 2238.78 ± 1.8% | | 1.00 | 0.79 | 29.53 |
| imported/rsc/match-class-in-range | 1 | 2234.91 ± 1.2% | not timed | not timed | 4388.00 ± 0.4% | 78.67 ± 9.9% | not timed | not timed | 2227.28 ± 0.9% | | 1.00 | 0.51 | 28.41 |
| imported/rsc/match-class-unicode | 1 | 641.55 ± 1.9% | not timed | not timed | 597.50 ± 3.4% | 84.53 ± 8.8% | not timed | not timed | 641.88 ± 0.2% | | 1.00 | 1.07 | 7.59 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1607.99 ± 1.3% | not timed | not timed | 1563.95 ± 2.3% | 419.73 ± 2.1% | not timed | not timed | 1606.82 ± 6.0% | | 1.00 | 1.03 | 3.83 |
| imported/rsc/anchored-literal-long-non-match | 0 | 24211.73 ± 5.8% | not timed | not timed | 23443.73 ± 3.6% | 6287.22 ± 2.1% | not timed | not timed | 24267.21 ± 3.1% | | 1.00 | 1.03 | 3.85 |
| imported/rsc/anchored-literal-short-match | 4 | 844.34 ± 1.8% | not timed | not timed | 1011.45 ± 1.1% | 110.35 ± 8.3% | not timed | not timed | 850.86 ± 1.1% | | 0.99 | 0.83 | 7.65 |
| imported/rsc/anchored-literal-long-match | 4 | 12729.03 ± 2.0% | not timed | not timed | 15185.27 ± 18.0% | 1657.50 ± 3.5% | not timed | not timed | 12755.10 ± 1.5% | | 1.00 | 0.84 | 7.68 |
| imported/rsc/one-pass-short | 17 | 697.48 ± 9.9% | not timed | not timed | 482.15 ± 13.0% | 41.70 ± 9.1% | not timed | not timed | 706.43 ± 3.1% | | 0.99 | 1.45 | 16.73 |
| imported/rsc/one-pass-short-not | 17 | 468.48 ± 1.7% | not timed | not timed | 442.02 ± 0.3% | 37.66 ± 19.2% | not timed | not timed | 468.89 ± 10.8% | | 1.00 | 1.06 | 12.44 |
| imported/rsc/one-pass-long-prefix | 26 | 668.69 ± 4.2% | not timed | not timed | 549.88 ± 17.6% | 130.64 ± 17.5% | not timed | not timed | 679.98 ± 2.0% | | 0.98 | 1.22 | 5.12 |
| imported/rsc/one-pass-long-prefix-not | 26 | 671.17 ± 7.0% | not timed | not timed | 548.39 ± 0.3% | 105.62 ± 16.4% | not timed | not timed | 680.59 ± 6.5% | | 0.99 | 1.22 | 6.35 |
| imported/rsc/long-needle1 | 31 | 42573.52 ± 0.3% | not timed | not timed | 37673.47 ± 2.0% | 4.64 ± 1.5% | not timed | not timed | 42545.94 ± 0.5% | | 1.00 | 1.13 | 9170.90 |
| imported/rsc/long-needle2 | 31 | 42303.26 ± 0.2% | not timed | not timed | 260.67 ± 0.3% | 4.64 ± 0.3% | not timed | not timed | 42253.77 ± 5.7% | | 1.00 | 162.28 | 9110.67 |
| imported/rsc/easy0-32 | 26 | 2295.70 ± 4.3% | not timed | not timed | 2654.56 ± 0.2% | 190.47 ± 12.6% | not timed | not timed | 2303.26 ± 3.4% | | 1.00 | 0.86 | 12.05 |
| imported/rsc/easy0-1k | 26 | 24096.99 ± 1.5% | not timed | not timed | 19056.37 ± 0.8% | 3147.47 ± 12.3% | not timed | not timed | 24102.31 ± 1.5% | | 1.00 | 1.26 | 7.66 |
| imported/rsc/easy0-32k | 26 | 54725.51 ± 1.9% | not timed | not timed | 39700.18 ± 0.4% | 27384.85 ± 12.3% | not timed | not timed | 54799.80 ± 0.3% | | 1.00 | 1.38 | 2.00 |
| imported/rsc/easy0-1mb | 26 | 49679.65 ± 0.4% | not timed | not timed | 36517.98 ± 0.1% | 58220.24 ± 0.2% | not timed | not timed | 49669.82 ± 0.4% | | 1.00 | 1.36 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1331.93 ± 6.8% | not timed | not timed | 1363.65 ± 1.3% | 189.06 ± 15.0% | not timed | not timed | 1333.10 ± 27.7% | | 1.00 | 0.98 | 7.04 |
| imported/rsc/easy1-1k | 19 | 27086.28 ± 1.8% | not timed | not timed | 27729.50 ± 0.2% | 3219.52 ± 26.5% | not timed | not timed | 27261.94 ± 0.3% | | 0.99 | 0.98 | 8.41 |
| imported/rsc/easy1-32k | 19 | 855886.08 ± 1.8% | not timed | not timed | 882071.50 ± 0.2% | 30407.21 ± 16.9% | not timed | not timed | 857182.28 ± 0.3% | | 1.00 | 0.97 | 28.15 |
| imported/rsc/easy1-1mb | 19 | 27398968.38 ± 0.2% | not timed | not timed | 28189175.55 ± 0.3% | 60357.69 ± 0.3% | not timed | not timed | 27423301.63 ± 0.1% | | 1.00 | 0.97 | 453.94 |
| imported/rsc/medium-32 | 27 | 1209.96 ± 3.6% | not timed | not timed | 954.35 ± 0.3% | 95.20 ± 8.4% | not timed | not timed | 1211.14 ± 2.9% | | 1.00 | 1.27 | 12.71 |
| imported/rsc/medium-1k | 27 | 21622.67 ± 6.2% | not timed | not timed | 22566.92 ± 0.1% | 98.16 ± 1.3% | not timed | not timed | 21593.94 ± 1.7% | | 1.00 | 0.96 | 220.28 |
| imported/rsc/medium-32k | 27 | 677278.90 ± 2.2% | not timed | not timed | 700950.61 ± 0.2% | 64.94 ± 1.3% | not timed | not timed | 672427.91 ± 16.6% | | 1.01 | 0.97 | 10429.92 |
| imported/rsc/medium-1mb | 27 | 21532583.39 ± 3.2% | not timed | not timed | 22519139.56 ± 0.1% | 66.22 ± 5.3% | not timed | not timed | 21748287.88 ± 1.8% | | 0.99 | 0.96 | 325183.43 |
| imported/rsc/hard-32 | 58 | 573.09 ± 0.1% | not timed | not timed | 486.09 ± 0.4% | 65.05 ± 8.2% | not timed | not timed | 572.89 ± 2.6% | | 1.00 | 1.18 | 8.81 |
| imported/rsc/hard-1k | 27 | 19720.83 ± 4.0% | not timed | not timed | 19667.85 ± 0.1% | 53.35 ± 2.6% | not timed | not timed | 19800.46 ± 12.0% | | 1.00 | 1.00 | 369.64 |
| imported/rsc/hard-32k | 27 | 619449.20 ± 5.6% | not timed | not timed | 614542.11 ± 0.2% | 39.70 ± 0.4% | not timed | not timed | 608395.03 ± 4.3% | | 1.02 | 1.01 | 15603.94 |
| imported/rsc/hard-1mb | 51 | 8818885.51 ± 0.2% | not timed | not timed | 8715566.59 ± 0.5% | 39.94 ± 0.5% | not timed | not timed | 8829656.32 ± 0.3% | | 1.00 | 1.01 | 220796.19 |
| imported/rsc/reallyhard0-32 | 58 | 352.77 ± 1.9% | not timed | not timed | 292.84 ± 0.2% | 65.74 ± 10.4% | not timed | not timed | 352.88 ± 0.3% | | 1.00 | 1.20 | 5.37 |
| imported/rsc/reallyhard0-1k | 27 | 632.75 ± 0.4% | not timed | not timed | 627.62 ± 0.4% | 53.49 ± 0.3% | not timed | not timed | 632.70 ± 0.3% | | 1.00 | 1.01 | 11.83 |
| imported/rsc/reallyhard0-32k | 27 | 642.21 ± 0.2% | not timed | not timed | 643.46 ± 0.1% | 39.61 ± 0.5% | not timed | not timed | 642.43 ± 0.3% | | 1.00 | 1.00 | 16.21 |
| imported/rsc/reallyhard0-1mb | 51 | 642.71 ± 0.1% | not timed | not timed | 643.94 ± 0.2% | 39.92 ± 0.6% | not timed | not timed | 642.77 ± 0.1% | | 1.00 | 1.00 | 16.10 |
| imported/rsc/reallyreallyhard0-32 | 47 | 390.65 ± 2.2% | not timed | not timed | 264.69 ± 5.3% | 76.96 ± 9.8% | not timed | not timed | 394.03 ± 1.5% | | 0.99 | 1.48 | 5.08 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9411.90 ± 9.3% | not timed | not timed | 9515.69 ± 1.8% | 41.49 ± 0.8% | not timed | not timed | 9433.41 ± 0.3% | | 1.00 | 0.99 | 226.83 |
| imported/rsc/reallyreallyhard0-32k | 16 | 49457.26 ± 0.2% | not timed | not timed | 37305.30 ± 0.2% | 30.69 ± 0.5% | not timed | not timed | 49488.37 ± 0.4% | | 1.00 | 1.33 | 1611.26 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 42472.97 ± 0.1% | not timed | not timed | 36240.36 ± 0.5% | 30.78 ± 0.1% | not timed | not timed | 42508.89 ± 0.6% | | 1.00 | 1.17 | 1379.75 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 381.08 ± 1.6% | not timed | not timed | 247.80 ± 0.2% | 76.45 ± 17.3% | not timed | not timed | 381.22 ± 4.1% | | 1.00 | 1.54 | 4.98 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7418.28 ± 0.5% | not timed | not timed | 9044.43 ± 1.5% | 41.46 ± 0.3% | not timed | not timed | 7427.87 ± 6.6% | | 1.00 | 0.82 | 178.93 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 47564.44 ± 6.6% | not timed | not timed | 36581.06 ± 0.3% | 30.59 ± 0.3% | not timed | not timed | 47582.43 ± 0.2% | | 1.00 | 1.30 | 1554.73 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 42258.06 ± 0.2% | not timed | not timed | 36208.42 ± 0.5% | 30.84 ± 0.5% | not timed | not timed | 42254.77 ± 0.3% | | 1.00 | 1.17 | 1370.27 |
| imported/sherlock/name-sherlock | 776 | 36416.55 ± 1.4% | not timed | not timed | 33420.98 ± 0.2% | 11370.69 ± 24.7% | not timed | not timed | 36327.61 ± 2.3% | | 1.00 | 1.09 | 3.20 |
| imported/sherlock/name-holmes | 2766 | 24216.71 ± 2.1% | not timed | not timed | 25503.51 ± 0.6% | 4110.47 ± 0.7% | not timed | not timed | 24611.08 ± 1.8% | | 0.98 | 0.95 | 5.89 |
| imported/sherlock/name-sherlock-holmes | 1365 | 36620.18 ± 1.4% | not timed | not timed | 32920.23 ± 7.5% | 10758.70 ± 33.5% | not timed | not timed | 36603.36 ± 1.6% | | 1.00 | 1.11 | 3.40 |
| imported/sherlock/name-sherlock-casei | 816 | 31930.62 ± 5.8% | not timed | not timed | 10236.81 ± 0.2% | 40.48 ± 0.7% | not timed | not timed | 31992.09 ± 0.1% | | 1.00 | 3.12 | 788.76 |
| imported/sherlock/name-holmes-casei | 2802 | 20022.46 ± 2.3% | not timed | not timed | 7079.11 ± 0.4% | 54.69 ± 0.5% | not timed | not timed | 20058.20 ± 1.0% | | 1.00 | 2.83 | 366.12 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 28680.13 ± 0.2% | not timed | not timed | 9996.02 ± 0.1% | 40.40 ± 0.2% | not timed | not timed | 28732.63 ± 0.3% | | 1.00 | 2.87 | 709.92 |
| imported/sherlock/name-whitespace | 1461 | 24764.01 ± 9.6% | not timed | not timed | 26400.67 ± 0.2% | 8067.59 ± 22.5% | not timed | not timed | 25050.17 ± 1.2% | | 0.99 | 0.94 | 3.07 |
| imported/sherlock/name-alt1 | 1142 | 23066.25 ± 0.6% | not timed | not timed | 35099.27 ± 2.8% | 5252.81 ± 30.0% | not timed | not timed | 23097.04 ± 2.0% | | 1.00 | 0.66 | 4.39 |
| imported/sherlock/name-alt2 | 3542 | 15206.52 ± 1.3% | not timed | not timed | 8829.46 ± 0.2% | 41.74 ± 0.4% | not timed | not timed | 15153.84 ± 1.8% | | 1.00 | 1.72 | 364.28 |
| imported/sherlock/name-alt3 | 4507 | 10692.08 ± 1.2% | not timed | not timed | 7931.11 ± 0.8% | 13.26 ± 0.5% | not timed | not timed | 10689.56 ± 1.8% | | 1.00 | 1.35 | 806.36 |
| imported/sherlock/name-alt3-casei | 4593 | 1781.30 ± 1.1% | not timed | not timed | 1391.69 ± 0.9% | 8.35 ± 0.2% | not timed | not timed | 1776.69 ± 1.4% | | 1.00 | 1.28 | 213.25 |
| imported/sherlock/name-alt4 | 3686 | 10313.99 ± 1.0% | not timed | not timed | 8206.45 ± 0.7% | 41.61 ± 0.8% | not timed | not timed | 10314.10 ± 8.9% | | 1.00 | 1.26 | 247.86 |
| imported/sherlock/name-alt4-casei | 4254 | 4020.66 ± 3.9% | not timed | not timed | 3995.98 ± 0.5% | 24.00 ± 0.6% | not timed | not timed | 4008.64 ± 3.9% | | 1.00 | 1.01 | 167.55 |
| imported/sherlock/name-alt5 | 4028 | 12713.93 ± 0.3% | not timed | not timed | 8425.13 ± 0.4% | 29.02 ± 0.6% | not timed | not timed | 12721.18 ± 0.5% | | 1.00 | 1.51 | 438.17 |
| imported/sherlock/name-alt5-casei | 4104 | 5919.91 ± 11.0% | not timed | not timed | 3040.77 ± 0.4% | 17.67 ± 0.3% | not timed | not timed | 5778.85 ± 13.0% | | 1.02 | 1.95 | 335.02 |
| imported/sherlock/no-match-uncommon | 0 | 42706.84 ± 0.2% | not timed | not timed | 37278.37 ± 6.0% | 54528.76 ± 0.1% | not timed | not timed | 42739.77 ± 0.2% | | 1.00 | 1.15 | 0.78 |
| imported/sherlock/no-match-common | 0 | 42366.41 ± 0.2% | not timed | not timed | 37303.37 ± 0.2% | 2006.95 ± 0.3% | not timed | not timed | 42350.75 ± 0.2% | | 1.00 | 1.14 | 21.11 |
| imported/sherlock/no-match-really-common | 0 | 31419.15 ± 1.3% | not timed | not timed | 32124.38 ± 0.9% | 2001.92 ± 0.3% | not timed | not timed | 31507.04 ± 1.5% | | 1.00 | 0.98 | 15.69 |
| imported/sherlock/the-lower | 21654 | 2687.77 ± 1.7% | not timed | not timed | 2462.70 ± 0.4% | 274.51 ± 17.2% | not timed | not timed | 2708.41 ± 3.0% | | 0.99 | 1.09 | 9.79 |
| imported/sherlock/the-upper | 2223 | 18802.82 ± 2.4% | not timed | not timed | 21353.47 ± 0.4% | 3089.04 ± 15.7% | not timed | not timed | 18984.72 ± 2.4% | | 0.99 | 0.88 | 6.09 |
| imported/sherlock/the-casei | 23961 | 2525.21 ± 2.0% | not timed | not timed | 1478.79 ± 0.5% | 48.46 ± 17.8% | not timed | not timed | 2531.53 ± 1.2% | | 1.00 | 1.71 | 52.11 |
| imported/sherlock/everything-greedy | 581881 | 333.49 ± 9.7% | not timed | not timed | 201.07 ± 0.3% | 34.84 ± 11.1% | not timed | not timed | 333.14 ± 0.2% | | 1.00 | 1.66 | 9.57 |
| imported/sherlock/everything-greedy-nl | 594933 | 539.85 ± 0.1% | not timed | not timed | 256.96 ± 0.4% | 39.85 ± 0.8% | not timed | not timed | 539.65 ± 0.1% | | 1.00 | 2.10 | 13.55 |
| imported/sherlock/letters | 447175 | 68.69 ± 19.8% | not timed | not timed | 41.61 ± 0.5% | 6.07 ± 35.4% | not timed | not timed | 74.02 ± 6.7% | | 0.93 | 1.65 | 11.31 |
| imported/sherlock/letters-upper | 14180 | 479.01 ± 0.2% | not timed | not timed | 402.69 ± 0.5% | 33.71 ± 27.6% | not timed | not timed | 478.03 ± 3.2% | | 1.00 | 1.19 | 14.21 |
| imported/sherlock/letters-lower | 432995 | 74.39 ± 0.8% | not timed | not timed | 42.53 ± 0.6% | 6.04 ± 5.9% | not timed | not timed | 74.55 ± 1.1% | | 1.00 | 1.75 | 12.31 |
| imported/sherlock/words | 447639 | 134.63 ± 7.3% | not timed | not timed | 92.85 ± 0.4% | 14.61 ± 4.3% | not timed | not timed | 134.76 ± 0.2% | | 1.00 | 1.45 | 9.22 |
| imported/sherlock/before-holmes | 4073 | 12997.78 ± 5.3% | not timed | not timed | 14660.97 ± 2.8% | 28.17 ± 0.5% | not timed | not timed | 13030.54 ± 1.0% | | 1.00 | 0.89 | 461.41 |
| imported/sherlock/before-after-holmes | 2593 | 13068.66 ± 0.9% | not timed | not timed | 16072.61 ± 6.2% | 28.25 ± 3.1% | not timed | not timed | 13101.22 ± 0.7% | | 1.00 | 0.81 | 462.67 |
| imported/sherlock/holmes-cochar-watson | 150 | 8302.68 ± 0.9% | not timed | not timed | 7097.08 ± 0.3% | 41.82 ± 0.6% | not timed | not timed | 8270.78 ± 1.5% | | 1.00 | 1.17 | 198.54 |
| imported/sherlock/holmes-coword-watson | 14309 | 1329.54 ± 0.6% | not timed | not timed | 1303.05 ± 0.3% | 8.53 ± 0.3% | not timed | not timed | 1329.10 ± 0.1% | | 1.00 | 1.02 | 155.95 |
| imported/sherlock/quotes | 14437 | 1473.82 ± 0.6% | not timed | not timed | 2038.35 ± 1.8% | 40.88 ± 0.4% | not timed | not timed | 1471.80 ± 1.5% | | 1.00 | 0.72 | 36.06 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 29333.89 ± 0.8% | not timed | not timed | 28470.81 ± 7.1% | 48.29 ± 0.2% | not timed | not timed | 29259.58 ± 1.1% | | 1.00 | 1.03 | 607.45 |
| imported/sherlock/word-ending-n | 35297 | 492.56 ± 0.4% | not timed | not timed | 436.92 ± 0.3% | 28.24 ± 16.4% | not timed | not timed | 492.64 ± 0.9% | | 1.00 | 1.13 | 17.44 |
| imported/sherlock/repeated-class-negation | 2130 | 15669.53 ± 1.9% | not timed | not timed | 17713.42 ± 2.3% | 12.57 ± 0.4% | not timed | not timed | 15792.10 ± 1.2% | | 0.99 | 0.88 | 1247.07 |
| imported/sherlock/ing-suffix | 20547 | 595.74 ± 1.5% | not timed | not timed | 546.75 ± 0.2% | 34.09 ± 36.4% | not timed | not timed | 596.69 ± 0.5% | | 1.00 | 1.09 | 17.48 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1717.16 ± 4.6% | not timed | not timed | 2717.60 ± 0.4% | 24.36 ± 0.1% | not timed | not timed | 1717.83 ± 0.4% | | 1.00 | 0.63 | 70.48 |
| opt/accelerate/whole-line | 239963 | 547.41 ± 0.4% | not timed | not timed | 442.77 ± 0.4% | 112.32 ± 17.9% | not timed | not timed | 547.18 ± 0.4% | | 1.00 | 1.24 | 4.87 |
| opt/accelerate/non-dna | 16745 | 536.35 ± 1.2% | not timed | not timed | 506.51 ± 0.9% | 37.76 ± 25.5% | not timed | not timed | 537.05 ± 0.2% | | 1.00 | 1.06 | 14.21 |
| opt/backtrack/words-english | 40536 | 141.55 ± 1.2% | not timed | not timed | 123.61 ± 0.2% | 23.98 ± 8.7% | not timed | not timed | 141.47 ± 1.7% | | 1.00 | 1.15 | 5.90 |
| opt/fixed-length/too-small-ascii | 0 | 1399.11 ± 9.2% | not timed | not timed | 1001.13 ± 1.2% | 140.34 ± 2.0% | not timed | not timed | 1389.36 ± 0.9% | | 1.01 | 1.40 | 9.97 |
| opt/fixed-length/too-big-ascii | 0 | 12698.70 ± 9.4% | not timed | not timed | 8280.93 ± 1.1% | 173.02 ± 0.7% | not timed | not timed | 12744.32 ± 1.4% | | 1.00 | 1.53 | 73.39 |
| opt/fixed-length/go33484-1 | 0 | 2444209.40 ± 0.7% | not timed | not timed | 1597582.96 ± 5.3% | 107212.31 ± 1.4% | not timed | not timed | 2441609.74 ± 6.0% | | 1.00 | 1.53 | 22.80 |
| opt/fixed-length/go33484-2 | 0 | 2429073.33 ± 4.4% | not timed | not timed | 1591756.16 ± 0.9% | 48299.60 ± 1.5% | not timed | not timed | 2443459.76 ± 8.6% | | 0.99 | 1.53 | 50.29 |
| opt/fixed-length/go33484-3 | 0 | 242932.72 ± 6.9% | not timed | not timed | 159379.87 ± 1.8% | 1107.00 ± 0.8% | not timed | not timed | 243748.23 ± 0.4% | | 1.00 | 1.52 | 219.45 |
| opt/literal-alt/one-pattern | 1 | 666.95 ± 3.9% | not timed | not timed | 656.30 ± 0.4% | 0.52 ± 0.3% | not timed | not timed | 666.97 ± 4.2% | | 1.00 | 1.02 | 1275.11 |
| opt/onepass/fn-predicate | 916 | 468.63 ± 0.7% | not timed | not timed | 445.77 ± 1.4% | 236.10 ± 16.6% | not timed | not timed | 467.90 ± 9.7% | | 1.00 | 1.05 | 1.98 |
| opt/onepass/first-three-words-english | 35128 | 181.32 ± 1.9% | not timed | not timed | 244.66 ± 0.4% | 92.61 ± 16.1% | not timed | not timed | 183.63 ± 1.3% | | 0.99 | 0.74 | 1.96 |
| opt/prefilter/literal-english | 1 | 41951.48 ± 0.4% | not timed | not timed | 36441.26 ± 0.3% | 24561.09 ± 0.3% | not timed | not timed | 41928.53 ± 0.2% | | 1.00 | 1.15 | 1.71 |
| opt/prefilter/literal-casei-english | 1 | 32286.04 ± 0.6% | not timed | not timed | 11923.29 ± 0.2% | 40.96 ± 0.4% | not timed | not timed | 32310.26 ± 0.6% | | 1.00 | 2.71 | 788.25 |
| opt/prefilter/literal-russian | 1 | 43118.79 ± 0.1% | not timed | not timed | 36635.72 ± 3.6% | 2306.31 ± 4.2% | not timed | not timed | 43119.54 ± 3.6% | | 1.00 | 1.18 | 18.70 |
| opt/prefilter/literal-casei-russian | 1 | 23796.32 ± 0.5% | not timed | not timed | 9033.64 ± 4.2% | 42.75 ± 0.3% | not timed | not timed | 23811.69 ± 0.2% | | 1.00 | 2.63 | 556.65 |
| opt/prefilter/rust-functions | 948 | 12735.16 ± 0.9% | not timed | not timed | 11443.58 ± 2.2% | 2107.04 ± 5.2% | not timed | not timed | 12780.60 ± 0.5% | | 1.00 | 1.11 | 6.04 |
| opt/reverse-anchored/word-end | 1 | 42735790.75 ± 0.8% | not timed | not timed | 37838446.41 ± 0.9% | 63.42 ± 0.5% | not timed | not timed | 42643405.23 ± 0.3% | | 1.00 | 1.13 | 673806.30 |
| opt/reverse-inner/holmes | 2593 | 13066.56 ± 1.2% | not timed | not timed | 16040.23 ± 2.0% | 28.13 ± 6.8% | not timed | not timed | 13073.84 ± 0.6% | | 1.00 | 0.81 | 464.45 |
| opt/reverse-inner/email | 47 | 28996.01 ± 0.1% | not timed | not timed | 29381.68 ± 0.2% | 38.49 ± 0.3% | not timed | not timed | 29037.25 ± 0.3% | | 1.00 | 0.99 | 753.29 |
| opt/reverse-inner/factored-prefix | 3542 | 633.23 ± 0.4% | not timed | not timed | 626.46 ± 0.4% | 15.07 ± 0.4% | not timed | not timed | 633.41 ± 0.9% | | 1.00 | 1.01 | 42.01 |
| opt/reverse-inner/no-quadratic-backward | 0 | 22302.06 ± 0.4% | not timed | not timed | 644.16 ± 0.2% | 102.06 ± 0.6% | not timed | not timed | 22349.55 ± 0.6% | | 1.00 | 34.62 | 218.51 |
| opt/reverse-inner/no-quadratic-forward | 0 | 749.62 ± 2.1% | not timed | not timed | 297.30 ± 0.1% | 34.97 ± 0.5% | not timed | not timed | 748.99 ± 1.6% | | 1.00 | 2.52 | 21.44 |
| opt/reverse-suffix/holmes | 4073 | 13041.53 ± 0.8% | not timed | not timed | 14625.27 ± 0.6% | 28.07 ± 0.3% | not timed | not timed | 13028.30 ± 10.9% | | 1.00 | 0.89 | 464.66 |
| opt/reverse-suffix/no-quadratic | 0 | 22433.78 ± 0.5% | not timed | not timed | 644.27 ± 0.1% | 103.36 ± 0.2% | not timed | not timed | 22455.99 ± 0.1% | | 1.00 | 34.82 | 217.04 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 199.21 ± 2.7% | not timed | not timed | 227.22 ± 1.5% | 17.22 ± 12.6% | not timed | not timed | 203.49 ± 3.1% | | 0.98 | 0.88 | 11.57 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 203.97 ± 5.3% | not timed | not timed | 226.31 ± 1.6% | 17.61 ± 23.2% | not timed | not timed | 202.91 ± 1.8% | | 1.01 | 0.90 | 11.58 |
| reported/i1095-word-repetition/unicode-search | 512 | 153.45 ± 33.9% | not timed | not timed | 0.62 ± 0.3% | 126.17 ± 0.3% | not timed | not timed | 154.32 ± 33.0% | | 0.99 | 249.14 | 1.22 |
| reported/i1095-word-repetition/ascii-search | 256 | 346.76 ± 3.9% | not timed | not timed | 320.41 ± 2.4% | 119.99 ± 7.9% | not timed | not timed | 346.82 ± 0.2% | | 1.00 | 1.08 | 2.89 |
| reported/i13-subset-regex/original-ascii | 4094 | 10098.27 ± 1.3% | not timed | not timed | 4300.09 ± 0.4% | 12.45 ± 0.5% | not timed | not timed | 10164.91 ± 0.9% | | 0.99 | 2.35 | 810.93 |
| reported/i13-subset-regex/original-unicode | 4094 | 10083.06 ± 3.1% | not timed | not timed | 252.84 ± 1.5% | 12.47 ± 0.7% | not timed | not timed | 10132.79 ± 1.0% | | 1.00 | 39.88 | 808.60 |
| reported/i13-subset-regex/big-ascii | 1955 | 9479.96 ± 1.8% | not timed | not timed | 67.21 ± 2.4% | 10.84 ± 0.6% | not timed | not timed | 9491.26 ± 4.6% | | 1.00 | 141.06 | 874.54 |
| reported/i13-subset-regex/big-unicode | 1955 | 9447.15 ± 1.8% | not timed | not timed | 11.70 ± 54.8% | 10.83 ± 0.5% | not timed | not timed | 9447.80 ± 1.8% | | 1.00 | 807.77 | 872.23 |
| reported/i13-subset-regex/huge-ascii | 55 | 8808.73 ± 1.5% | not timed | not timed | 11.24 ± 0.2% | 10.10 ± 0.7% | not timed | not timed | 8804.79 ± 2.5% | | 1.00 | 783.84 | 872.43 |
| reported/i13-subset-regex/huge-unicode | 55 | 8706.98 ± 1.8% | not timed | not timed | 11.00 ± 0.9% | 10.00 ± 0.6% | not timed | not timed | 8738.88 ± 1.8% | | 1.00 | 791.31 | 870.41 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.83 ± 0.5% | not timed | not timed | 11.28 ± 0.2% | 10.01 ± 0.6% | not timed | not timed | 7.61 ± 0.4% | | 1.03 | 0.69 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.89 ± 0.6% | not timed | not timed | 11.36 ± 0.3% | 10.10 ± 0.4% | not timed | not timed | 7.65 ± 0.5% | | 1.03 | 0.69 | 0.78 |
| reported/i787-keywords/ascii | 5674 | 563.31 ± 1.3% | not timed | not timed | 153.76 ± 0.6% | 8.12 ± 0.5% | not timed | not timed | 563.16 ± 1.3% | | 1.00 | 3.66 | 69.35 |
| reported/i787-keywords/opt-ascii | 5674 | 563.76 ± 1.2% | not timed | not timed | 295.02 ± 0.2% | 12.70 ± 20.8% | not timed | not timed | 563.61 ± 2.1% | | 1.00 | 1.91 | 44.38 |
| slow/quadratic-regex-1x | 100 | 8.93 ± 0.3% | not timed | not timed | 6.80 ± 1.1% | 0.06 ± 0.9% | not timed | not timed | 8.94 ± 0.9% | | 1.00 | 1.31 | 137.74 |
| slow/quadratic-regex-2x | 199 | 4.02 ± 0.6% | not timed | not timed | 3.33 ± 3.9% | 0.02 ± 0.6% | not timed | not timed | 4.02 ± 0.3% | | 1.00 | 1.21 | 241.41 |
| slow/quadratic-haystack-1x | 100 | 30.54 ± 11.6% | not timed | not timed | 13.55 ± 0.7% | 1.29 ± 7.4% | not timed | not timed | 30.58 ± 8.1% | | 1.00 | 2.25 | 23.76 |
| slow/quadratic-haystack-2x | 200 | 27.85 ± 11.3% | not timed | not timed | 6.62 ± 0.1% | 0.71 ± 7.9% | not timed | not timed | 27.93 ± 0.2% | | 1.00 | 4.21 | 39.19 |
| unicode/codepoints/any-one | 1112064 | 378.24 ± 0.3% | not timed | not timed | 314.25 ± 8.4% | 18.64 ± 5.2% | not timed | not timed | 378.67 ± 0.7% | | 1.00 | 1.20 | 20.29 |
| unicode/codepoints/any-all | 4382592 | 291.64 ± 0.7% | not timed | not timed | 291.14 ± 1.1% | 144.94 ± 1.0% | not timed | not timed | 291.48 ± 0.1% | | 1.00 | 1.00 | 2.01 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.15 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 643.72 ± 0.6% | not timed | not timed | 643.00 ± 0.1% | 182.01 ± 0.4% | not timed | not timed | 643.80 ± 0.6% | | 1.00 | 1.00 | 3.54 |
| unicode/overlapping-words/ascii | 6156 | 41.27 ± 0.9% | not timed | not timed | 52.72 ± 7.8% | 4.39 ± 3.0% | not timed | not timed | 41.55 ± 0.6% | | 0.99 | 0.78 | 9.40 |
| unicode/overlapping-words/english | 6156 | 20.56 ± 2.2% | not timed | not timed | 3.61 ± 9.6% | 2.74 ± 1.3% | not timed | not timed | 18.74 ± 4.6% | | 1.10 | 5.69 | 7.50 |
| unicode/overlapping-words/russian | 5710 | 8.35 ± 10.8% | not timed | not timed | 3.37 ± 0.1% | 6.97 ± 12.0% | not timed | not timed | 7.74 ± 0.1% | | 1.08 | 2.48 | 1.20 |
| unicode/word/boundary-any-english | 450561 | 137.41 ± 0.8% | not timed | not timed | 93.71 ± 3.5% | 14.06 ± 22.4% | not timed | not timed | 137.36 ± 0.8% | | 1.00 | 1.47 | 9.78 |
| unicode/word/boundary-long-english | 3466 | 647.77 ± 0.3% | not timed | not timed | 633.59 ± 0.1% | 38.43 ± 5.1% | not timed | not timed | 648.19 ± 0.3% | | 1.00 | 1.02 | 16.86 |
| unicode/word/around-holmes-english | 27 | 37561.48 ± 0.3% | not timed | not timed | 36186.69 ± 0.8% | 26.35 ± 8.2% | not timed | not timed | 37561.90 ± 0.3% | | 1.00 | 1.04 | 1425.63 |
| wild/bibleref/long | 874 | 606.27 ± 0.4% | not timed | not timed | 613.58 ± 1.7% | 9.51 ± 0.4% | not timed | not timed | 606.20 ± 0.1% | | 1.00 | 0.99 | 63.77 |
| wild/bibleref/short | 30 | 27.71 ± 2.7% | not timed | not timed | 38.74 ± 0.3% | 14.06 ± 13.9% | not timed | not timed | 27.66 ± 9.3% | | 1.00 | 0.72 | 1.97 |
| wild/bibleref/line | 874 | 538.36 ± 6.6% | not timed | not timed | 284.11 ± 0.3% | 10.82 ± 9.3% | not timed | not timed | 537.63 ± 1.9% | | 1.00 | 1.89 | 49.76 |
| wild/caddy/caddy | 6 | 468.37 ± 9.4% | not timed | not timed | 283.86 ± 0.5% | 90.07 ± 7.7% | not timed | not timed | 472.39 ± 1.9% | | 0.99 | 1.65 | 5.20 |
| wild/dot-star-capture/rust-src-tools | 6 | 1533.66 ± 0.3% | not timed | not timed | 353.61 ± 0.4% | 17.62 ± 1.7% | not timed | not timed | 1534.01 ± 6.8% | | 1.00 | 4.34 | 87.06 |
| wild/ruff/noqa | 84 | 572.81 ± 0.2% | not timed | not timed | 564.09 ± 0.1% | 25.75 ± 2.4% | not timed | not timed | 573.03 ± 0.5% | | 1.00 | 1.02 | 22.25 |
| wild/ruff/unnecessary-coding-comment | 16 | 1129.63 ± 1.9% | not timed | not timed | 749.86 ± 0.3% | 157.40 ± 4.5% | not timed | not timed | 1133.07 ± 1.5% | | 1.00 | 1.51 | 7.18 |
| wild/ruff/string-quote-prefix | 2972 | 1601.20 ± 2.3% | not timed | not timed | 498.01 ± 0.5% | 426.45 ± 11.3% | not timed | not timed | 1619.43 ± 4.3% | | 0.99 | 3.22 | 3.75 |
| wild/ruff/space-around-operator | 1224378 | 253.08 ± 2.5% | not timed | not timed | 248.54 ± 1.4% | 22.24 ± 1.7% | not timed | not timed | 254.04 ± 2.3% | | 1.00 | 1.02 | 11.38 |
| wild/ruff/shebang | 282 | 1084.29 ± 8.3% | not timed | not timed | 438.10 ± 3.1% | 144.61 ± 6.7% | not timed | not timed | 1073.27 ± 5.9% | | 1.01 | 2.48 | 7.50 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15848.14 ± 4.0% | not timed | not timed | 17655.95 ± 0.2% | 7798.43 ± 1.4% | not timed | not timed | 15871.92 ± 0.6% | | 1.00 | 0.90 | 2.03 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15012.71 ± 3.1% | not timed | not timed | 17073.81 ± 1.6% | 7186.33 ± 3.7% | not timed | not timed | 15004.65 ± 1.9% | | 1.00 | 0.88 | 2.09 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15628.64 ± 2.4% | not timed | not timed | 17664.51 ± 5.6% | 7396.06 ± 0.7% | not timed | not timed | 15645.87 ± 0.6% | | 1.00 | 0.88 | 2.11 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14378.65 ± 3.1% | not timed | not timed | 17641.06 ± 0.9% | 7662.23 ± 16.3% | not timed | not timed | 14430.04 ± 1.0% | | 1.00 | 0.82 | 1.88 |
| wild/url/search | 234965 | 482.65 ± 1.2% | not timed | not timed | 75.27 ± 1.6% | 2.73 ± 0.9% | not timed | not timed | 482.51 ± 0.9% | | 1.00 | 6.41 | 176.97 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.5% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 14.0% | not timed | not timed | 0.03 ± 16.7% | | 0.99 | 3.53 | 4.40 |
| dictionary/compile/english-15 | 1 | 0.37 ± 0.9% | not timed | not timed | 0.09 ± 1.3% | 0.12 ± 25.5% | not timed | not timed | 0.37 ± 2.5% | | 1.00 | 4.35 | 3.09 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 10.9% | not timed | not timed | 0.02 ± 1.6% | 39.86 ± 9.5% | not timed | not timed | 0.24 ± 9.2% | | 0.96 | 9.46 | 0.0058 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.73 ± 16.7% | not timed | not timed | 16.43 ± 0.6% | 70.09 ± 20.8% | not timed | not timed | 46.00 ± 1.6% | | 0.99 | 2.78 | 0.65 |
| reported/i787-keywords/compile | 1 | 43.23 ± 16.8% | not timed | not timed | 2.34 ± 0.8% | 19.50 ± 28.7% | not timed | not timed | 43.40 ± 1.9% | | 1.00 | 18.48 | 2.22 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 428.99 ± 8.4% | not timed | not timed | 158.41 ± 0.3% | 730.25 ± 14.1% | not timed | not timed | 438.27 ± 3.3% | | 0.98 | 2.71 | 0.59 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 58.76 ± 8.9% | not timed | not timed | 5.06 ± 0.8% | 52.67 ± 8.6% | not timed | not timed | 60.77 ± 13.5% | | 0.97 | 11.60 | 1.12 |
| unicode/compile/one-letter | 53 | 7.28 ± 5.3% | not timed | not timed | 6.10 ± 5.7% | 77.06 ± 11.4% | not timed | not timed | 7.27 ± 3.8% | | 1.00 | 1.20 | 0.0945 |
| unicode/compile/fifty-letters | 1 | 1.08 ± 3.7% | not timed | not timed | 0.13 ± 1.4% | 79.81 ± 20.3% | not timed | not timed | 1.10 ± 15.1% | | 0.98 | 8.18 | 0.0136 |
| unicode/compile/fifty-letters-ascii | 1 | 227.04 ± 6.7% | not timed | not timed | 71.78 ± 0.4% | 244.00 ± 22.0% | not timed | not timed | 228.36 ± 8.0% | | 0.99 | 3.16 | 0.93 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 484.93 ± 4.7% | not timed | not timed | 50.63 ± 0.1% | 860.66 ± 6.0% | not timed | not timed | 501.57 ± 6.1% | | 0.97 | 9.58 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 784.03 ± 2.4% | not timed | not timed | 197.59 ± 6.2% | 873.54 ± 2.9% | not timed | not timed | 807.01 ± 3.0% | | 0.97 | 3.97 | 0.90 |
| unicode/compile/negated-class-matches-codepoint | 1 | 396.13 ± 2.8% | not timed | not timed | 54.61 ± 0.2% | 1579.27 ± 1.1% | not timed | not timed | 406.50 ± 3.3% | | 0.97 | 7.25 | 0.25 |
| wild/bibleref/compile | 3 | 6.34 ± 3.1% | not timed | not timed | 2.38 ± 0.4% | 38.30 ± 7.9% | not timed | not timed | 6.46 ± 3.2% | | 0.98 | 2.67 | 0.17 |
| wild/url/compile | 1 | 0.73 ± 0.5% | not timed | not timed | 0.19 ± 1.5% | 0.50 ± 22.6% | not timed | not timed | 0.73 ± 21.1% | | 1.00 | 3.86 | 1.44 |

