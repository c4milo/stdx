# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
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
| literal: a word | 217 | 21750.83 ± 0.2% | 12562.08 ± 0.1% | 35.05 ± 0.2% | 19161.22 ± 0.1% | 12266.04 ± 1.0% | 20.70 ± 0.4% | 122.79 ± 0.1% | 21751.94 ± 0.2% | 1.73 | 1.00 | 1.14 | 1.77 |
| literal: a word that is not there | 0 | 24720.20 ± 0.0% | 11903.71 ± 0.4% | 35.22 ± 0.1% | 20398.41 ± 0.1% | 28784.62 ± 0.3% | 20.56 ± 0.1% | 117.96 ± 0.1% | 24712.15 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7104.04 ± 1.2% | 2183.08 ± 1.3% | 17.96 ± 0.4% | 3843.92 ± 0.2% | 29.42 ± 1.8% | 5.92 ± 0.1% | 8.23 ± 0.7% | 7097.35 ± 1.1% | 3.25 | 1.00 | 1.85 | 241.50 |
| literal: a word in any case | 217 | 14235.27 ± 0.2% | 2326.61 ± 2.9% | 26.13 ± 0.1% | 3844.91 ± 0.1% | 55.51 ± 1.1% | refused | differs | 14248.09 ± 1.3% | 6.12 | 1.00 | 3.70 | 256.43 |
| literal: an href attribute | 33 | 19094.44 ± 0.4% | 630.72 ± 0.2% | 33.67 ± 0.3% | 18084.26 ± 1.4% | 2422.84 ± 4.2% | 15.69 ± 0.2% | 110.22 ± 0.2% | 19099.41 ± 0.1% | 30.27 | 1.00 | 1.06 | 7.88 |
| literal: a word, second text | 123 | 22725.01 ± 0.2% | 6213.01 ± 4.0% | 35.08 ± 0.2% | 18946.10 ± 0.1% | 9523.29 ± 4.8% | 23.15 ± 0.1% | 107.98 ± 0.5% | 22726.93 ± 0.0% | 3.66 | 1.00 | 1.20 | 2.39 |
| class: two capitalized words | 1331 | 1268.04 ± 0.5% | 625.37 ± 0.4% | 33.12 ± 0.1% | 568.77 ± 0.6% | 50.54 ± 19.3% | 17.22 ± 0.2% | 96.54 ± 0.5% | 1271.94 ± 0.7% | 2.03 | 1.00 | 2.23 | 25.09 |
| class: a word that ends in ing | 3399 | 595.32 ± 0.3% | 594.57 ± 0.3% | 23.60 ± 0.2% | 534.39 ± 0.2% | 36.98 ± 8.8% | 9.29 ± 0.1% | 27.65 ± 1.1% | 596.94 ± 0.4% | 1.00 | 1.00 | 1.11 | 16.10 |
| class: a word in capitals | 2332 | 1787.60 ± 1.7% | 624.30 ± 0.3% | 34.48 ± 0.1% | 560.89 ± 0.3% | 53.83 ± 2.6% | 19.63 ± 0.2% | 118.12 ± 0.1% | 1803.48 ± 1.5% | 2.86 | 0.99 | 3.19 | 33.21 |
| class: a number | 8288 | 3474.33 ± 0.4% | 847.36 ± 0.2% | 34.48 ± 0.2% | 1973.13 ± 0.1% | 52.45 ± 17.2% | 0.65 ± 0.1% | 82.59 ± 0.3% | 3470.57 ± 0.8% | 4.10 | 1.00 | 1.76 | 66.24 |
| class: two capitalized words, second text | 5359 | 546.67 ± 1.1% | 545.83 ± 0.3% | 30.30 ± 0.1% | 479.46 ± 0.2% | 44.64 ± 10.2% | 19.12 ± 0.3% | 89.30 ± 0.5% | 550.36 ± 2.5% | 1.00 | 0.99 | 1.14 | 12.25 |
| other: a word between two words | 6104 | 796.17 ± 0.2% | 629.07 ± 0.4% | 30.37 ± 0.2% | 782.37 ± 0.2% | 140.08 ± 10.8% | 13.17 ± 0.2% | 98.80 ± 0.1% | 798.09 ± 1.0% | 1.27 | 1.00 | 1.02 | 5.68 |
| other: a number before a unit, second text | 1481 | 7795.67 ± 0.8% | 1384.84 ± 0.2% | 33.30 ± 0.1% | 7564.16 ± 0.2% | 51.75 ± 1.7% | 20.55 ± 0.3% | 92.66 ± 0.2% | 7758.34 ± 0.9% | 5.63 | 1.00 | 1.03 | 150.64 |
| other: a heading's start tag | 110 | 16164.32 ± 0.2% | 752.17 ± 0.7% | 34.41 ± 0.2% | 1763.56 ± 0.2% | 1622.21 ± 7.8% | 18.95 ± 0.2% | 123.77 ± 0.9% | 16177.04 ± 0.1% | 21.49 | 1.00 | 9.17 | 9.96 |
| other: a whole word | 217 | 18875.76 ± 0.1% | 620.15 ± 0.3% | 35.10 ± 0.1% | 16232.05 ± 0.3% | 65.15 ± 0.3% | 17.56 ± 0.0% | 76.82 ± 0.2% | 18860.64 ± 0.1% | 30.44 | 1.00 | 1.16 | 289.73 |
| other: a line's first word, second text | 3716 | 3160.89 ± 2.6% | 617.30 ± 1.2% | 39.55 ± 0.3% | 2292.69 ± 0.4% | 83.50 ± 4.8% | refused | refused | 3165.12 ± 1.6% | 5.12 | 1.00 | 1.38 | 37.86 |
| other: fourteen octets before an x | 87 | 28813.51 ± 0.2% | 329.56 ± 0.4% | 10.14 ± 0.1% | 4429.66 ± 0.1% | 13.29 ± 0.3% | differs | 25.84 ± 1.6% | 28801.56 ± 0.1% | 87.43 | 1.00 | 6.50 | 2167.57 |
| other: a Greek word | 21815 | 542.15 ± 0.1% | 412.68 ± 0.1% | 47.53 ± 0.3% | 301.90 ± 0.2% | 54.77 ± 2.2% | differs | refused | 544.05 ± 0.2% | 1.31 | 1.00 | 1.80 | 9.90 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.87 ± 0.2% | 33.73 ± 0.3% | 1.31 ± 0.2% | 18.98 ± 0.4% | 3.45 ± 0.2% | differs | 5.71 ± 0.6% | 33.83 ± 0.4% | 1.00 | 1.00 | 1.78 | 9.83 |
| a UUID | 32895 | 28.10 ± 0.1% | 28.29 ± 0.2% | 1.09 ± 0.1% | 14.44 ± 1.6% | 3.49 ± 1.1% | 0.81 ± 0.3% | 4.67 ± 1.5% | 28.21 ± 0.3% | 0.99 | 1.00 | 1.95 | 8.06 |
| an IPv4 address | 33176 | 44.93 ± 0.3% | 45.02 ± 0.4% | 2.98 ± 0.1% | 28.30 ± 0.1% | 8.38 ± 0.1% | differs | 5.80 ± 0.3% | 44.96 ± 0.7% | 1.00 | 1.00 | 1.59 | 5.36 |
| a date and time | 32954 | 39.25 ± 0.2% | 39.42 ± 0.3% | 2.17 ± 0.2% | 20.72 ± 0.2% | 9.15 ± 2.8% | 1.36 ± 0.1% | 9.76 ± 1.9% | 39.44 ± 0.2% | 1.00 | 1.00 | 1.89 | 4.29 |
| a field path | 32606 | 37.68 ± 0.2% | 37.78 ± 0.3% | 1.50 ± 0.1% | 22.37 ± 0.3% | 4.31 ± 0.3% | differs | 3.78 ± 0.4% | 37.77 ± 0.6% | 1.00 | 1.00 | 1.68 | 8.74 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.38 ± 0.8% | 14.48 ± 0.9% | 14.55 ± 1.3% | 13.80 ± 0.2% | 6.64 ± 1.7% | 1.03 ± 0.2% | none | 14.54 ± 1.4% | 0.99 | 0.99 | 1.04 | 2.17 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 245.04 ± 0.2% | 245.14 ± 0.2% | 289.61 ± 0.2% | 110.49 ± 0.4% | 288.19 ± 2.1% | 579.49 ± 1.5% | 5190.31 ± 0.4% | 245.10 ± 0.1% | 1.00 | 1.00 | 2.22 | 0.85 |
| a UUID | 62 | 166.31 ± 0.3% | 166.32 ± 0.3% | 186.04 ± 0.1% | 55.93 ± 1.2% | 135.41 ± 2.6% | 216.45 ± 2.2% | 6239.10 ± 1.4% | 165.88 ± 0.4% | 1.00 | 1.00 | 2.97 | 1.23 |
| an IPv4 address | 29 | 493.56 ± 1.2% | 492.30 ± 1.0% | 727.94 ± 0.2% | 97.21 ± 0.8% | 180.27 ± 1.2% | 368.71 ± 0.6% | 10084.82 ± 3.8% | 495.57 ± 0.6% | 1.00 | 1.00 | 5.08 | 2.74 |
| a date and time | 56 | 324.42 ± 0.4% | 324.28 ± 0.5% | 409.22 ± 0.1% | 91.38 ± 0.8% | 189.27 ± 1.5% | 387.41 ± 0.3% | 7015.39 ± 0.8% | 325.03 ± 0.2% | 1.00 | 1.00 | 3.55 | 1.71 |
| a field path | 39 | 241.12 ± 0.4% | 240.85 ± 0.3% | 284.55 ± 0.1% | 100.67 ± 1.4% | 268.58 ± 1.8% | 597.46 ± 1.2% | 6690.77 ± 0.1% | 240.94 ± 0.2% | 1.00 | 1.00 | 2.40 | 0.90 |
| literal: a word | 7 | 657.74 ± 0.7% | 699.16 ± 1.4% | 1251.82 ± 0.1% | 639.46 ± 2.4% | 844.67 ± 1.0% | 1188.68 ± 0.2% | 34439.63 ± 1.1% | 659.28 ± 0.7% | 0.94 | 1.00 | 1.03 | 0.78 |
| literal: a word that is not there | 8 | 621.92 ± 0.9% | 664.35 ± 1.3% | 1152.16 ± 0.8% | 576.58 ± 0.1% | 804.11 ± 1.3% | 1111.10 ± 0.3% | 33189.77 ± 0.1% | 620.27 ± 0.4% | 0.94 | 1.00 | 1.08 | 0.77 |
| literal: one of four words | 26 | 257.96 ± 0.3% | 404.30 ± 0.5% | 545.81 ± 0.5% | 54.76 ± 1.2% | 322.81 ± 0.9% | 434.24 ± 1.6% | 22095.81 ± 0.8% | 258.39 ± 0.3% | 0.64 | 1.00 | 4.71 | 0.80 |
| literal: a word in any case | 11 | 504.66 ± 0.3% | 532.73 ± 0.7% | 814.44 ± 0.5% | 18.21 ± 1.7% | 889.40 ± 1.0% | refused | 29528.25 ± 1.6% | 505.07 ± 0.3% | 0.95 | 1.00 | 27.71 | 0.57 |
| literal: an href attribute | 12 | 349.79 ± 0.1% | 359.80 ± 0.2% | 469.94 ± 0.1% | 43.54 ± 1.1% | 645.71 ± 1.2% | 966.06 ± 0.6% | 26752.21 ± 0.3% | 349.78 ± 0.2% | 0.97 | 1.00 | 8.03 | 0.54 |
| literal: a word, second text | 10 | 569.64 ± 0.8% | 616.32 ± 1.0% | 1002.50 ± 0.3% | 528.31 ± 0.6% | 711.23 ± 1.3% | 993.29 ± 0.4% | 32206.54 ± 0.1% | 570.47 ± 1.1% | 0.92 | 1.00 | 1.08 | 0.80 |
| class: two capitalized words | 23 | 514.33 ± 0.7% | 553.88 ± 0.7% | 842.57 ± 0.1% | 126.04 ± 0.3% | 671.13 ± 1.2% | 908.84 ± 0.4% | 8710.31 ± 0.2% | 514.40 ± 0.6% | 0.93 | 1.00 | 4.08 | 0.77 |
| class: a word that ends in ing | 9 | 617.20 ± 0.2% | 696.74 ± 0.8% | 1274.51 ± 0.0% | 166.73 ± 0.5% | 982.97 ± 2.8% | 1408.26 ± 0.2% | 21300.72 ± 1.0% | 618.07 ± 0.3% | 0.89 | 1.00 | 3.70 | 0.63 |
| class: a word in capitals | 16 | 583.46 ± 0.5% | 632.43 ± 0.8% | 1105.32 ± 0.7% | 172.57 ± 1.2% | 977.96 ± 1.3% | 1279.63 ± 0.7% | 11351.07 ± 0.5% | 583.70 ± 0.1% | 0.92 | 1.00 | 3.38 | 0.60 |
| class: a number | 6 | 730.30 ± 0.1% | 806.65 ± 0.3% | 1709.56 ± 0.0% | 47.06 ± 0.8% | 1817.55 ± 2.1% | 2218.43 ± 1.2% | 29723.53 ± 0.7% | 730.61 ± 0.2% | 0.91 | 1.00 | 15.52 | 0.40 |
| class: two capitalized words, second text | 23 | 514.22 ± 0.2% | 553.44 ± 0.2% | 842.62 ± 0.1% | 128.21 ± 2.8% | 673.15 ± 1.7% | 927.96 ± 1.4% | 8715.05 ± 0.6% | 514.15 ± 0.1% | 0.93 | 1.00 | 4.01 | 0.76 |
| other: a word between two words | 13 | 573.40 ± 0.5% | 594.83 ± 0.7% | 945.69 ± 0.3% | 169.30 ± 0.7% | 661.59 ± 0.9% | 1006.58 ± 0.5% | 19888.40 ± 2.0% | 571.88 ± 0.8% | 0.96 | 1.00 | 3.39 | 0.87 |
| other: a number before a unit, second text | 15 | 439.63 ± 0.1% | 483.52 ± 0.2% | 706.23 ± 0.2% | 44.68 ± 0.3% | 835.09 ± 1.4% | 1129.41 ± 1.0% | 20439.68 ± 3.0% | 439.63 ± 0.1% | 0.91 | 1.00 | 9.84 | 0.53 |
| other: a heading's start tag | 13 | 370.41 ± 0.2% | 375.69 ± 0.1% | 499.12 ± 0.2% | 42.03 ± 6.7% | 811.72 ± 0.4% | 1093.87 ± 0.7% | 23541.47 ± 0.4% | 370.53 ± 0.1% | 0.99 | 1.00 | 8.81 | 0.46 |
| other: a whole word | 11 | 592.55 ± 0.4% | 624.89 ± 0.3% | 1024.19 ± 0.3% | 148.24 ± 1.7% | 741.91 ± 1.0% | 1029.81 ± 1.3% | 33827.28 ± 1.3% | 593.43 ± 0.2% | 0.95 | 1.00 | 4.00 | 0.80 |
| other: a line's first word, second text | 17 | 600.37 ± 0.2% | 635.59 ± 0.7% | 1090.97 ± 0.1% | 163.57 ± 0.6% | 917.81 ± 1.3% | refused | refused | 600.88 ± 0.1% | 0.94 | 1.00 | 3.67 | 0.65 |
| other: fourteen octets before an x | 16 | 127.64 ± 0.2% | 172.30 ± 0.3% | 199.41 ± 0.4% | 15.97 ± 0.8% | 592.65 ± 2.0% | 497.60 ± 0.3% | 16901.11 ± 1.9% | 127.70 ± 0.3% | 0.74 | 1.00 | 7.99 | 0.22 |
| other: a Greek word | 8 | 479.20 ± 0.3% | 671.49 ± 0.9% | 1245.17 ± 0.8% | 53.53 ± 0.2% | 1819.03 ± 1.5% | 2081.51 ± 0.3% | refused | 479.17 ± 0.3% | 0.71 | 1.00 | 8.95 | 0.26 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22323.89 ± 0.2% | not timed | not timed | 17712.54 ± 0.2% | 3015.06 ± 8.3% | not timed | not timed | 22326.84 ± 0.3% | | 1.00 | 1.26 | 7.40 |
| 01-literal/sherlock-casei-en | 522 | 14037.29 ± 0.3% | not timed | not timed | 3617.19 ± 0.1% | 41.82 ± 0.3% | not timed | not timed | 14034.22 ± 0.2% | | 1.00 | 3.88 | 335.62 |
| 01-literal/sherlock-ru | 724 | 22362.10 ± 0.5% | not timed | not timed | 17972.86 ± 0.1% | 1860.93 ± 4.9% | not timed | not timed | 22361.58 ± 0.2% | | 1.00 | 1.24 | 12.02 |
| 01-literal/sherlock-casei-ru | 746 | 6186.42 ± 0.3% | not timed | not timed | 3401.25 ± 0.3% | 42.25 ± 0.9% | not timed | not timed | 6186.74 ± 0.2% | | 1.00 | 1.82 | 146.42 |
| 01-literal/sherlock-zh | 30 | 22965.46 ± 0.1% | not timed | not timed | 19838.52 ± 0.2% | 3000.59 ± 2.6% | not timed | not timed | 22968.01 ± 0.2% | | 1.00 | 1.16 | 7.65 |
| 02-literal-alternate/sherlock-en | 714 | 6902.96 ± 1.2% | not timed | not timed | 3808.19 ± 0.1% | 22.72 ± 30.6% | not timed | not timed | 6924.98 ± 0.4% | | 1.00 | 1.81 | 303.86 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2501.28 ± 15.3% | not timed | not timed | 795.94 ± 0.4% | 14.29 ± 0.3% | not timed | not timed | 2535.15 ± 5.9% | | 0.99 | 3.14 | 175.07 |
| 02-literal-alternate/sherlock-ru | 899 | 5821.49 ± 1.1% | not timed | not timed | 3208.67 ± 1.0% | 29.67 ± 1.1% | not timed | not timed | 5826.43 ± 0.4% | | 1.00 | 1.81 | 196.18 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2195.80 ± 6.3% | not timed | not timed | 1266.13 ± 0.9% | 11.95 ± 0.6% | not timed | not timed | 2211.31 ± 5.4% | | 0.99 | 1.73 | 183.83 |
| 02-literal-alternate/sherlock-zh | 207 | 7627.48 ± 0.1% | not timed | not timed | 3970.45 ± 0.0% | 41.96 ± 0.5% | not timed | not timed | 7633.14 ± 0.1% | | 1.00 | 1.92 | 181.78 |
| 03-date/ascii | 111817 | 141.68 ± 1.5% | not timed | not timed | 106.81 ± 0.3% | 0.30 ± 4.3% | not timed | not timed | 142.34 ± 1.4% | | 1.00 | 1.33 | 478.28 |
| 04-ruff-noqa/real | 84 | 545.73 ± 0.2% | not timed | not timed | 490.79 ± 0.1% | 23.91 ± 0.2% | not timed | not timed | 545.92 ± 0.2% | | 1.00 | 1.11 | 22.83 |
| 04-ruff-noqa/tweaked | 44 | 1015.66 ± 4.7% | not timed | not timed | 487.25 ± 1.1% | 473.40 ± 2.3% | not timed | not timed | 1001.57 ± 3.7% | | 1.01 | 2.08 | 2.15 |
| 05-lexer-veryl/single | 124800 | 6.58 ± 0.7% | not timed | not timed | 6.39 ± 0.4% | 0.30 ± 6.8% | not timed | not timed | 6.64 ± 0.4% | | 0.99 | 1.03 | 21.72 |
| 06-cloud-flare-redos/original | 107 | 470.01 ± 0.3% | not timed | not timed | 234.55 ± 0.1% | 28.94 ± 0.8% | not timed | not timed | 471.05 ± 0.1% | | 1.00 | 2.00 | 16.24 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.71 ± 1.8% | not timed | not timed | 237.18 ± 0.1% | 31.26 ± 0.8% | not timed | not timed | 469.33 ± 0.5% | | 1.01 | 1.99 | 15.09 |
| 06-cloud-flare-redos/simplified-long | 10000 | 576.75 ± 0.2% | not timed | not timed | 266.85 ± 0.1% | 32.96 ± 0.2% | not timed | not timed | 579.20 ± 0.1% | | 1.00 | 2.16 | 17.50 |
| 07-unicode-character-data/parse-line | 558784 | 297.05 ± 2.9% | not timed | not timed | 201.52 ± 0.1% | 57.70 ± 5.0% | not timed | not timed | 298.08 ± 1.5% | | 1.00 | 1.47 | 5.15 |
| 08-words/all-english | 56691 | 143.96 ± 1.0% | not timed | not timed | 86.51 ± 0.2% | 16.08 ± 5.4% | not timed | not timed | 143.79 ± 1.1% | | 1.00 | 1.66 | 8.95 |
| 08-words/long-english | 839 | 637.52 ± 0.4% | not timed | not timed | 578.08 ± 0.4% | 42.05 ± 2.3% | not timed | not timed | 640.40 ± 0.3% | | 1.00 | 1.10 | 15.16 |
| 09-aws-keys/full | 0 | 1085.51 ± 6.0% | not timed | not timed | 504.92 ± 1.7% | 77.23 ± 0.0% | not timed | not timed | 1074.62 ± 3.6% | | 1.01 | 2.15 | 14.05 |
| 09-aws-keys/quick | 0 | 1196.05 ± 4.1% | not timed | not timed | 1049.55 ± 5.7% | 550.42 ± 0.7% | not timed | not timed | 1208.65 ± 5.5% | | 0.99 | 1.14 | 2.17 |
| 10-bounded-repeat/letters-en | 1833 | 688.63 ± 1.9% | not timed | not timed | 580.30 ± 2.0% | 26.54 ± 1.6% | not timed | not timed | 690.38 ± 1.0% | | 1.00 | 1.19 | 25.95 |
| 10-bounded-repeat/letters-ru | 3475 | 571.08 ± 2.8% | not timed | not timed | 528.76 ± 1.8% | 28.21 ± 31.7% | not timed | not timed | 568.39 ± 3.5% | | 1.00 | 1.08 | 20.25 |
| 10-bounded-repeat/context | 53 | 134.42 ± 3.8% | not timed | not timed | 79.17 ± 0.8% | 26.26 ± 0.6% | not timed | not timed | 134.67 ± 3.5% | | 1.00 | 1.70 | 5.12 |
| 10-bounded-repeat/capitals | 11 | 642.31 ± 8.6% | not timed | not timed | 585.03 ± 1.1% | 46.39 ± 0.3% | not timed | not timed | 647.08 ± 8.1% | | 0.99 | 1.10 | 13.85 |
| 11-unstructured-to-json/extract | 600 | 113.64 ± 0.8% | not timed | not timed | 88.22 ± 0.4% | 58.15 ± 1.4% | not timed | not timed | 113.04 ± 1.1% | | 1.01 | 1.29 | 1.95 |
| 12-dictionary/single | 1 | 583.53 ± 2.0% | not timed | not timed | 546.42 ± 0.1% | 0.59 ± 0.1% | not timed | not timed | 583.71 ± 1.6% | | 1.00 | 1.07 | 980.96 |
| 14-quadratic/1x | 100 | 33.12 ± 1.0% | not timed | not timed | 12.39 ± 0.1% | 1.18 ± 1.4% | not timed | not timed | 32.62 ± 2.0% | | 1.02 | 2.67 | 27.99 |
| 14-quadratic/2x | 200 | 30.35 ± 0.8% | not timed | not timed | 6.13 ± 0.2% | 0.63 ± 1.2% | not timed | not timed | 29.99 ± 1.0% | | 1.01 | 4.95 | 47.82 |
| 14-quadratic/10x | 1000 | 17.70 ± 0.2% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 1.6% | not timed | not timed | 17.67 ± 0.5% | | 1.00 | 14.62 | 128.46 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.37 ± 1.0% | not timed | not timed | 0.39 ± 0.5% | 0.74 ± 2.2% | not timed | not timed | 1.37 ± 0.3% | | 1.00 | 3.50 | 1.87 |
| 04-ruff-noqa/compile-real | 1 | 117.46 ± 0.3% | not timed | not timed | 16.15 ± 0.4% | 188.89 ± 1.1% | not timed | not timed | 117.42 ± 0.5% | | 1.00 | 7.27 | 0.62 |
| 05-lexer-veryl/compile-single | 1 | 16.82 ± 1.0% | not timed | not timed | 3.12 ± 0.5% | 8.94 ± 2.3% | not timed | not timed | 16.84 ± 0.5% | | 1.00 | 5.40 | 1.88 |
| 07-unicode-character-data/compile | 1 | 136.12 ± 0.7% | not timed | not timed | 32.29 ± 0.2% | 48.68 ± 0.5% | not timed | not timed | 135.99 ± 1.2% | | 1.00 | 4.22 | 2.80 |
| 09-aws-keys/compile-full | 1 | 66.11 ± 0.3% | not timed | not timed | 9.61 ± 0.8% | 31.47 ± 1.4% | not timed | not timed | 66.11 ± 0.7% | | 1.00 | 6.88 | 2.10 |
| 09-aws-keys/compile-quick | 1 | 215.22 ± 1.3% | not timed | not timed | 57.00 ± 0.1% | 177.72 ± 1.6% | not timed | not timed | 214.84 ± 0.8% | | 1.00 | 3.78 | 1.21 |
| 10-bounded-repeat/compile-context | 1 | 82.95 ± 0.4% | not timed | not timed | 12.54 ± 0.3% | 20.93 ± 1.0% | not timed | not timed | 82.72 ± 0.1% | | 1.00 | 6.61 | 3.96 |
| 10-bounded-repeat/compile-capitals | 1 | 100.26 ± 1.3% | not timed | not timed | 9.22 ± 0.3% | 30.60 ± 1.4% | not timed | not timed | 100.59 ± 1.3% | | 1.00 | 10.87 | 3.28 |
| 11-unstructured-to-json/compile | 1 | 207.57 ± 0.3% | not timed | not timed | 50.63 ± 1.2% | 92.51 ± 0.8% | not timed | not timed | 205.66 ± 0.2% | | 1.01 | 4.10 | 2.24 |
| 12-dictionary/compile-single | 1 | 0.41 ± 3.2% | not timed | not timed | 0.08 ± 0.4% | 0.13 ± 17.0% | not timed | not timed | 0.41 ± 2.7% | | 1.00 | 5.22 | 3.19 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.67 ± 0.8% | not timed | not timed | 7.77 ± 0.2% | 0.77 ± 14.6% | not timed | not timed | 9.74 ± 1.4% | | 0.99 | 1.24 | 12.56 |
| dictionary/search/english-10 | 690 | 466.87 ± 6.5% | not timed | not timed | 249.41 ± 3.0% | 0.01 ± 0.2% | not timed | not timed | 479.56 ± 6.9% | | 0.97 | 1.87 | 41072.02 |
| dictionary/search/english-15 | 15 | 582.41 ± 1.6% | not timed | not timed | 540.37 ± 0.1% | 0.55 ± 0.1% | not timed | not timed | 583.51 ± 1.9% | | 1.00 | 1.08 | 1064.79 |
| folly/awyer-inn-busted | 1 | 33023.16 ± 0.2% | not timed | not timed | 138.91 ± 0.1% | 55.91 ± 0.4% | not timed | not timed | 33004.02 ± 0.3% | | 1.00 | 237.73 | 590.69 |
| folly/literal-never-match-rare | 0 | 24594.70 ± 1.1% | not timed | not timed | 20331.69 ± 0.3% | 38871.98 ± 0.4% | not timed | not timed | 24595.72 ± 0.3% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 15980.72 ± 8.8% | not timed | not timed | 20304.71 ± 0.6% | 2011.52 ± 1.4% | not timed | not timed | 16209.03 ± 6.0% | | 0.99 | 0.79 | 7.94 |
| folly/literal-never-match-tricksy | 1 | 11220.41 ± 0.2% | not timed | not timed | 5877.91 ± 0.3% | 2870.55 ± 0.6% | not timed | not timed | 11222.91 ± 0.1% | | 1.00 | 1.91 | 3.91 |
| grep/every-line | 239963 | 1476.07 ± 5.6% | not timed | not timed | 1039.36 ± 2.1% | 426.91 ± 14.2% | not timed | not timed | 1472.98 ± 2.3% | | 1.00 | 1.42 | 3.46 |
| grep/long-words-ascii | 5073 | 577.77 ± 0.9% | not timed | not timed | 487.90 ± 2.1% | 59.79 ± 6.9% | not timed | not timed | 579.64 ± 1.7% | | 1.00 | 1.18 | 9.66 |
| imported/leipzig/twain | 811 | 22535.68 ± 6.5% | not timed | not timed | 19595.35 ± 1.3% | 12357.11 ± 2.9% | not timed | not timed | 22559.90 ± 4.1% | | 1.00 | 1.15 | 1.82 |
| imported/leipzig/twain-insensitive | 965 | 9265.56 ± 7.2% | not timed | not timed | 3909.83 ± 1.1% | 51.60 ± 0.8% | not timed | not timed | 9567.36 ± 6.8% | | 0.97 | 2.37 | 179.58 |
| imported/leipzig/shing | 1540 | 17193.25 ± 6.6% | not timed | not timed | 14268.35 ± 1.6% | 43.92 ± 4.3% | not timed | not timed | 17290.95 ± 7.5% | | 0.99 | 1.20 | 391.47 |
| imported/leipzig/huck-saw | 262 | 7642.20 ± 4.0% | not timed | not timed | 5087.12 ± 4.4% | 42.91 ± 7.6% | not timed | not timed | 7807.02 ± 7.0% | | 0.98 | 1.50 | 178.10 |
| imported/leipzig/word-ending-nn | 262 | 607.42 ± 3.2% | not timed | not timed | 567.68 ± 3.6% | 33.31 ± 0.4% | not timed | not timed | 596.65 ± 3.4% | | 1.02 | 1.07 | 18.24 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11202.47 ± 2.1% | not timed | not timed | 4600.08 ± 1.1% | 14.25 ± 0.1% | not timed | not timed | 11377.84 ± 4.8% | | 0.98 | 2.44 | 786.39 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7393.81 ± 3.7% | not timed | not timed | 4698.37 ± 8.5% | 22.91 ± 5.6% | not timed | not timed | 7373.30 ± 2.9% | | 1.00 | 1.57 | 322.76 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4055.93 ± 4.5% | not timed | not timed | 478.06 ± 4.2% | 14.23 ± 0.1% | not timed | not timed | 3975.67 ± 10.7% | | 1.02 | 8.48 | 285.07 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7064.85 ± 3.3% | not timed | not timed | 561.87 ± 5.4% | 14.68 ± 0.1% | not timed | not timed | 7036.61 ± 8.6% | | 1.00 | 12.57 | 481.20 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6884.67 ± 2.0% | not timed | not timed | 568.47 ± 5.6% | 12.28 ± 0.1% | not timed | not timed | 6847.29 ± 10.6% | | 1.01 | 12.11 | 560.65 |
| imported/leipzig/tom-river | 2 | 6198.96 ± 7.7% | not timed | not timed | 4757.80 ± 3.7% | 41.39 ± 0.4% | not timed | not timed | 6177.47 ± 6.5% | | 1.00 | 1.30 | 149.75 |
| imported/leipzig/ing | 78424 | 604.71 ± 1.3% | not timed | not timed | 536.75 ± 2.0% | 35.41 ± 3.9% | not timed | not timed | 605.94 ± 1.9% | | 1.00 | 1.13 | 17.08 |
| imported/leipzig/ing-whitespace | 55248 | 1949.23 ± 1.8% | not timed | not timed | 2088.31 ± 2.2% | 27.14 ± 4.0% | not timed | not timed | 1961.95 ± 6.7% | | 0.99 | 0.93 | 71.81 |
| imported/leipzig/awyer-inn | 209 | 5863.43 ± 2.2% | not timed | not timed | 3874.77 ± 3.6% | 29.74 ± 0.6% | not timed | not timed | 5870.16 ± 6.8% | | 1.00 | 1.51 | 197.18 |
| imported/leipzig/quotes-bounded | 8886 | 2473.09 ± 2.4% | not timed | not timed | 2970.42 ± 4.3% | 48.42 ± 0.2% | not timed | not timed | 2502.23 ± 3.1% | | 0.99 | 0.83 | 51.08 |
| imported/leipzig/non-ascii-alternate | 2 | 11958.35 ± 7.6% | not timed | not timed | 5189.28 ± 2.4% | 66.22 ± 5.5% | not timed | not timed | 11977.04 ± 5.8% | | 1.00 | 2.30 | 180.60 |
| imported/leipzig/math-symbols | 69 | 2628.46 ± 6.7% | not timed | not timed | 574.97 ± 3.1% | 45.83 ± 0.8% | not timed | not timed | 2639.08 ± 3.8% | | 1.00 | 4.57 | 57.36 |
| imported/leipzig/bounded-strings-ending-z | 0 | 619.54 ± 2.1% | not timed | not timed | 584.64 ± 4.7% | 30.60 ± 0.5% | not timed | not timed | 600.38 ± 1.8% | | 1.03 | 1.06 | 20.25 |
| imported/lh3lh3-reb/uri | 17549 | 1199.78 ± 0.4% | not timed | not timed | 1201.32 ± 0.3% | 35.90 ± 2.6% | not timed | not timed | 1202.70 ± 0.4% | | 1.00 | 1.00 | 33.42 |
| imported/lh3lh3-reb/email | 15057 | 1608.89 ± 0.5% | not timed | not timed | 1255.29 ± 1.6% | 39.43 ± 2.5% | not timed | not timed | 1613.46 ± 1.7% | | 1.00 | 1.28 | 40.81 |
| imported/lh3lh3-reb/date | 668 | 1316.53 ± 1.2% | not timed | not timed | 1106.66 ± 2.0% | 59.88 ± 3.9% | not timed | not timed | 1316.91 ± 1.4% | | 1.00 | 1.19 | 21.99 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 763.35 ± 0.2% | not timed | not timed | 439.80 ± 0.3% | 19.95 ± 1.2% | not timed | not timed | 761.91 ± 0.3% | | 1.00 | 1.74 | 38.26 |
| imported/mariomka/email | 92 | 32401.58 ± 1.8% | not timed | not timed | 32739.07 ± 0.8% | 42.19 ± 0.3% | not timed | not timed | 32525.30 ± 0.4% | | 1.00 | 0.99 | 767.96 |
| imported/mariomka/uri | 5301 | 6212.40 ± 0.4% | not timed | not timed | 6323.18 ± 0.7% | 42.44 ± 0.4% | not timed | not timed | 6208.97 ± 0.3% | | 1.00 | 0.98 | 146.37 |
| imported/mariomka/ip | 5 | 2875.30 ± 3.3% | not timed | not timed | 3024.26 ± 1.2% | 27.44 ± 0.8% | not timed | not timed | 2887.34 ± 5.5% | | 1.00 | 0.95 | 104.79 |
| imported/rsc/no-exponential | 0 | 827.26 ± 0.1% | not timed | not timed | 372.10 ± 0.1% | 29.68 ± 0.5% | not timed | not timed | 828.94 ± 0.1% | | 1.00 | 2.22 | 27.87 |
| imported/rsc/literal | 1 | 3163.84 ± 1.2% | not timed | not timed | 1815.81 ± 0.1% | 261.04 ± 14.4% | not timed | not timed | 3109.08 ± 4.7% | | 1.02 | 1.74 | 12.12 |
| imported/rsc/not-literal | 2 | 1150.86 ± 4.2% | not timed | not timed | 950.17 ± 0.2% | 59.45 ± 10.7% | not timed | not timed | 1154.08 ± 3.1% | | 1.00 | 1.21 | 19.36 |
| imported/rsc/match-class | 1 | 2266.97 ± 1.3% | not timed | not timed | 2096.53 ± 0.1% | 76.24 ± 7.7% | not timed | not timed | 2257.03 ± 0.2% | | 1.00 | 1.08 | 29.73 |
| imported/rsc/match-class-in-range | 1 | 2278.87 ± 4.9% | not timed | not timed | 2788.86 ± 0.1% | 77.72 ± 3.5% | not timed | not timed | 2293.64 ± 0.2% | | 0.99 | 0.82 | 29.32 |
| imported/rsc/match-class-unicode | 1 | 592.90 ± 1.4% | not timed | not timed | 513.70 ± 0.1% | 86.53 ± 7.4% | not timed | not timed | 594.92 ± 0.1% | | 1.00 | 1.15 | 6.85 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1896.17 ± 0.1% | not timed | not timed | 1032.32 ± 0.1% | 308.25 ± 0.5% | not timed | not timed | 1883.72 ± 0.1% | | 1.01 | 1.84 | 6.15 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28300.34 ± 0.1% | not timed | not timed | 15539.45 ± 0.4% | 4684.72 ± 1.0% | not timed | not timed | 28301.89 ± 0.1% | | 1.00 | 1.82 | 6.04 |
| imported/rsc/anchored-literal-short-match | 4 | 952.50 ± 0.9% | not timed | not timed | 511.02 ± 0.1% | 108.87 ± 2.8% | not timed | not timed | 955.18 ± 8.5% | | 1.00 | 1.86 | 8.75 |
| imported/rsc/anchored-literal-long-match | 4 | 14134.91 ± 0.8% | not timed | not timed | 7662.42 ± 0.0% | 1636.38 ± 2.8% | not timed | not timed | 14373.94 ± 1.0% | | 0.98 | 1.84 | 8.64 |
| imported/rsc/one-pass-short | 17 | 533.29 ± 5.4% | not timed | not timed | 234.78 ± 0.1% | 39.21 ± 11.1% | not timed | not timed | 527.70 ± 1.7% | | 1.01 | 2.27 | 13.60 |
| imported/rsc/one-pass-short-not | 17 | 310.03 ± 2.2% | not timed | not timed | 254.89 ± 0.3% | 40.29 ± 15.7% | not timed | not timed | 311.94 ± 6.1% | | 0.99 | 1.22 | 7.70 |
| imported/rsc/one-pass-long-prefix | 26 | 485.09 ± 1.5% | not timed | not timed | 291.29 ± 0.1% | 131.86 ± 12.8% | not timed | not timed | 488.90 ± 6.4% | | 0.99 | 1.67 | 3.68 |
| imported/rsc/one-pass-long-prefix-not | 26 | 491.37 ± 0.6% | not timed | not timed | 291.49 ± 0.3% | 87.66 ± 14.5% | not timed | not timed | 489.30 ± 2.0% | | 1.00 | 1.69 | 5.61 |
| imported/rsc/long-needle1 | 31 | 24574.40 ± 0.0% | not timed | not timed | 20298.14 ± 0.1% | 5.11 ± 0.2% | not timed | not timed | 24581.59 ± 0.0% | | 1.00 | 1.21 | 4805.59 |
| imported/rsc/long-needle2 | 31 | 24576.73 ± 0.2% | not timed | not timed | 270.95 ± 0.1% | 5.12 ± 0.6% | not timed | not timed | 24587.50 ± 0.1% | | 1.00 | 90.71 | 4803.76 |
| imported/rsc/easy0-32 | 26 | 1865.05 ± 0.2% | not timed | not timed | 1823.40 ± 0.1% | 184.51 ± 12.3% | not timed | not timed | 1858.15 ± 6.2% | | 1.00 | 1.02 | 10.11 |
| imported/rsc/easy0-1k | 26 | 15976.95 ± 1.3% | not timed | not timed | 13561.55 ± 0.0% | 2767.40 ± 15.4% | not timed | not timed | 16145.12 ± 0.2% | | 0.99 | 1.18 | 5.77 |
| imported/rsc/easy0-32k | 26 | 24353.02 ± 0.1% | not timed | not timed | 20105.16 ± 0.3% | 21570.35 ± 1.3% | not timed | not timed | 24338.49 ± 0.1% | | 1.00 | 1.21 | 1.13 |
| imported/rsc/easy0-1mb | 26 | 24688.01 ± 0.2% | not timed | not timed | 20380.06 ± 0.1% | 38018.79 ± 10.1% | not timed | not timed | 24670.04 ± 1.6% | | 1.00 | 1.21 | 0.65 |
| imported/rsc/easy1-32 | 19 | 890.08 ± 3.5% | not timed | not timed | 694.77 ± 0.2% | 181.89 ± 7.5% | not timed | not timed | 898.45 ± 4.0% | | 0.99 | 1.28 | 4.89 |
| imported/rsc/easy1-1k | 19 | 18310.29 ± 2.3% | not timed | not timed | 14185.08 ± 0.1% | 3101.80 ± 9.6% | not timed | not timed | 18369.54 ± 9.3% | | 1.00 | 1.29 | 5.90 |
| imported/rsc/easy1-32k | 19 | 574472.86 ± 0.2% | not timed | not timed | 445298.84 ± 0.3% | 23220.64 ± 20.7% | not timed | not timed | 576030.67 ± 1.2% | | 1.00 | 1.29 | 24.74 |
| imported/rsc/easy1-1mb | 19 | 18393348.25 ± 5.0% | not timed | not timed | 14199581.61 ± 0.2% | 38287.62 ± 2.1% | not timed | not timed | 18471372.49 ± 2.6% | | 1.00 | 1.30 | 480.40 |
| imported/rsc/medium-32 | 27 | 818.49 ± 0.7% | not timed | not timed | 672.33 ± 0.1% | 91.54 ± 8.0% | not timed | not timed | 813.82 ± 0.5% | | 1.01 | 1.22 | 8.94 |
| imported/rsc/medium-1k | 27 | 14611.50 ± 0.4% | not timed | not timed | 12133.98 ± 0.1% | 90.41 ± 3.1% | not timed | not timed | 14546.19 ± 1.5% | | 1.00 | 1.20 | 161.62 |
| imported/rsc/medium-32k | 27 | 455308.11 ± 0.2% | not timed | not timed | 377109.51 ± 0.2% | 64.22 ± 0.2% | not timed | not timed | 453092.20 ± 0.3% | | 1.00 | 1.21 | 7090.23 |
| imported/rsc/medium-1mb | 27 | 14610142.96 ± 0.2% | not timed | not timed | 12006024.21 ± 0.1% | 64.31 ± 0.1% | not timed | not timed | 14565692.20 ± 0.2% | | 1.00 | 1.22 | 227181.77 |
| imported/rsc/hard-32 | 58 | 436.95 ± 0.4% | not timed | not timed | 407.46 ± 0.2% | 63.33 ± 8.9% | not timed | not timed | 437.63 ± 1.6% | | 1.00 | 1.07 | 6.90 |
| imported/rsc/hard-1k | 27 | 14516.65 ± 0.2% | not timed | not timed | 12174.16 ± 0.1% | 51.68 ± 1.0% | not timed | not timed | 14477.32 ± 0.1% | | 1.00 | 1.19 | 280.92 |
| imported/rsc/hard-32k | 27 | 441083.13 ± 0.7% | not timed | not timed | 379941.47 ± 0.2% | 39.09 ± 0.2% | not timed | not timed | 442574.30 ± 0.2% | | 1.00 | 1.16 | 11285.05 |
| imported/rsc/hard-1mb | 51 | 8690305.44 ± 0.3% | not timed | not timed | 8047097.82 ± 0.1% | 39.23 ± 0.0% | not timed | not timed | 8648702.78 ± 0.2% | | 1.00 | 1.08 | 221515.13 |
| imported/rsc/reallyhard0-32 | 58 | 296.47 ± 2.0% | not timed | not timed | 256.44 ± 0.0% | 63.54 ± 8.7% | not timed | not timed | 297.11 ± 0.2% | | 1.00 | 1.16 | 4.67 |
| imported/rsc/reallyhard0-1k | 27 | 614.31 ± 0.2% | not timed | not timed | 572.37 ± 0.2% | 51.60 ± 1.7% | not timed | not timed | 608.52 ± 0.4% | | 1.01 | 1.07 | 11.91 |
| imported/rsc/reallyhard0-32k | 27 | 624.73 ± 1.0% | not timed | not timed | 590.48 ± 0.1% | 39.09 ± 0.2% | not timed | not timed | 617.60 ± 0.6% | | 1.01 | 1.06 | 15.98 |
| imported/rsc/reallyhard0-1mb | 51 | 624.02 ± 0.1% | not timed | not timed | 595.73 ± 0.3% | 39.30 ± 0.1% | not timed | not timed | 567.49 ± 0.1% | | 1.10 | 1.05 | 15.88 |
| imported/rsc/reallyreallyhard0-32 | 47 | 337.12 ± 2.2% | not timed | not timed | 218.31 ± 0.2% | 80.26 ± 8.9% | not timed | not timed | 337.69 ± 1.6% | | 1.00 | 1.54 | 4.20 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8090.94 ± 0.4% | not timed | not timed | 6657.82 ± 1.7% | 44.01 ± 8.1% | not timed | not timed | 8079.51 ± 2.0% | | 1.00 | 1.22 | 183.84 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23146.24 ± 0.1% | not timed | not timed | 19225.33 ± 0.0% | 33.42 ± 0.1% | not timed | not timed | 23236.75 ± 0.0% | | 1.00 | 1.20 | 692.55 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24650.29 ± 0.1% | not timed | not timed | 20319.83 ± 0.1% | 33.45 ± 0.3% | not timed | not timed | 24664.30 ± 0.1% | | 1.00 | 1.21 | 736.84 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 327.98 ± 5.0% | not timed | not timed | 242.65 ± 0.1% | 78.89 ± 6.5% | not timed | not timed | 332.21 ± 1.4% | | 0.99 | 1.35 | 4.16 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6947.74 ± 0.0% | not timed | not timed | 7298.49 ± 0.1% | 44.14 ± 0.9% | not timed | not timed | 6935.77 ± 0.1% | | 1.00 | 0.95 | 157.42 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22844.60 ± 0.1% | not timed | not timed | 19255.79 ± 0.0% | 33.43 ± 0.1% | not timed | not timed | 22888.10 ± 0.1% | | 1.00 | 1.19 | 683.32 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24603.65 ± 1.6% | not timed | not timed | 20329.53 ± 0.0% | 33.49 ± 0.1% | not timed | not timed | 24621.69 ± 0.1% | | 1.00 | 1.21 | 734.72 |
| imported/sherlock/name-sherlock | 776 | 22386.58 ± 2.4% | not timed | not timed | 19086.44 ± 0.1% | 11538.62 ± 16.5% | not timed | not timed | 22400.93 ± 1.8% | | 1.00 | 1.17 | 1.94 |
| imported/sherlock/name-holmes | 2766 | 16359.62 ± 1.1% | not timed | not timed | 16598.36 ± 0.5% | 4147.09 ± 1.7% | not timed | not timed | 16484.92 ± 1.1% | | 0.99 | 0.99 | 3.94 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22496.59 ± 1.3% | not timed | not timed | 19187.25 ± 0.1% | 10260.17 ± 14.1% | not timed | not timed | 22519.51 ± 1.4% | | 1.00 | 1.17 | 2.19 |
| imported/sherlock/name-sherlock-casei | 816 | 15189.46 ± 0.1% | not timed | not timed | 3867.37 ± 0.1% | 41.94 ± 0.2% | not timed | not timed | 15186.17 ± 0.1% | | 1.00 | 3.93 | 362.15 |
| imported/sherlock/name-holmes-casei | 2802 | 10739.24 ± 0.1% | not timed | not timed | 3302.80 ± 0.1% | 52.27 ± 0.8% | not timed | not timed | 10741.68 ± 0.1% | | 1.00 | 3.25 | 205.45 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12931.28 ± 0.1% | not timed | not timed | 3830.13 ± 0.1% | 41.92 ± 0.2% | not timed | not timed | 12936.01 ± 0.1% | | 1.00 | 3.38 | 308.47 |
| imported/sherlock/name-whitespace | 1461 | 18013.39 ± 6.6% | not timed | not timed | 15991.28 ± 0.1% | 9293.98 ± 56.5% | not timed | not timed | 18063.20 ± 1.5% | | 1.00 | 1.13 | 1.94 |
| imported/sherlock/name-alt1 | 1142 | 11416.36 ± 0.6% | not timed | not timed | 19801.38 ± 0.4% | 5663.72 ± 33.5% | not timed | not timed | 11419.22 ± 2.4% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9723.38 ± 0.3% | not timed | not timed | 3707.54 ± 0.0% | 42.60 ± 3.9% | not timed | not timed | 9728.01 ± 0.1% | | 1.00 | 2.62 | 228.23 |
| imported/sherlock/name-alt3 | 4507 | 6508.96 ± 0.8% | not timed | not timed | 3608.84 ± 0.2% | 13.40 ± 0.4% | not timed | not timed | 6517.20 ± 0.3% | | 1.00 | 1.80 | 485.91 |
| imported/sherlock/name-alt3-casei | 4593 | 2085.69 ± 10.5% | not timed | not timed | 333.53 ± 0.5% | 8.59 ± 0.3% | not timed | not timed | 2076.92 ± 5.3% | | 1.00 | 6.25 | 242.82 |
| imported/sherlock/name-alt4 | 3686 | 7326.78 ± 0.2% | not timed | not timed | 3931.24 ± 0.1% | 41.94 ± 1.9% | not timed | not timed | 7332.77 ± 0.2% | | 1.00 | 1.86 | 174.69 |
| imported/sherlock/name-alt4-casei | 4254 | 4065.04 ± 2.7% | not timed | not timed | 2871.04 ± 0.3% | 25.04 ± 0.8% | not timed | not timed | 4052.18 ± 2.1% | | 1.00 | 1.42 | 162.34 |
| imported/sherlock/name-alt5 | 4028 | 6825.01 ± 0.1% | not timed | not timed | 3663.90 ± 0.2% | 29.37 ± 0.2% | not timed | not timed | 6828.10 ± 0.0% | | 1.00 | 1.86 | 232.38 |
| imported/sherlock/name-alt5-casei | 4104 | 5024.84 ± 2.2% | not timed | not timed | 2411.96 ± 0.4% | 18.23 ± 0.1% | not timed | not timed | 5034.99 ± 0.6% | | 1.00 | 2.08 | 275.68 |
| imported/sherlock/no-match-uncommon | 0 | 24725.01 ± 0.1% | not timed | not timed | 20405.15 ± 0.1% | 36110.11 ± 0.1% | not timed | not timed | 24727.96 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23289.69 ± 0.1% | not timed | not timed | 20399.31 ± 0.1% | 1215.11 ± 1.6% | not timed | not timed | 23293.40 ± 0.1% | | 1.00 | 1.14 | 19.17 |
| imported/sherlock/no-match-really-common | 0 | 18783.60 ± 0.0% | not timed | not timed | 19881.26 ± 6.5% | 1224.49 ± 0.2% | not timed | not timed | 18795.32 ± 0.0% | | 1.00 | 0.94 | 15.34 |
| imported/sherlock/the-lower | 21654 | 2394.02 ± 2.7% | not timed | not timed | 2899.99 ± 15.3% | 287.24 ± 12.4% | not timed | not timed | 2408.85 ± 6.6% | | 0.99 | 0.83 | 8.33 |
| imported/sherlock/the-upper | 2223 | 13758.98 ± 0.8% | not timed | not timed | 15211.89 ± 0.5% | 3240.37 ± 22.3% | not timed | not timed | 13770.57 ± 0.4% | | 1.00 | 0.90 | 4.25 |
| imported/sherlock/the-casei | 23961 | 2061.26 ± 4.7% | not timed | not timed | 1375.86 ± 0.2% | 47.71 ± 19.0% | not timed | not timed | 2034.62 ± 4.6% | | 1.01 | 1.50 | 43.20 |
| imported/sherlock/everything-greedy | 581881 | 312.46 ± 0.4% | not timed | not timed | 188.68 ± 0.1% | 33.20 ± 31.0% | not timed | not timed | 312.56 ± 0.8% | | 1.00 | 1.66 | 9.41 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.74 ± 0.1% | not timed | not timed | 244.07 ± 0.1% | 45.09 ± 0.2% | not timed | not timed | 507.25 ± 0.1% | | 1.00 | 2.08 | 11.28 |
| imported/sherlock/letters | 447175 | 67.11 ± 6.4% | not timed | not timed | 37.06 ± 0.2% | 8.44 ± 52.7% | not timed | not timed | 67.26 ± 0.5% | | 1.00 | 1.81 | 7.95 |
| imported/sherlock/letters-upper | 14180 | 476.65 ± 1.5% | not timed | not timed | 367.12 ± 0.1% | 35.48 ± 27.7% | not timed | not timed | 480.04 ± 0.8% | | 0.99 | 1.30 | 13.43 |
| imported/sherlock/letters-lower | 432995 | 68.00 ± 0.9% | not timed | not timed | 37.69 ± 0.3% | 7.12 ± 36.1% | not timed | not timed | 68.24 ± 0.7% | | 1.00 | 1.80 | 9.55 |
| imported/sherlock/words | 447639 | 110.64 ± 1.2% | not timed | not timed | 88.66 ± 0.2% | 19.39 ± 17.7% | not timed | not timed | 110.74 ± 1.3% | | 1.00 | 1.25 | 5.71 |
| imported/sherlock/before-holmes | 4073 | 11967.45 ± 0.1% | not timed | not timed | 10794.40 ± 0.1% | 31.06 ± 0.5% | not timed | not timed | 11982.22 ± 0.1% | | 1.00 | 1.11 | 385.36 |
| imported/sherlock/before-after-holmes | 2593 | 12032.87 ± 0.1% | not timed | not timed | 11875.59 ± 1.1% | 31.19 ± 0.5% | not timed | not timed | 12036.05 ± 0.2% | | 1.00 | 1.01 | 385.81 |
| imported/sherlock/holmes-cochar-watson | 150 | 5926.98 ± 0.7% | not timed | not timed | 3493.49 ± 0.3% | 42.51 ± 0.5% | not timed | not timed | 5955.45 ± 0.4% | | 1.00 | 1.70 | 139.44 |
| imported/sherlock/holmes-coword-watson | 14309 | 1146.67 ± 0.1% | not timed | not timed | 1110.13 ± 0.6% | 9.02 ± 0.9% | not timed | not timed | 1152.53 ± 0.1% | | 0.99 | 1.03 | 127.13 |
| imported/sherlock/quotes | 14437 | 1770.35 ± 4.4% | not timed | not timed | 1874.35 ± 0.5% | 44.41 ± 0.7% | not timed | not timed | 1787.73 ± 2.3% | | 0.99 | 0.94 | 39.87 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20194.35 ± 0.2% | not timed | not timed | 17336.11 ± 0.1% | 50.67 ± 0.1% | not timed | not timed | 20234.80 ± 0.1% | | 1.00 | 1.16 | 398.54 |
| imported/sherlock/word-ending-n | 35297 | 511.98 ± 2.3% | not timed | not timed | 407.79 ± 1.3% | 31.53 ± 28.1% | not timed | not timed | 511.18 ± 2.9% | | 1.00 | 1.26 | 16.24 |
| imported/sherlock/repeated-class-negation | 2130 | 15802.39 ± 0.3% | not timed | not timed | 14113.99 ± 0.3% | 14.37 ± 0.3% | not timed | not timed | 15806.67 ± 0.3% | | 1.00 | 1.12 | 1099.65 |
| imported/sherlock/ing-suffix | 20547 | 583.22 ± 1.2% | not timed | not timed | 508.37 ± 1.0% | 35.38 ± 23.1% | not timed | not timed | 582.59 ± 1.3% | | 1.00 | 1.15 | 16.49 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1893.70 ± 3.0% | not timed | not timed | 3167.83 ± 1.0% | 26.25 ± 0.2% | not timed | not timed | 1918.60 ± 2.3% | | 0.99 | 0.60 | 72.13 |
| opt/accelerate/whole-line | 239963 | 529.23 ± 1.5% | not timed | not timed | 395.73 ± 1.5% | 103.91 ± 14.8% | not timed | not timed | 530.29 ± 1.4% | | 1.00 | 1.34 | 5.09 |
| opt/accelerate/non-dna | 16745 | 422.97 ± 1.4% | not timed | not timed | 412.87 ± 0.1% | 39.72 ± 26.1% | not timed | not timed | 426.35 ± 1.0% | | 0.99 | 1.02 | 10.65 |
| opt/backtrack/words-english | 40536 | 187.78 ± 1.0% | not timed | not timed | 118.95 ± 0.2% | 26.73 ± 10.0% | not timed | not timed | 188.42 ± 3.9% | | 1.00 | 1.58 | 7.03 |
| opt/fixed-length/too-small-ascii | 0 | 1596.51 ± 0.1% | not timed | not timed | 686.93 ± 0.7% | 99.12 ± 0.3% | not timed | not timed | 1596.94 ± 0.1% | | 1.00 | 2.32 | 16.11 |
| opt/fixed-length/too-big-ascii | 0 | 13838.87 ± 0.1% | not timed | not timed | 5967.75 ± 0.4% | 168.15 ± 0.3% | not timed | not timed | 13786.72 ± 0.1% | | 1.00 | 2.32 | 82.30 |
| opt/fixed-length/go33484-1 | 0 | 2661462.06 ± 0.0% | not timed | not timed | 1160365.46 ± 1.1% | 84100.10 ± 0.4% | not timed | not timed | 2661352.78 ± 0.2% | | 1.00 | 2.29 | 31.65 |
| opt/fixed-length/go33484-2 | 0 | 2660223.77 ± 0.1% | not timed | not timed | 1158073.35 ± 1.6% | 38176.14 ± 2.0% | not timed | not timed | 2660210.27 ± 0.1% | | 1.00 | 2.30 | 69.68 |
| opt/fixed-length/go33484-3 | 0 | 266146.38 ± 0.7% | not timed | not timed | 115121.94 ± 0.6% | 977.67 ± 0.2% | not timed | not timed | 265988.27 ± 0.7% | | 1.00 | 2.31 | 272.22 |
| opt/literal-alt/one-pattern | 1 | 641.76 ± 5.4% | not timed | not timed | 564.79 ± 0.1% | 0.57 ± 1.3% | not timed | not timed | 644.62 ± 1.9% | | 1.00 | 1.14 | 1124.92 |
| opt/onepass/fn-predicate | 916 | 472.62 ± 1.1% | not timed | not timed | 372.12 ± 1.4% | 248.25 ± 13.9% | not timed | not timed | 474.45 ± 1.2% | | 1.00 | 1.27 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 255.50 ± 5.0% | not timed | not timed | 237.83 ± 0.1% | 103.96 ± 4.1% | not timed | not timed | 256.92 ± 1.1% | | 0.99 | 1.07 | 2.46 |
| opt/prefilter/literal-english | 1 | 23825.98 ± 11.1% | not timed | not timed | 20394.62 ± 0.1% | 17321.45 ± 2.3% | not timed | not timed | 23839.66 ± 0.1% | | 1.00 | 1.17 | 1.38 |
| opt/prefilter/literal-casei-english | 1 | 13998.98 ± 0.1% | not timed | not timed | 4082.49 ± 0.1% | 41.63 ± 0.8% | not timed | not timed | 14000.19 ± 0.1% | | 1.00 | 3.43 | 336.31 |
| opt/prefilter/literal-russian | 1 | 24705.92 ± 0.2% | not timed | not timed | 20393.16 ± 0.1% | 3145.16 ± 1.8% | not timed | not timed | 24704.62 ± 0.1% | | 1.00 | 1.21 | 7.86 |
| opt/prefilter/literal-casei-russian | 1 | 8137.42 ± 0.1% | not timed | not timed | 3806.01 ± 0.1% | 42.43 ± 0.1% | not timed | not timed | 8139.89 ± 0.1% | | 1.00 | 2.14 | 191.78 |
| opt/prefilter/rust-functions | 948 | 6847.61 ± 7.7% | not timed | not timed | 10080.85 ± 0.9% | 2080.67 ± 0.9% | not timed | not timed | 6888.21 ± 1.3% | | 0.99 | 0.68 | 3.29 |
| opt/reverse-anchored/word-end | 1 | 39462684.62 ± 0.3% | not timed | not timed | 24561291.72 ± 0.3% | 66.59 ± 3.6% | not timed | not timed | 40004296.14 ± 0.2% | | 0.99 | 1.61 | 592613.63 |
| opt/reverse-inner/holmes | 2593 | 12032.40 ± 0.1% | not timed | not timed | 11869.83 ± 0.2% | 30.66 ± 0.2% | not timed | not timed | 12035.03 ± 0.1% | | 1.00 | 1.01 | 392.44 |
| opt/reverse-inner/email | 47 | 45601.35 ± 0.4% | not timed | not timed | 43975.69 ± 0.1% | 40.85 ± 0.1% | not timed | not timed | 45575.58 ± 0.2% | | 1.00 | 1.04 | 1116.33 |
| opt/reverse-inner/factored-prefix | 3542 | 615.34 ± 0.2% | not timed | not timed | 576.98 ± 0.2% | 16.04 ± 0.5% | not timed | not timed | 616.63 ± 0.2% | | 1.00 | 1.07 | 38.36 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31367.97 ± 0.5% | not timed | not timed | 591.13 ± 0.4% | 97.82 ± 0.2% | not timed | not timed | 31402.00 ± 0.6% | | 1.00 | 53.06 | 320.67 |
| opt/reverse-inner/no-quadratic-forward | 0 | 711.94 ± 1.9% | not timed | not timed | 275.92 ± 0.2% | 31.19 ± 0.3% | not timed | not timed | 716.00 ± 1.9% | | 0.99 | 2.58 | 22.83 |
| opt/reverse-suffix/holmes | 4073 | 11971.41 ± 0.1% | not timed | not timed | 10766.13 ± 0.3% | 30.69 ± 0.2% | not timed | not timed | 11971.26 ± 0.3% | | 1.00 | 1.11 | 390.01 |
| opt/reverse-suffix/no-quadratic | 0 | 31373.52 ± 0.4% | not timed | not timed | 588.84 ± 0.4% | 97.55 ± 0.2% | not timed | not timed | 31399.54 ± 0.7% | | 1.00 | 53.28 | 321.60 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 216.96 ± 4.1% | not timed | not timed | 199.33 ± 0.1% | 17.82 ± 21.8% | not timed | not timed | 216.86 ± 1.9% | | 1.00 | 1.09 | 12.18 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 213.69 ± 7.7% | not timed | not timed | 201.44 ± 0.1% | 19.06 ± 21.2% | not timed | not timed | 212.14 ± 0.2% | | 1.01 | 1.06 | 11.21 |
| reported/i1095-word-repetition/unicode-search | 512 | 258.39 ± 24.6% | not timed | not timed | 0.74 ± 0.3% | 142.34 ± 0.6% | not timed | not timed | 260.91 ± 25.3% | | 0.99 | 349.90 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 313.46 ± 3.1% | not timed | not timed | 291.47 ± 0.5% | 133.65 ± 8.6% | not timed | not timed | 315.74 ± 0.2% | | 0.99 | 1.08 | 2.35 |
| reported/i13-subset-regex/original-ascii | 4094 | 11189.31 ± 4.6% | not timed | not timed | 4617.71 ± 2.2% | 14.15 ± 0.2% | not timed | not timed | 11372.12 ± 5.2% | | 0.98 | 2.42 | 790.53 |
| reported/i13-subset-regex/original-unicode | 4094 | 11046.94 ± 4.5% | not timed | not timed | 321.53 ± 2.7% | 14.20 ± 0.5% | not timed | not timed | 11257.79 ± 3.4% | | 0.98 | 34.36 | 777.95 |
| reported/i13-subset-regex/big-ascii | 1955 | 10721.46 ± 4.0% | not timed | not timed | 87.99 ± 4.1% | 12.21 ± 0.2% | not timed | not timed | 10666.50 ± 5.5% | | 1.01 | 121.86 | 877.82 |
| reported/i13-subset-regex/big-unicode | 1955 | 10687.26 ± 1.2% | not timed | not timed | 16.06 ± 54.9% | 12.26 ± 0.1% | not timed | not timed | 10800.04 ± 3.2% | | 0.99 | 665.62 | 871.54 |
| reported/i13-subset-regex/huge-ascii | 55 | 9897.78 ± 3.0% | not timed | not timed | 15.05 ± 0.2% | 11.16 ± 0.7% | not timed | not timed | 10093.97 ± 4.5% | | 0.98 | 657.82 | 886.90 |
| reported/i13-subset-regex/huge-unicode | 55 | 9884.39 ± 2.9% | not timed | not timed | 14.74 ± 0.5% | 11.26 ± 0.2% | not timed | not timed | 10122.65 ± 3.1% | | 0.98 | 670.70 | 877.78 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.02 ± 0.3% | not timed | not timed | 15.22 ± 0.4% | 11.26 ± 1.2% | not timed | not timed | 7.93 ± 0.2% | | 1.01 | 0.53 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.95 ± 0.5% | not timed | not timed | 14.83 ± 0.7% | 11.22 ± 0.6% | not timed | not timed | 7.85 ± 0.4% | | 1.01 | 0.54 | 0.71 |
| reported/i787-keywords/ascii | 5674 | 579.49 ± 2.7% | not timed | not timed | 125.21 ± 0.1% | 8.88 ± 0.6% | not timed | not timed | 577.59 ± 2.1% | | 1.00 | 4.63 | 65.29 |
| reported/i787-keywords/opt-ascii | 5674 | 584.16 ± 3.0% | not timed | not timed | 308.41 ± 0.8% | 14.53 ± 33.3% | not timed | not timed | 584.78 ± 1.5% | | 1.00 | 1.89 | 40.21 |
| slow/quadratic-regex-1x | 100 | 8.33 ± 0.2% | not timed | not timed | 6.11 ± 0.1% | 0.06 ± 1.0% | not timed | not timed | 8.34 ± 0.1% | | 1.00 | 1.36 | 141.25 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.1% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.6% | not timed | not timed | 3.75 ± 0.2% | | 1.00 | 1.23 | 246.00 |
| slow/quadratic-haystack-1x | 100 | 32.86 ± 0.9% | not timed | not timed | 12.40 ± 0.2% | 1.23 ± 8.6% | not timed | not timed | 32.59 ± 1.2% | | 1.01 | 2.65 | 26.81 |
| slow/quadratic-haystack-2x | 200 | 30.32 ± 1.9% | not timed | not timed | 6.15 ± 0.1% | 0.65 ± 6.2% | not timed | not timed | 29.97 ± 1.4% | | 1.01 | 4.93 | 46.90 |
| unicode/codepoints/any-one | 1112064 | 403.36 ± 0.6% | not timed | not timed | 259.44 ± 0.5% | 23.99 ± 9.9% | not timed | not timed | 401.18 ± 0.9% | | 1.01 | 1.55 | 16.82 |
| unicode/codepoints/any-all | 4382592 | 278.16 ± 0.8% | not timed | not timed | 259.57 ± 0.7% | 156.25 ± 0.0% | not timed | not timed | 278.37 ± 0.7% | | 1.00 | 1.07 | 1.78 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.64 ± 3.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 617.90 ± 1.0% | not timed | not timed | 589.44 ± 0.8% | 174.39 ± 2.9% | not timed | not timed | 618.69 ± 1.2% | | 1.00 | 1.05 | 3.54 |
| unicode/overlapping-words/ascii | 6156 | 63.87 ± 0.5% | not timed | not timed | 49.06 ± 0.1% | 5.22 ± 1.4% | not timed | not timed | 63.92 ± 0.3% | | 1.00 | 1.30 | 12.23 |
| unicode/overlapping-words/english | 6156 | 18.29 ± 0.3% | not timed | not timed | 4.90 ± 0.3% | 3.08 ± 2.7% | not timed | not timed | 16.43 ± 0.1% | | 1.11 | 3.73 | 5.93 |
| unicode/overlapping-words/russian | 5710 | 8.25 ± 7.8% | not timed | not timed | 4.13 ± 0.2% | 7.87 ± 13.0% | not timed | not timed | 7.51 ± 0.2% | | 1.10 | 2.00 | 1.05 |
| unicode/word/boundary-any-english | 450561 | 142.73 ± 3.6% | not timed | not timed | 86.67 ± 0.3% | 16.62 ± 12.3% | not timed | not timed | 142.83 ± 1.2% | | 1.00 | 1.65 | 8.59 |
| unicode/word/boundary-long-english | 3466 | 628.10 ± 0.2% | not timed | not timed | 585.41 ± 0.7% | 42.45 ± 0.5% | not timed | not timed | 628.39 ± 0.2% | | 1.00 | 1.07 | 14.80 |
| unicode/word/around-holmes-english | 27 | 22452.25 ± 0.1% | not timed | not timed | 20183.38 ± 0.4% | 29.10 ± 0.2% | not timed | not timed | 22446.92 ± 0.1% | | 1.00 | 1.11 | 771.55 |
| wild/bibleref/long | 874 | 593.88 ± 0.2% | not timed | not timed | 569.13 ± 0.3% | 9.23 ± 0.4% | not timed | not timed | 594.05 ± 0.2% | | 1.00 | 1.04 | 64.34 |
| wild/bibleref/short | 30 | 36.29 ± 2.7% | not timed | not timed | 35.52 ± 0.9% | 19.51 ± 7.9% | not timed | not timed | 36.25 ± 7.3% | | 1.00 | 1.02 | 1.86 |
| wild/bibleref/line | 874 | 558.54 ± 0.4% | not timed | not timed | 252.56 ± 0.1% | 11.10 ± 0.3% | not timed | not timed | 557.35 ± 0.3% | | 1.00 | 2.21 | 50.32 |
| wild/caddy/caddy | 6 | 574.86 ± 12.1% | not timed | not timed | 291.90 ± 1.5% | 82.61 ± 8.1% | not timed | not timed | 581.91 ± 2.2% | | 0.99 | 1.97 | 6.96 |
| wild/dot-star-capture/rust-src-tools | 6 | 1511.17 ± 3.6% | not timed | not timed | 381.42 ± 0.7% | 17.71 ± 0.2% | not timed | not timed | 1517.20 ± 2.3% | | 1.00 | 3.96 | 85.35 |
| wild/ruff/noqa | 84 | 544.85 ± 0.2% | not timed | not timed | 499.18 ± 0.2% | 22.77 ± 2.1% | not timed | not timed | 544.97 ± 0.2% | | 1.00 | 1.09 | 23.93 |
| wild/ruff/unnecessary-coding-comment | 16 | 1094.20 ± 5.9% | not timed | not timed | 726.79 ± 6.0% | 173.18 ± 11.9% | not timed | not timed | 1067.08 ± 2.6% | | 1.03 | 1.51 | 6.32 |
| wild/ruff/string-quote-prefix | 2972 | 1614.40 ± 5.5% | not timed | not timed | 424.96 ± 2.0% | 373.59 ± 25.8% | not timed | not timed | 1611.22 ± 5.4% | | 1.00 | 3.80 | 4.32 |
| wild/ruff/space-around-operator | 1224378 | 285.94 ± 1.9% | not timed | not timed | 231.30 ± 0.0% | 22.68 ± 2.1% | not timed | not timed | 285.79 ± 1.8% | | 1.00 | 1.24 | 12.61 |
| wild/ruff/shebang | 282 | 1159.99 ± 2.5% | not timed | not timed | 368.13 ± 1.2% | 137.62 ± 9.4% | not timed | not timed | 1161.65 ± 3.3% | | 1.00 | 3.15 | 8.43 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15840.77 ± 2.2% | not timed | not timed | 14445.15 ± 0.7% | 8408.51 ± 0.8% | not timed | not timed | 15838.92 ± 0.4% | | 1.00 | 1.10 | 1.88 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15249.48 ± 0.9% | not timed | not timed | 13973.46 ± 0.4% | 7989.69 ± 2.1% | not timed | not timed | 15221.99 ± 0.5% | | 1.00 | 1.09 | 1.91 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15439.41 ± 2.4% | not timed | not timed | 14322.11 ± 0.8% | 8189.07 ± 1.6% | not timed | not timed | 15477.51 ± 0.4% | | 1.00 | 1.08 | 1.89 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9715.86 ± 4.7% | not timed | not timed | 14273.42 ± 0.4% | 8252.48 ± 19.5% | not timed | not timed | 9723.58 ± 0.3% | | 1.00 | 0.68 | 1.18 |
| wild/url/search | 234965 | 480.37 ± 3.5% | not timed | not timed | 76.25 ± 1.0% | 2.99 ± 0.8% | not timed | not timed | 488.36 ± 2.5% | | 0.98 | 6.30 | 160.50 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 15.5% | not timed | not timed | 0.01 ± 1.7% | 0.01 ± 11.6% | not timed | not timed | 0.03 ± 3.5% | | 0.99 | 3.17 | 3.36 |
| dictionary/compile/english-15 | 1 | 0.38 ± 7.6% | not timed | not timed | 0.08 ± 0.9% | 0.14 ± 2.7% | not timed | not timed | 0.41 ± 8.7% | | 0.93 | 4.83 | 2.64 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.26 ± 13.6% | not timed | not timed | 0.02 ± 1.3% | 47.16 ± 12.1% | not timed | not timed | 0.29 ± 12.8% | | 0.89 | 11.58 | 0.0055 |
| reported/i1095-word-repetition/ascii-compile | 1 | 60.98 ± 8.8% | not timed | not timed | 12.54 ± 0.4% | 68.92 ± 14.5% | not timed | not timed | 62.05 ± 1.0% | | 0.98 | 4.86 | 0.88 |
| reported/i787-keywords/compile | 1 | 40.37 ± 7.4% | not timed | not timed | 2.60 ± 0.8% | 21.73 ± 24.2% | not timed | not timed | 40.45 ± 2.2% | | 1.00 | 15.56 | 1.86 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 398.75 ± 2.4% | not timed | not timed | 148.88 ± 0.2% | 741.19 ± 15.3% | not timed | not timed | 402.19 ± 2.8% | | 0.99 | 2.68 | 0.54 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 51.09 ± 5.3% | not timed | not timed | 4.89 ± 0.8% | 59.01 ± 9.2% | not timed | not timed | 52.83 ± 5.8% | | 0.97 | 10.46 | 0.87 |
| unicode/compile/one-letter | 53 | 7.95 ± 9.2% | not timed | not timed | 5.51 ± 0.4% | 84.20 ± 8.4% | not timed | not timed | 8.16 ± 3.2% | | 0.97 | 1.44 | 0.0944 |
| unicode/compile/fifty-letters | 1 | 1.31 ± 6.2% | not timed | not timed | 0.11 ± 1.0% | 84.35 ± 8.5% | not timed | not timed | 1.33 ± 11.5% | | 0.98 | 11.49 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 263.52 ± 1.7% | not timed | not timed | 59.94 ± 0.2% | 260.94 ± 26.5% | not timed | not timed | 263.36 ± 4.9% | | 1.00 | 4.40 | 1.01 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 409.63 ± 3.0% | not timed | not timed | 44.53 ± 0.1% | 837.64 ± 4.7% | not timed | not timed | 409.60 ± 9.4% | | 1.00 | 9.20 | 0.49 |
| unicode/compile/match-every-line-ascii | 4 | 709.16 ± 10.5% | not timed | not timed | 180.55 ± 0.2% | 844.89 ± 11.7% | not timed | not timed | 711.59 ± 2.7% | | 1.00 | 3.93 | 0.84 |
| unicode/compile/negated-class-matches-codepoint | 1 | 341.89 ± 2.3% | not timed | not timed | 47.56 ± 1.1% | 1571.00 ± 2.4% | not timed | not timed | 346.53 ± 2.4% | | 0.99 | 7.19 | 0.22 |
| wild/bibleref/compile | 3 | 7.21 ± 1.8% | not timed | not timed | 2.40 ± 0.4% | 42.59 ± 18.0% | not timed | not timed | 7.23 ± 3.4% | | 1.00 | 3.00 | 0.17 |
| wild/url/compile | 1 | 0.71 ± 6.3% | not timed | not timed | 0.16 ± 0.5% | 0.59 ± 25.4% | not timed | not timed | 0.71 ± 1.1% | | 1.00 | 4.48 | 1.20 |

