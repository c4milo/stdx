# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-V3 |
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
| literal: a word | 217 | 21867.23 ± 0.1% | 12550.15 ± 0.2% | 35.22 ± 0.3% | 19147.77 ± 0.2% | 12243.14 ± 3.2% | 21.14 ± 0.1% | 122.82 ± 0.1% | 21859.36 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.79 |
| literal: a word that is not there | 0 | 24668.03 ± 0.1% | 11873.69 ± 0.3% | 35.17 ± 0.1% | 20371.15 ± 0.1% | 28720.45 ± 0.2% | 20.92 ± 0.5% | 117.88 ± 2.8% | 24660.13 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7114.19 ± 0.7% | 2179.19 ± 1.5% | 17.98 ± 0.2% | 3841.71 ± 0.2% | 29.72 ± 0.6% | 6.10 ± 0.0% | 8.74 ± 0.2% | 7097.69 ± 0.6% | 3.26 | 1.00 | 1.85 | 239.37 |
| literal: a word in any case | 217 | 14286.88 ± 0.1% | 2330.14 ± 2.6% | 26.15 ± 0.3% | 3839.11 ± 0.1% | 56.28 ± 1.3% | refused | differs | 14288.38 ± 0.0% | 6.13 | 1.00 | 3.72 | 253.87 |
| literal: an href attribute | 33 | 19086.20 ± 0.2% | 626.72 ± 0.5% | 33.49 ± 0.2% | 18009.30 ± 0.9% | 2425.10 ± 4.3% | 15.98 ± 0.2% | 110.62 ± 0.2% | 19069.63 ± 0.2% | 30.45 | 1.00 | 1.06 | 7.87 |
| literal: a word, second text | 123 | 22763.69 ± 0.4% | 6069.83 ± 2.9% | 34.87 ± 0.3% | 18934.13 ± 0.2% | 9699.32 ± 4.8% | 23.41 ± 0.1% | 107.77 ± 0.9% | 22763.39 ± 0.4% | 3.75 | 1.00 | 1.20 | 2.35 |
| class: two capitalized words | 1331 | 1269.73 ± 1.5% | 628.01 ± 0.6% | 32.96 ± 0.2% | 569.91 ± 0.3% | 51.22 ± 20.5% | 17.47 ± 0.3% | 97.40 ± 0.3% | 1272.00 ± 0.8% | 2.02 | 1.00 | 2.23 | 24.79 |
| class: a word that ends in ing | 3399 | 595.39 ± 0.4% | 594.62 ± 0.4% | 23.54 ± 0.1% | 534.29 ± 0.6% | 37.61 ± 7.1% | 9.45 ± 0.3% | 27.83 ± 0.3% | 598.78 ± 0.4% | 1.00 | 0.99 | 1.11 | 15.83 |
| class: a word in capitals | 2332 | 1797.02 ± 0.3% | 626.78 ± 0.4% | 34.40 ± 0.2% | 561.43 ± 0.3% | 54.04 ± 8.7% | 19.93 ± 0.3% | 119.95 ± 0.6% | 1803.73 ± 1.6% | 2.87 | 1.00 | 3.20 | 33.25 |
| class: a number | 8288 | 3525.47 ± 0.4% | 847.10 ± 0.2% | 34.35 ± 0.1% | 1929.41 ± 0.2% | 56.19 ± 14.8% | 0.65 ± 0.3% | 84.05 ± 1.0% | 3543.15 ± 1.2% | 4.16 | 1.00 | 1.83 | 62.74 |
| class: two capitalized words, second text | 5359 | 545.44 ± 1.0% | 547.76 ± 0.5% | 30.22 ± 0.2% | 477.15 ± 0.3% | 44.59 ± 15.1% | 19.28 ± 0.3% | 89.80 ± 0.2% | 546.94 ± 1.3% | 1.00 | 1.00 | 1.14 | 12.23 |
| other: a word between two words | 6104 | 792.18 ± 0.2% | 630.50 ± 0.8% | 30.19 ± 0.2% | 777.87 ± 0.8% | 137.49 ± 9.3% | 13.41 ± 0.1% | 98.92 ± 0.2% | 794.05 ± 0.6% | 1.26 | 1.00 | 1.02 | 5.76 |
| other: a number before a unit, second text | 1481 | 7790.51 ± 0.7% | 1381.77 ± 0.3% | 33.20 ± 0.1% | 7570.62 ± 0.2% | 50.90 ± 21.2% | 20.66 ± 0.3% | 92.76 ± 0.1% | 7775.05 ± 1.0% | 5.64 | 1.00 | 1.03 | 153.05 |
| other: a heading's start tag | 110 | 16081.33 ± 0.1% | 752.84 ± 0.7% | 34.23 ± 0.2% | 1763.81 ± 0.3% | 1608.85 ± 3.1% | 19.32 ± 0.3% | 123.84 ± 0.5% | 16093.27 ± 0.2% | 21.36 | 1.00 | 9.12 | 10.00 |
| other: a whole word | 217 | 18845.14 ± 0.2% | 622.52 ± 0.7% | 35.08 ± 0.2% | 16186.42 ± 0.4% | 65.34 ± 0.3% | 17.59 ± 0.1% | 76.59 ± 0.2% | 18873.07 ± 0.2% | 30.27 | 1.00 | 1.16 | 288.44 |
| other: a line's first word, second text | 3716 | 3178.55 ± 1.3% | 619.36 ± 0.4% | 39.32 ± 0.4% | 2301.17 ± 1.1% | 84.13 ± 3.9% | refused | refused | 3190.42 ± 1.8% | 5.13 | 1.00 | 1.38 | 37.78 |
| other: fourteen octets before an x | 87 | 28500.40 ± 0.1% | 329.44 ± 0.2% | 10.11 ± 0.1% | 4434.78 ± 0.2% | 13.29 ± 0.5% | differs | 25.60 ± 1.5% | 28421.63 ± 0.7% | 86.51 | 1.00 | 6.43 | 2144.66 |
| other: a Greek word | 21815 | 546.67 ± 0.3% | 416.16 ± 0.1% | 47.50 ± 0.2% | 299.94 ± 0.1% | 54.61 ± 0.9% | differs | refused | 544.44 ± 0.1% | 1.31 | 1.00 | 1.82 | 10.01 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.60 ± 0.2% | 33.57 ± 0.2% | 1.30 ± 0.2% | 19.24 ± 0.2% | 3.44 ± 0.2% | differs | 5.68 ± 0.3% | 33.57 ± 0.3% | 1.00 | 1.00 | 1.75 | 9.76 |
| a UUID | 32895 | 28.30 ± 0.1% | 28.27 ± 0.1% | 1.07 ± 0.7% | 14.73 ± 0.1% | 3.50 ± 0.2% | 0.81 ± 0.3% | 4.62 ± 1.1% | 28.24 ± 0.4% | 1.00 | 1.00 | 1.92 | 8.10 |
| an IPv4 address | 33176 | 44.56 ± 0.3% | 44.64 ± 0.1% | 2.93 ± 0.1% | 28.32 ± 0.2% | 8.36 ± 0.2% | differs | 5.91 ± 1.0% | 44.55 ± 0.3% | 1.00 | 1.00 | 1.57 | 5.33 |
| a date and time | 32954 | 39.11 ± 0.4% | 39.07 ± 0.5% | 2.17 ± 0.3% | 21.18 ± 0.1% | 9.39 ± 0.1% | 1.38 ± 0.1% | 9.63 ± 1.2% | 39.10 ± 0.4% | 1.00 | 1.00 | 1.85 | 4.17 |
| a field path | 32606 | 37.42 ± 0.3% | 37.54 ± 0.2% | 1.48 ± 0.1% | 22.84 ± 0.2% | 4.31 ± 0.2% | differs | 3.93 ± 0.8% | 37.51 ± 0.3% | 1.00 | 1.00 | 1.64 | 8.67 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.41 ± 0.6% | 14.47 ± 0.1% | 14.50 ± 0.0% | 13.80 ± 0.0% | 6.71 ± 0.9% | 1.05 ± 0.4% | none | 14.46 ± 0.3% | 1.00 | 1.00 | 1.04 | 2.15 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 240.79 ± 1.1% | 242.39 ± 0.9% | 291.43 ± 1.3% | 109.70 ± 0.4% | 290.92 ± 1.0% | 580.12 ± 2.8% | 4557.68 ± 1.2% | 241.75 ± 0.7% | 0.99 | 1.00 | 2.19 | 0.83 |
| a UUID | 62 | 167.07 ± 1.2% | 167.35 ± 0.8% | 190.56 ± 0.9% | 54.93 ± 0.7% | 134.81 ± 1.0% | 213.46 ± 2.7% | 5875.52 ± 0.9% | 166.86 ± 1.2% | 1.00 | 1.00 | 3.04 | 1.24 |
| an IPv4 address | 29 | 474.21 ± 0.6% | 474.37 ± 0.5% | 689.41 ± 0.2% | 96.33 ± 0.4% | 179.89 ± 0.6% | 373.36 ± 0.2% | 10137.33 ± 4.0% | 474.66 ± 0.6% | 1.00 | 1.00 | 4.92 | 2.64 |
| a date and time | 56 | 315.57 ± 0.7% | 315.72 ± 0.5% | 397.80 ± 0.4% | 91.69 ± 0.2% | 188.38 ± 0.8% | 387.47 ± 0.2% | 7026.61 ± 0.7% | 316.12 ± 0.2% | 1.00 | 1.00 | 3.44 | 1.68 |
| a field path | 39 | 239.08 ± 1.8% | 239.57 ± 1.2% | 287.24 ± 0.9% | 100.96 ± 0.2% | 270.05 ± 1.6% | 592.64 ± 0.4% | 5922.35 ± 1.7% | 238.25 ± 1.2% | 1.00 | 1.00 | 2.37 | 0.89 |
| literal: a word | 7 | 620.68 ± 1.5% | 658.27 ± 1.1% | 1147.35 ± 0.1% | 622.35 ± 0.3% | 847.16 ± 1.2% | 1170.32 ± 0.5% | 33736.87 ± 0.3% | 620.55 ± 1.4% | 0.94 | 1.00 | 1.00 | 0.73 |
| literal: a word that is not there | 8 | 588.48 ± 1.7% | 629.98 ± 1.4% | 1067.54 ± 0.4% | 575.77 ± 0.2% | 804.26 ± 1.7% | 1091.59 ± 0.3% | 34026.63 ± 0.1% | 590.40 ± 0.8% | 0.93 | 1.00 | 1.02 | 0.73 |
| literal: one of four words | 26 | 254.41 ± 0.1% | 391.12 ± 0.1% | 526.60 ± 0.2% | 55.86 ± 0.3% | 323.14 ± 2.3% | 435.53 ± 1.4% | 22341.75 ± 1.7% | 254.71 ± 0.2% | 0.65 | 1.00 | 4.55 | 0.79 |
| literal: a word in any case | 11 | 481.71 ± 0.6% | 510.47 ± 0.9% | 771.79 ± 0.1% | 17.78 ± 0.5% | 881.29 ± 1.3% | refused | 29832.26 ± 0.3% | 483.01 ± 0.3% | 0.94 | 1.00 | 27.09 | 0.55 |
| literal: an href attribute | 12 | 337.80 ± 0.5% | 346.51 ± 0.2% | 454.20 ± 0.4% | 44.01 ± 0.4% | 649.02 ± 1.5% | 955.06 ± 0.4% | 27072.03 ± 0.2% | 337.24 ± 0.3% | 0.97 | 1.00 | 7.67 | 0.52 |
| literal: a word, second text | 10 | 542.52 ± 0.9% | 582.60 ± 0.4% | 936.73 ± 0.1% | 525.84 ± 2.2% | 709.36 ± 1.1% | 977.97 ± 0.3% | 33151.01 ± 0.1% | 541.90 ± 1.0% | 0.93 | 1.00 | 1.03 | 0.76 |
| class: two capitalized words | 23 | 484.24 ± 0.6% | 525.05 ± 1.1% | 791.46 ± 0.2% | 127.02 ± 1.7% | 672.41 ± 1.1% | 914.30 ± 1.0% | 7802.22 ± 1.1% | 485.27 ± 0.4% | 0.92 | 1.00 | 3.81 | 0.72 |
| class: a word that ends in ing | 9 | 571.82 ± 0.9% | 647.57 ± 1.1% | 1160.82 ± 0.2% | 167.48 ± 1.3% | 987.78 ± 0.9% | 1387.57 ± 0.1% | 20446.15 ± 2.2% | 572.70 ± 0.6% | 0.88 | 1.00 | 3.41 | 0.58 |
| class: a word in capitals | 16 | 537.93 ± 0.2% | 581.05 ± 0.6% | 1013.66 ± 0.1% | 172.45 ± 1.8% | 982.19 ± 2.8% | 1259.09 ± 0.2% | 10511.62 ± 3.0% | 537.89 ± 0.2% | 0.93 | 1.00 | 3.12 | 0.55 |
| class: a number | 6 | 663.19 ± 0.5% | 733.62 ± 0.6% | 1510.87 ± 0.2% | 47.32 ± 2.2% | 1814.72 ± 0.7% | 2207.81 ± 1.3% | 29677.97 ± 0.1% | 666.32 ± 0.8% | 0.90 | 1.00 | 14.02 | 0.37 |
| class: two capitalized words, second text | 23 | 484.51 ± 1.1% | 526.92 ± 0.9% | 790.24 ± 0.1% | 126.31 ± 2.4% | 673.67 ± 3.7% | 901.17 ± 0.7% | 7849.47 ± 3.2% | 485.15 ± 0.3% | 0.92 | 1.00 | 3.84 | 0.72 |
| other: a word between two words | 13 | 551.63 ± 0.4% | 565.52 ± 0.9% | 889.03 ± 0.1% | 166.68 ± 0.8% | 654.51 ± 1.8% | 992.29 ± 0.5% | 18448.05 ± 2.2% | 551.81 ± 0.3% | 0.98 | 1.00 | 3.31 | 0.84 |
| other: a number before a unit, second text | 15 | 417.04 ± 0.6% | 459.38 ± 0.5% | 680.65 ± 0.5% | 44.97 ± 0.5% | 840.87 ± 2.0% | 1116.47 ± 0.2% | 20378.07 ± 0.4% | 417.96 ± 1.0% | 0.91 | 1.00 | 9.27 | 0.50 |
| other: a heading's start tag | 13 | 356.80 ± 0.7% | 361.83 ± 0.1% | 482.97 ± 0.6% | 42.53 ± 2.3% | 811.98 ± 1.0% | 1085.83 ± 0.2% | 23723.09 ± 0.4% | 357.10 ± 0.4% | 0.99 | 1.00 | 8.39 | 0.44 |
| other: a whole word | 11 | 563.78 ± 2.0% | 589.78 ± 2.2% | 953.77 ± 0.4% | 151.24 ± 0.9% | 744.04 ± 0.9% | 1024.51 ± 0.3% | 33055.54 ± 0.1% | 562.51 ± 2.4% | 0.96 | 1.00 | 3.73 | 0.76 |
| other: a line's first word, second text | 17 | 563.44 ± 0.8% | 593.80 ± 1.2% | 1005.94 ± 0.1% | 163.69 ± 0.3% | 918.78 ± 1.1% | refused | refused | 564.96 ± 1.0% | 0.95 | 1.00 | 3.44 | 0.61 |
| other: fourteen octets before an x | 16 | 123.77 ± 0.2% | 167.52 ± 0.1% | 196.27 ± 0.1% | 16.10 ± 0.1% | 589.47 ± 1.2% | 490.13 ± 0.4% | 16389.83 ± 0.3% | 123.90 ± 0.4% | 0.74 | 1.00 | 7.69 | 0.21 |
| other: a Greek word | 8 | 460.88 ± 0.3% | 625.38 ± 0.3% | 1156.38 ± 1.5% | 53.63 ± 0.1% | 1809.94 ± 1.3% | 2102.39 ± 0.5% | refused | 461.82 ± 0.7% | 0.74 | 1.00 | 8.59 | 0.25 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22310.89 ± 0.3% | not timed | not timed | 17709.98 ± 0.3% | 3162.11 ± 15.2% | not timed | not timed | 22330.82 ± 0.2% | | 1.00 | 1.26 | 7.06 |
| 01-literal/sherlock-casei-en | 522 | 14035.97 ± 0.1% | not timed | not timed | 3617.12 ± 0.1% | 41.87 ± 0.2% | not timed | not timed | 14032.10 ± 0.1% | | 1.00 | 3.88 | 335.25 |
| 01-literal/sherlock-ru | 724 | 22343.64 ± 0.2% | not timed | not timed | 17925.15 ± 0.0% | 1835.11 ± 6.6% | not timed | not timed | 22360.84 ± 0.1% | | 1.00 | 1.25 | 12.18 |
| 01-literal/sherlock-casei-ru | 746 | 6172.86 ± 0.3% | not timed | not timed | 3402.13 ± 0.6% | 42.43 ± 2.7% | not timed | not timed | 6175.01 ± 0.3% | | 1.00 | 1.81 | 145.47 |
| 01-literal/sherlock-zh | 30 | 22940.97 ± 0.2% | not timed | not timed | 19819.81 ± 0.2% | 2320.05 ± 25.7% | not timed | not timed | 22950.69 ± 0.1% | | 1.00 | 1.16 | 9.89 |
| 02-literal-alternate/sherlock-en | 714 | 6904.79 ± 0.7% | not timed | not timed | 3806.99 ± 0.1% | 22.51 ± 4.3% | not timed | not timed | 6914.44 ± 0.8% | | 1.00 | 1.81 | 306.72 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2543.01 ± 9.2% | not timed | not timed | 798.03 ± 0.3% | 14.30 ± 0.1% | not timed | not timed | 2539.24 ± 5.1% | | 1.00 | 3.19 | 177.84 |
| 02-literal-alternate/sherlock-ru | 899 | 5822.07 ± 0.8% | not timed | not timed | 3152.77 ± 0.7% | 29.78 ± 0.4% | not timed | not timed | 5842.85 ± 0.3% | | 1.00 | 1.85 | 195.48 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2170.58 ± 4.9% | not timed | not timed | 1275.66 ± 0.4% | 11.93 ± 0.2% | not timed | not timed | 2201.87 ± 5.3% | | 0.99 | 1.70 | 181.94 |
| 02-literal-alternate/sherlock-zh | 207 | 7627.65 ± 0.2% | not timed | not timed | 3969.78 ± 0.0% | 42.29 ± 0.2% | not timed | not timed | 7630.59 ± 0.1% | | 1.00 | 1.92 | 180.38 |
| 03-date/ascii | 111817 | 142.65 ± 0.7% | not timed | not timed | 107.80 ± 0.2% | 0.30 ± 2.8% | not timed | not timed | 142.62 ± 0.5% | | 1.00 | 1.32 | 477.72 |
| 04-ruff-noqa/real | 84 | 546.13 ± 0.2% | not timed | not timed | 492.07 ± 0.2% | 23.95 ± 0.7% | not timed | not timed | 546.90 ± 0.1% | | 1.00 | 1.11 | 22.81 |
| 04-ruff-noqa/tweaked | 44 | 1040.92 ± 0.2% | not timed | not timed | 501.42 ± 2.2% | 465.38 ± 1.9% | not timed | not timed | 1039.82 ± 0.1% | | 1.00 | 2.08 | 2.24 |
| 05-lexer-veryl/single | 124800 | 7.03 ± 3.1% | not timed | not timed | 6.41 ± 0.2% | 0.30 ± 6.5% | not timed | not timed | 7.06 ± 0.4% | | 1.00 | 1.10 | 23.50 |
| 06-cloud-flare-redos/original | 107 | 470.29 ± 0.2% | not timed | not timed | 235.05 ± 0.1% | 29.28 ± 0.1% | not timed | not timed | 470.21 ± 0.1% | | 1.00 | 2.00 | 16.06 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.73 ± 0.2% | not timed | not timed | 238.04 ± 0.2% | 31.48 ± 0.1% | not timed | not timed | 468.85 ± 0.1% | | 1.01 | 1.98 | 14.98 |
| 06-cloud-flare-redos/simplified-long | 10000 | 572.46 ± 0.4% | not timed | not timed | 264.79 ± 0.0% | 33.01 ± 0.2% | not timed | not timed | 572.05 ± 0.4% | | 1.00 | 2.16 | 17.34 |
| 07-unicode-character-data/parse-line | 558784 | 298.22 ± 1.4% | not timed | not timed | 202.27 ± 0.2% | 57.54 ± 4.1% | not timed | not timed | 297.64 ± 0.6% | | 1.00 | 1.47 | 5.18 |
| 08-words/all-english | 56691 | 143.48 ± 1.0% | not timed | not timed | 88.03 ± 0.2% | 18.17 ± 12.4% | not timed | not timed | 142.22 ± 0.7% | | 1.01 | 1.63 | 7.90 |
| 08-words/long-english | 839 | 637.04 ± 0.2% | not timed | not timed | 578.33 ± 0.3% | 42.23 ± 0.3% | not timed | not timed | 640.40 ± 0.3% | | 0.99 | 1.10 | 15.09 |
| 09-aws-keys/full | 0 | 1088.14 ± 0.2% | not timed | not timed | 522.33 ± 0.1% | 76.84 ± 0.4% | not timed | not timed | 1088.55 ± 0.3% | | 1.00 | 2.08 | 14.16 |
| 09-aws-keys/quick | 0 | 1252.46 ± 0.2% | not timed | not timed | 1082.91 ± 0.1% | 537.52 ± 2.0% | not timed | not timed | 1253.30 ± 0.4% | | 1.00 | 1.16 | 2.33 |
| 10-bounded-repeat/letters-en | 1833 | 695.33 ± 2.6% | not timed | not timed | 582.21 ± 2.5% | 26.93 ± 0.4% | not timed | not timed | 696.33 ± 0.7% | | 1.00 | 1.19 | 25.82 |
| 10-bounded-repeat/letters-ru | 3475 | 562.29 ± 4.3% | not timed | not timed | 523.62 ± 4.0% | 28.75 ± 8.8% | not timed | not timed | 561.61 ± 1.8% | | 1.00 | 1.07 | 19.56 |
| 10-bounded-repeat/context | 53 | 138.16 ± 2.7% | not timed | not timed | 80.60 ± 0.5% | 26.56 ± 0.4% | not timed | not timed | 137.58 ± 2.7% | | 1.00 | 1.71 | 5.20 |
| 10-bounded-repeat/capitals | 11 | 649.23 ± 7.6% | not timed | not timed | 591.50 ± 0.5% | 46.54 ± 0.2% | not timed | not timed | 651.75 ± 7.7% | | 1.00 | 1.10 | 13.95 |
| 11-unstructured-to-json/extract | 600 | 113.61 ± 0.8% | not timed | not timed | 87.50 ± 0.1% | 59.71 ± 1.7% | not timed | not timed | 113.22 ± 1.6% | | 1.00 | 1.30 | 1.90 |
| 12-dictionary/single | 1 | 583.52 ± 2.0% | not timed | not timed | 540.44 ± 0.2% | 0.59 ± 0.1% | not timed | not timed | 585.76 ± 2.6% | | 1.00 | 1.08 | 981.04 |
| 14-quadratic/1x | 100 | 33.41 ± 0.3% | not timed | not timed | 12.36 ± 0.0% | 1.19 ± 0.8% | not timed | not timed | 32.87 ± 0.1% | | 1.02 | 2.70 | 28.12 |
| 14-quadratic/2x | 200 | 30.74 ± 0.2% | not timed | not timed | 6.15 ± 0.1% | 0.64 ± 0.4% | not timed | not timed | 30.30 ± 0.1% | | 1.01 | 5.00 | 47.81 |
| 14-quadratic/10x | 1000 | 17.81 ± 0.2% | not timed | not timed | 1.21 ± 0.0% | 0.14 ± 1.2% | not timed | not timed | 17.72 ± 0.9% | | 1.00 | 14.69 | 130.64 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 1.0% | not timed | not timed | 0.39 ± 0.8% | 0.74 ± 2.7% | not timed | not timed | 1.38 ± 0.6% | | 1.00 | 3.52 | 1.86 |
| 04-ruff-noqa/compile-real | 1 | 116.87 ± 0.5% | not timed | not timed | 15.99 ± 0.4% | 191.12 ± 1.4% | not timed | not timed | 116.51 ± 0.4% | | 1.00 | 7.31 | 0.61 |
| 05-lexer-veryl/compile-single | 1 | 16.97 ± 0.3% | not timed | not timed | 3.10 ± 0.7% | 8.92 ± 2.0% | not timed | not timed | 16.99 ± 0.1% | | 1.00 | 5.48 | 1.90 |
| 07-unicode-character-data/compile | 1 | 135.72 ± 0.9% | not timed | not timed | 32.22 ± 0.3% | 49.84 ± 2.1% | not timed | not timed | 135.59 ± 1.2% | | 1.00 | 4.21 | 2.72 |
| 09-aws-keys/compile-full | 1 | 65.25 ± 1.3% | not timed | not timed | 9.58 ± 0.9% | 32.36 ± 1.7% | not timed | not timed | 65.80 ± 0.4% | | 0.99 | 6.81 | 2.02 |
| 09-aws-keys/compile-quick | 1 | 211.86 ± 0.3% | not timed | not timed | 57.02 ± 0.3% | 181.06 ± 1.4% | not timed | not timed | 210.36 ± 0.4% | | 1.01 | 3.72 | 1.17 |
| 10-bounded-repeat/compile-context | 1 | 82.28 ± 0.2% | not timed | not timed | 12.75 ± 0.4% | 21.53 ± 1.3% | not timed | not timed | 81.76 ± 0.2% | | 1.01 | 6.46 | 3.82 |
| 10-bounded-repeat/compile-capitals | 1 | 99.48 ± 1.0% | not timed | not timed | 9.16 ± 0.4% | 31.72 ± 1.1% | not timed | not timed | 98.89 ± 0.4% | | 1.01 | 10.85 | 3.14 |
| 11-unstructured-to-json/compile | 1 | 206.25 ± 0.6% | not timed | not timed | 51.01 ± 0.5% | 94.58 ± 1.2% | not timed | not timed | 204.02 ± 0.4% | | 1.01 | 4.04 | 2.18 |
| 12-dictionary/compile-single | 1 | 0.40 ± 2.9% | not timed | not timed | 0.08 ± 0.6% | 0.12 ± 31.3% | not timed | not timed | 0.41 ± 1.1% | | 0.99 | 5.15 | 3.42 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.20 ± 0.3% | not timed | not timed | 7.53 ± 0.1% | 0.78 ± 12.2% | not timed | not timed | 10.24 ± 1.3% | | 1.00 | 1.36 | 13.07 |
| dictionary/search/english-10 | 690 | 466.49 ± 6.5% | not timed | not timed | 250.75 ± 3.2% | 0.01 ± 0.2% | not timed | not timed | 479.01 ± 7.1% | | 0.97 | 1.86 | 40552.19 |
| dictionary/search/english-15 | 15 | 582.29 ± 4.5% | not timed | not timed | 545.48 ± 0.3% | 0.55 ± 2.5% | not timed | not timed | 585.20 ± 2.2% | | 1.00 | 1.07 | 1065.60 |
| folly/awyer-inn-busted | 1 | 33010.46 ± 0.2% | not timed | not timed | 145.35 ± 0.2% | 56.56 ± 0.6% | not timed | not timed | 32961.98 ± 0.3% | | 1.00 | 227.11 | 583.62 |
| folly/literal-never-match-rare | 0 | 24693.68 ± 0.4% | not timed | not timed | 20402.97 ± 0.3% | 39001.14 ± 0.3% | not timed | not timed | 24706.58 ± 0.7% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14793.28 ± 7.3% | not timed | not timed | 20349.78 ± 0.0% | 2026.12 ± 2.2% | not timed | not timed | 14972.56 ± 6.6% | | 0.99 | 0.73 | 7.30 |
| folly/literal-never-match-tricksy | 1 | 11227.82 ± 0.1% | not timed | not timed | 5881.93 ± 0.5% | 2904.61 ± 0.2% | not timed | not timed | 11229.15 ± 0.1% | | 1.00 | 1.91 | 3.87 |
| grep/every-line | 239963 | 1488.15 ± 1.5% | not timed | not timed | 1044.70 ± 0.1% | 422.27 ± 18.1% | not timed | not timed | 1491.02 ± 0.4% | | 1.00 | 1.42 | 3.52 |
| grep/long-words-ascii | 5073 | 583.93 ± 0.4% | not timed | not timed | 494.03 ± 0.5% | 59.65 ± 6.9% | not timed | not timed | 584.21 ± 0.2% | | 1.00 | 1.18 | 9.79 |
| imported/leipzig/twain | 811 | 22768.01 ± 1.5% | not timed | not timed | 19841.61 ± 0.1% | 12392.98 ± 9.7% | not timed | not timed | 22750.01 ± 0.6% | | 1.00 | 1.15 | 1.84 |
| imported/leipzig/twain-insensitive | 965 | 9532.43 ± 6.0% | not timed | not timed | 3925.58 ± 5.7% | 51.72 ± 1.6% | not timed | not timed | 9682.26 ± 2.8% | | 0.98 | 2.43 | 184.31 |
| imported/leipzig/shing | 1540 | 16467.99 ± 5.7% | not timed | not timed | 14270.64 ± 0.7% | 44.05 ± 0.9% | not timed | not timed | 17145.15 ± 7.7% | | 0.96 | 1.15 | 373.89 |
| imported/leipzig/huck-saw | 262 | 7706.22 ± 158.5% | not timed | not timed | 5292.00 ± 2.7% | 43.12 ± 7.3% | not timed | not timed | 7946.27 ± 85.2% | | 0.97 | 1.46 | 178.72 |
| imported/leipzig/word-ending-nn | 262 | 611.26 ± 0.6% | not timed | not timed | 589.60 ± 0.8% | 33.51 ± 0.9% | not timed | not timed | 609.50 ± 1.4% | | 1.00 | 1.04 | 18.24 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11370.72 ± 2.9% | not timed | not timed | 4662.53 ± 1.1% | 14.24 ± 0.1% | not timed | not timed | 11558.99 ± 4.1% | | 0.98 | 2.44 | 798.76 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7373.58 ± 4.9% | not timed | not timed | 5112.36 ± 3.5% | 22.58 ± 7.0% | not timed | not timed | 7262.11 ± 6.5% | | 1.02 | 1.44 | 326.56 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4041.35 ± 3.1% | not timed | not timed | 489.34 ± 5.2% | 14.20 ± 0.3% | not timed | not timed | 4011.17 ± 5.4% | | 1.01 | 8.26 | 284.56 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7033.15 ± 2.9% | not timed | not timed | 565.52 ± 4.8% | 14.69 ± 0.1% | not timed | not timed | 6876.87 ± 5.7% | | 1.02 | 12.44 | 478.88 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6911.10 ± 0.9% | not timed | not timed | 564.82 ± 2.0% | 12.26 ± 1.3% | not timed | not timed | 6738.20 ± 5.4% | | 1.03 | 12.24 | 563.69 |
| imported/leipzig/tom-river | 2 | 6063.45 ± 7.2% | not timed | not timed | 4876.78 ± 3.7% | 41.46 ± 0.2% | not timed | not timed | 6254.84 ± 5.4% | | 0.97 | 1.24 | 146.25 |
| imported/leipzig/ing | 78424 | 604.66 ± 1.7% | not timed | not timed | 535.20 ± 2.1% | 35.68 ± 4.1% | not timed | not timed | 601.92 ± 0.9% | | 1.00 | 1.13 | 16.95 |
| imported/leipzig/ing-whitespace | 55248 | 1906.60 ± 3.8% | not timed | not timed | 2159.30 ± 3.1% | 27.11 ± 4.1% | not timed | not timed | 1909.40 ± 4.2% | | 1.00 | 0.88 | 70.32 |
| imported/leipzig/awyer-inn | 209 | 5937.84 ± 4.5% | not timed | not timed | 3899.89 ± 4.2% | 29.84 ± 0.3% | not timed | not timed | 5848.96 ± 4.1% | | 1.02 | 1.52 | 198.96 |
| imported/leipzig/quotes-bounded | 8886 | 2380.75 ± 4.7% | not timed | not timed | 3018.80 ± 2.0% | 48.56 ± 0.6% | not timed | not timed | 2403.08 ± 2.1% | | 0.99 | 0.79 | 49.03 |
| imported/leipzig/non-ascii-alternate | 2 | 12107.02 ± 3.1% | not timed | not timed | 5237.52 ± 1.4% | 66.49 ± 1.5% | not timed | not timed | 12133.99 ± 4.2% | | 1.00 | 2.31 | 182.09 |
| imported/leipzig/math-symbols | 69 | 2624.70 ± 5.0% | not timed | not timed | 570.03 ± 2.8% | 46.42 ± 0.4% | not timed | not timed | 2689.10 ± 6.5% | | 0.98 | 4.60 | 56.54 |
| imported/leipzig/bounded-strings-ending-z | 0 | 593.32 ± 2.8% | not timed | not timed | 573.55 ± 4.5% | 30.63 ± 0.7% | not timed | not timed | 593.87 ± 3.7% | | 1.00 | 1.03 | 19.37 |
| imported/lh3lh3-reb/uri | 17549 | 1179.99 ± 0.4% | not timed | not timed | 1190.39 ± 1.4% | 33.18 ± 2.4% | not timed | not timed | 1181.55 ± 0.3% | | 1.00 | 0.99 | 35.56 |
| imported/lh3lh3-reb/email | 15057 | 1560.97 ± 0.5% | not timed | not timed | 1249.90 ± 0.2% | 39.77 ± 2.5% | not timed | not timed | 1566.91 ± 0.9% | | 1.00 | 1.25 | 39.25 |
| imported/lh3lh3-reb/date | 668 | 1298.01 ± 0.5% | not timed | not timed | 1110.77 ± 0.2% | 61.12 ± 3.8% | not timed | not timed | 1300.03 ± 0.7% | | 1.00 | 1.17 | 21.24 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 767.37 ± 0.5% | not timed | not timed | 438.31 ± 0.3% | 20.00 ± 0.4% | not timed | not timed | 766.02 ± 0.3% | | 1.00 | 1.75 | 38.37 |
| imported/mariomka/email | 92 | 32233.38 ± 1.7% | not timed | not timed | 33298.47 ± 0.9% | 42.30 ± 0.8% | not timed | not timed | 32487.54 ± 1.2% | | 0.99 | 0.97 | 762.07 |
| imported/mariomka/uri | 5301 | 6212.77 ± 2.1% | not timed | not timed | 6358.27 ± 1.6% | 42.55 ± 0.5% | not timed | not timed | 6186.75 ± 3.9% | | 1.00 | 0.98 | 146.03 |
| imported/mariomka/ip | 5 | 2920.89 ± 3.0% | not timed | not timed | 3061.72 ± 0.7% | 27.64 ± 0.3% | not timed | not timed | 2919.17 ± 4.8% | | 1.00 | 0.95 | 105.67 |
| imported/rsc/no-exponential | 0 | 822.06 ± 0.0% | not timed | not timed | 371.82 ± 0.2% | 29.64 ± 0.5% | not timed | not timed | 822.51 ± 0.1% | | 1.00 | 2.21 | 27.73 |
| imported/rsc/literal | 1 | 3179.02 ± 1.9% | not timed | not timed | 1830.21 ± 0.1% | 266.17 ± 11.2% | not timed | not timed | 3184.36 ± 7.6% | | 1.00 | 1.74 | 11.94 |
| imported/rsc/not-literal | 2 | 1200.84 ± 1.1% | not timed | not timed | 972.68 ± 0.2% | 59.32 ± 7.8% | not timed | not timed | 1193.46 ± 5.2% | | 1.01 | 1.23 | 20.24 |
| imported/rsc/match-class | 1 | 2289.90 ± 1.3% | not timed | not timed | 2105.56 ± 0.1% | 76.10 ± 8.8% | not timed | not timed | 2258.07 ± 0.1% | | 1.01 | 1.09 | 30.09 |
| imported/rsc/match-class-in-range | 1 | 2299.77 ± 1.2% | not timed | not timed | 2811.46 ± 0.2% | 77.94 ± 7.2% | not timed | not timed | 2292.63 ± 0.1% | | 1.00 | 0.82 | 29.51 |
| imported/rsc/match-class-unicode | 1 | 588.11 ± 0.5% | not timed | not timed | 511.52 ± 0.1% | 86.37 ± 0.4% | not timed | not timed | 589.37 ± 0.2% | | 1.00 | 1.15 | 6.81 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1844.79 ± 6.5% | not timed | not timed | 994.03 ± 0.1% | 311.57 ± 0.3% | not timed | not timed | 1849.01 ± 4.0% | | 1.00 | 1.86 | 5.92 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27386.20 ± 1.9% | not timed | not timed | 15027.17 ± 0.1% | 4651.75 ± 0.7% | not timed | not timed | 26827.21 ± 5.4% | | 1.02 | 1.82 | 5.89 |
| imported/rsc/anchored-literal-short-match | 4 | 894.27 ± 8.6% | not timed | not timed | 513.01 ± 0.1% | 112.06 ± 12.2% | not timed | not timed | 943.41 ± 8.2% | | 0.95 | 1.74 | 7.98 |
| imported/rsc/anchored-literal-long-match | 4 | 13827.94 ± 7.7% | not timed | not timed | 7650.67 ± 0.3% | 1629.37 ± 2.9% | not timed | not timed | 14167.35 ± 9.9% | | 0.98 | 1.81 | 8.49 |
| imported/rsc/one-pass-short | 17 | 523.44 ± 6.4% | not timed | not timed | 232.28 ± 0.1% | 40.94 ± 13.4% | not timed | not timed | 524.23 ± 1.1% | | 1.00 | 2.25 | 12.78 |
| imported/rsc/one-pass-short-not | 17 | 311.33 ± 1.7% | not timed | not timed | 254.84 ± 0.1% | 40.55 ± 15.3% | not timed | not timed | 311.07 ± 2.0% | | 1.00 | 1.22 | 7.68 |
| imported/rsc/one-pass-long-prefix | 26 | 480.19 ± 2.0% | not timed | not timed | 291.75 ± 0.4% | 124.26 ± 7.6% | not timed | not timed | 488.64 ± 1.0% | | 0.98 | 1.65 | 3.86 |
| imported/rsc/one-pass-long-prefix-not | 26 | 487.83 ± 1.3% | not timed | not timed | 291.96 ± 0.1% | 87.85 ± 9.8% | not timed | not timed | 487.36 ± 1.3% | | 1.00 | 1.67 | 5.55 |
| imported/rsc/long-needle1 | 31 | 24579.51 ± 0.1% | not timed | not timed | 20310.02 ± 0.1% | 5.10 ± 0.8% | not timed | not timed | 24586.02 ± 0.1% | | 1.00 | 1.21 | 4818.03 |
| imported/rsc/long-needle2 | 31 | 24550.22 ± 0.0% | not timed | not timed | 298.04 ± 0.2% | 5.10 ± 0.6% | not timed | not timed | 24560.54 ± 0.1% | | 1.00 | 82.37 | 4810.23 |
| imported/rsc/easy0-32 | 26 | 1858.85 ± 5.7% | not timed | not timed | 1829.35 ± 0.0% | 189.84 ± 10.8% | not timed | not timed | 1860.82 ± 7.0% | | 1.00 | 1.02 | 9.79 |
| imported/rsc/easy0-1k | 26 | 16145.03 ± 1.4% | not timed | not timed | 13739.81 ± 0.1% | 2971.51 ± 19.6% | not timed | not timed | 16156.99 ± 1.5% | | 1.00 | 1.18 | 5.43 |
| imported/rsc/easy0-32k | 26 | 24355.21 ± 0.1% | not timed | not timed | 20116.96 ± 0.0% | 21809.27 ± 32.7% | not timed | not timed | 24340.86 ± 1.2% | | 1.00 | 1.21 | 1.12 |
| imported/rsc/easy0-1mb | 26 | 24747.71 ± 0.1% | not timed | not timed | 20416.16 ± 0.0% | 39524.46 ± 2.8% | not timed | not timed | 24750.64 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 890.03 ± 1.3% | not timed | not timed | 697.19 ± 0.0% | 178.24 ± 14.3% | not timed | not timed | 898.66 ± 1.7% | | 0.99 | 1.28 | 4.99 |
| imported/rsc/easy1-1k | 19 | 18156.13 ± 8.8% | not timed | not timed | 14295.84 ± 0.2% | 3003.20 ± 10.1% | not timed | not timed | 18398.12 ± 0.1% | | 0.99 | 1.27 | 6.05 |
| imported/rsc/easy1-32k | 19 | 574653.36 ± 1.7% | not timed | not timed | 446397.61 ± 0.1% | 23352.45 ± 8.8% | not timed | not timed | 576875.32 ± 0.0% | | 1.00 | 1.29 | 24.61 |
| imported/rsc/easy1-1mb | 19 | 18392107.11 ± 0.0% | not timed | not timed | 14459425.50 ± 0.1% | 39483.35 ± 1.5% | not timed | not timed | 18502655.88 ± 0.1% | | 0.99 | 1.27 | 465.82 |
| imported/rsc/medium-32 | 27 | 819.10 ± 0.3% | not timed | not timed | 677.56 ± 0.2% | 91.57 ± 7.6% | not timed | not timed | 813.31 ± 1.3% | | 1.01 | 1.21 | 8.95 |
| imported/rsc/medium-1k | 27 | 14598.56 ± 0.4% | not timed | not timed | 12178.72 ± 0.1% | 91.02 ± 1.0% | not timed | not timed | 14537.78 ± 0.3% | | 1.00 | 1.20 | 160.38 |
| imported/rsc/medium-32k | 27 | 455353.77 ± 0.5% | not timed | not timed | 377883.22 ± 0.1% | 64.31 ± 0.1% | not timed | not timed | 453450.69 ± 0.2% | | 1.00 | 1.21 | 7080.36 |
| imported/rsc/medium-1mb | 27 | 14613282.18 ± 0.5% | not timed | not timed | 12116253.59 ± 0.1% | 64.59 ± 0.2% | not timed | not timed | 14548139.79 ± 0.3% | | 1.00 | 1.21 | 226230.93 |
| imported/rsc/hard-32 | 58 | 435.70 ± 0.3% | not timed | not timed | 408.70 ± 0.2% | 63.38 ± 8.8% | not timed | not timed | 435.57 ± 1.6% | | 1.00 | 1.07 | 6.87 |
| imported/rsc/hard-1k | 27 | 14219.33 ± 0.9% | not timed | not timed | 12188.90 ± 0.0% | 52.42 ± 1.6% | not timed | not timed | 14167.62 ± 1.0% | | 1.00 | 1.17 | 271.26 |
| imported/rsc/hard-32k | 27 | 440979.07 ± 0.1% | not timed | not timed | 383158.32 ± 0.1% | 39.19 ± 0.1% | not timed | not timed | 441679.07 ± 0.1% | | 1.00 | 1.15 | 11251.22 |
| imported/rsc/hard-1mb | 51 | 8646607.60 ± 0.4% | not timed | not timed | 8068985.56 ± 0.1% | 39.27 ± 0.1% | not timed | not timed | 8625232.80 ± 0.1% | | 1.00 | 1.07 | 220186.61 |
| imported/rsc/reallyhard0-32 | 58 | 297.20 ± 0.1% | not timed | not timed | 256.64 ± 0.1% | 63.30 ± 9.7% | not timed | not timed | 296.96 ± 2.2% | | 1.00 | 1.16 | 4.69 |
| imported/rsc/reallyhard0-1k | 27 | 608.99 ± 0.4% | not timed | not timed | 571.15 ± 0.2% | 52.21 ± 0.9% | not timed | not timed | 605.82 ± 0.2% | | 1.01 | 1.07 | 11.66 |
| imported/rsc/reallyhard0-32k | 27 | 621.98 ± 0.1% | not timed | not timed | 595.78 ± 0.1% | 39.18 ± 0.3% | not timed | not timed | 618.93 ± 0.2% | | 1.00 | 1.04 | 15.87 |
| imported/rsc/reallyhard0-1mb | 51 | 609.83 ± 0.3% | not timed | not timed | 593.23 ± 0.3% | 39.28 ± 0.1% | not timed | not timed | 597.92 ± 0.2% | | 1.02 | 1.03 | 15.52 |
| imported/rsc/reallyreallyhard0-32 | 47 | 346.22 ± 1.7% | not timed | not timed | 218.24 ± 0.1% | 80.18 ± 12.3% | not timed | not timed | 344.45 ± 1.7% | | 1.01 | 1.59 | 4.32 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8142.89 ± 0.2% | not timed | not timed | 6885.19 ± 0.4% | 43.98 ± 0.3% | not timed | not timed | 8135.95 ± 0.1% | | 1.00 | 1.18 | 185.17 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23255.96 ± 0.1% | not timed | not timed | 19227.46 ± 0.1% | 33.48 ± 0.3% | not timed | not timed | 23260.24 ± 0.1% | | 1.00 | 1.21 | 694.63 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24656.31 ± 0.2% | not timed | not timed | 20329.86 ± 0.1% | 33.51 ± 1.4% | not timed | not timed | 24660.17 ± 0.1% | | 1.00 | 1.21 | 735.80 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 336.31 ± 1.4% | not timed | not timed | 241.52 ± 0.1% | 79.70 ± 7.9% | not timed | not timed | 337.79 ± 2.9% | | 1.00 | 1.39 | 4.22 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6988.01 ± 0.1% | not timed | not timed | 7319.42 ± 0.0% | 44.17 ± 1.1% | not timed | not timed | 6871.62 ± 0.1% | | 1.02 | 0.95 | 158.21 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22870.43 ± 0.0% | not timed | not timed | 19260.72 ± 0.1% | 33.47 ± 0.1% | not timed | not timed | 22898.19 ± 0.0% | | 1.00 | 1.19 | 683.22 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24630.85 ± 0.1% | not timed | not timed | 20339.14 ± 0.0% | 33.52 ± 0.1% | not timed | not timed | 24626.62 ± 0.0% | | 1.00 | 1.21 | 734.77 |
| imported/sherlock/name-sherlock | 776 | 22393.13 ± 1.6% | not timed | not timed | 19072.25 ± 0.1% | 10963.91 ± 20.5% | not timed | not timed | 22396.49 ± 2.2% | | 1.00 | 1.17 | 2.04 |
| imported/sherlock/name-holmes | 2766 | 16286.84 ± 5.7% | not timed | not timed | 16572.39 ± 0.3% | 3888.29 ± 12.4% | not timed | not timed | 16521.76 ± 1.4% | | 0.99 | 0.98 | 4.19 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22509.12 ± 7.0% | not timed | not timed | 19162.75 ± 0.1% | 10177.12 ± 25.0% | not timed | not timed | 22512.60 ± 4.5% | | 1.00 | 1.17 | 2.21 |
| imported/sherlock/name-sherlock-casei | 816 | 15194.44 ± 0.0% | not timed | not timed | 3867.59 ± 0.0% | 42.00 ± 0.2% | not timed | not timed | 15193.15 ± 0.1% | | 1.00 | 3.93 | 361.81 |
| imported/sherlock/name-holmes-casei | 2802 | 10750.98 ± 0.1% | not timed | not timed | 3308.61 ± 0.0% | 52.55 ± 0.3% | not timed | not timed | 10752.04 ± 0.2% | | 1.00 | 3.25 | 204.58 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12934.05 ± 0.1% | not timed | not timed | 3831.80 ± 0.1% | 41.92 ± 0.2% | not timed | not timed | 12934.87 ± 0.1% | | 1.00 | 3.38 | 308.54 |
| imported/sherlock/name-whitespace | 1461 | 18044.42 ± 1.7% | not timed | not timed | 15988.20 ± 0.0% | 8045.96 ± 24.0% | not timed | not timed | 18015.34 ± 1.5% | | 1.00 | 1.13 | 2.24 |
| imported/sherlock/name-alt1 | 1142 | 11469.13 ± 0.2% | not timed | not timed | 19798.27 ± 0.2% | 5626.59 ± 27.8% | not timed | not timed | 11469.43 ± 2.5% | | 1.00 | 0.58 | 2.04 |
| imported/sherlock/name-alt2 | 3542 | 9727.74 ± 0.1% | not timed | not timed | 3699.89 ± 0.1% | 40.77 ± 4.0% | not timed | not timed | 9727.42 ± 0.1% | | 1.00 | 2.63 | 238.61 |
| imported/sherlock/name-alt3 | 4507 | 6521.48 ± 0.6% | not timed | not timed | 3597.94 ± 0.2% | 13.40 ± 0.4% | not timed | not timed | 6522.95 ± 0.1% | | 1.00 | 1.81 | 486.85 |
| imported/sherlock/name-alt3-casei | 4593 | 2108.18 ± 11.8% | not timed | not timed | 332.77 ± 1.0% | 8.62 ± 0.6% | not timed | not timed | 2104.01 ± 6.1% | | 1.00 | 6.34 | 244.64 |
| imported/sherlock/name-alt4 | 3686 | 7321.32 ± 0.2% | not timed | not timed | 3945.24 ± 0.1% | 42.43 ± 0.2% | not timed | not timed | 7296.36 ± 0.2% | | 1.00 | 1.86 | 172.55 |
| imported/sherlock/name-alt4-casei | 4254 | 4137.50 ± 3.0% | not timed | not timed | 2891.92 ± 0.8% | 25.26 ± 0.3% | not timed | not timed | 4073.32 ± 1.7% | | 1.02 | 1.43 | 163.78 |
| imported/sherlock/name-alt5 | 4028 | 6826.56 ± 0.1% | not timed | not timed | 3652.84 ± 0.2% | 29.77 ± 0.6% | not timed | not timed | 6827.82 ± 0.0% | | 1.00 | 1.87 | 229.31 |
| imported/sherlock/name-alt5-casei | 4104 | 4998.10 ± 1.9% | not timed | not timed | 2413.39 ± 0.2% | 18.34 ± 0.7% | not timed | not timed | 5011.40 ± 0.6% | | 1.00 | 2.07 | 272.50 |
| imported/sherlock/no-match-uncommon | 0 | 24716.05 ± 0.1% | not timed | not timed | 20390.79 ± 0.1% | 36099.48 ± 0.1% | not timed | not timed | 24718.56 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23284.03 ± 0.1% | not timed | not timed | 20392.81 ± 0.1% | 1221.85 ± 1.1% | not timed | not timed | 23300.49 ± 0.1% | | 1.00 | 1.14 | 19.06 |
| imported/sherlock/no-match-really-common | 0 | 18788.26 ± 0.1% | not timed | not timed | 20059.25 ± 3.2% | 1220.64 ± 0.8% | not timed | not timed | 18798.78 ± 0.1% | | 1.00 | 0.94 | 15.39 |
| imported/sherlock/the-lower | 21654 | 2334.91 ± 4.2% | not timed | not timed | 2941.52 ± 2.7% | 283.03 ± 17.2% | not timed | not timed | 2352.48 ± 4.1% | | 0.99 | 0.79 | 8.25 |
| imported/sherlock/the-upper | 2223 | 13711.95 ± 0.5% | not timed | not timed | 15141.85 ± 0.7% | 3200.27 ± 16.6% | not timed | not timed | 13714.57 ± 2.3% | | 1.00 | 0.91 | 4.28 |
| imported/sherlock/the-casei | 23961 | 2061.18 ± 4.1% | not timed | not timed | 1367.95 ± 0.2% | 47.95 ± 36.5% | not timed | not timed | 2039.23 ± 4.7% | | 1.01 | 1.51 | 42.99 |
| imported/sherlock/everything-greedy | 581881 | 313.30 ± 7.0% | not timed | not timed | 192.86 ± 0.0% | 31.30 ± 30.6% | not timed | not timed | 312.44 ± 0.9% | | 1.00 | 1.62 | 10.01 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.74 ± 0.1% | not timed | not timed | 243.94 ± 0.2% | 45.16 ± 0.2% | not timed | not timed | 508.06 ± 0.2% | | 1.00 | 2.09 | 11.27 |
| imported/sherlock/letters | 447175 | 66.68 ± 0.8% | not timed | not timed | 37.50 ± 0.2% | 8.60 ± 1.9% | not timed | not timed | 66.69 ± 1.0% | | 1.00 | 1.78 | 7.75 |
| imported/sherlock/letters-upper | 14180 | 472.92 ± 2.0% | not timed | not timed | 369.57 ± 0.2% | 35.90 ± 25.1% | not timed | not timed | 475.50 ± 2.5% | | 0.99 | 1.28 | 13.17 |
| imported/sherlock/letters-lower | 432995 | 67.87 ± 0.8% | not timed | not timed | 37.92 ± 0.3% | 7.40 ± 11.1% | not timed | not timed | 67.81 ± 0.5% | | 1.00 | 1.79 | 9.17 |
| imported/sherlock/words | 447639 | 110.03 ± 0.8% | not timed | not timed | 89.01 ± 0.2% | 19.13 ± 16.2% | not timed | not timed | 110.42 ± 0.5% | | 1.00 | 1.24 | 5.75 |
| imported/sherlock/before-holmes | 4073 | 12029.36 ± 0.1% | not timed | not timed | 10827.11 ± 0.3% | 31.22 ± 0.1% | not timed | not timed | 12046.20 ± 0.1% | | 1.00 | 1.11 | 385.30 |
| imported/sherlock/before-after-holmes | 2593 | 12028.05 ± 0.2% | not timed | not timed | 11871.57 ± 0.4% | 30.90 ± 0.2% | not timed | not timed | 11997.49 ± 0.3% | | 1.00 | 1.01 | 389.22 |
| imported/sherlock/holmes-cochar-watson | 150 | 5931.46 ± 0.8% | not timed | not timed | 3494.72 ± 0.2% | 42.03 ± 3.5% | not timed | not timed | 5952.07 ± 0.5% | | 1.00 | 1.70 | 141.12 |
| imported/sherlock/holmes-coword-watson | 14309 | 1149.84 ± 0.5% | not timed | not timed | 1120.31 ± 0.4% | 9.10 ± 0.6% | not timed | not timed | 1152.67 ± 0.3% | | 1.00 | 1.03 | 126.41 |
| imported/sherlock/quotes | 14437 | 1726.43 ± 3.5% | not timed | not timed | 1891.30 ± 0.7% | 45.13 ± 0.9% | not timed | not timed | 1751.16 ± 1.7% | | 0.99 | 0.91 | 38.25 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20086.41 ± 0.1% | not timed | not timed | 17284.39 ± 0.0% | 50.68 ± 0.2% | not timed | not timed | 19881.50 ± 0.3% | | 1.01 | 1.16 | 396.37 |
| imported/sherlock/word-ending-n | 35297 | 506.43 ± 2.2% | not timed | not timed | 409.26 ± 1.1% | 32.07 ± 23.5% | not timed | not timed | 506.43 ± 2.5% | | 1.00 | 1.24 | 15.79 |
| imported/sherlock/repeated-class-negation | 2130 | 15763.28 ± 0.6% | not timed | not timed | 14138.31 ± 1.0% | 14.26 ± 1.2% | not timed | not timed | 15781.87 ± 0.3% | | 1.00 | 1.11 | 1105.06 |
| imported/sherlock/ing-suffix | 20547 | 581.78 ± 7.1% | not timed | not timed | 512.05 ± 1.0% | 36.49 ± 9.7% | not timed | not timed | 582.43 ± 0.3% | | 1.00 | 1.14 | 15.95 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1906.94 ± 3.3% | not timed | not timed | 3177.79 ± 1.1% | 27.12 ± 0.9% | not timed | not timed | 1907.22 ± 2.7% | | 1.00 | 0.60 | 70.31 |
| opt/accelerate/whole-line | 239963 | 533.36 ± 0.7% | not timed | not timed | 402.78 ± 0.1% | 104.37 ± 15.2% | not timed | not timed | 532.40 ± 0.7% | | 1.00 | 1.32 | 5.11 |
| opt/accelerate/non-dna | 16745 | 429.19 ± 0.8% | not timed | not timed | 412.37 ± 0.1% | 39.64 ± 24.5% | not timed | not timed | 433.35 ± 0.5% | | 0.99 | 1.04 | 10.83 |
| opt/backtrack/words-english | 40536 | 188.60 ± 1.1% | not timed | not timed | 117.88 ± 0.2% | 26.80 ± 8.5% | not timed | not timed | 188.84 ± 1.2% | | 1.00 | 1.60 | 7.04 |
| opt/fixed-length/too-small-ascii | 0 | 1595.85 ± 0.4% | not timed | not timed | 669.12 ± 0.9% | 99.37 ± 0.5% | not timed | not timed | 1595.23 ± 0.9% | | 1.00 | 2.38 | 16.06 |
| opt/fixed-length/too-big-ascii | 0 | 13839.26 ± 0.1% | not timed | not timed | 5725.09 ± 0.3% | 167.41 ± 0.4% | not timed | not timed | 13832.27 ± 0.1% | | 1.00 | 2.42 | 82.67 |
| opt/fixed-length/go33484-1 | 0 | 2661511.63 ± 0.1% | not timed | not timed | 1127046.97 ± 0.2% | 84220.71 ± 0.3% | not timed | not timed | 2661930.48 ± 0.0% | | 1.00 | 2.36 | 31.60 |
| opt/fixed-length/go33484-2 | 0 | 2661432.64 ± 10.1% | not timed | not timed | 1121846.33 ± 0.5% | 38282.34 ± 3.3% | not timed | not timed | 2662035.70 ± 0.0% | | 1.00 | 2.37 | 69.52 |
| opt/fixed-length/go33484-3 | 0 | 263809.83 ± 8.2% | not timed | not timed | 112189.51 ± 0.5% | 971.06 ± 0.3% | not timed | not timed | 264589.26 ± 6.3% | | 1.00 | 2.35 | 271.67 |
| opt/literal-alt/one-pattern | 1 | 641.35 ± 1.8% | not timed | not timed | 564.18 ± 0.1% | 0.58 ± 0.2% | not timed | not timed | 644.64 ± 1.8% | | 0.99 | 1.14 | 1108.63 |
| opt/onepass/fn-predicate | 916 | 480.79 ± 2.4% | not timed | not timed | 376.45 ± 1.0% | 252.54 ± 14.0% | not timed | not timed | 476.49 ± 2.3% | | 1.01 | 1.28 | 1.90 |
| opt/onepass/first-three-words-english | 35128 | 255.81 ± 1.5% | not timed | not timed | 243.28 ± 0.2% | 101.20 ± 10.4% | not timed | not timed | 259.64 ± 1.9% | | 0.99 | 1.05 | 2.53 |
| opt/prefilter/literal-english | 1 | 23809.22 ± 0.2% | not timed | not timed | 20400.56 ± 0.1% | 17490.93 ± 0.2% | not timed | not timed | 23827.97 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13997.18 ± 0.1% | not timed | not timed | 4083.97 ± 0.0% | 42.38 ± 0.1% | not timed | not timed | 14000.80 ± 0.2% | | 1.00 | 3.43 | 330.26 |
| opt/prefilter/literal-russian | 1 | 24705.63 ± 0.0% | not timed | not timed | 20391.70 ± 0.1% | 3155.08 ± 0.1% | not timed | not timed | 24702.08 ± 0.1% | | 1.00 | 1.21 | 7.83 |
| opt/prefilter/literal-casei-russian | 1 | 8137.04 ± 0.1% | not timed | not timed | 3807.60 ± 0.1% | 42.55 ± 0.2% | not timed | not timed | 8136.76 ± 0.2% | | 1.00 | 2.14 | 191.26 |
| opt/prefilter/rust-functions | 948 | 6918.46 ± 6.6% | not timed | not timed | 10108.71 ± 0.4% | 2126.37 ± 0.7% | not timed | not timed | 6912.76 ± 1.0% | | 1.00 | 0.68 | 3.25 |
| opt/reverse-anchored/word-end | 1 | 40484783.05 ± 0.5% | not timed | not timed | 24517852.78 ± 0.1% | 66.99 ± 0.2% | not timed | not timed | 40297844.42 ± 0.2% | | 1.00 | 1.65 | 604304.05 |
| opt/reverse-inner/holmes | 2593 | 12025.57 ± 0.1% | not timed | not timed | 11843.24 ± 0.2% | 31.04 ± 0.7% | not timed | not timed | 11997.04 ± 0.1% | | 1.00 | 1.02 | 387.45 |
| opt/reverse-inner/email | 47 | 45482.34 ± 0.5% | not timed | not timed | 43948.40 ± 0.3% | 41.18 ± 0.5% | not timed | not timed | 45566.07 ± 0.7% | | 1.00 | 1.03 | 1104.59 |
| opt/reverse-inner/factored-prefix | 3542 | 613.86 ± 0.4% | not timed | not timed | 577.92 ± 0.6% | 16.54 ± 0.1% | not timed | not timed | 613.81 ± 0.3% | | 1.00 | 1.06 | 37.12 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31325.09 ± 0.3% | not timed | not timed | 590.33 ± 0.6% | 97.85 ± 0.2% | not timed | not timed | 31301.83 ± 0.3% | | 1.00 | 53.06 | 320.12 |
| opt/reverse-inner/no-quadratic-forward | 0 | 702.83 ± 1.6% | not timed | not timed | 276.23 ± 0.2% | 31.12 ± 0.2% | not timed | not timed | 697.61 ± 1.9% | | 1.01 | 2.54 | 22.58 |
| opt/reverse-suffix/holmes | 4073 | 12026.76 ± 0.2% | not timed | not timed | 10838.71 ± 0.3% | 31.08 ± 0.9% | not timed | not timed | 12040.09 ± 0.1% | | 1.00 | 1.11 | 387.01 |
| opt/reverse-suffix/no-quadratic | 0 | 31310.20 ± 0.2% | not timed | not timed | 591.46 ± 0.7% | 97.63 ± 0.2% | not timed | not timed | 31323.11 ± 0.3% | | 1.00 | 52.94 | 320.69 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 215.37 ± 1.3% | not timed | not timed | 200.82 ± 0.3% | 18.13 ± 21.9% | not timed | not timed | 213.34 ± 4.4% | | 1.01 | 1.07 | 11.88 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 212.20 ± 2.1% | not timed | not timed | 199.39 ± 0.2% | 17.25 ± 18.2% | not timed | not timed | 208.71 ± 0.4% | | 1.02 | 1.06 | 12.30 |
| reported/i1095-word-repetition/unicode-search | 512 | 257.30 ± 25.7% | not timed | not timed | 0.76 ± 0.5% | 142.82 ± 0.6% | not timed | not timed | 256.07 ± 23.9% | | 1.00 | 339.28 | 1.80 |
| reported/i1095-word-repetition/ascii-search | 256 | 316.40 ± 2.5% | not timed | not timed | 291.97 ± 0.1% | 134.13 ± 8.1% | not timed | not timed | 316.63 ± 0.4% | | 1.00 | 1.08 | 2.36 |
| reported/i13-subset-regex/original-ascii | 4094 | 11613.33 ± 0.6% | not timed | not timed | 4708.05 ± 0.2% | 14.19 ± 0.4% | not timed | not timed | 11662.39 ± 1.5% | | 1.00 | 2.47 | 818.56 |
| reported/i13-subset-regex/original-unicode | 4094 | 11509.87 ± 1.8% | not timed | not timed | 327.66 ± 2.5% | 14.23 ± 0.1% | not timed | not timed | 11593.89 ± 1.3% | | 0.99 | 35.13 | 808.73 |
| reported/i13-subset-regex/big-ascii | 1955 | 10766.22 ± 1.4% | not timed | not timed | 89.76 ± 3.8% | 12.26 ± 0.4% | not timed | not timed | 10731.72 ± 2.6% | | 1.00 | 119.95 | 878.06 |
| reported/i13-subset-regex/big-unicode | 1955 | 10806.00 ± 0.7% | not timed | not timed | 16.32 ± 54.9% | 12.28 ± 0.1% | not timed | not timed | 10877.86 ± 2.1% | | 0.99 | 662.29 | 880.22 |
| reported/i13-subset-regex/huge-ascii | 55 | 10062.18 ± 3.0% | not timed | not timed | 15.33 ± 0.0% | 11.31 ± 0.1% | not timed | not timed | 10127.12 ± 0.7% | | 0.99 | 656.33 | 889.52 |
| reported/i13-subset-regex/huge-unicode | 55 | 9901.25 ± 3.7% | not timed | not timed | 15.10 ± 0.3% | 11.25 ± 0.5% | not timed | not timed | 10139.46 ± 5.2% | | 0.98 | 655.55 | 879.77 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.03 ± 0.1% | not timed | not timed | 15.11 ± 0.0% | 11.33 ± 1.2% | not timed | not timed | 8.02 ± 0.0% | | 1.00 | 0.53 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.93 ± 0.5% | not timed | not timed | 14.72 ± 1.4% | 11.22 ± 0.7% | not timed | not timed | 7.93 ± 0.8% | | 1.00 | 0.54 | 0.71 |
| reported/i787-keywords/ascii | 5674 | 592.29 ± 1.9% | not timed | not timed | 125.00 ± 0.2% | 8.85 ± 0.8% | not timed | not timed | 591.07 ± 0.7% | | 1.00 | 4.74 | 66.93 |
| reported/i787-keywords/opt-ascii | 5674 | 588.33 ± 2.6% | not timed | not timed | 308.10 ± 0.8% | 14.54 ± 26.4% | not timed | not timed | 586.86 ± 1.5% | | 1.00 | 1.91 | 40.47 |
| slow/quadratic-regex-1x | 100 | 8.32 ± 0.8% | not timed | not timed | 6.01 ± 0.0% | 0.06 ± 0.3% | not timed | not timed | 8.33 ± 0.3% | | 1.00 | 1.38 | 142.17 |
| slow/quadratic-regex-2x | 199 | 3.77 ± 0.3% | not timed | not timed | 3.06 ± 0.2% | 0.02 ± 0.3% | not timed | not timed | 3.77 ± 0.2% | | 1.00 | 1.23 | 247.52 |
| slow/quadratic-haystack-1x | 100 | 33.24 ± 1.9% | not timed | not timed | 12.34 ± 0.1% | 1.23 ± 7.8% | not timed | not timed | 32.87 ± 2.3% | | 1.01 | 2.69 | 27.10 |
| slow/quadratic-haystack-2x | 200 | 30.76 ± 1.9% | not timed | not timed | 6.16 ± 0.1% | 0.66 ± 7.7% | not timed | not timed | 30.35 ± 0.2% | | 1.01 | 5.00 | 46.92 |
| unicode/codepoints/any-one | 1112064 | 397.96 ± 3.0% | not timed | not timed | 252.34 ± 1.1% | 24.01 ± 3.5% | not timed | not timed | 396.21 ± 1.6% | | 1.00 | 1.58 | 16.57 |
| unicode/codepoints/any-all | 4382592 | 281.62 ± 0.6% | not timed | not timed | 260.70 ± 1.1% | 151.42 ± 0.3% | not timed | not timed | 281.61 ± 0.7% | | 1.00 | 1.08 | 1.86 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.72 ± 4.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 620.54 ± 0.9% | not timed | not timed | 590.02 ± 0.9% | 181.33 ± 0.5% | not timed | not timed | 620.51 ± 0.4% | | 1.00 | 1.05 | 3.42 |
| unicode/overlapping-words/ascii | 6156 | 63.67 ± 0.5% | not timed | not timed | 48.94 ± 0.1% | 5.22 ± 3.0% | not timed | not timed | 63.62 ± 0.4% | | 1.00 | 1.30 | 12.20 |
| unicode/overlapping-words/english | 6156 | 20.56 ± 2.3% | not timed | not timed | 4.42 ± 0.1% | 3.13 ± 3.7% | not timed | not timed | 19.63 ± 2.5% | | 1.05 | 4.65 | 6.57 |
| unicode/overlapping-words/russian | 5710 | 9.19 ± 8.1% | not timed | not timed | 4.14 ± 1.4% | 8.22 ± 11.9% | not timed | not timed | 7.63 ± 0.3% | | 1.20 | 2.22 | 1.12 |
| unicode/word/boundary-any-english | 450561 | 142.15 ± 3.5% | not timed | not timed | 87.89 ± 0.2% | 16.15 ± 8.6% | not timed | not timed | 141.97 ± 1.0% | | 1.00 | 1.62 | 8.80 |
| unicode/word/boundary-long-english | 3466 | 626.41 ± 0.3% | not timed | not timed | 588.05 ± 0.6% | 42.80 ± 0.8% | not timed | not timed | 625.22 ± 0.3% | | 1.00 | 1.07 | 14.64 |
| unicode/word/around-holmes-english | 27 | 22449.61 ± 0.2% | not timed | not timed | 20188.02 ± 0.1% | 29.16 ± 0.2% | not timed | not timed | 22451.66 ± 0.0% | | 1.00 | 1.11 | 770.01 |
| wild/bibleref/long | 874 | 593.71 ± 0.5% | not timed | not timed | 566.38 ± 0.3% | 9.29 ± 0.2% | not timed | not timed | 592.83 ± 0.2% | | 1.00 | 1.05 | 63.92 |
| wild/bibleref/short | 30 | 36.72 ± 1.7% | not timed | not timed | 35.58 ± 1.1% | 19.49 ± 6.1% | not timed | not timed | 36.83 ± 7.7% | | 1.00 | 1.03 | 1.88 |
| wild/bibleref/line | 874 | 559.74 ± 0.4% | not timed | not timed | 251.16 ± 0.1% | 11.08 ± 0.4% | not timed | not timed | 558.41 ± 0.4% | | 1.00 | 2.23 | 50.50 |
| wild/caddy/caddy | 6 | 557.15 ± 5.2% | not timed | not timed | 292.45 ± 0.2% | 81.86 ± 6.1% | not timed | not timed | 550.90 ± 3.3% | | 1.01 | 1.91 | 6.81 |
| wild/dot-star-capture/rust-src-tools | 6 | 1547.79 ± 0.8% | not timed | not timed | 387.35 ± 0.1% | 17.74 ± 0.2% | not timed | not timed | 1556.16 ± 1.6% | | 0.99 | 4.00 | 87.25 |
| wild/ruff/noqa | 84 | 545.81 ± 0.4% | not timed | not timed | 491.52 ± 0.3% | 22.51 ± 1.8% | not timed | not timed | 545.80 ± 0.1% | | 1.00 | 1.11 | 24.25 |
| wild/ruff/unnecessary-coding-comment | 16 | 1103.75 ± 0.9% | not timed | not timed | 748.99 ± 0.4% | 172.87 ± 12.0% | not timed | not timed | 1098.93 ± 4.7% | | 1.00 | 1.47 | 6.38 |
| wild/ruff/string-quote-prefix | 2972 | 1704.29 ± 0.7% | not timed | not timed | 474.41 ± 0.7% | 373.62 ± 26.8% | not timed | not timed | 1705.53 ± 0.7% | | 1.00 | 3.59 | 4.56 |
| wild/ruff/space-around-operator | 1224378 | 287.84 ± 2.0% | not timed | not timed | 229.58 ± 0.1% | 22.99 ± 1.8% | not timed | not timed | 286.29 ± 1.9% | | 1.01 | 1.25 | 12.52 |
| wild/ruff/shebang | 282 | 1177.06 ± 0.7% | not timed | not timed | 383.38 ± 0.1% | 145.17 ± 11.9% | not timed | not timed | 1174.34 ± 0.7% | | 1.00 | 3.07 | 8.11 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15914.94 ± 0.9% | not timed | not timed | 14549.31 ± 0.1% | 8509.43 ± 1.1% | not timed | not timed | 15922.25 ± 0.2% | | 1.00 | 1.09 | 1.87 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15330.48 ± 0.4% | not timed | not timed | 14032.20 ± 0.1% | 8133.11 ± 1.2% | not timed | not timed | 15315.92 ± 0.1% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15546.15 ± 0.8% | not timed | not timed | 14449.60 ± 0.0% | 8319.46 ± 1.8% | not timed | not timed | 15558.08 ± 0.1% | | 1.00 | 1.08 | 1.87 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9796.62 ± 5.1% | not timed | not timed | 14321.89 ± 0.1% | 8297.27 ± 19.2% | not timed | not timed | 9800.55 ± 0.3% | | 1.00 | 0.68 | 1.18 |
| wild/url/search | 234965 | 491.34 ± 0.9% | not timed | not timed | 77.21 ± 0.5% | 3.02 ± 1.1% | not timed | not timed | 491.25 ± 0.4% | | 1.00 | 6.36 | 162.59 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 8.4% | not timed | not timed | 0.01 ± 0.5% | 0.01 ± 25.5% | not timed | not timed | 0.03 ± 1.4% | | 0.99 | 3.18 | 3.72 |
| dictionary/compile/english-15 | 1 | 0.41 ± 3.4% | not timed | not timed | 0.08 ± 0.6% | 0.13 ± 6.0% | not timed | not timed | 0.41 ± 2.7% | | 0.99 | 5.14 | 3.08 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 12.2% | not timed | not timed | 0.02 ± 1.2% | 45.87 ± 19.8% | not timed | not timed | 0.29 ± 4.1% | | 1.01 | 13.12 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 60.41 ± 7.0% | not timed | not timed | 12.51 ± 0.1% | 68.69 ± 16.9% | not timed | not timed | 61.68 ± 1.4% | | 0.98 | 4.83 | 0.88 |
| reported/i787-keywords/compile | 1 | 39.90 ± 3.9% | not timed | not timed | 2.61 ± 0.6% | 23.30 ± 15.7% | not timed | not timed | 40.41 ± 10.5% | | 0.99 | 15.28 | 1.71 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 396.97 ± 7.5% | not timed | not timed | 152.93 ± 0.2% | 716.77 ± 17.5% | not timed | not timed | 393.84 ± 1.0% | | 1.01 | 2.60 | 0.55 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 51.36 ± 7.7% | not timed | not timed | 4.93 ± 0.8% | 55.38 ± 9.0% | not timed | not timed | 52.51 ± 4.5% | | 0.98 | 10.42 | 0.93 |
| unicode/compile/one-letter | 53 | 8.10 ± 3.0% | not timed | not timed | 5.49 ± 0.3% | 82.89 ± 8.6% | not timed | not timed | 8.27 ± 3.0% | | 0.98 | 1.48 | 0.0977 |
| unicode/compile/fifty-letters | 1 | 1.28 ± 4.2% | not timed | not timed | 0.11 ± 0.9% | 83.08 ± 1.8% | not timed | not timed | 1.34 ± 2.6% | | 0.96 | 11.31 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 255.85 ± 2.5% | not timed | not timed | 60.03 ± 0.2% | 249.59 ± 20.6% | not timed | not timed | 257.71 ± 2.8% | | 0.99 | 4.26 | 1.03 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 398.19 ± 2.1% | not timed | not timed | 44.49 ± 0.7% | 811.25 ± 6.1% | not timed | not timed | 399.56 ± 7.7% | | 1.00 | 8.95 | 0.49 |
| unicode/compile/match-every-line-ascii | 4 | 706.63 ± 3.3% | not timed | not timed | 183.38 ± 0.3% | 815.13 ± 9.7% | not timed | not timed | 689.96 ± 15.4% | | 1.02 | 3.85 | 0.87 |
| unicode/compile/negated-class-matches-codepoint | 1 | 333.84 ± 4.1% | not timed | not timed | 47.18 ± 2.0% | 1523.49 ± 3.2% | not timed | not timed | 334.64 ± 3.8% | | 1.00 | 7.08 | 0.22 |
| wild/bibleref/compile | 3 | 7.13 ± 10.7% | not timed | not timed | 2.43 ± 0.4% | 41.72 ± 13.8% | not timed | not timed | 7.31 ± 11.6% | | 0.98 | 2.94 | 0.17 |
| wild/url/compile | 1 | 0.71 ± 0.9% | not timed | not timed | 0.16 ± 0.4% | 0.57 ± 22.1% | not timed | not timed | 0.71 ± 0.8% | | 1.00 | 4.51 | 1.24 |

