# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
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
| literal: a word | 217 | 49493.22 ± 0.3% | 11762.92 ± 0.2% | 34.41 ± 0.5% | 38719.85 ± 1.1% | 12148.07 ± 4.8% | 12.76 ± 0.9% | 107.43 ± 0.2% | 49553.35 ± 0.3% | 4.21 | 1.00 | 1.28 | 4.07 |
| literal: a word that is not there | 0 | 64370.90 ± 1.6% | 10999.50 ± 1.4% | 34.33 ± 1.6% | 46080.38 ± 0.5% | 43552.54 ± 2.2% | 12.61 ± 0.3% | 101.11 ± 0.2% | 64323.71 ± 0.3% | 5.85 | 1.00 | 1.40 | 1.48 |
| literal: one of four words | 661 | 15404.15 ± 1.2% | 1649.23 ± 1.0% | 18.32 ± 1.2% | 11160.07 ± 23.5% | 23.03 ± 0.2% | 4.48 ± 0.8% | 7.61 ± 10.5% | 15518.77 ± 0.5% | 9.34 | 0.99 | 1.38 | 668.93 |
| literal: a word in any case | 217 | 43510.72 ± 2.6% | 1767.12 ± 1.5% | 25.63 ± 8.1% | 11354.95 ± 2.8% | 47.26 ± 0.8% | refused | differs | 43493.10 ± 0.3% | 24.62 | 1.00 | 3.83 | 920.65 |
| literal: an href attribute | 33 | 41174.03 ± 5.6% | 616.35 ± 2.2% | 33.08 ± 2.4% | 35063.05 ± 0.2% | 2916.87 ± 13.0% | 9.57 ± 0.2% | 92.09 ± 0.4% | 41193.72 ± 3.6% | 66.80 | 1.00 | 1.17 | 14.12 |
| literal: a word, second text | 123 | 52662.56 ± 0.8% | 6300.82 ± 0.6% | 33.81 ± 1.3% | 39790.21 ± 0.7% | 11428.99 ± 3.5% | 14.45 ± 0.3% | 90.90 ± 0.3% | 52716.61 ± 0.8% | 8.36 | 1.00 | 1.32 | 4.61 |
| class: two capitalized words | 1331 | 1127.73 ± 0.1% | 611.90 ± 0.5% | 29.60 ± 1.4% | 576.09 ± 0.2% | 44.19 ± 15.4% | 10.97 ± 0.3% | 79.78 ± 0.4% | 1125.23 ± 0.6% | 1.84 | 1.00 | 1.96 | 25.52 |
| class: a word that ends in ing | 3399 | 584.14 ± 0.3% | 584.76 ± 0.3% | 22.63 ± 0.8% | 540.57 ± 0.2% | 32.89 ± 1.0% | 6.20 ± 0.2% | 20.51 ± 1.0% | 584.50 ± 0.5% | 1.00 | 1.00 | 1.08 | 17.76 |
| class: a word in capitals | 2332 | 1565.26 ± 0.4% | 617.81 ± 0.0% | 33.54 ± 1.2% | 567.04 ± 0.5% | 47.35 ± 7.7% | 12.41 ± 1.3% | 101.67 ± 11.0% | 1565.85 ± 0.7% | 2.53 | 1.00 | 2.76 | 33.06 |
| class: a number | 8288 | 3058.45 ± 2.7% | 819.70 ± 4.2% | 34.08 ± 0.5% | 1805.06 ± 3.5% | 47.42 ± 25.8% | 0.38 ± 1.0% | 75.20 ± 0.6% | 3038.63 ± 16.7% | 3.73 | 1.01 | 1.69 | 64.49 |
| class: two capitalized words, second text | 5359 | 522.29 ± 0.4% | 524.70 ± 0.5% | 29.04 ± 0.6% | 478.47 ± 0.1% | 36.84 ± 9.1% | 12.76 ± 0.4% | 72.23 ± 1.0% | 522.64 ± 2.1% | 1.00 | 1.00 | 1.09 | 14.18 |
| other: a word between two words | 6104 | 857.63 ± 0.7% | 604.38 ± 0.5% | 28.61 ± 2.1% | 816.56 ± 0.6% | 120.10 ± 14.9% | 8.48 ± 0.5% | 83.20 ± 0.4% | 861.29 ± 5.5% | 1.42 | 1.00 | 1.05 | 7.14 |
| other: a number before a unit, second text | 1481 | 10662.01 ± 1.6% | 1172.60 ± 0.3% | 30.94 ± 0.1% | 8107.48 ± 0.5% | 44.70 ± 0.3% | 13.33 ± 0.1% | 77.80 ± 8.9% | 10674.91 ± 0.6% | 9.09 | 1.00 | 1.32 | 238.52 |
| other: a heading's start tag | 110 | 24741.55 ± 0.2% | 748.33 ± 0.1% | 34.05 ± 0.9% | 2623.15 ± 1.0% | 1953.51 ± 7.8% | 11.71 ± 0.4% | 110.32 ± 0.3% | 24820.89 ± 0.1% | 33.06 | 1.00 | 9.43 | 12.67 |
| other: a whole word | 217 | 31586.91 ± 0.5% | 609.03 ± 0.2% | 32.45 ± 0.1% | 28281.59 ± 1.0% | 54.20 ± 2.1% | 11.02 ± 0.3% | 62.46 ± 0.9% | 31598.89 ± 0.5% | 51.86 | 1.00 | 1.12 | 582.74 |
| other: a line's first word, second text | 3716 | 2959.25 ± 1.2% | 599.03 ± 1.2% | 36.38 ± 0.4% | 2325.73 ± 1.9% | 70.05 ± 5.5% | refused | refused | 3008.75 ± 9.5% | 4.94 | 0.98 | 1.27 | 42.24 |
| other: fourteen octets before an x | 87 | 35194.69 ± 0.4% | 249.43 ± 0.8% | 9.35 ± 0.4% | 3527.34 ± 1.2% | 11.39 ± 2.0% | differs | 19.51 ± 4.6% | 35134.99 ± 0.2% | 141.10 | 1.00 | 9.98 | 3089.63 |
| other: a Greek word | 21815 | 567.99 ± 0.7% | 440.64 ± 0.8% | 42.82 ± 0.5% | 304.58 ± 1.1% | 51.74 ± 21.6% | differs | refused | 567.57 ± 1.0% | 1.29 | 1.00 | 1.86 | 10.98 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 31.76 ± 3.3% | 31.14 ± 8.1% | 1.14 ± 0.6% | 19.82 ± 0.1% | 2.71 ± 12.9% | differs | 4.08 ± 15.0% | 31.05 ± 1.1% | 1.02 | 1.02 | 1.60 | 11.72 |
| a UUID | 32895 | 27.69 ± 0.3% | 27.63 ± 0.9% | 0.90 ± 8.0% | 15.11 ± 0.1% | 3.03 ± 1.7% | 0.52 ± 0.5% | 3.55 ± 1.0% | 27.68 ± 2.7% | 1.00 | 1.00 | 1.83 | 9.15 |
| an IPv4 address | 33176 | 40.09 ± 14.2% | 40.29 ± 0.2% | 2.47 ± 1.5% | 28.35 ± 0.3% | 7.01 ± 2.1% | differs | 4.16 ± 1.7% | 40.19 ± 0.5% | 1.00 | 1.00 | 1.41 | 5.72 |
| a date and time | 32954 | 35.94 ± 2.2% | 37.98 ± 0.5% | 1.86 ± 0.5% | 21.64 ± 0.1% | 8.24 ± 1.4% | 0.91 ± 0.6% | 7.11 ± 5.3% | 37.99 ± 0.3% | 0.95 | 0.95 | 1.66 | 4.36 |
| a field path | 32606 | 34.01 ± 3.1% | 34.01 ± 0.5% | 1.18 ± 0.9% | 22.88 ± 0.1% | 3.50 ± 6.0% | differs | 3.00 ± 1.4% | 34.04 ± 0.4% | 1.00 | 1.00 | 1.49 | 9.73 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.90 ± 0.6% | 10.91 ± 0.5% | 10.90 ± 0.5% | 13.03 ± 1.7% | 5.82 ± 2.9% | 0.75 ± 0.5% | none | 10.83 ± 0.2% | 1.00 | 1.01 | 0.84 | 1.87 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 243.50 ± 0.6% | 243.58 ± 0.4% | 283.61 ± 0.3% | 102.88 ± 1.9% | 242.68 ± 3.6% | 708.50 ± 1.4% | 4849.98 ± 18.7% | 243.58 ± 0.2% | 1.00 | 1.00 | 2.37 | 1.00 |
| a UUID | 62 | 163.66 ± 0.3% | 163.60 ± 0.9% | 182.05 ± 9.1% | 56.27 ± 3.4% | 117.74 ± 1.2% | 255.03 ± 3.0% | 5204.77 ± 0.3% | 163.65 ± 1.4% | 1.00 | 1.00 | 2.91 | 1.39 |
| an IPv4 address | 29 | 466.20 ± 0.2% | 467.23 ± 1.3% | 650.40 ± 1.5% | 86.99 ± 1.7% | 146.43 ± 2.9% | 411.82 ± 1.2% | 8860.32 ± 1.1% | 464.89 ± 1.1% | 1.00 | 1.00 | 5.36 | 3.18 |
| a date and time | 56 | 346.64 ± 1.1% | 347.05 ± 6.5% | 433.16 ± 17.9% | 85.93 ± 0.7% | 154.73 ± 5.2% | 480.09 ± 1.2% | 5281.01 ± 0.6% | 347.05 ± 1.0% | 1.00 | 1.00 | 4.03 | 2.24 |
| a field path | 39 | 239.17 ± 0.8% | 239.54 ± 0.5% | 278.61 ± 0.8% | 95.06 ± 3.6% | 226.20 ± 6.8% | 752.06 ± 2.0% | 5835.25 ± 14.2% | 239.22 ± 0.5% | 1.00 | 1.00 | 2.52 | 1.06 |
| literal: a word | 7 | 714.58 ± 0.3% | 768.22 ± 1.9% | 1363.97 ± 0.5% | 640.44 ± 1.6% | 780.48 ± 3.5% | 1621.04 ± 0.7% | 34375.89 ± 2.4% | 713.65 ± 0.7% | 0.93 | 1.00 | 1.12 | 0.92 |
| literal: a word that is not there | 8 | 685.10 ± 1.1% | 740.91 ± 0.8% | 1284.41 ± 14.4% | 589.43 ± 1.4% | 752.50 ± 3.2% | 1515.29 ± 0.8% | 32694.78 ± 1.1% | 685.24 ± 10.7% | 0.92 | 1.00 | 1.16 | 0.91 |
| literal: one of four words | 26 | 273.00 ± 0.7% | 438.99 ± 1.9% | 586.32 ± 0.4% | 53.32 ± 1.1% | 290.64 ± 1.7% | 586.11 ± 16.3% | 16039.39 ± 2.4% | 273.05 ± 0.9% | 0.62 | 1.00 | 5.12 | 0.94 |
| literal: a word in any case | 11 | 490.55 ± 0.9% | 522.15 ± 0.4% | 760.38 ± 1.1% | 18.91 ± 1.1% | 821.55 ± 0.8% | refused | 21528.99 ± 1.1% | 493.42 ± 0.9% | 0.94 | 0.99 | 25.95 | 0.60 |
| literal: an href attribute | 12 | 382.58 ± 0.2% | 396.88 ± 0.3% | 523.62 ± 0.3% | 50.04 ± 1.5% | 502.96 ± 15.3% | 1240.51 ± 7.3% | 24345.37 ± 0.4% | 383.53 ± 2.0% | 0.96 | 1.00 | 7.65 | 0.76 |
| literal: a word, second text | 10 | 635.36 ± 0.6% | 695.16 ± 21.7% | 1153.05 ± 0.6% | 528.88 ± 2.4% | 649.45 ± 2.2% | 1335.74 ± 1.0% | 29599.04 ± 1.5% | 635.16 ± 1.0% | 0.91 | 1.00 | 1.20 | 0.98 |
| class: two capitalized words | 23 | 507.46 ± 0.9% | 544.57 ± 1.3% | 790.78 ± 1.6% | 121.69 ± 1.0% | 595.93 ± 1.4% | 1234.68 ± 14.6% | 7848.65 ± 5.7% | 508.76 ± 0.9% | 0.93 | 1.00 | 4.17 | 0.85 |
| class: a word that ends in ing | 9 | 621.14 ± 3.8% | 704.06 ± 19.7% | 1228.14 ± 0.6% | 149.35 ± 1.2% | 859.79 ± 10.5% | 1860.75 ± 6.4% | 19043.06 ± 8.2% | 622.68 ± 0.1% | 0.88 | 1.00 | 4.16 | 0.72 |
| class: a word in capitals | 16 | 570.52 ± 0.9% | 616.82 ± 0.2% | 995.44 ± 0.4% | 155.15 ± 1.2% | 892.48 ± 2.2% | 1730.25 ± 1.3% | 10494.26 ± 0.5% | 571.06 ± 0.5% | 0.92 | 1.00 | 3.68 | 0.64 |
| class: a number | 6 | 695.98 ± 0.2% | 767.83 ± 0.3% | 1418.15 ± 0.5% | 46.69 ± 17.5% | 1644.97 ± 1.8% | 2982.00 ± 12.7% | 25819.72 ± 1.5% | 695.12 ± 0.4% | 0.91 | 1.00 | 14.91 | 0.42 |
| class: two capitalized words, second text | 23 | 508.84 ± 1.3% | 546.99 ± 1.5% | 800.23 ± 18.1% | 121.77 ± 0.8% | 597.87 ± 1.5% | 1270.59 ± 0.9% | 7855.67 ± 0.6% | 509.00 ± 0.8% | 0.93 | 1.00 | 4.18 | 0.85 |
| other: a word between two words | 13 | 605.95 ± 0.2% | 632.31 ± 0.4% | 991.72 ± 2.0% | 158.35 ± 0.6% | 580.64 ± 1.8% | 1305.89 ± 3.9% | 17143.24 ± 1.6% | 606.64 ± 1.3% | 0.96 | 1.00 | 3.83 | 1.04 |
| other: a number before a unit, second text | 15 | 432.58 ± 0.6% | 481.57 ± 1.6% | 691.00 ± 3.2% | 43.97 ± 1.2% | 721.72 ± 1.2% | 1433.80 ± 9.4% | 16818.80 ± 1.6% | 432.83 ± 0.3% | 0.90 | 1.00 | 9.84 | 0.60 |
| other: a heading's start tag | 13 | 389.60 ± 0.7% | 398.51 ± 1.4% | 528.39 ± 0.4% | 48.90 ± 8.6% | 692.07 ± 22.3% | 1400.26 ± 7.8% | 20507.46 ± 0.4% | 389.77 ± 2.8% | 0.98 | 1.00 | 7.97 | 0.56 |
| other: a whole word | 11 | 619.99 ± 0.6% | 658.68 ± 0.7% | 1055.27 ± 0.8% | 141.48 ± 0.6% | 676.85 ± 0.6% | 1368.90 ± 20.7% | 29513.71 ± 1.8% | 620.35 ± 0.7% | 0.94 | 1.00 | 4.38 | 0.92 |
| other: a line's first word, second text | 17 | 572.23 ± 0.8% | 622.43 ± 0.9% | 998.54 ± 2.1% | 147.78 ± 0.4% | 799.65 ± 0.8% | refused | refused | 573.41 ± 15.3% | 0.92 | 1.00 | 3.87 | 0.72 |
| other: fourteen octets before an x | 16 | 107.40 ± 1.9% | 156.80 ± 0.7% | 181.14 ± 0.7% | 18.14 ± 2.5% | 519.56 ± 5.2% | 574.62 ± 1.3% | 15624.53 ± 1.5% | 107.58 ± 0.5% | 0.68 | 1.00 | 5.92 | 0.21 |
| other: a Greek word | 8 | 468.98 ± 1.1% | 651.83 ± 2.4% | 1103.68 ± 3.9% | 63.18 ± 7.1% | 1596.29 ± 6.2% | 2776.20 ± 19.3% | refused | 470.10 ± 0.8% | 0.72 | 1.00 | 7.42 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 53748.11 ± 0.4% | not timed | not timed | 33564.32 ± 0.8% | 2769.10 ± 4.5% | not timed | not timed | 53800.34 ± 0.3% | | 1.00 | 1.60 | 19.41 |
| 01-literal/sherlock-casei-en | 522 | 43118.94 ± 0.7% | not timed | not timed | 9025.32 ± 17.9% | 33.75 ± 2.7% | not timed | not timed | 42909.14 ± 2.4% | | 1.00 | 4.78 | 1277.48 |
| 01-literal/sherlock-ru | 724 | 54989.79 ± 5.6% | not timed | not timed | 34547.28 ± 1.4% | 1277.76 ± 6.5% | not timed | not timed | 54909.17 ± 9.1% | | 1.00 | 1.59 | 43.04 |
| 01-literal/sherlock-casei-ru | 746 | 12058.00 ± 0.8% | not timed | not timed | 7796.77 ± 1.2% | 37.80 ± 1.7% | not timed | not timed | 12134.31 ± 0.4% | | 0.99 | 1.55 | 318.98 |
| 01-literal/sherlock-zh | 30 | 59103.33 ± 0.6% | not timed | not timed | 43070.55 ± 0.9% | 1630.20 ± 2.7% | not timed | not timed | 59283.57 ± 0.5% | | 1.00 | 1.37 | 36.26 |
| 02-literal-alternate/sherlock-en | 714 | 14135.78 ± 0.3% | not timed | not timed | 10883.82 ± 21.0% | 18.67 ± 18.8% | not timed | not timed | 14164.13 ± 0.8% | | 1.00 | 1.30 | 757.23 |
| 02-literal-alternate/sherlock-casei-en | 725 | 5079.05 ± 3.6% | not timed | not timed | 2299.77 ± 11.1% | 12.11 ± 8.4% | not timed | not timed | 5061.35 ± 3.9% | | 1.00 | 2.21 | 419.38 |
| 02-literal-alternate/sherlock-ru | 899 | 10604.80 ± 2.6% | not timed | not timed | 9734.76 ± 0.8% | 25.39 ± 3.9% | not timed | not timed | 10605.55 ± 15.8% | | 1.00 | 1.09 | 417.61 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2468.44 ± 2.9% | not timed | not timed | 1107.92 ± 0.7% | 10.63 ± 0.5% | not timed | not timed | 2521.56 ± 3.5% | | 0.98 | 2.23 | 232.24 |
| 02-literal-alternate/sherlock-zh | 207 | 19964.57 ± 0.5% | not timed | not timed | 12664.81 ± 0.1% | 35.44 ± 0.6% | not timed | not timed | 19931.72 ± 4.2% | | 1.00 | 1.58 | 563.28 |
| 03-date/ascii | 111817 | 143.54 ± 1.8% | not timed | not timed | 99.08 ± 0.1% | 0.22 ± 2.8% | not timed | not timed | 145.54 ± 17.3% | | 0.99 | 1.45 | 639.36 |
| 04-ruff-noqa/real | 84 | 502.52 ± 0.1% | not timed | not timed | 509.29 ± 0.3% | 19.61 ± 2.3% | not timed | not timed | 501.85 ± 7.4% | | 1.00 | 0.99 | 25.62 |
| 04-ruff-noqa/tweaked | 44 | 913.03 ± 0.6% | not timed | not timed | 509.31 ± 0.4% | 364.57 ± 6.8% | not timed | not timed | 914.62 ± 0.2% | | 1.00 | 1.79 | 2.50 |
| 05-lexer-veryl/single | 124800 | 4.35 ± 0.9% | not timed | not timed | 5.45 ± 1.4% | 0.26 ± 8.2% | not timed | not timed | 4.43 ± 2.2% | | 0.98 | 0.80 | 16.86 |
| 06-cloud-flare-redos/original | 107 | 458.06 ± 0.8% | not timed | not timed | 226.08 ± 0.9% | 25.78 ± 3.0% | not timed | not timed | 458.41 ± 0.9% | | 1.00 | 2.03 | 17.77 |
| 06-cloud-flare-redos/simplified-short | 102 | 449.73 ± 0.1% | not timed | not timed | 236.26 ± 0.4% | 27.79 ± 1.1% | not timed | not timed | 459.28 ± 0.8% | | 0.98 | 1.90 | 16.18 |
| 06-cloud-flare-redos/simplified-long | 10000 | 583.83 ± 0.5% | not timed | not timed | 258.42 ± 0.4% | 29.70 ± 0.5% | not timed | not timed | 584.12 ± 0.2% | | 1.00 | 2.26 | 19.66 |
| 07-unicode-character-data/parse-line | 558784 | 247.84 ± 0.7% | not timed | not timed | 202.23 ± 1.4% | 47.18 ± 2.4% | not timed | not timed | 248.41 ± 21.6% | | 1.00 | 1.23 | 5.25 |
| 08-words/all-english | 56691 | 130.94 ± 1.1% | not timed | not timed | 83.77 ± 0.5% | 12.65 ± 27.4% | not timed | not timed | 127.28 ± 0.7% | | 1.03 | 1.56 | 10.35 |
| 08-words/long-english | 839 | 619.27 ± 1.2% | not timed | not timed | 584.77 ± 0.3% | 35.21 ± 14.1% | not timed | not timed | 619.42 ± 0.7% | | 1.00 | 1.06 | 17.59 |
| 09-aws-keys/full | 0 | 1080.59 ± 0.3% | not timed | not timed | 537.37 ± 0.7% | 66.06 ± 6.7% | not timed | not timed | 1079.64 ± 0.4% | | 1.00 | 2.01 | 16.36 |
| 09-aws-keys/quick | 0 | 1217.41 ± 1.4% | not timed | not timed | 959.91 ± 0.5% | 407.23 ± 7.4% | not timed | not timed | 1218.70 ± 0.2% | | 1.00 | 1.27 | 2.99 |
| 10-bounded-repeat/letters-en | 1833 | 680.55 ± 0.7% | not timed | not timed | 555.36 ± 1.0% | 22.70 ± 1.0% | not timed | not timed | 680.03 ± 0.6% | | 1.00 | 1.23 | 29.97 |
| 10-bounded-repeat/letters-ru | 3475 | 525.43 ± 0.8% | not timed | not timed | 483.72 ± 0.2% | 24.58 ± 11.5% | not timed | not timed | 522.79 ± 1.7% | | 1.01 | 1.09 | 21.38 |
| 10-bounded-repeat/context | 53 | 109.63 ± 3.3% | not timed | not timed | 70.64 ± 1.8% | 22.51 ± 6.0% | not timed | not timed | 109.53 ± 1.7% | | 1.00 | 1.55 | 4.87 |
| 10-bounded-repeat/capitals | 11 | 640.50 ± 7.9% | not timed | not timed | 604.89 ± 0.1% | 40.25 ± 9.4% | not timed | not timed | 640.58 ± 8.3% | | 1.00 | 1.06 | 15.91 |
| 11-unstructured-to-json/extract | 600 | 70.90 ± 5.8% | not timed | not timed | 81.14 ± 0.5% | 49.94 ± 0.5% | not timed | not timed | 73.37 ± 4.5% | | 0.97 | 0.87 | 1.42 |
| 12-dictionary/single | 1 | 509.17 ± 2.8% | not timed | not timed | 479.01 ± 0.1% | 0.38 ± 8.0% | not timed | not timed | 513.68 ± 1.4% | | 0.99 | 1.06 | 1351.82 |
| 14-quadratic/1x | 100 | 28.02 ± 1.8% | not timed | not timed | 12.15 ± 8.4% | 1.02 ± 18.3% | not timed | not timed | 27.82 ± 13.0% | | 1.01 | 2.31 | 27.55 |
| 14-quadratic/2x | 200 | 25.13 ± 3.3% | not timed | not timed | 6.13 ± 0.1% | 0.50 ± 1.5% | not timed | not timed | 25.14 ± 1.6% | | 1.00 | 4.10 | 50.41 |
| 14-quadratic/10x | 1000 | 14.90 ± 1.7% | not timed | not timed | 1.22 ± 0.2% | 0.12 ± 1.7% | not timed | not timed | 14.85 ± 0.6% | | 1.00 | 12.25 | 124.37 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.24 ± 1.7% | not timed | not timed | 0.48 ± 1.3% | 0.63 ± 6.9% | not timed | not timed | 1.24 ± 9.5% | | 1.00 | 2.60 | 1.95 |
| 04-ruff-noqa/compile-real | 1 | 119.41 ± 7.2% | not timed | not timed | 17.67 ± 22.2% | 167.57 ± 4.5% | not timed | not timed | 120.07 ± 6.6% | | 0.99 | 6.76 | 0.71 |
| 05-lexer-veryl/compile-single | 1 | 15.95 ± 1.5% | not timed | not timed | 3.00 ± 14.3% | 7.76 ± 2.8% | not timed | not timed | 15.97 ± 1.7% | | 1.00 | 5.32 | 2.06 |
| 07-unicode-character-data/compile | 1 | 130.08 ± 0.4% | not timed | not timed | 30.64 ± 0.4% | 43.89 ± 22.6% | not timed | not timed | 130.86 ± 2.5% | | 0.99 | 4.25 | 2.96 |
| 09-aws-keys/compile-full | 1 | 55.19 ± 14.3% | not timed | not timed | 10.03 ± 0.5% | 26.48 ± 4.5% | not timed | not timed | 55.23 ± 14.6% | | 1.00 | 5.50 | 2.08 |
| 09-aws-keys/compile-quick | 1 | 188.05 ± 3.0% | not timed | not timed | 58.34 ± 1.5% | 145.61 ± 5.7% | not timed | not timed | 189.75 ± 8.1% | | 0.99 | 3.22 | 1.29 |
| 10-bounded-repeat/compile-context | 1 | 58.00 ± 4.8% | not timed | not timed | 13.84 ± 0.7% | 19.82 ± 4.0% | not timed | not timed | 55.89 ± 0.5% | | 1.04 | 4.19 | 2.93 |
| 10-bounded-repeat/compile-capitals | 1 | 86.29 ± 5.5% | not timed | not timed | 10.41 ± 3.4% | 28.87 ± 1.8% | not timed | not timed | 87.04 ± 0.4% | | 0.99 | 8.29 | 2.99 |
| 11-unstructured-to-json/compile | 1 | 194.62 ± 4.6% | not timed | not timed | 47.70 ± 5.5% | 73.88 ± 8.4% | not timed | not timed | 194.11 ± 23.3% | | 1.00 | 4.08 | 2.63 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.1% | not timed | not timed | 0.08 ± 1.4% | 0.10 ± 15.7% | not timed | not timed | 0.34 ± 1.4% | | 1.00 | 4.33 | 3.35 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.12 ± 4.3% | not timed | not timed | 6.84 ± 0.3% | 0.57 ± 16.5% | not timed | not timed | 7.05 ± 2.1% | | 1.01 | 1.04 | 12.39 |
| dictionary/search/english-10 | 690 | 372.20 ± 6.7% | not timed | not timed | 153.76 ± 3.6% | 0.01 ± 0.8% | not timed | not timed | 370.97 ± 6.5% | | 1.00 | 2.42 | 54198.85 |
| dictionary/search/english-15 | 15 | 508.56 ± 1.5% | not timed | not timed | 482.18 ± 1.3% | 0.36 ± 1.7% | not timed | not timed | 512.76 ± 1.4% | | 0.99 | 1.05 | 1405.33 |
| folly/awyer-inn-busted | 1 | 24107.71 ± 12.8% | not timed | not timed | 131.24 ± 1.0% | 48.51 ± 0.3% | not timed | not timed | 24123.54 ± 3.3% | | 1.00 | 183.69 | 497.00 |
| folly/literal-never-match-rare | 0 | 67843.95 ± 0.3% | not timed | not timed | 46484.72 ± 35.9% | 69293.34 ± 0.8% | not timed | not timed | 67746.56 ± 0.5% | | 1.00 | 1.46 | 0.98 |
| folly/literal-never-match-frequent | 0 | 52932.07 ± 1.3% | not timed | not timed | 46115.19 ± 0.9% | 2582.74 ± 1.0% | not timed | not timed | 53427.14 ± 1.5% | | 0.99 | 1.15 | 20.49 |
| folly/literal-never-match-tricksy | 1 | 27328.67 ± 0.4% | not timed | not timed | 6150.97 ± 0.3% | 1723.36 ± 0.4% | not timed | not timed | 27246.10 ± 1.6% | | 1.00 | 4.44 | 15.86 |
| grep/every-line | 239963 | 1410.88 ± 0.7% | not timed | not timed | 972.70 ± 2.0% | 376.52 ± 15.6% | not timed | not timed | 1408.60 ± 1.9% | | 1.00 | 1.45 | 3.75 |
| grep/long-words-ascii | 5073 | 558.97 ± 0.2% | not timed | not timed | 497.63 ± 0.4% | 51.89 ± 7.3% | not timed | not timed | 557.94 ± 0.2% | | 1.00 | 1.12 | 10.77 |
| imported/leipzig/twain | 811 | 55921.79 ± 3.4% | not timed | not timed | 42579.34 ± 1.3% | 13054.63 ± 29.7% | not timed | not timed | 55257.05 ± 3.6% | | 1.01 | 1.31 | 4.28 |
| imported/leipzig/twain-insensitive | 965 | 16438.78 ± 3.1% | not timed | not timed | 13354.90 ± 0.2% | 44.39 ± 2.0% | not timed | not timed | 16380.54 ± 3.0% | | 1.00 | 1.23 | 370.37 |
| imported/leipzig/shing | 1540 | 29350.78 ± 2.0% | not timed | not timed | 21777.18 ± 2.9% | 37.94 ± 4.7% | not timed | not timed | 29198.65 ± 4.6% | | 1.01 | 1.35 | 773.67 |
| imported/leipzig/huck-saw | 262 | 24604.32 ± 15.0% | not timed | not timed | 18661.09 ± 0.8% | 35.32 ± 4.3% | not timed | not timed | 24560.65 ± 0.7% | | 1.00 | 1.32 | 696.64 |
| imported/leipzig/word-ending-nn | 262 | 609.18 ± 0.3% | not timed | not timed | 604.04 ± 0.1% | 27.56 ± 1.0% | not timed | not timed | 609.60 ± 0.2% | | 1.00 | 1.01 | 22.10 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11309.44 ± 1.1% | not timed | not timed | 3877.23 ± 5.2% | 12.02 ± 1.4% | not timed | not timed | 11322.04 ± 3.3% | | 1.00 | 2.92 | 941.14 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21288.78 ± 1.2% | not timed | not timed | 17452.10 ± 0.9% | 19.29 ± 2.0% | not timed | not timed | 21368.20 ± 1.0% | | 1.00 | 1.22 | 1103.37 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5475.24 ± 1.2% | not timed | not timed | 790.85 ± 0.3% | 12.03 ± 1.0% | not timed | not timed | 5486.70 ± 0.7% | | 1.00 | 6.92 | 455.14 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17291.80 ± 12.9% | not timed | not timed | 602.09 ± 0.3% | 12.48 ± 0.7% | not timed | not timed | 17344.49 ± 2.1% | | 1.00 | 28.72 | 1385.11 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16545.30 ± 3.9% | not timed | not timed | 602.67 ± 0.1% | 10.37 ± 1.7% | not timed | not timed | 16484.54 ± 3.7% | | 1.00 | 27.45 | 1595.14 |
| imported/leipzig/tom-river | 2 | 12583.14 ± 2.1% | not timed | not timed | 12605.57 ± 3.5% | 34.69 ± 4.0% | not timed | not timed | 12700.08 ± 3.8% | | 0.99 | 1.00 | 362.70 |
| imported/leipzig/ing | 78424 | 597.82 ± 0.7% | not timed | not timed | 560.17 ± 0.5% | 30.64 ± 3.6% | not timed | not timed | 596.68 ± 0.7% | | 1.00 | 1.07 | 19.51 |
| imported/leipzig/ing-whitespace | 55248 | 1913.27 ± 1.8% | not timed | not timed | 2152.34 ± 0.5% | 22.94 ± 2.9% | not timed | not timed | 1915.58 ± 0.8% | | 1.00 | 0.89 | 83.41 |
| imported/leipzig/awyer-inn | 209 | 10876.45 ± 5.2% | not timed | not timed | 13627.71 ± 1.4% | 25.06 ± 3.1% | not timed | not timed | 10901.98 ± 0.5% | | 1.00 | 0.80 | 433.97 |
| imported/leipzig/quotes-bounded | 8886 | 2293.29 ± 1.1% | not timed | not timed | 3284.43 ± 0.7% | 41.00 ± 0.4% | not timed | not timed | 2301.97 ± 3.4% | | 1.00 | 0.70 | 55.94 |
| imported/leipzig/non-ascii-alternate | 2 | 39966.55 ± 1.7% | not timed | not timed | 19542.31 ± 0.4% | 57.01 ± 1.8% | not timed | not timed | 40063.55 ± 2.9% | | 1.00 | 2.05 | 701.03 |
| imported/leipzig/math-symbols | 69 | 1823.32 ± 6.9% | not timed | not timed | 603.71 ± 0.3% | 39.05 ± 1.9% | not timed | not timed | 1820.05 ± 9.0% | | 1.00 | 3.02 | 46.69 |
| imported/leipzig/bounded-strings-ending-z | 0 | 608.92 ± 0.4% | not timed | not timed | 604.01 ± 0.2% | 25.89 ± 0.4% | not timed | not timed | 609.84 ± 0.2% | | 1.00 | 1.01 | 23.52 |
| imported/lh3lh3-reb/uri | 17549 | 961.83 ± 7.1% | not timed | not timed | 1133.49 ± 1.0% | 30.47 ± 4.5% | not timed | not timed | 959.67 ± 29.4% | | 1.00 | 0.85 | 31.56 |
| imported/lh3lh3-reb/email | 15057 | 1458.46 ± 8.0% | not timed | not timed | 1127.30 ± 0.6% | 32.84 ± 3.4% | not timed | not timed | 1456.89 ± 0.7% | | 1.00 | 1.29 | 44.42 |
| imported/lh3lh3-reb/date | 668 | 1170.36 ± 0.9% | not timed | not timed | 1006.54 ± 0.4% | 53.92 ± 5.9% | not timed | not timed | 1172.71 ± 0.2% | | 1.00 | 1.16 | 21.71 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 757.88 ± 0.6% | not timed | not timed | 432.67 ± 3.9% | 16.77 ± 1.9% | not timed | not timed | 757.28 ± 0.4% | | 1.00 | 1.75 | 45.20 |
| imported/mariomka/email | 92 | 39790.40 ± 0.5% | not timed | not timed | 60303.47 ± 0.4% | 32.96 ± 2.5% | not timed | not timed | 39795.27 ± 1.5% | | 1.00 | 0.66 | 1207.31 |
| imported/mariomka/uri | 5301 | 6662.70 ± 10.1% | not timed | not timed | 7923.75 ± 12.8% | 35.55 ± 1.4% | not timed | not timed | 6673.70 ± 1.7% | | 1.00 | 0.84 | 187.42 |
| imported/mariomka/ip | 5 | 2525.88 ± 2.9% | not timed | not timed | 2324.00 ± 1.1% | 22.91 ± 6.8% | not timed | not timed | 2520.88 ± 2.0% | | 1.00 | 1.09 | 110.26 |
| imported/rsc/no-exponential | 0 | 872.84 ± 33.7% | not timed | not timed | 420.84 ± 13.4% | 26.19 ± 7.6% | not timed | not timed | 809.86 ± 3.6% | | 1.08 | 2.07 | 33.33 |
| imported/rsc/literal | 1 | 2665.58 ± 3.0% | not timed | not timed | 2189.54 ± 0.8% | 229.88 ± 18.4% | not timed | not timed | 2696.98 ± 3.6% | | 0.99 | 1.22 | 11.60 |
| imported/rsc/not-literal | 2 | 1075.70 ± 14.2% | not timed | not timed | 850.93 ± 0.8% | 54.55 ± 0.5% | not timed | not timed | 1078.48 ± 30.1% | | 1.00 | 1.26 | 19.72 |
| imported/rsc/match-class | 1 | 2001.46 ± 23.0% | not timed | not timed | 1818.45 ± 2.4% | 68.24 ± 7.3% | not timed | not timed | 1999.50 ± 12.5% | | 1.00 | 1.10 | 29.33 |
| imported/rsc/match-class-in-range | 1 | 1997.86 ± 5.3% | not timed | not timed | 3344.47 ± 0.7% | 70.30 ± 2.1% | not timed | not timed | 1976.88 ± 1.0% | | 1.01 | 0.60 | 28.42 |
| imported/rsc/match-class-unicode | 1 | 575.05 ± 1.4% | not timed | not timed | 517.75 ± 0.3% | 83.01 ± 7.5% | not timed | not timed | 575.31 ± 1.9% | | 1.00 | 1.11 | 6.93 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1511.16 ± 0.2% | not timed | not timed | 1122.97 ± 14.1% | 344.25 ± 6.4% | not timed | not timed | 1505.44 ± 24.8% | | 1.00 | 1.35 | 4.39 |
| imported/rsc/anchored-literal-long-non-match | 0 | 22667.78 ± 0.2% | not timed | not timed | 16984.43 ± 0.3% | 5152.73 ± 1.3% | not timed | not timed | 22627.32 ± 2.4% | | 1.00 | 1.33 | 4.40 |
| imported/rsc/anchored-literal-short-match | 4 | 768.11 ± 3.0% | not timed | not timed | 550.95 ± 1.2% | 107.89 ± 9.6% | not timed | not timed | 781.99 ± 2.5% | | 0.98 | 1.39 | 7.12 |
| imported/rsc/anchored-literal-long-match | 4 | 11618.39 ± 2.3% | not timed | not timed | 8364.77 ± 3.7% | 1662.40 ± 5.9% | not timed | not timed | 11784.30 ± 6.3% | | 0.99 | 1.39 | 6.99 |
| imported/rsc/one-pass-short | 17 | 525.26 ± 2.2% | not timed | not timed | 258.51 ± 6.3% | 35.47 ± 12.8% | not timed | not timed | 529.14 ± 7.8% | | 0.99 | 2.03 | 14.81 |
| imported/rsc/one-pass-short-not | 17 | 322.43 ± 2.6% | not timed | not timed | 271.35 ± 0.7% | 37.28 ± 16.4% | not timed | not timed | 320.81 ± 12.2% | | 1.01 | 1.19 | 8.65 |
| imported/rsc/one-pass-long-prefix | 26 | 462.39 ± 3.4% | not timed | not timed | 322.58 ± 0.4% | 121.82 ± 13.0% | not timed | not timed | 457.63 ± 2.1% | | 1.01 | 1.43 | 3.80 |
| imported/rsc/one-pass-long-prefix-not | 26 | 468.05 ± 2.3% | not timed | not timed | 322.80 ± 0.8% | 86.18 ± 12.4% | not timed | not timed | 452.20 ± 15.6% | | 1.04 | 1.45 | 5.43 |
| imported/rsc/long-needle1 | 31 | 68876.90 ± 0.1% | not timed | not timed | 45874.17 ± 0.2% | 4.24 ± 1.4% | not timed | not timed | 68768.90 ± 0.5% | | 1.00 | 1.50 | 16226.48 |
| imported/rsc/long-needle2 | 31 | 68784.90 ± 1.5% | not timed | not timed | 227.14 ± 0.3% | 4.21 ± 1.4% | not timed | not timed | 68777.92 ± 0.7% | | 1.00 | 302.82 | 16355.69 |
| imported/rsc/easy0-32 | 26 | 1872.60 ± 3.6% | not timed | not timed | 1919.06 ± 13.1% | 162.27 ± 19.3% | not timed | not timed | 1872.96 ± 17.0% | | 1.00 | 0.98 | 11.54 |
| imported/rsc/easy0-1k | 26 | 21159.55 ± 3.4% | not timed | not timed | 20589.63 ± 0.2% | 2450.18 ± 13.9% | not timed | not timed | 21046.61 ± 2.9% | | 1.01 | 1.03 | 8.64 |
| imported/rsc/easy0-32k | 26 | 65811.97 ± 0.4% | not timed | not timed | 43938.03 ± 0.5% | 26363.29 ± 25.8% | not timed | not timed | 65517.84 ± 1.6% | | 1.00 | 1.50 | 2.50 |
| imported/rsc/easy0-1mb | 26 | 73817.93 ± 6.6% | not timed | not timed | 45863.50 ± 0.5% | 67920.89 ± 4.4% | not timed | not timed | 73946.42 ± 1.0% | | 1.00 | 1.61 | 1.09 |
| imported/rsc/easy1-32 | 19 | 900.81 ± 2.6% | not timed | not timed | 768.20 ± 0.7% | 156.57 ± 11.2% | not timed | not timed | 893.39 ± 3.1% | | 1.01 | 1.17 | 5.75 |
| imported/rsc/easy1-1k | 19 | 18407.34 ± 3.4% | not timed | not timed | 15370.01 ± 0.4% | 2603.81 ± 12.4% | not timed | not timed | 18236.34 ± 1.8% | | 1.01 | 1.20 | 7.07 |
| imported/rsc/easy1-32k | 19 | 583181.98 ± 1.9% | not timed | not timed | 492352.03 ± 1.1% | 29158.64 ± 18.9% | not timed | not timed | 574602.05 ± 0.7% | | 1.01 | 1.18 | 20.00 |
| imported/rsc/easy1-1mb | 19 | 18550412.33 ± 1.6% | not timed | not timed | 15711796.55 ± 1.1% | 67832.95 ± 0.5% | not timed | not timed | 18322054.36 ± 2.0% | | 1.01 | 1.18 | 273.47 |
| imported/rsc/medium-32 | 27 | 851.03 ± 1.9% | not timed | not timed | 743.50 ± 0.9% | 82.46 ± 14.1% | not timed | not timed | 841.81 ± 0.5% | | 1.01 | 1.14 | 10.32 |
| imported/rsc/medium-1k | 27 | 15204.97 ± 1.0% | not timed | not timed | 13156.23 ± 0.9% | 83.27 ± 0.7% | not timed | not timed | 15028.43 ± 0.5% | | 1.01 | 1.16 | 182.59 |
| imported/rsc/medium-32k | 27 | 474685.16 ± 0.8% | not timed | not timed | 413175.64 ± 0.2% | 53.74 ± 1.1% | not timed | not timed | 470263.77 ± 0.5% | | 1.01 | 1.15 | 8832.42 |
| imported/rsc/medium-1mb | 27 | 15216325.47 ± 0.8% | not timed | not timed | 13137378.58 ± 0.4% | 54.39 ± 1.2% | not timed | not timed | 15011818.72 ± 0.4% | | 1.01 | 1.16 | 279779.80 |
| imported/rsc/hard-32 | 58 | 450.10 ± 0.5% | not timed | not timed | 392.49 ± 1.4% | 52.28 ± 7.2% | not timed | not timed | 446.53 ± 2.1% | | 1.01 | 1.15 | 8.61 |
| imported/rsc/hard-1k | 27 | 14732.39 ± 0.5% | not timed | not timed | 13077.75 ± 0.2% | 44.85 ± 1.2% | not timed | not timed | 14559.72 ± 4.0% | | 1.01 | 1.13 | 328.48 |
| imported/rsc/hard-32k | 27 | 461119.04 ± 1.2% | not timed | not timed | 406230.73 ± 0.6% | 32.22 ± 0.6% | not timed | not timed | 455015.80 ± 0.7% | | 1.01 | 1.14 | 14312.56 |
| imported/rsc/hard-1mb | 51 | 8915999.85 ± 0.9% | not timed | not timed | 7804968.34 ± 0.9% | 33.07 ± 22.2% | not timed | not timed | 8882141.88 ± 0.4% | | 1.00 | 1.14 | 269638.61 |
| imported/rsc/reallyhard0-32 | 58 | 285.90 ± 0.3% | not timed | not timed | 245.20 ± 0.6% | 53.19 ± 6.1% | not timed | not timed | 285.05 ± 2.3% | | 1.00 | 1.17 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 592.50 ± 2.1% | not timed | not timed | 580.95 ± 0.3% | 44.97 ± 9.3% | not timed | not timed | 593.10 ± 0.2% | | 1.00 | 1.02 | 13.17 |
| imported/rsc/reallyhard0-32k | 27 | 609.04 ± 0.1% | not timed | not timed | 602.80 ± 0.2% | 32.83 ± 0.1% | not timed | not timed | 609.24 ± 1.4% | | 1.00 | 1.01 | 18.55 |
| imported/rsc/reallyhard0-1mb | 51 | 609.88 ± 0.5% | not timed | not timed | 603.93 ± 0.4% | 33.16 ± 0.6% | not timed | not timed | 610.07 ± 0.5% | | 1.00 | 1.01 | 18.39 |
| imported/rsc/reallyreallyhard0-32 | 47 | 335.45 ± 15.4% | not timed | not timed | 209.64 ± 0.5% | 66.50 ± 5.9% | not timed | not timed | 338.30 ± 12.4% | | 0.99 | 1.60 | 5.04 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7848.04 ± 0.3% | not timed | not timed | 7698.89 ± 0.4% | 36.92 ± 3.3% | not timed | not timed | 7869.51 ± 1.4% | | 1.00 | 1.02 | 212.54 |
| imported/rsc/reallyreallyhard0-32k | 16 | 52296.79 ± 24.7% | not timed | not timed | 37016.23 ± 0.2% | 26.81 ± 0.6% | not timed | not timed | 52020.49 ± 0.5% | | 1.01 | 1.41 | 1950.62 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 65407.51 ± 0.7% | not timed | not timed | 45438.85 ± 5.3% | 27.08 ± 3.8% | not timed | not timed | 65668.41 ± 1.0% | | 1.00 | 1.44 | 2414.99 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 328.30 ± 1.5% | not timed | not timed | 167.21 ± 3.6% | 65.57 ± 11.4% | not timed | not timed | 326.70 ± 4.5% | | 1.00 | 1.96 | 5.01 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6251.67 ± 3.9% | not timed | not timed | 7533.87 ± 0.3% | 36.81 ± 33.8% | not timed | not timed | 6257.56 ± 15.5% | | 1.00 | 0.83 | 169.82 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 48171.21 ± 0.6% | not timed | not timed | 37203.82 ± 0.6% | 27.09 ± 0.4% | not timed | not timed | 48109.02 ± 0.4% | | 1.00 | 1.29 | 1778.32 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 65327.75 ± 0.6% | not timed | not timed | 45961.40 ± 34.1% | 27.15 ± 4.0% | not timed | not timed | 65362.03 ± 1.2% | | 1.00 | 1.42 | 2406.36 |
| imported/sherlock/name-sherlock | 776 | 52427.72 ± 26.4% | not timed | not timed | 40475.44 ± 3.7% | 12708.92 ± 27.5% | not timed | not timed | 52920.10 ± 1.4% | | 0.99 | 1.30 | 4.13 |
| imported/sherlock/name-holmes | 2766 | 29793.64 ± 1.1% | not timed | not timed | 30084.58 ± 2.4% | 4119.29 ± 37.7% | not timed | not timed | 29989.52 ± 1.8% | | 0.99 | 0.99 | 7.23 |
| imported/sherlock/name-sherlock-holmes | 1365 | 53285.12 ± 1.7% | not timed | not timed | 40577.38 ± 1.4% | 10568.66 ± 29.3% | not timed | not timed | 53308.79 ± 1.1% | | 1.00 | 1.31 | 5.04 |
| imported/sherlock/name-sherlock-casei | 816 | 47113.71 ± 0.3% | not timed | not timed | 11562.60 ± 0.6% | 33.82 ± 2.5% | not timed | not timed | 47167.12 ± 0.6% | | 1.00 | 4.07 | 1393.24 |
| imported/sherlock/name-holmes-casei | 2802 | 23636.25 ± 0.3% | not timed | not timed | 7606.17 ± 0.9% | 44.58 ± 13.1% | not timed | not timed | 23667.51 ± 2.7% | | 1.00 | 3.11 | 530.23 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 37760.65 ± 2.1% | not timed | not timed | 11206.57 ± 0.2% | 33.98 ± 2.0% | not timed | not timed | 37830.27 ± 0.4% | | 1.00 | 3.37 | 1111.26 |
| imported/sherlock/name-whitespace | 1461 | 28308.11 ± 1.6% | not timed | not timed | 28048.13 ± 0.1% | 9733.07 ± 32.9% | not timed | not timed | 28255.26 ± 22.1% | | 1.00 | 1.01 | 2.91 |
| imported/sherlock/name-alt1 | 1142 | 29091.68 ± 12.3% | not timed | not timed | 29410.64 ± 6.4% | 5612.96 ± 26.7% | not timed | not timed | 29209.73 ± 0.3% | | 1.00 | 0.99 | 5.18 |
| imported/sherlock/name-alt2 | 3542 | 17879.25 ± 0.4% | not timed | not timed | 10066.47 ± 0.2% | 35.64 ± 18.1% | not timed | not timed | 17863.38 ± 0.1% | | 1.00 | 1.78 | 501.68 |
| imported/sherlock/name-alt3 | 4507 | 11830.73 ± 7.9% | not timed | not timed | 9188.75 ± 0.3% | 11.21 ± 0.9% | not timed | not timed | 11821.99 ± 1.2% | | 1.00 | 1.29 | 1055.64 |
| imported/sherlock/name-alt3-casei | 4593 | 3573.00 ± 2.9% | not timed | not timed | 1309.40 ± 0.3% | 7.43 ± 1.4% | not timed | not timed | 3583.96 ± 3.4% | | 1.00 | 2.73 | 480.75 |
| imported/sherlock/name-alt4 | 3686 | 9952.16 ± 0.7% | not timed | not timed | 7907.50 ± 17.0% | 36.01 ± 1.5% | not timed | not timed | 9927.95 ± 0.3% | | 1.00 | 1.26 | 276.33 |
| imported/sherlock/name-alt4-casei | 4254 | 5429.87 ± 15.4% | not timed | not timed | 4473.52 ± 7.9% | 20.75 ± 1.1% | not timed | not timed | 5453.07 ± 1.3% | | 1.00 | 1.21 | 261.63 |
| imported/sherlock/name-alt5 | 4028 | 14767.33 ± 40.0% | not timed | not timed | 9670.43 ± 0.3% | 24.80 ± 0.9% | not timed | not timed | 14822.84 ± 2.1% | | 1.00 | 1.53 | 595.49 |
| imported/sherlock/name-alt5-casei | 4104 | 6974.30 ± 3.9% | not timed | not timed | 2996.36 ± 0.3% | 15.46 ± 0.6% | not timed | not timed | 6967.26 ± 0.7% | | 1.00 | 2.33 | 451.02 |
| imported/sherlock/no-match-uncommon | 0 | 68717.41 ± 0.7% | not timed | not timed | 57958.14 ± 0.4% | 58219.82 ± 1.3% | not timed | not timed | 68778.78 ± 19.1% | | 1.00 | 1.19 | 1.18 |
| imported/sherlock/no-match-common | 0 | 67123.45 ± 1.1% | not timed | not timed | 58099.34 ± 3.4% | 2143.45 ± 0.6% | not timed | not timed | 67205.05 ± 10.9% | | 1.00 | 1.16 | 31.32 |
| imported/sherlock/no-match-really-common | 0 | 52276.69 ± 0.1% | not timed | not timed | 49755.29 ± 7.1% | 2147.69 ± 9.0% | not timed | not timed | 52240.91 ± 0.2% | | 1.00 | 1.05 | 24.34 |
| imported/sherlock/the-lower | 21654 | 3280.20 ± 13.0% | not timed | not timed | 4596.52 ± 3.0% | 280.81 ± 28.7% | not timed | not timed | 3310.30 ± 11.9% | | 0.99 | 0.71 | 11.68 |
| imported/sherlock/the-upper | 2223 | 22130.54 ± 11.5% | not timed | not timed | 29107.12 ± 2.5% | 3038.42 ± 18.4% | not timed | not timed | 22452.58 ± 1.5% | | 0.99 | 0.76 | 7.28 |
| imported/sherlock/the-casei | 23961 | 2996.51 ± 11.8% | not timed | not timed | 1350.11 ± 1.6% | 41.27 ± 25.0% | not timed | not timed | 3000.02 ± 0.8% | | 1.00 | 2.22 | 72.61 |
| imported/sherlock/everything-greedy | 581881 | 291.12 ± 1.1% | not timed | not timed | 169.84 ± 20.2% | 30.80 ± 22.4% | not timed | not timed | 294.34 ± 0.7% | | 0.99 | 1.71 | 9.45 |
| imported/sherlock/everything-greedy-nl | 594933 | 510.81 ± 0.2% | not timed | not timed | 224.87 ± 0.8% | 34.68 ± 1.2% | not timed | not timed | 511.24 ± 0.3% | | 1.00 | 2.27 | 14.73 |
| imported/sherlock/letters | 447175 | 60.79 ± 34.4% | not timed | not timed | 33.63 ± 0.5% | 5.55 ± 25.6% | not timed | not timed | 65.65 ± 9.9% | | 0.93 | 1.81 | 10.96 |
| imported/sherlock/letters-upper | 14180 | 446.47 ± 1.1% | not timed | not timed | 369.84 ± 0.6% | 31.34 ± 29.8% | not timed | not timed | 447.71 ± 0.3% | | 1.00 | 1.21 | 14.25 |
| imported/sherlock/letters-lower | 432995 | 67.04 ± 1.8% | not timed | not timed | 34.47 ± 1.1% | 7.96 ± 6.5% | not timed | not timed | 67.35 ± 1.1% | | 1.00 | 1.94 | 8.42 |
| imported/sherlock/words | 447639 | 122.64 ± 1.2% | not timed | not timed | 83.20 ± 0.5% | 15.56 ± 15.1% | not timed | not timed | 122.59 ± 0.7% | | 1.00 | 1.47 | 7.88 |
| imported/sherlock/before-holmes | 4073 | 13436.56 ± 0.2% | not timed | not timed | 13298.15 ± 0.8% | 25.90 ± 0.3% | not timed | not timed | 13661.90 ± 0.4% | | 0.98 | 1.01 | 518.81 |
| imported/sherlock/before-after-holmes | 2593 | 13250.49 ± 0.2% | not timed | not timed | 14934.73 ± 1.1% | 25.90 ± 28.0% | not timed | not timed | 13258.24 ± 0.2% | | 1.00 | 0.89 | 511.68 |
| imported/sherlock/holmes-cochar-watson | 150 | 10076.66 ± 9.4% | not timed | not timed | 7649.20 ± 0.8% | 35.24 ± 0.4% | not timed | not timed | 10080.53 ± 0.4% | | 1.00 | 1.32 | 285.95 |
| imported/sherlock/holmes-coword-watson | 14309 | 1272.60 ± 0.8% | not timed | not timed | 1233.22 ± 0.1% | 7.63 ± 0.3% | not timed | not timed | 1272.41 ± 0.5% | | 1.00 | 1.03 | 166.70 |
| imported/sherlock/quotes | 14437 | 1522.38 ± 0.4% | not timed | not timed | 2190.71 ± 3.0% | 37.71 ± 18.2% | not timed | not timed | 1521.72 ± 7.3% | | 1.00 | 0.69 | 40.37 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 35232.95 ± 2.0% | not timed | not timed | 31592.45 ± 1.6% | 40.30 ± 20.9% | not timed | not timed | 35101.56 ± 3.4% | | 1.00 | 1.12 | 874.17 |
| imported/sherlock/word-ending-n | 35297 | 472.94 ± 0.8% | not timed | not timed | 403.40 ± 0.4% | 25.86 ± 26.9% | not timed | not timed | 472.95 ± 5.5% | | 1.00 | 1.17 | 18.29 |
| imported/sherlock/repeated-class-negation | 2130 | 16626.41 ± 0.4% | not timed | not timed | 16666.92 ± 0.3% | 12.35 ± 13.5% | not timed | not timed | 16735.27 ± 10.6% | | 0.99 | 1.00 | 1346.26 |
| imported/sherlock/ing-suffix | 20547 | 569.82 ± 2.4% | not timed | not timed | 512.97 ± 2.9% | 30.96 ± 33.4% | not timed | not timed | 571.30 ± 3.1% | | 1.00 | 1.11 | 18.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1679.18 ± 1.1% | not timed | not timed | 2911.58 ± 0.5% | 22.57 ± 24.0% | not timed | not timed | 1686.03 ± 3.2% | | 1.00 | 0.58 | 74.40 |
| opt/accelerate/whole-line | 239963 | 501.74 ± 0.6% | not timed | not timed | 412.77 ± 0.1% | 80.77 ± 20.4% | not timed | not timed | 501.53 ± 0.5% | | 1.00 | 1.22 | 6.21 |
| opt/accelerate/non-dna | 16745 | 448.97 ± 1.0% | not timed | not timed | 434.29 ± 0.3% | 30.75 ± 35.5% | not timed | not timed | 447.00 ± 0.6% | | 1.00 | 1.03 | 14.60 |
| opt/backtrack/words-english | 40536 | 130.94 ± 21.8% | not timed | not timed | 110.44 ± 1.0% | 21.41 ± 22.4% | not timed | not timed | 135.52 ± 5.7% | | 0.97 | 1.19 | 6.12 |
| opt/fixed-length/too-small-ascii | 0 | 1371.43 ± 0.6% | not timed | not timed | 708.46 ± 0.6% | 123.49 ± 2.6% | not timed | not timed | 1371.92 ± 68.1% | | 1.00 | 1.94 | 11.11 |
| opt/fixed-length/too-big-ascii | 0 | 11188.21 ± 0.4% | not timed | not timed | 6264.84 ± 20.4% | 150.93 ± 20.2% | not timed | not timed | 11198.86 ± 2.1% | | 1.00 | 1.79 | 74.13 |
| opt/fixed-length/go33484-1 | 0 | 2154539.95 ± 0.2% | not timed | not timed | 1207091.21 ± 1.8% | 89881.05 ± 5.6% | not timed | not timed | 2142176.91 ± 16.6% | | 1.01 | 1.78 | 23.97 |
| opt/fixed-length/go33484-2 | 0 | 2156229.65 ± 0.9% | not timed | not timed | 1208791.82 ± 0.4% | 30100.75 ± 1.6% | not timed | not timed | 2156023.41 ± 1.1% | | 1.00 | 1.78 | 71.63 |
| opt/fixed-length/go33484-3 | 0 | 215173.68 ± 1.8% | not timed | not timed | 120242.90 ± 0.5% | 938.05 ± 2.1% | not timed | not timed | 215436.10 ± 5.8% | | 1.00 | 1.79 | 229.38 |
| opt/literal-alt/one-pattern | 1 | 606.48 ± 2.4% | not timed | not timed | 569.01 ± 0.9% | 0.38 ± 3.5% | not timed | not timed | 606.57 ± 2.9% | | 1.00 | 1.07 | 1590.62 |
| opt/onepass/fn-predicate | 916 | 433.10 ± 35.1% | not timed | not timed | 398.83 ± 0.3% | 209.80 ± 15.8% | not timed | not timed | 432.74 ± 1.8% | | 1.00 | 1.09 | 2.06 |
| opt/onepass/first-three-words-english | 35128 | 173.13 ± 2.6% | not timed | not timed | 233.38 ± 0.8% | 84.86 ± 10.7% | not timed | not timed | 175.10 ± 1.4% | | 0.99 | 0.74 | 2.04 |
| opt/prefilter/literal-english | 1 | 69083.84 ± 0.7% | not timed | not timed | 46582.79 ± 0.7% | 27095.15 ± 0.3% | not timed | not timed | 69242.45 ± 0.3% | | 1.00 | 1.48 | 2.55 |
| opt/prefilter/literal-casei-english | 1 | 49287.71 ± 35.0% | not timed | not timed | 14308.01 ± 0.1% | 33.95 ± 2.4% | not timed | not timed | 49539.52 ± 1.2% | | 0.99 | 3.44 | 1451.77 |
| opt/prefilter/literal-russian | 1 | 67641.55 ± 4.1% | not timed | not timed | 46442.19 ± 0.4% | 1807.99 ± 38.8% | not timed | not timed | 67492.18 ± 6.9% | | 1.00 | 1.46 | 37.41 |
| opt/prefilter/literal-casei-russian | 1 | 26167.40 ± 0.2% | not timed | not timed | 11006.22 ± 0.7% | 37.92 ± 0.8% | not timed | not timed | 26174.40 ± 0.2% | | 1.00 | 2.38 | 690.14 |
| opt/prefilter/rust-functions | 948 | 14462.60 ± 12.2% | not timed | not timed | 12929.01 ± 0.5% | 1962.20 ± 6.2% | not timed | not timed | 14520.29 ± 18.1% | | 1.00 | 1.12 | 7.37 |
| opt/reverse-anchored/word-end | 1 | 34981318.51 ± 1.2% | not timed | not timed | 26343919.10 ± 0.4% | 54.43 ± 36.4% | not timed | not timed | 34605745.53 ± 0.4% | | 1.01 | 1.33 | 642717.16 |
| opt/reverse-inner/holmes | 2593 | 13251.59 ± 0.3% | not timed | not timed | 14999.13 ± 0.5% | 25.45 ± 9.5% | not timed | not timed | 13122.41 ± 12.9% | | 1.01 | 0.88 | 520.67 |
| opt/reverse-inner/email | 47 | 82930.75 ± 0.3% | not timed | not timed | 92585.25 ± 0.6% | 35.07 ± 1.1% | not timed | not timed | 82860.41 ± 0.7% | | 1.00 | 0.90 | 2364.81 |
| opt/reverse-inner/factored-prefix | 3542 | 600.16 ± 0.2% | not timed | not timed | 585.95 ± 0.2% | 13.81 ± 0.4% | not timed | not timed | 600.29 ± 0.6% | | 1.00 | 1.02 | 43.46 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23256.70 ± 0.2% | not timed | not timed | 603.07 ± 0.6% | 86.31 ± 1.1% | not timed | not timed | 23262.83 ± 0.2% | | 1.00 | 38.56 | 269.47 |
| opt/reverse-inner/no-quadratic-forward | 0 | 708.93 ± 2.7% | not timed | not timed | 278.53 ± 0.6% | 27.02 ± 0.9% | not timed | not timed | 709.17 ± 2.0% | | 1.00 | 2.55 | 26.24 |
| opt/reverse-suffix/holmes | 4073 | 13430.17 ± 0.5% | not timed | not timed | 13306.16 ± 0.2% | 25.52 ± 27.6% | not timed | not timed | 13685.89 ± 0.3% | | 0.98 | 1.01 | 526.25 |
| opt/reverse-suffix/no-quadratic | 0 | 23263.02 ± 22.9% | not timed | not timed | 604.92 ± 0.3% | 86.29 ± 0.2% | not timed | not timed | 23291.53 ± 0.1% | | 1.00 | 38.46 | 269.60 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 181.65 ± 46.4% | not timed | not timed | 180.81 ± 0.5% | 16.63 ± 18.5% | not timed | not timed | 180.36 ± 1.9% | | 1.01 | 1.00 | 10.92 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 176.62 ± 20.6% | not timed | not timed | 181.71 ± 30.2% | 16.24 ± 17.4% | not timed | not timed | 179.69 ± 0.6% | | 0.98 | 0.97 | 10.87 |
| reported/i1095-word-repetition/unicode-search | 512 | 147.01 ± 30.9% | not timed | not timed | 0.49 ± 0.6% | 120.63 ± 29.1% | not timed | not timed | 147.95 ± 30.9% | | 0.99 | 298.95 | 1.22 |
| reported/i1095-word-repetition/ascii-search | 256 | 304.35 ± 0.2% | not timed | not timed | 284.34 ± 0.4% | 109.76 ± 6.6% | not timed | not timed | 303.96 ± 2.7% | | 1.00 | 1.07 | 2.77 |
| reported/i13-subset-regex/original-ascii | 4094 | 11406.68 ± 0.4% | not timed | not timed | 3925.51 ± 1.2% | 12.04 ± 1.1% | not timed | not timed | 11375.69 ± 1.0% | | 1.00 | 2.91 | 947.15 |
| reported/i13-subset-regex/original-unicode | 4094 | 11381.26 ± 1.3% | not timed | not timed | 204.06 ± 13.6% | 12.07 ± 3.4% | not timed | not timed | 11392.18 ± 0.2% | | 1.00 | 55.77 | 942.61 |
| reported/i13-subset-regex/big-ascii | 1955 | 10527.78 ± 1.3% | not timed | not timed | 54.36 ± 2.3% | 10.36 ± 2.0% | not timed | not timed | 10689.71 ± 3.1% | | 0.98 | 193.65 | 1016.68 |
| reported/i13-subset-regex/big-unicode | 1955 | 10629.88 ± 1.2% | not timed | not timed | 9.60 ± 54.7% | 10.44 ± 2.1% | not timed | not timed | 10747.13 ± 0.5% | | 0.99 | 1107.17 | 1018.15 |
| reported/i13-subset-regex/huge-ascii | 55 | 9861.37 ± 1.3% | not timed | not timed | 8.93 ± 1.2% | 9.42 ± 1.7% | not timed | not timed | 9904.18 ± 7.9% | | 1.00 | 1104.62 | 1047.06 |
| reported/i13-subset-regex/huge-unicode | 55 | 9729.51 ± 1.5% | not timed | not timed | 8.78 ± 1.2% | 9.45 ± 2.6% | not timed | not timed | 9826.94 ± 2.0% | | 0.99 | 1108.05 | 1029.35 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.33 ± 0.8% | not timed | not timed | 8.86 ± 0.5% | 9.40 ± 2.6% | not timed | not timed | 7.33 ± 0.9% | | 1.00 | 0.83 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.08 ± 1.5% | not timed | not timed | 8.84 ± 1.8% | 9.40 ± 2.0% | not timed | not timed | 7.23 ± 1.1% | | 0.98 | 0.80 | 0.75 |
| reported/i787-keywords/ascii | 5674 | 555.84 ± 2.2% | not timed | not timed | 170.30 ± 16.8% | 7.12 ± 2.0% | not timed | not timed | 554.65 ± 4.9% | | 1.00 | 3.26 | 78.05 |
| reported/i787-keywords/opt-ascii | 5674 | 553.93 ± 4.5% | not timed | not timed | 273.36 ± 0.7% | 12.05 ± 4.3% | not timed | not timed | 556.64 ± 1.0% | | 1.00 | 2.03 | 45.95 |
| slow/quadratic-regex-1x | 100 | 7.87 ± 1.8% | not timed | not timed | 5.99 ± 0.8% | 0.05 ± 2.4% | not timed | not timed | 7.79 ± 0.4% | | 1.01 | 1.31 | 151.38 |
| slow/quadratic-regex-2x | 199 | 3.64 ± 7.5% | not timed | not timed | 3.05 ± 3.6% | 0.01 ± 3.4% | not timed | not timed | 3.53 ± 0.3% | | 1.03 | 1.19 | 272.34 |
| slow/quadratic-haystack-1x | 100 | 28.13 ± 5.7% | not timed | not timed | 12.13 ± 0.6% | 0.94 ± 14.0% | not timed | not timed | 27.04 ± 22.4% | | 1.04 | 2.32 | 29.78 |
| slow/quadratic-haystack-2x | 200 | 25.11 ± 7.9% | not timed | not timed | 6.13 ± 0.2% | 0.57 ± 1.1% | not timed | not timed | 24.98 ± 1.3% | | 1.01 | 4.10 | 44.23 |
| unicode/codepoints/any-one | 1112064 | 321.31 ± 1.0% | not timed | not timed | 240.27 ± 3.5% | 20.55 ± 15.3% | not timed | not timed | 320.96 ± 5.4% | | 1.00 | 1.34 | 15.64 |
| unicode/codepoints/any-all | 4382592 | 286.04 ± 0.2% | not timed | not timed | 263.26 ± 1.3% | 126.04 ± 1.6% | not timed | not timed | 286.23 ± 0.3% | | 1.00 | 1.09 | 2.27 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.87 ± 2.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 609.58 ± 0.5% | not timed | not timed | 603.73 ± 0.6% | 153.78 ± 0.2% | not timed | not timed | 610.65 ± 0.3% | | 1.00 | 1.01 | 3.96 |
| unicode/overlapping-words/ascii | 6156 | 39.85 ± 6.3% | not timed | not timed | 43.43 ± 14.5% | 4.35 ± 3.8% | not timed | not timed | 39.25 ± 22.5% | | 1.02 | 0.92 | 9.17 |
| unicode/overlapping-words/english | 6156 | 17.66 ± 0.5% | not timed | not timed | 3.02 ± 0.6% | 2.89 ± 3.2% | not timed | not timed | 14.95 ± 12.0% | | 1.18 | 5.86 | 6.12 |
| unicode/overlapping-words/russian | 5710 | 8.36 ± 7.6% | not timed | not timed | 2.69 ± 1.6% | 7.10 ± 9.7% | not timed | not timed | 7.16 ± 8.4% | | 1.17 | 3.10 | 1.18 |
| unicode/word/boundary-any-english | 450561 | 133.52 ± 6.8% | not timed | not timed | 85.06 ± 3.3% | 13.25 ± 10.6% | not timed | not timed | 134.07 ± 0.9% | | 1.00 | 1.57 | 10.08 |
| unicode/word/boundary-long-english | 3466 | 612.78 ± 0.8% | not timed | not timed | 593.19 ± 1.7% | 35.44 ± 0.9% | not timed | not timed | 612.52 ± 1.4% | | 1.00 | 1.03 | 17.29 |
| unicode/word/around-holmes-english | 27 | 63892.84 ± 2.3% | not timed | not timed | 45223.31 ± 0.3% | 23.67 ± 0.9% | not timed | not timed | 63304.88 ± 0.3% | | 1.01 | 1.41 | 2699.36 |
| wild/bibleref/long | 874 | 572.07 ± 0.4% | not timed | not timed | 572.88 ± 0.2% | 7.84 ± 1.0% | not timed | not timed | 572.39 ± 0.2% | | 1.00 | 1.00 | 73.00 |
| wild/bibleref/short | 30 | 24.43 ± 12.3% | not timed | not timed | 32.80 ± 0.6% | 16.65 ± 17.7% | not timed | not timed | 24.72 ± 14.5% | | 0.99 | 0.74 | 1.47 |
| wild/bibleref/line | 874 | 498.49 ± 1.2% | not timed | not timed | 276.82 ± 0.3% | 10.05 ± 0.6% | not timed | not timed | 497.14 ± 17.4% | | 1.00 | 1.80 | 49.59 |
| wild/caddy/caddy | 6 | 449.56 ± 2.0% | not timed | not timed | 293.11 ± 5.6% | 77.91 ± 15.5% | not timed | not timed | 441.79 ± 22.1% | | 1.02 | 1.53 | 5.77 |
| wild/dot-star-capture/rust-src-tools | 6 | 1455.59 ± 0.2% | not timed | not timed | 405.02 ± 0.6% | 15.78 ± 3.1% | not timed | not timed | 1455.71 ± 0.2% | | 1.00 | 3.59 | 92.22 |
| wild/ruff/noqa | 84 | 501.84 ± 1.1% | not timed | not timed | 504.57 ± 0.6% | 21.55 ± 3.7% | not timed | not timed | 502.06 ± 0.2% | | 1.00 | 0.99 | 23.29 |
| wild/ruff/unnecessary-coding-comment | 16 | 1079.97 ± 0.8% | not timed | not timed | 724.17 ± 6.9% | 137.77 ± 13.0% | not timed | not timed | 1083.79 ± 0.7% | | 1.00 | 1.49 | 7.84 |
| wild/ruff/string-quote-prefix | 2972 | 1570.90 ± 0.8% | not timed | not timed | 458.94 ± 9.1% | 322.20 ± 38.1% | not timed | not timed | 1574.78 ± 1.2% | | 1.00 | 3.42 | 4.88 |
| wild/ruff/space-around-operator | 1224378 | 231.33 ± 3.2% | not timed | not timed | 228.41 ± 5.4% | 19.15 ± 2.1% | not timed | not timed | 232.10 ± 1.6% | | 1.00 | 1.01 | 12.08 |
| wild/ruff/shebang | 282 | 1075.02 ± 0.6% | not timed | not timed | 392.05 ± 0.9% | 114.60 ± 12.5% | not timed | not timed | 1093.25 ± 0.8% | | 0.98 | 2.74 | 9.38 |
| wild/rustsec-cargo-audit/original-unix | 471 | 23334.18 ± 1.5% | not timed | not timed | 23679.47 ± 0.5% | 8654.15 ± 2.0% | not timed | not timed | 23292.29 ± 1.4% | | 1.00 | 0.99 | 2.70 |
| wild/rustsec-cargo-audit/original-windows | 462 | 21615.64 ± 1.1% | not timed | not timed | 22561.51 ± 0.5% | 8098.37 ± 2.9% | not timed | not timed | 21461.75 ± 1.8% | | 1.01 | 0.96 | 2.67 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 21945.16 ± 0.9% | not timed | not timed | 23469.32 ± 0.9% | 8553.07 ± 1.5% | not timed | not timed | 21931.76 ± 0.9% | | 1.00 | 0.94 | 2.57 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18797.17 ± 3.7% | not timed | not timed | 23502.73 ± 0.3% | 8599.90 ± 23.5% | not timed | not timed | 18325.38 ± 1.4% | | 1.03 | 0.80 | 2.19 |
| wild/url/search | 234965 | 435.05 ± 0.5% | not timed | not timed | 60.76 ± 0.3% | 2.44 ± 1.4% | not timed | not timed | 437.55 ± 1.9% | | 0.99 | 7.16 | 178.62 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 59.8% | not timed | not timed | 0.01 ± 2.2% | 0.01 ± 16.9% | not timed | not timed | 0.03 ± 10.4% | | 0.99 | 2.53 | 4.59 |
| dictionary/compile/english-15 | 1 | 0.34 ± 1.7% | not timed | not timed | 0.09 ± 2.6% | 0.11 ± 14.1% | not timed | not timed | 0.34 ± 8.0% | | 1.00 | 3.85 | 3.01 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.25 ± 1.8% | not timed | not timed | 0.02 ± 2.0% | 36.27 ± 3.1% | not timed | not timed | 0.26 ± 2.0% | | 1.00 | 11.99 | 0.0070 |
| reported/i1095-word-repetition/ascii-compile | 1 | 43.69 ± 9.8% | not timed | not timed | 16.93 ± 1.3% | 57.67 ± 21.0% | not timed | not timed | 43.59 ± 3.3% | | 1.00 | 2.58 | 0.76 |
| reported/i787-keywords/compile | 1 | 38.76 ± 4.9% | not timed | not timed | 2.39 ± 0.8% | 19.50 ± 28.7% | not timed | not timed | 38.78 ± 2.9% | | 1.00 | 16.22 | 1.99 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 348.88 ± 7.8% | not timed | not timed | 151.23 ± 0.7% | 539.73 ± 24.7% | not timed | not timed | 355.67 ± 3.5% | | 0.98 | 2.31 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.06 ± 5.1% | not timed | not timed | 5.57 ± 0.3% | 47.78 ± 3.4% | not timed | not timed | 51.81 ± 3.4% | | 0.97 | 8.99 | 1.05 |
| unicode/compile/one-letter | 53 | 6.45 ± 12.0% | not timed | not timed | 5.83 ± 1.2% | 63.02 ± 7.0% | not timed | not timed | 6.56 ± 2.2% | | 0.98 | 1.11 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.13 ± 15.1% | not timed | not timed | 0.12 ± 1.2% | 62.05 ± 4.1% | not timed | not timed | 1.16 ± 2.9% | | 0.97 | 9.34 | 0.0182 |
| unicode/compile/fifty-letters-ascii | 1 | 190.39 ± 21.8% | not timed | not timed | 69.71 ± 6.7% | 222.12 ± 16.8% | not timed | not timed | 197.70 ± 3.5% | | 0.96 | 2.73 | 0.86 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 419.26 ± 5.4% | not timed | not timed | 51.19 ± 34.5% | 729.41 ± 15.0% | not timed | not timed | 428.48 ± 22.7% | | 0.98 | 8.19 | 0.57 |
| unicode/compile/match-every-line-ascii | 4 | 643.45 ± 10.2% | not timed | not timed | 164.57 ± 0.3% | 726.56 ± 12.7% | not timed | not timed | 664.78 ± 4.0% | | 0.97 | 3.91 | 0.89 |
| unicode/compile/negated-class-matches-codepoint | 1 | 335.15 ± 7.0% | not timed | not timed | 54.61 ± 1.8% | 1330.78 ± 8.8% | not timed | not timed | 341.79 ± 21.9% | | 0.98 | 6.14 | 0.25 |
| wild/bibleref/compile | 3 | 5.80 ± 3.6% | not timed | not timed | 2.32 ± 0.7% | 32.86 ± 4.8% | not timed | not timed | 5.89 ± 2.3% | | 0.98 | 2.50 | 0.18 |
| wild/url/compile | 1 | 0.64 ± 0.6% | not timed | not timed | 0.20 ± 3.3% | 0.45 ± 22.6% | not timed | not timed | 0.65 ± 18.1% | | 1.00 | 3.22 | 1.44 |

