# bench-regex

| Field | Value |
|---|---|
| Commit | f0a0337e |
| Version | v0.14.0+41 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969307917 |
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
| literal: a word | 217 | 25015.30 ± 0.6% | 9128.65 ± 0.5% | 25.98 ± 0.9% | 22820.75 ± 0.3% | 8744.57 ± 4.1% | 11.71 ± 0.5% | 87.24 ± 1.1% | 25012.26 ± 0.3% | 2.74 | 1.00 | 1.10 | 2.86 |
| literal: a word that is not there | 0 | 28692.61 ± 0.3% | 8252.96 ± 0.5% | 25.93 ± 1.5% | 25169.55 ± 0.8% | 28441.41 ± 1.0% | 11.41 ± 0.1% | 82.78 ± 1.0% | 28708.51 ± 0.5% | 3.48 | 1.00 | 1.14 | 1.01 |
| literal: one of four words | 661 | 9954.00 ± 1.2% | 1358.94 ± 0.9% | 15.18 ± 0.3% | 7373.48 ± 3.0% | 22.42 ± 1.0% | 3.42 ± 0.4% | 7.38 ± 0.9% | 9971.15 ± 1.6% | 7.32 | 1.00 | 1.35 | 444.05 |
| literal: a word in any case | 217 | 21815.12 ± 1.2% | 1454.37 ± 0.7% | 19.67 ± 0.2% | 7623.06 ± 0.7% | 42.56 ± 0.7% | refused | differs | 21902.09 ± 0.2% | 15.00 | 1.00 | 2.86 | 512.57 |
| literal: an href attribute | 33 | 21769.53 ± 0.5% | 498.88 ± 0.3% | 23.80 ± 0.8% | 20595.72 ± 3.5% | 1989.83 ± 0.8% | 8.38 ± 0.1% | 72.11 ± 2.7% | 21763.19 ± 0.4% | 43.64 | 1.00 | 1.06 | 10.94 |
| literal: a word, second text | 123 | 26202.25 ± 0.3% | 3686.51 ± 0.4% | 25.41 ± 1.0% | 22738.97 ± 0.4% | 6820.07 ± 4.3% | 15.30 ± 0.3% | 65.95 ± 0.5% | 26218.21 ± 0.5% | 7.11 | 1.00 | 1.15 | 3.84 |
| class: two capitalized words | 1331 | 838.65 ± 2.5% | 496.10 ± 0.5% | 24.55 ± 0.9% | 471.69 ± 1.6% | 37.35 ± 7.2% | 9.93 ± 3.3% | 61.63 ± 4.3% | 839.79 ± 1.5% | 1.69 | 1.00 | 1.78 | 22.45 |
| class: a word that ends in ing | 3399 | 472.38 ± 0.8% | 472.90 ± 0.2% | 16.94 ± 0.6% | 443.71 ± 0.5% | 26.97 ± 9.6% | 5.54 ± 0.3% | 16.80 ± 2.0% | 473.77 ± 0.2% | 1.00 | 1.00 | 1.06 | 17.52 |
| class: a word in capitals | 2332 | 1215.41 ± 0.4% | 501.78 ± 0.2% | 26.07 ± 1.3% | 465.14 ± 0.2% | 40.54 ± 4.3% | 11.88 ± 0.4% | 79.70 ± 1.1% | 1215.59 ± 0.5% | 2.42 | 1.00 | 2.61 | 29.98 |
| class: a number | 8288 | 2365.59 ± 1.6% | 691.92 ± 0.2% | 25.44 ± 1.1% | 1621.97 ± 0.4% | 39.53 ± 13.4% | 0.33 ± 0.3% | 57.38 ± 1.2% | 2363.83 ± 1.5% | 3.42 | 1.00 | 1.46 | 59.84 |
| class: two capitalized words, second text | 5359 | 419.71 ± 0.7% | 426.36 ± 0.2% | 22.46 ± 2.1% | 391.71 ± 0.2% | 29.87 ± 7.8% | 13.05 ± 0.7% | 56.23 ± 0.4% | 420.23 ± 0.2% | 0.98 | 1.00 | 1.07 | 14.05 |
| other: a word between two words | 6104 | 697.29 ± 0.5% | 490.02 ± 0.6% | 22.29 ± 0.4% | 668.45 ± 0.2% | 99.42 ± 14.5% | 7.59 ± 1.4% | 63.20 ± 1.5% | 696.96 ± 6.2% | 1.42 | 1.00 | 1.04 | 7.01 |
| other: a number before a unit, second text | 1481 | 7169.62 ± 2.8% | 925.81 ± 1.2% | 24.94 ± 0.8% | 6941.58 ± 0.4% | 37.95 ± 6.4% | 13.59 ± 0.3% | 59.80 ± 0.3% | 7327.11 ± 1.7% | 7.74 | 0.98 | 1.03 | 188.92 |
| other: a heading's start tag | 110 | 15229.98 ± 0.6% | 605.91 ± 0.5% | 25.45 ± 2.2% | 2036.20 ± 0.4% | 1480.40 ± 3.7% | 10.40 ± 0.2% | 90.46 ± 0.4% | 15210.59 ± 0.8% | 25.14 | 1.00 | 7.48 | 10.29 |
| other: a whole word | 217 | 19218.72 ± 0.8% | 492.89 ± 0.1% | 24.93 ± 1.8% | 18402.98 ± 0.4% | 44.46 ± 0.7% | 9.92 ± 0.2% | 49.59 ± 1.4% | 19242.38 ± 0.5% | 38.99 | 1.00 | 1.04 | 432.29 |
| other: a line's first word, second text | 3716 | 2026.25 ± 0.3% | 485.98 ± 1.1% | 25.90 ± 1.2% | 1883.91 ± 4.6% | 62.62 ± 4.9% | refused | refused | 2032.02 ± 3.1% | 4.17 | 1.00 | 1.08 | 32.36 |
| other: fourteen octets before an x | 87 | 24041.86 ± 3.6% | 231.45 ± 2.4% | 7.21 ± 1.0% | 3186.30 ± 3.0% | 8.83 ± 4.6% | differs | 16.21 ± 3.7% | 24181.05 ± 1.6% | 103.87 | 0.99 | 7.55 | 2722.76 |
| other: a Greek word | 21815 | 478.06 ± 1.2% | 369.63 ± 0.1% | 33.88 ± 0.9% | 240.66 ± 0.6% | 42.73 ± 22.6% | differs | refused | 477.46 ± 1.0% | 1.29 | 1.00 | 1.99 | 11.19 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 24.53 ± 0.8% | 24.53 ± 0.5% | 0.88 ± 0.6% | 16.35 ± 0.4% | 2.43 ± 0.6% | differs | 3.79 ± 1.0% | 24.55 ± 0.5% | 1.00 | 1.00 | 1.50 | 10.08 |
| a UUID | 32895 | 23.17 ± 0.3% | 23.17 ± 0.4% | 0.67 ± 0.6% | 12.65 ± 0.2% | 2.47 ± 0.4% | 0.56 ± 0.8% | 3.15 ± 0.8% | 23.15 ± 4.8% | 1.00 | 1.00 | 1.83 | 9.37 |
| an IPv4 address | 33176 | 30.10 ± 3.6% | 30.08 ± 0.3% | 1.88 ± 0.5% | 24.10 ± 0.2% | 5.82 ± 0.7% | differs | 3.63 ± 0.3% | 30.08 ± 0.7% | 1.00 | 1.00 | 1.25 | 5.17 |
| a date and time | 32954 | 31.07 ± 0.7% | 31.18 ± 0.3% | 1.34 ± 7.5% | 18.28 ± 0.6% | 7.55 ± 0.5% | 1.05 ± 0.4% | 7.10 ± 4.6% | 31.17 ± 0.7% | 1.00 | 1.00 | 1.70 | 4.12 |
| a field path | 32606 | 25.81 ± 0.3% | 25.76 ± 0.4% | 0.99 ± 0.2% | 18.82 ± 0.6% | 2.72 ± 0.2% | differs | 2.41 ± 0.4% | 25.79 ± 3.5% | 1.00 | 1.00 | 1.37 | 9.49 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.57 ± 1.3% | 9.62 ± 6.1% | 9.60 ± 0.4% | 11.59 ± 1.9% | 5.01 ± 1.0% | 0.84 ± 0.7% | none | 9.58 ± 0.6% | 0.99 | 1.00 | 0.83 | 1.91 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 235.77 ± 0.6% | 236.60 ± 0.1% | 276.89 ± 0.3% | 83.37 ± 2.5% | 193.83 ± 22.7% | 538.11 ± 1.7% | 3222.20 ± 0.6% | 236.45 ± 0.6% | 1.00 | 1.00 | 2.83 | 1.22 |
| a UUID | 62 | 154.31 ± 2.6% | 153.88 ± 3.2% | 168.44 ± 0.4% | 45.07 ± 1.8% | 88.90 ± 1.3% | 198.40 ± 1.4% | 4212.62 ± 0.8% | 154.22 ± 1.3% | 1.00 | 1.00 | 3.42 | 1.74 |
| an IPv4 address | 29 | 425.45 ± 0.4% | 424.55 ± 0.8% | 559.08 ± 0.2% | 74.26 ± 0.8% | 116.66 ± 1.7% | 340.22 ± 0.5% | 6882.12 ± 0.7% | 425.92 ± 0.5% | 1.00 | 1.00 | 5.73 | 3.65 |
| a date and time | 56 | 304.44 ± 0.6% | 304.90 ± 0.6% | 362.93 ± 0.5% | 71.13 ± 0.8% | 124.06 ± 3.2% | 333.74 ± 2.3% | 4224.90 ± 0.3% | 305.39 ± 1.0% | 1.00 | 1.00 | 4.28 | 2.45 |
| a field path | 39 | 246.51 ± 0.7% | 247.27 ± 1.8% | 289.14 ± 1.1% | 77.37 ± 2.9% | 184.29 ± 1.7% | 552.16 ± 1.7% | 4059.71 ± 0.6% | 247.14 ± 0.3% | 1.00 | 1.00 | 3.19 | 1.34 |
| literal: a word | 7 | 657.99 ± 1.8% | 705.05 ± 0.4% | 1161.50 ± 0.8% | 521.30 ± 0.7% | 604.38 ± 2.6% | 1158.89 ± 0.9% | 27366.59 ± 0.8% | 658.70 ± 1.1% | 0.93 | 1.00 | 1.26 | 1.09 |
| literal: a word that is not there | 8 | 631.93 ± 0.3% | 683.57 ± 0.4% | 1089.16 ± 0.5% | 481.60 ± 0.9% | 577.61 ± 1.3% | 1091.73 ± 7.7% | 26276.33 ± 1.1% | 631.52 ± 0.4% | 0.92 | 1.00 | 1.31 | 1.09 |
| literal: one of four words | 26 | 257.66 ± 3.7% | 397.14 ± 5.8% | 518.78 ± 7.2% | 37.77 ± 0.9% | 228.25 ± 1.7% | 403.67 ± 1.3% | 14356.41 ± 2.2% | 258.60 ± 4.1% | 0.65 | 1.00 | 6.82 | 1.13 |
| literal: a word in any case | 11 | 460.23 ± 6.1% | 489.15 ± 0.6% | 667.45 ± 3.1% | 13.07 ± 0.2% | 623.66 ± 1.7% | refused | 20817.54 ± 1.1% | 459.85 ± 1.5% | 0.94 | 1.00 | 35.21 | 0.74 |
| literal: an href attribute | 12 | 340.24 ± 0.4% | 353.93 ± 0.9% | 449.86 ± 0.3% | 37.47 ± 1.0% | 460.07 ± 12.2% | 896.93 ± 7.8% | 19748.07 ± 1.2% | 339.89 ± 0.9% | 0.96 | 1.00 | 9.08 | 0.74 |
| literal: a word, second text | 10 | 574.55 ± 10.8% | 629.94 ± 0.9% | 966.64 ± 6.6% | 434.86 ± 0.9% | 507.35 ± 1.9% | 925.44 ± 1.0% | 24075.99 ± 3.6% | 575.21 ± 0.1% | 0.91 | 1.00 | 1.32 | 1.13 |
| class: two capitalized words | 23 | 466.19 ± 0.4% | 492.33 ± 0.6% | 674.20 ± 0.6% | 100.29 ± 2.6% | 470.43 ± 0.9% | 840.75 ± 1.1% | 5811.55 ± 0.5% | 466.21 ± 0.3% | 0.95 | 1.00 | 4.65 | 0.99 |
| class: a word that ends in ing | 9 | 589.29 ± 0.2% | 662.80 ± 0.4% | 1038.57 ± 1.3% | 130.93 ± 7.5% | 690.85 ± 0.9% | 1338.00 ± 1.2% | 14933.96 ± 0.9% | 589.14 ± 7.8% | 0.89 | 1.00 | 4.50 | 0.85 |
| class: a word in capitals | 16 | 534.84 ± 6.1% | 568.75 ± 6.5% | 846.07 ± 4.8% | 134.75 ± 2.6% | 696.44 ± 3.0% | 1163.92 ± 9.6% | 7714.55 ± 1.0% | 535.39 ± 0.3% | 0.94 | 1.00 | 3.97 | 0.77 |
| class: a number | 6 | 675.25 ± 7.3% | 737.30 ± 3.7% | 1226.85 ± 1.3% | 33.81 ± 1.4% | 1255.29 ± 13.7% | 2298.60 ± 4.3% | 21401.82 ± 1.0% | 676.61 ± 0.5% | 0.92 | 1.00 | 19.97 | 0.54 |
| class: two capitalized words, second text | 23 | 465.67 ± 0.9% | 491.92 ± 0.4% | 674.52 ± 0.9% | 99.69 ± 1.3% | 467.69 ± 1.9% | 836.83 ± 0.6% | 5807.22 ± 1.0% | 465.33 ± 0.6% | 0.95 | 1.00 | 4.67 | 1.00 |
| other: a word between two words | 13 | 551.93 ± 0.4% | 573.82 ± 0.6% | 846.28 ± 1.2% | 135.64 ± 1.7% | 462.22 ± 1.3% | 943.18 ± 0.6% | 13419.84 ± 0.9% | 553.12 ± 0.7% | 0.96 | 1.00 | 4.07 | 1.19 |
| other: a number before a unit, second text | 15 | 431.93 ± 0.5% | 483.33 ± 0.4% | 662.46 ± 0.3% | 32.11 ± 0.6% | 573.69 ± 13.0% | 1052.69 ± 2.3% | 13440.52 ± 1.8% | 432.26 ± 0.3% | 0.89 | 1.00 | 13.45 | 0.75 |
| other: a heading's start tag | 13 | 348.62 ± 0.4% | 356.33 ± 0.2% | 453.88 ± 0.5% | 36.26 ± 0.2% | 566.00 ± 1.3% | 996.25 ± 1.0% | 16218.53 ± 1.5% | 348.58 ± 0.6% | 0.98 | 1.00 | 9.61 | 0.62 |
| other: a whole word | 11 | 587.31 ± 0.4% | 626.11 ± 0.6% | 960.93 ± 1.4% | 119.20 ± 0.6% | 527.80 ± 1.6% | 986.62 ± 1.7% | 23742.79 ± 0.7% | 585.81 ± 0.4% | 0.94 | 1.00 | 4.93 | 1.11 |
| other: a line's first word, second text | 17 | 547.47 ± 0.7% | 581.60 ± 8.9% | 861.60 ± 2.0% | 129.97 ± 0.7% | 638.52 ± 1.5% | refused | refused | 546.24 ± 7.8% | 0.94 | 1.00 | 4.21 | 0.86 |
| other: fourteen octets before an x | 16 | 92.37 ± 0.8% | 130.31 ± 0.3% | 145.33 ± 0.9% | 13.98 ± 4.4% | 409.63 ± 3.5% | 463.67 ± 0.5% | 11887.99 ± 0.6% | 92.31 ± 0.4% | 0.71 | 1.00 | 6.61 | 0.23 |
| other: a Greek word | 8 | 484.92 ± 2.9% | 620.22 ± 10.3% | 1009.00 ± 1.3% | 46.26 ± 0.6% | 1254.34 ± 2.6% | 2163.22 ± 1.2% | refused | 483.79 ± 0.7% | 0.78 | 1.00 | 10.48 | 0.39 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 25928.80 ± 0.4% | not timed | not timed | 19892.66 ± 4.3% | 2027.07 ± 20.3% | not timed | not timed | 25985.77 ± 0.2% | | 1.00 | 1.30 | 12.79 |
| 01-literal/sherlock-casei-en | 522 | 21367.98 ± 0.9% | not timed | not timed | 6433.97 ± 2.5% | 28.37 ± 4.4% | not timed | not timed | 21432.82 ± 0.5% | | 1.00 | 3.32 | 753.17 |
| 01-literal/sherlock-ru | 724 | 25600.19 ± 1.1% | not timed | not timed | 20100.90 ± 3.2% | 1116.69 ± 3.1% | not timed | not timed | 25619.10 ± 0.9% | | 1.00 | 1.27 | 22.93 |
| 01-literal/sherlock-casei-ru | 746 | 8546.62 ± 7.6% | not timed | not timed | 5092.74 ± 0.3% | 31.73 ± 3.4% | not timed | not timed | 8583.69 ± 1.7% | | 1.00 | 1.68 | 269.34 |
| 01-literal/sherlock-zh | 30 | 27460.75 ± 1.0% | not timed | not timed | 24185.97 ± 0.2% | 1234.40 ± 0.4% | not timed | not timed | 27483.17 ± 1.2% | | 1.00 | 1.14 | 22.25 |
| 02-literal-alternate/sherlock-en | 714 | 9313.80 ± 0.9% | not timed | not timed | 7115.32 ± 0.8% | 17.23 ± 0.7% | not timed | not timed | 9306.99 ± 1.7% | | 1.00 | 1.31 | 540.57 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1740.46 ± 2.2% | not timed | not timed | 1847.46 ± 1.3% | 10.03 ± 5.9% | not timed | not timed | 1751.37 ± 1.8% | | 0.99 | 0.94 | 173.60 |
| 02-literal-alternate/sherlock-ru | 899 | 7194.55 ± 1.0% | not timed | not timed | 3915.55 ± 3.4% | 22.13 ± 1.9% | not timed | not timed | 7202.94 ± 0.3% | | 1.00 | 1.84 | 325.11 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1800.82 ± 4.3% | not timed | not timed | 949.38 ± 0.6% | 8.61 ± 0.4% | not timed | not timed | 1821.44 ± 1.0% | | 0.99 | 1.90 | 209.27 |
| 02-literal-alternate/sherlock-zh | 207 | 12479.31 ± 2.8% | not timed | not timed | 8152.49 ± 5.1% | 32.04 ± 0.7% | not timed | not timed | 12453.91 ± 5.0% | | 1.00 | 1.53 | 389.51 |
| 03-date/ascii | 111817 | 113.42 ± 0.8% | not timed | not timed | 84.87 ± 0.4% | 0.19 ± 1.6% | not timed | not timed | 113.26 ± 1.3% | | 1.00 | 1.34 | 606.91 |
| 04-ruff-noqa/real | 84 | 435.93 ± 0.3% | not timed | not timed | 437.48 ± 6.0% | 15.89 ± 0.5% | not timed | not timed | 435.23 ± 0.8% | | 1.00 | 1.00 | 27.44 |
| 04-ruff-noqa/tweaked | 44 | 716.53 ± 4.2% | not timed | not timed | 440.02 ± 0.5% | 293.50 ± 0.5% | not timed | not timed | 710.27 ± 4.0% | | 1.01 | 1.63 | 2.44 |
| 05-lexer-veryl/single | 124800 | 3.92 ± 2.8% | not timed | not timed | 4.63 ± 0.4% | 0.20 ± 5.9% | not timed | not timed | 3.92 ± 0.3% | | 1.00 | 0.85 | 19.63 |
| 06-cloud-flare-redos/original | 107 | 401.65 ± 0.8% | not timed | not timed | 187.73 ± 0.9% | 23.75 ± 1.1% | not timed | not timed | 400.62 ± 0.4% | | 1.00 | 2.14 | 16.91 |
| 06-cloud-flare-redos/simplified-short | 102 | 391.12 ± 2.6% | not timed | not timed | 173.29 ± 1.2% | 25.33 ± 1.4% | not timed | not timed | 391.21 ± 0.1% | | 1.00 | 2.26 | 15.44 |
| 06-cloud-flare-redos/simplified-long | 10000 | 471.23 ± 0.3% | not timed | not timed | 206.68 ± 1.5% | 27.80 ± 3.6% | not timed | not timed | 471.22 ± 0.8% | | 1.00 | 2.28 | 16.95 |
| 07-unicode-character-data/parse-line | 558784 | 212.17 ± 2.8% | not timed | not timed | 168.18 ± 0.4% | 37.06 ± 2.5% | not timed | not timed | 211.66 ± 2.5% | | 1.00 | 1.26 | 5.72 |
| 08-words/all-english | 56691 | 104.27 ± 0.8% | not timed | not timed | 71.69 ± 0.6% | 10.59 ± 10.3% | not timed | not timed | 104.73 ± 1.3% | | 1.00 | 1.45 | 9.85 |
| 08-words/long-english | 839 | 503.00 ± 0.4% | not timed | not timed | 479.30 ± 0.1% | 28.08 ± 0.4% | not timed | not timed | 502.51 ± 0.2% | | 1.00 | 1.05 | 17.92 |
| 09-aws-keys/full | 0 | 910.22 ± 0.6% | not timed | not timed | 453.60 ± 0.4% | 58.32 ± 3.5% | not timed | not timed | 911.48 ± 0.3% | | 1.00 | 2.01 | 15.61 |
| 09-aws-keys/quick | 0 | 981.52 ± 0.9% | not timed | not timed | 723.69 ± 3.3% | 347.39 ± 0.9% | not timed | not timed | 981.84 ± 0.8% | | 1.00 | 1.36 | 2.83 |
| 10-bounded-repeat/letters-en | 1833 | 508.73 ± 4.0% | not timed | not timed | 439.12 ± 0.7% | 18.35 ± 0.7% | not timed | not timed | 510.74 ± 2.3% | | 1.00 | 1.16 | 27.72 |
| 10-bounded-repeat/letters-ru | 3475 | 420.64 ± 1.6% | not timed | not timed | 391.84 ± 1.0% | 20.08 ± 5.8% | not timed | not timed | 422.34 ± 3.0% | | 1.00 | 1.07 | 20.95 |
| 10-bounded-repeat/context | 53 | 90.96 ± 2.0% | not timed | not timed | 57.18 ± 0.6% | 18.49 ± 0.4% | not timed | not timed | 90.85 ± 2.0% | | 1.00 | 1.59 | 4.92 |
| 10-bounded-repeat/capitals | 11 | 517.27 ± 7.9% | not timed | not timed | 491.07 ± 0.4% | 34.15 ± 0.7% | not timed | not timed | 517.00 ± 8.0% | | 1.00 | 1.05 | 15.15 |
| 11-unstructured-to-json/extract | 600 | 65.01 ± 0.5% | not timed | not timed | 62.38 ± 0.2% | 47.41 ± 1.0% | not timed | not timed | 65.17 ± 0.9% | | 1.00 | 1.04 | 1.37 |
| 12-dictionary/single | 1 | 437.40 ± 1.4% | not timed | not timed | 420.21 ± 1.4% | 0.37 ± 0.6% | not timed | not timed | 437.48 ± 1.3% | | 1.00 | 1.04 | 1188.21 |
| 14-quadratic/1x | 100 | 22.96 ± 1.7% | not timed | not timed | 10.55 ± 0.6% | 0.94 ± 3.2% | not timed | not timed | 23.13 ± 2.3% | | 0.99 | 2.18 | 24.56 |
| 14-quadratic/2x | 200 | 20.99 ± 0.9% | not timed | not timed | 5.14 ± 0.3% | 0.52 ± 2.2% | not timed | not timed | 20.98 ± 0.7% | | 1.00 | 4.08 | 40.59 |
| 14-quadratic/10x | 1000 | 11.02 ± 0.9% | not timed | not timed | 0.99 ± 0.3% | 0.11 ± 2.8% | not timed | not timed | 11.01 ± 0.5% | | 1.00 | 11.08 | 95.84 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.06 ± 1.2% | not timed | not timed | 0.33 ± 0.5% | 0.50 ± 2.2% | not timed | not timed | 1.06 ± 1.4% | | 1.00 | 3.21 | 2.13 |
| 04-ruff-noqa/compile-real | 1 | 118.08 ± 4.3% | not timed | not timed | 11.18 ± 7.1% | 128.64 ± 9.5% | not timed | not timed | 118.03 ± 5.6% | | 1.00 | 10.56 | 0.92 |
| 05-lexer-veryl/compile-single | 1 | 13.88 ± 6.7% | not timed | not timed | 2.21 ± 9.3% | 5.90 ± 1.8% | not timed | not timed | 13.94 ± 0.5% | | 1.00 | 6.29 | 2.35 |
| 07-unicode-character-data/compile | 1 | 117.35 ± 8.5% | not timed | not timed | 23.91 ± 0.5% | 32.27 ± 2.9% | not timed | not timed | 117.31 ± 0.9% | | 1.00 | 4.91 | 3.64 |
| 09-aws-keys/compile-full | 1 | 45.31 ± 1.1% | not timed | not timed | 6.76 ± 2.0% | 21.24 ± 8.2% | not timed | not timed | 45.29 ± 1.0% | | 1.00 | 6.71 | 2.13 |
| 09-aws-keys/compile-quick | 1 | 176.94 ± 7.5% | not timed | not timed | 45.22 ± 0.2% | 122.78 ± 1.4% | not timed | not timed | 177.51 ± 0.6% | | 1.00 | 3.91 | 1.44 |
| 10-bounded-repeat/compile-context | 1 | 48.74 ± 1.0% | not timed | not timed | 10.59 ± 8.4% | 15.56 ± 1.3% | not timed | not timed | 48.87 ± 1.1% | | 1.00 | 4.60 | 3.13 |
| 10-bounded-repeat/compile-capitals | 1 | 63.78 ± 2.9% | not timed | not timed | 8.00 ± 0.2% | 22.59 ± 3.2% | not timed | not timed | 63.65 ± 2.2% | | 1.00 | 7.97 | 2.82 |
| 11-unstructured-to-json/compile | 1 | 171.54 ± 0.8% | not timed | not timed | 37.50 ± 1.0% | 62.12 ± 2.7% | not timed | not timed | 171.70 ± 2.0% | | 1.00 | 4.57 | 2.76 |
| 12-dictionary/compile-single | 1 | 0.28 ± 5.0% | not timed | not timed | 0.06 ± 2.8% | 0.09 ± 18.2% | not timed | not timed | 0.28 ± 3.2% | | 0.99 | 4.65 | 3.14 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.50 ± 3.1% | not timed | not timed | 6.04 ± 0.2% | 0.62 ± 29.5% | not timed | not timed | 5.53 ± 6.2% | | 0.99 | 0.91 | 8.88 |
| dictionary/search/english-10 | 690 | 322.88 ± 12.8% | not timed | not timed | 94.22 ± 0.9% | 0.01 ± 0.2% | not timed | not timed | 325.65 ± 13.3% | | 0.99 | 3.43 | 56046.49 |
| dictionary/search/english-15 | 15 | 437.48 ± 1.5% | not timed | not timed | 419.31 ± 0.5% | 0.34 ± 3.5% | not timed | not timed | 435.52 ± 1.3% | | 1.00 | 1.04 | 1282.30 |
| folly/awyer-inn-busted | 1 | 17534.56 ± 5.6% | not timed | not timed | 104.27 ± 0.6% | 42.87 ± 0.3% | not timed | not timed | 17505.98 ± 0.2% | | 1.00 | 168.17 | 408.99 |
| folly/literal-never-match-rare | 0 | 23076.96 ± 1.2% | not timed | not timed | 21150.77 ± 0.2% | 26658.45 ± 1.6% | not timed | not timed | 23083.22 ± 0.4% | | 1.00 | 1.09 | 0.87 |
| folly/literal-never-match-frequent | 0 | 15204.46 ± 0.2% | not timed | not timed | 21124.65 ± 0.3% | 2023.32 ± 0.7% | not timed | not timed | 15241.86 ± 0.6% | | 1.00 | 0.72 | 7.51 |
| folly/literal-never-match-tricksy | 1 | 16417.23 ± 1.5% | not timed | not timed | 3050.31 ± 9.7% | 1253.72 ± 0.1% | not timed | not timed | 16363.91 ± 2.1% | | 1.00 | 5.38 | 13.09 |
| grep/every-line | 239963 | 1142.35 ± 0.4% | not timed | not timed | 723.89 ± 0.9% | 323.15 ± 38.6% | not timed | not timed | 1144.70 ± 0.8% | | 1.00 | 1.58 | 3.54 |
| grep/long-words-ascii | 5073 | 481.89 ± 0.5% | not timed | not timed | 400.45 ± 0.5% | 39.86 ± 6.4% | not timed | not timed | 479.09 ± 3.5% | | 1.01 | 1.20 | 12.09 |
| imported/leipzig/twain | 811 | 22019.25 ± 0.3% | not timed | not timed | 20483.27 ± 0.4% | 9608.65 ± 0.8% | not timed | not timed | 21939.42 ± 0.8% | | 1.00 | 1.07 | 2.29 |
| imported/leipzig/twain-insensitive | 965 | 10619.73 ± 4.1% | not timed | not timed | 8668.60 ± 1.7% | 38.25 ± 0.6% | not timed | not timed | 10772.42 ± 1.8% | | 0.99 | 1.23 | 277.67 |
| imported/leipzig/shing | 1540 | 15686.10 ± 3.8% | not timed | not timed | 13428.49 ± 0.3% | 31.23 ± 1.0% | not timed | not timed | 16056.70 ± 3.8% | | 0.98 | 1.17 | 502.23 |
| imported/leipzig/huck-saw | 262 | 13975.29 ± 3.9% | not timed | not timed | 13316.39 ± 0.3% | 32.42 ± 3.5% | not timed | not timed | 14401.19 ± 4.0% | | 0.97 | 1.05 | 431.03 |
| imported/leipzig/word-ending-nn | 262 | 492.90 ± 0.1% | not timed | not timed | 487.40 ± 0.9% | 22.03 ± 1.1% | not timed | not timed | 493.08 ± 0.2% | | 1.00 | 1.01 | 22.38 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 7708.06 ± 1.9% | not timed | not timed | 3368.17 ± 2.2% | 9.50 ± 0.4% | not timed | not timed | 7728.83 ± 2.0% | | 1.00 | 2.29 | 810.95 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 12337.49 ± 3.0% | not timed | not timed | 12233.21 ± 0.2% | 17.47 ± 0.3% | not timed | not timed | 12711.29 ± 3.1% | | 0.97 | 1.01 | 706.26 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4366.46 ± 2.2% | not timed | not timed | 763.70 ± 4.7% | 9.91 ± 0.6% | not timed | not timed | 4436.85 ± 3.0% | | 0.98 | 5.72 | 440.41 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 11135.16 ± 5.6% | not timed | not timed | 488.13 ± 0.4% | 11.01 ± 2.2% | not timed | not timed | 11291.74 ± 3.0% | | 0.99 | 22.81 | 1011.14 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 10666.52 ± 2.9% | not timed | not timed | 488.70 ± 0.7% | 9.13 ± 1.2% | not timed | not timed | 10822.66 ± 4.9% | | 0.99 | 21.83 | 1168.39 |
| imported/leipzig/tom-river | 2 | 8822.56 ± 3.7% | not timed | not timed | 10001.93 ± 0.7% | 31.30 ± 1.3% | not timed | not timed | 9112.92 ± 4.5% | | 0.97 | 0.88 | 281.83 |
| imported/leipzig/ing | 78424 | 483.12 ± 0.6% | not timed | not timed | 452.31 ± 0.6% | 25.37 ± 4.5% | not timed | not timed | 483.45 ± 0.9% | | 1.00 | 1.07 | 19.05 |
| imported/leipzig/ing-whitespace | 55248 | 1545.87 ± 1.5% | not timed | not timed | 1750.35 ± 0.9% | 18.76 ± 2.5% | not timed | not timed | 1552.29 ± 1.7% | | 1.00 | 0.88 | 82.41 |
| imported/leipzig/awyer-inn | 209 | 7101.73 ± 2.8% | not timed | not timed | 8865.88 ± 1.0% | 20.91 ± 0.7% | not timed | not timed | 7198.10 ± 3.0% | | 0.99 | 0.80 | 339.70 |
| imported/leipzig/quotes-bounded | 8886 | 1916.85 ± 2.6% | not timed | not timed | 2656.36 ± 0.3% | 34.16 ± 1.0% | not timed | not timed | 1941.65 ± 3.4% | | 0.99 | 0.72 | 56.11 |
| imported/leipzig/non-ascii-alternate | 2 | 17095.57 ± 3.7% | not timed | not timed | 13689.26 ± 0.2% | 49.96 ± 1.8% | not timed | not timed | 17326.16 ± 4.0% | | 0.99 | 1.25 | 342.22 |
| imported/leipzig/math-symbols | 69 | 1505.29 ± 2.8% | not timed | not timed | 489.50 ± 0.9% | 33.21 ± 1.4% | not timed | not timed | 1511.11 ± 3.1% | | 1.00 | 3.08 | 45.32 |
| imported/leipzig/bounded-strings-ending-z | 0 | 494.01 ± 0.5% | not timed | not timed | 489.43 ± 1.0% | 22.97 ± 0.4% | not timed | not timed | 493.28 ± 0.2% | | 1.00 | 1.01 | 21.51 |
| imported/lh3lh3-reb/uri | 17549 | 790.55 ± 5.5% | not timed | not timed | 824.11 ± 5.3% | 24.34 ± 2.9% | not timed | not timed | 753.38 ± 8.9% | | 1.05 | 0.96 | 32.48 |
| imported/lh3lh3-reb/email | 15057 | 1177.52 ± 7.8% | not timed | not timed | 823.86 ± 0.8% | 27.84 ± 2.4% | not timed | not timed | 1199.34 ± 5.1% | | 0.98 | 1.43 | 42.30 |
| imported/lh3lh3-reb/date | 668 | 947.48 ± 1.1% | not timed | not timed | 738.44 ± 0.8% | 42.81 ± 4.1% | not timed | not timed | 943.37 ± 1.6% | | 1.00 | 1.28 | 22.13 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 638.54 ± 0.5% | not timed | not timed | 365.25 ± 0.6% | 13.82 ± 1.4% | not timed | not timed | 633.38 ± 7.0% | | 1.01 | 1.75 | 46.22 |
| imported/mariomka/email | 92 | 18878.81 ± 1.2% | not timed | not timed | 23619.50 ± 1.0% | 29.49 ± 0.9% | not timed | not timed | 18848.64 ± 1.6% | | 1.00 | 0.80 | 640.12 |
| imported/mariomka/uri | 5301 | 4939.70 ± 4.6% | not timed | not timed | 5665.53 ± 1.0% | 30.02 ± 0.3% | not timed | not timed | 4958.39 ± 1.4% | | 1.00 | 0.87 | 164.54 |
| imported/mariomka/ip | 5 | 1869.94 ± 4.4% | not timed | not timed | 1881.29 ± 0.2% | 20.16 ± 0.6% | not timed | not timed | 1870.40 ± 9.0% | | 1.00 | 0.99 | 92.75 |
| imported/rsc/no-exponential | 0 | 771.89 ± 1.4% | not timed | not timed | 498.98 ± 0.7% | 22.15 ± 1.1% | not timed | not timed | 770.63 ± 1.6% | | 1.00 | 1.55 | 34.84 |
| imported/rsc/literal | 1 | 1896.90 ± 16.3% | not timed | not timed | 2121.58 ± 1.0% | 213.32 ± 17.9% | not timed | not timed | 2143.57 ± 13.4% | | 0.88 | 0.89 | 8.89 |
| imported/rsc/not-literal | 2 | 895.24 ± 2.8% | not timed | not timed | 1033.46 ± 0.7% | 43.80 ± 6.2% | not timed | not timed | 890.65 ± 6.4% | | 1.01 | 0.87 | 20.44 |
| imported/rsc/match-class | 1 | 1663.79 ± 0.8% | not timed | not timed | 2112.89 ± 1.5% | 51.01 ± 1.1% | not timed | not timed | 1667.84 ± 0.7% | | 1.00 | 0.79 | 32.62 |
| imported/rsc/match-class-in-range | 1 | 1655.06 ± 3.8% | not timed | not timed | 3366.84 ± 0.5% | 55.22 ± 9.6% | not timed | not timed | 1663.57 ± 0.5% | | 0.99 | 0.49 | 29.97 |
| imported/rsc/match-class-unicode | 1 | 493.62 ± 3.0% | not timed | not timed | 456.91 ± 2.9% | 61.79 ± 7.5% | not timed | not timed | 493.94 ± 2.6% | | 1.00 | 1.08 | 7.99 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1238.95 ± 0.4% | not timed | not timed | 1113.64 ± 2.6% | 285.54 ± 7.0% | not timed | not timed | 1238.42 ± 1.5% | | 1.00 | 1.11 | 4.34 |
| imported/rsc/anchored-literal-long-non-match | 0 | 18495.40 ± 1.3% | not timed | not timed | 16484.82 ± 3.1% | 4244.80 ± 3.2% | not timed | not timed | 18434.94 ± 1.5% | | 1.00 | 1.12 | 4.36 |
| imported/rsc/anchored-literal-short-match | 4 | 617.80 ± 3.4% | not timed | not timed | 770.09 ± 3.5% | 82.89 ± 5.0% | not timed | not timed | 616.92 ± 4.9% | | 1.00 | 0.80 | 7.45 |
| imported/rsc/anchored-literal-long-match | 4 | 9164.32 ± 3.4% | not timed | not timed | 11628.68 ± 1.5% | 1241.88 ± 12.6% | not timed | not timed | 9214.39 ± 6.1% | | 0.99 | 0.79 | 7.38 |
| imported/rsc/one-pass-short | 17 | 540.46 ± 1.9% | not timed | not timed | 358.73 ± 0.5% | 30.18 ± 14.1% | not timed | not timed | 539.72 ± 8.3% | | 1.00 | 1.51 | 17.91 |
| imported/rsc/one-pass-short-not | 17 | 345.51 ± 4.2% | not timed | not timed | 346.29 ± 0.2% | 27.51 ± 13.7% | not timed | not timed | 345.23 ± 1.4% | | 1.00 | 1.00 | 12.56 |
| imported/rsc/one-pass-long-prefix | 26 | 514.35 ± 11.5% | not timed | not timed | 420.31 ± 2.4% | 95.46 ± 18.2% | not timed | not timed | 503.49 ± 2.9% | | 1.02 | 1.22 | 5.39 |
| imported/rsc/one-pass-long-prefix-not | 26 | 513.46 ± 1.9% | not timed | not timed | 422.57 ± 0.2% | 75.94 ± 17.0% | not timed | not timed | 503.43 ± 30.9% | | 1.02 | 1.22 | 6.76 |
| imported/rsc/long-needle1 | 31 | 28721.80 ± 2.6% | not timed | not timed | 25576.68 ± 0.2% | 3.79 ± 1.9% | not timed | not timed | 28743.05 ± 0.2% | | 1.00 | 1.12 | 7573.16 |
| imported/rsc/long-needle2 | 31 | 28399.81 ± 0.4% | not timed | not timed | 166.06 ± 0.4% | 3.81 ± 1.2% | not timed | not timed | 28429.50 ± 1.0% | | 1.00 | 171.03 | 7450.37 |
| imported/rsc/easy0-32 | 26 | 1710.72 ± 5.0% | not timed | not timed | 1899.77 ± 1.2% | 144.49 ± 18.2% | not timed | not timed | 1729.01 ± 1.2% | | 0.99 | 0.90 | 11.84 |
| imported/rsc/easy0-1k | 26 | 17818.50 ± 2.3% | not timed | not timed | 17516.01 ± 0.8% | 2470.99 ± 20.3% | not timed | not timed | 17786.98 ± 0.5% | | 1.00 | 1.02 | 7.21 |
| imported/rsc/easy0-32k | 26 | 36303.83 ± 0.6% | not timed | not timed | 30400.81 ± 0.8% | 19623.96 ± 28.6% | not timed | not timed | 36280.64 ± 3.0% | | 1.00 | 1.19 | 1.85 |
| imported/rsc/easy0-1mb | 26 | 32416.90 ± 0.2% | not timed | not timed | 24947.27 ± 0.2% | 37477.37 ± 0.2% | not timed | not timed | 32376.22 ± 0.5% | | 1.00 | 1.30 | 0.86 |
| imported/rsc/easy1-32 | 19 | 1011.50 ± 2.8% | not timed | not timed | 1026.66 ± 1.3% | 131.92 ± 17.9% | not timed | not timed | 1014.90 ± 3.4% | | 1.00 | 0.99 | 7.67 |
| imported/rsc/easy1-1k | 19 | 20743.78 ± 0.6% | not timed | not timed | 20776.06 ± 0.4% | 2509.63 ± 15.9% | not timed | not timed | 20640.14 ± 3.0% | | 1.01 | 1.00 | 8.27 |
| imported/rsc/easy1-32k | 19 | 651132.04 ± 3.2% | not timed | not timed | 651339.59 ± 0.6% | 21385.43 ± 35.0% | not timed | not timed | 651384.52 ± 2.4% | | 1.00 | 1.00 | 30.45 |
| imported/rsc/easy1-1mb | 19 | 20793987.98 ± 1.2% | not timed | not timed | 21111520.42 ± 0.3% | 40231.35 ± 7.9% | not timed | not timed | 20847517.32 ± 3.1% | | 1.00 | 0.98 | 516.86 |
| imported/rsc/medium-32 | 27 | 935.95 ± 0.3% | not timed | not timed | 954.81 ± 0.4% | 66.11 ± 15.7% | not timed | not timed | 935.92 ± 2.4% | | 1.00 | 0.98 | 14.16 |
| imported/rsc/medium-1k | 27 | 16697.57 ± 0.3% | not timed | not timed | 17053.30 ± 0.5% | 68.88 ± 0.6% | not timed | not timed | 16701.10 ± 0.5% | | 1.00 | 0.98 | 242.41 |
| imported/rsc/medium-32k | 27 | 520568.46 ± 3.1% | not timed | not timed | 531555.06 ± 0.2% | 49.89 ± 0.9% | not timed | not timed | 521168.14 ± 0.5% | | 1.00 | 0.98 | 10434.06 |
| imported/rsc/medium-1mb | 27 | 16663345.85 ± 0.2% | not timed | not timed | 17021316.34 ± 0.4% | 50.88 ± 0.2% | not timed | not timed | 16640809.23 ± 0.3% | | 1.00 | 0.98 | 327531.06 |
| imported/rsc/hard-32 | 58 | 444.21 ± 1.4% | not timed | not timed | 383.46 ± 0.5% | 48.05 ± 9.9% | not timed | not timed | 445.07 ± 2.1% | | 1.00 | 1.16 | 9.24 |
| imported/rsc/hard-1k | 27 | 16142.89 ± 0.8% | not timed | not timed | 14902.19 ± 0.5% | 39.62 ± 1.2% | not timed | not timed | 16179.56 ± 0.7% | | 1.00 | 1.08 | 407.41 |
| imported/rsc/hard-32k | 27 | 503896.00 ± 0.6% | not timed | not timed | 468223.38 ± 1.3% | 29.19 ± 0.9% | not timed | not timed | 504530.00 ± 0.3% | | 1.00 | 1.08 | 17265.00 |
| imported/rsc/hard-1mb | 51 | 8901417.67 ± 0.5% | not timed | not timed | 7824448.85 ± 1.8% | 29.40 ± 1.1% | not timed | not timed | 8909369.64 ± 0.5% | | 1.00 | 1.14 | 302792.01 |
| imported/rsc/reallyhard0-32 | 58 | 274.17 ± 0.1% | not timed | not timed | 231.08 ± 1.8% | 49.08 ± 10.1% | not timed | not timed | 274.00 ± 2.7% | | 1.00 | 1.19 | 5.59 |
| imported/rsc/reallyhard0-1k | 27 | 485.84 ± 0.4% | not timed | not timed | 481.86 ± 0.1% | 39.70 ± 2.3% | not timed | not timed | 485.78 ± 0.2% | | 1.00 | 1.01 | 12.24 |
| imported/rsc/reallyhard0-32k | 27 | 493.22 ± 0.6% | not timed | not timed | 494.10 ± 0.0% | 29.25 ± 0.6% | not timed | not timed | 493.48 ± 1.1% | | 1.00 | 1.00 | 16.86 |
| imported/rsc/reallyhard0-1mb | 51 | 493.83 ± 0.8% | not timed | not timed | 494.55 ± 1.1% | 29.30 ± 0.6% | not timed | not timed | 494.12 ± 0.2% | | 1.00 | 1.00 | 16.85 |
| imported/rsc/reallyreallyhard0-32 | 47 | 300.66 ± 1.5% | not timed | not timed | 210.42 ± 1.3% | 57.06 ± 18.8% | not timed | not timed | 297.15 ± 2.0% | | 1.01 | 1.43 | 5.27 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7086.45 ± 0.5% | not timed | not timed | 8097.12 ± 1.8% | 31.37 ± 2.6% | not timed | not timed | 7093.20 ± 0.2% | | 1.00 | 0.88 | 225.88 |
| imported/rsc/reallyreallyhard0-32k | 16 | 33126.09 ± 0.3% | not timed | not timed | 28523.09 ± 0.1% | 23.53 ± 0.3% | not timed | not timed | 33135.06 ± 7.8% | | 1.00 | 1.16 | 1407.65 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 28542.60 ± 0.8% | not timed | not timed | 24957.46 ± 0.7% | 23.59 ± 1.5% | not timed | not timed | 28598.15 ± 0.3% | | 1.00 | 1.14 | 1210.12 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 289.74 ± 1.8% | not timed | not timed | 209.23 ± 1.9% | 55.27 ± 11.5% | not timed | not timed | 290.21 ± 1.6% | | 1.00 | 1.38 | 5.24 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5653.68 ± 0.4% | not timed | not timed | 7745.25 ± 0.5% | 31.40 ± 1.1% | not timed | not timed | 5654.74 ± 0.4% | | 1.00 | 0.73 | 180.05 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 31973.74 ± 1.2% | not timed | not timed | 28471.14 ± 0.1% | 23.44 ± 0.7% | not timed | not timed | 31931.26 ± 0.3% | | 1.00 | 1.12 | 1363.80 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 28482.71 ± 0.1% | not timed | not timed | 25024.35 ± 0.4% | 23.59 ± 2.2% | not timed | not timed | 28482.16 ± 0.2% | | 1.00 | 1.14 | 1207.55 |
| imported/sherlock/name-sherlock | 776 | 25137.29 ± 1.4% | not timed | not timed | 23213.09 ± 0.2% | 9019.36 ± 26.1% | not timed | not timed | 25176.91 ± 1.6% | | 1.00 | 1.08 | 2.79 |
| imported/sherlock/name-holmes | 2766 | 17959.17 ± 1.6% | not timed | not timed | 18487.96 ± 4.9% | 3083.46 ± 1.9% | not timed | not timed | 18124.12 ± 4.6% | | 0.99 | 0.97 | 5.82 |
| imported/sherlock/name-sherlock-holmes | 1365 | 25231.20 ± 3.4% | not timed | not timed | 22835.69 ± 1.2% | 7592.95 ± 33.2% | not timed | not timed | 25225.82 ± 3.1% | | 1.00 | 1.10 | 3.32 |
| imported/sherlock/name-sherlock-casei | 816 | 22498.90 ± 3.9% | not timed | not timed | 7777.49 ± 0.5% | 29.03 ± 1.4% | not timed | not timed | 22549.88 ± 0.6% | | 1.00 | 2.89 | 774.92 |
| imported/sherlock/name-holmes-casei | 2802 | 14463.40 ± 0.5% | not timed | not timed | 5471.88 ± 0.4% | 39.20 ± 0.9% | not timed | not timed | 14480.46 ± 0.3% | | 1.00 | 2.64 | 368.95 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 19907.90 ± 0.3% | not timed | not timed | 7607.38 ± 0.3% | 28.79 ± 1.0% | not timed | not timed | 19915.10 ± 0.2% | | 1.00 | 2.62 | 691.42 |
| imported/sherlock/name-whitespace | 1461 | 17705.98 ± 10.5% | not timed | not timed | 18358.49 ± 1.4% | 7115.69 ± 46.2% | not timed | not timed | 17841.85 ± 1.9% | | 0.99 | 0.96 | 2.49 |
| imported/sherlock/name-alt1 | 1142 | 16399.49 ± 0.3% | not timed | not timed | 26965.79 ± 1.3% | 3829.50 ± 15.3% | not timed | not timed | 16372.33 ± 1.8% | | 1.00 | 0.61 | 4.28 |
| imported/sherlock/name-alt2 | 3542 | 11130.48 ± 1.1% | not timed | not timed | 6836.38 ± 0.7% | 31.67 ± 0.4% | not timed | not timed | 11145.35 ± 0.3% | | 1.00 | 1.63 | 351.48 |
| imported/sherlock/name-alt3 | 4507 | 8226.58 ± 2.6% | not timed | not timed | 6191.95 ± 1.8% | 10.09 ± 2.1% | not timed | not timed | 8142.77 ± 4.5% | | 1.01 | 1.33 | 815.51 |
| imported/sherlock/name-alt3-casei | 4593 | 1361.91 ± 2.7% | not timed | not timed | 1101.94 ± 0.7% | 6.11 ± 0.7% | not timed | not timed | 1364.86 ± 3.5% | | 1.00 | 1.24 | 222.76 |
| imported/sherlock/name-alt4 | 3686 | 7681.70 ± 0.6% | not timed | not timed | 6407.05 ± 6.8% | 31.58 ± 1.3% | not timed | not timed | 7698.40 ± 0.4% | | 1.00 | 1.20 | 243.25 |
| imported/sherlock/name-alt4-casei | 4254 | 3151.83 ± 6.3% | not timed | not timed | 3283.03 ± 0.5% | 17.29 ± 1.2% | not timed | not timed | 3183.87 ± 2.3% | | 0.99 | 0.96 | 182.30 |
| imported/sherlock/name-alt5 | 4028 | 9706.37 ± 0.5% | not timed | not timed | 6609.25 ± 0.9% | 22.23 ± 0.5% | not timed | not timed | 9701.69 ± 1.0% | | 1.00 | 1.47 | 436.64 |
| imported/sherlock/name-alt5-casei | 4104 | 4850.11 ± 6.0% | not timed | not timed | 2283.70 ± 0.3% | 12.73 ± 0.3% | not timed | not timed | 4859.23 ± 5.9% | | 1.00 | 2.12 | 381.06 |
| imported/sherlock/no-match-uncommon | 0 | 28786.30 ± 0.3% | not timed | not timed | 24546.04 ± 0.7% | 36309.42 ± 0.4% | not timed | not timed | 28815.97 ± 0.7% | | 1.00 | 1.17 | 0.79 |
| imported/sherlock/no-match-common | 0 | 28527.27 ± 0.2% | not timed | not timed | 24516.87 ± 0.3% | 1555.04 ± 0.4% | not timed | not timed | 28529.41 ± 0.5% | | 1.00 | 1.16 | 18.34 |
| imported/sherlock/no-match-really-common | 0 | 24763.39 ± 0.4% | not timed | not timed | 24046.97 ± 2.9% | 1547.17 ± 0.3% | not timed | not timed | 24740.67 ± 0.3% | | 1.00 | 1.03 | 16.01 |
| imported/sherlock/the-lower | 21654 | 2136.58 ± 1.7% | not timed | not timed | 1878.16 ± 0.6% | 226.63 ± 14.2% | not timed | not timed | 2151.64 ± 1.0% | | 0.99 | 1.14 | 9.43 |
| imported/sherlock/the-upper | 2223 | 14264.08 ± 4.4% | not timed | not timed | 15865.22 ± 4.3% | 2545.87 ± 1.2% | not timed | not timed | 14470.60 ± 1.7% | | 0.99 | 0.90 | 5.60 |
| imported/sherlock/the-casei | 23961 | 2002.44 ± 1.1% | not timed | not timed | 1119.16 ± 0.5% | 35.31 ± 38.5% | not timed | not timed | 2008.19 ± 1.3% | | 1.00 | 1.79 | 56.70 |
| imported/sherlock/everything-greedy | 581881 | 253.31 ± 1.4% | not timed | not timed | 145.22 ± 1.0% | 25.31 ± 18.0% | not timed | not timed | 253.75 ± 0.4% | | 1.00 | 1.74 | 10.01 |
| imported/sherlock/everything-greedy-nl | 594933 | 413.77 ± 0.1% | not timed | not timed | 182.71 ± 0.9% | 29.05 ± 0.6% | not timed | not timed | 413.12 ± 0.7% | | 1.00 | 2.26 | 14.24 |
| imported/sherlock/letters | 447175 | 57.42 ± 1.0% | not timed | not timed | 32.92 ± 0.6% | 5.13 ± 27.5% | not timed | not timed | 57.56 ± 0.7% | | 1.00 | 1.74 | 11.19 |
| imported/sherlock/letters-upper | 14180 | 369.48 ± 1.3% | not timed | not timed | 311.77 ± 0.6% | 24.74 ± 27.7% | not timed | not timed | 368.99 ± 3.3% | | 1.00 | 1.19 | 14.93 |
| imported/sherlock/letters-lower | 432995 | 57.98 ± 1.1% | not timed | not timed | 33.54 ± 1.0% | 5.54 ± 44.4% | not timed | not timed | 58.24 ± 1.8% | | 1.00 | 1.73 | 10.46 |
| imported/sherlock/words | 447639 | 102.93 ± 4.7% | not timed | not timed | 72.28 ± 0.5% | 11.67 ± 16.6% | not timed | not timed | 102.59 ± 3.6% | | 1.00 | 1.42 | 8.82 |
| imported/sherlock/before-holmes | 4073 | 9621.31 ± 1.5% | not timed | not timed | 11208.99 ± 2.4% | 21.64 ± 1.3% | not timed | not timed | 9673.56 ± 1.6% | | 0.99 | 0.86 | 444.52 |
| imported/sherlock/before-after-holmes | 2593 | 9769.43 ± 2.6% | not timed | not timed | 11772.30 ± 2.6% | 21.65 ± 0.4% | not timed | not timed | 9778.64 ± 2.0% | | 1.00 | 0.83 | 451.16 |
| imported/sherlock/holmes-cochar-watson | 150 | 7448.04 ± 1.5% | not timed | not timed | 5576.32 ± 1.5% | 31.71 ± 1.0% | not timed | not timed | 7446.22 ± 1.0% | | 1.00 | 1.34 | 234.89 |
| imported/sherlock/holmes-coword-watson | 14309 | 1008.95 ± 0.8% | not timed | not timed | 999.07 ± 0.3% | 6.41 ± 0.4% | not timed | not timed | 1007.50 ± 0.5% | | 1.00 | 1.01 | 157.40 |
| imported/sherlock/quotes | 14437 | 1222.38 ± 2.3% | not timed | not timed | 1550.10 ± 5.1% | 31.40 ± 1.6% | not timed | not timed | 1225.87 ± 0.8% | | 1.00 | 0.79 | 38.94 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20699.83 ± 0.5% | not timed | not timed | 19878.05 ± 7.3% | 37.07 ± 0.4% | not timed | not timed | 20719.68 ± 0.4% | | 1.00 | 1.04 | 558.47 |
| imported/sherlock/word-ending-n | 35297 | 379.82 ± 0.6% | not timed | not timed | 335.64 ± 0.5% | 20.67 ± 0.8% | not timed | not timed | 379.20 ± 2.0% | | 1.00 | 1.13 | 18.37 |
| imported/sherlock/repeated-class-negation | 2130 | 11781.40 ± 3.7% | not timed | not timed | 14090.89 ± 3.5% | 9.59 ± 0.8% | not timed | not timed | 11632.58 ± 3.5% | | 1.01 | 0.84 | 1228.82 |
| imported/sherlock/ing-suffix | 20547 | 460.62 ± 1.5% | not timed | not timed | 421.26 ± 0.9% | 25.32 ± 31.4% | not timed | not timed | 461.89 ± 0.8% | | 1.00 | 1.09 | 18.19 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1346.67 ± 1.8% | not timed | not timed | 2078.12 ± 4.3% | 18.76 ± 1.2% | not timed | not timed | 1351.69 ± 2.8% | | 1.00 | 0.65 | 71.80 |
| opt/accelerate/whole-line | 239963 | 427.21 ± 0.5% | not timed | not timed | 339.54 ± 1.3% | 86.62 ± 17.0% | not timed | not timed | 427.74 ± 0.9% | | 1.00 | 1.26 | 4.93 |
| opt/accelerate/non-dna | 16745 | 410.41 ± 0.6% | not timed | not timed | 387.17 ± 0.2% | 26.75 ± 21.1% | not timed | not timed | 411.78 ± 0.3% | | 1.00 | 1.06 | 15.34 |
| opt/backtrack/words-english | 40536 | 112.70 ± 0.8% | not timed | not timed | 98.39 ± 1.3% | 18.18 ± 7.3% | not timed | not timed | 112.06 ± 9.9% | | 1.01 | 1.15 | 6.20 |
| opt/fixed-length/too-small-ascii | 0 | 1080.80 ± 6.2% | not timed | not timed | 760.88 ± 8.4% | 103.02 ± 4.0% | not timed | not timed | 1070.75 ± 6.0% | | 1.01 | 1.42 | 10.49 |
| opt/fixed-length/too-big-ascii | 0 | 9753.87 ± 1.3% | not timed | not timed | 6351.91 ± 3.8% | 128.88 ± 0.7% | not timed | not timed | 9806.44 ± 1.3% | | 0.99 | 1.54 | 75.68 |
| opt/fixed-length/go33484-1 | 0 | 1924864.07 ± 3.3% | not timed | not timed | 1228487.55 ± 1.7% | 70586.46 ± 2.9% | not timed | not timed | 1878343.95 ± 2.5% | | 1.02 | 1.57 | 27.27 |
| opt/fixed-length/go33484-2 | 0 | 1902629.23 ± 4.4% | not timed | not timed | 1223548.34 ± 1.1% | 36000.47 ± 1.6% | not timed | not timed | 1898016.71 ± 2.2% | | 1.00 | 1.56 | 52.85 |
| opt/fixed-length/go33484-3 | 0 | 189313.56 ± 5.4% | not timed | not timed | 121907.34 ± 3.1% | 847.27 ± 0.9% | not timed | not timed | 191127.42 ± 5.5% | | 0.99 | 1.55 | 223.44 |
| opt/literal-alt/one-pattern | 1 | 510.46 ± 1.9% | not timed | not timed | 503.70 ± 0.5% | 0.35 ± 0.6% | not timed | not timed | 511.98 ± 1.8% | | 1.00 | 1.01 | 1447.43 |
| opt/onepass/fn-predicate | 916 | 345.52 ± 0.9% | not timed | not timed | 338.53 ± 0.5% | 177.23 ± 43.6% | not timed | not timed | 344.37 ± 0.9% | | 1.00 | 1.02 | 1.95 |
| opt/onepass/first-three-words-english | 35128 | 142.33 ± 2.8% | not timed | not timed | 186.85 ± 1.5% | 54.48 ± 16.4% | not timed | not timed | 141.34 ± 2.7% | | 1.01 | 0.76 | 2.61 |
| opt/prefilter/literal-english | 1 | 28141.98 ± 0.6% | not timed | not timed | 25171.94 ± 0.1% | 18351.26 ± 0.3% | not timed | not timed | 28225.60 ± 0.2% | | 1.00 | 1.12 | 1.53 |
| opt/prefilter/literal-casei-english | 1 | 22422.92 ± 0.2% | not timed | not timed | 9042.35 ± 1.1% | 29.11 ± 0.8% | not timed | not timed | 22416.91 ± 0.2% | | 1.00 | 2.48 | 770.20 |
| opt/prefilter/literal-russian | 1 | 29112.95 ± 0.4% | not timed | not timed | 25383.79 ± 0.1% | 1646.36 ± 3.0% | not timed | not timed | 29141.28 ± 0.2% | | 1.00 | 1.15 | 17.68 |
| opt/prefilter/literal-casei-russian | 1 | 16541.05 ± 1.3% | not timed | not timed | 7128.28 ± 1.3% | 32.05 ± 1.7% | not timed | not timed | 16530.98 ± 0.3% | | 1.00 | 2.32 | 516.09 |
| opt/prefilter/rust-functions | 948 | 9804.79 ± 1.7% | not timed | not timed | 8706.88 ± 0.3% | 1610.26 ± 20.2% | not timed | not timed | 9810.03 ± 0.5% | | 1.00 | 1.13 | 6.09 |
| opt/reverse-anchored/word-end | 1 | 31125168.50 ± 0.6% | not timed | not timed | 29254870.59 ± 0.9% | 49.66 ± 11.6% | not timed | not timed | 31088622.85 ± 1.2% | | 1.00 | 1.06 | 626776.74 |
| opt/reverse-inner/holmes | 2593 | 9734.76 ± 5.1% | not timed | not timed | 11822.24 ± 2.0% | 21.55 ± 1.2% | not timed | not timed | 9808.62 ± 1.0% | | 0.99 | 0.82 | 451.64 |
| opt/reverse-inner/email | 47 | 27408.79 ± 1.3% | not timed | not timed | 28083.03 ± 0.8% | 29.59 ± 2.0% | not timed | not timed | 27386.88 ± 2.3% | | 1.00 | 0.98 | 926.44 |
| opt/reverse-inner/factored-prefix | 3542 | 486.99 ± 0.2% | not timed | not timed | 481.70 ± 0.4% | 11.14 ± 0.7% | not timed | not timed | 486.84 ± 0.6% | | 1.00 | 1.01 | 43.73 |
| opt/reverse-inner/no-quadratic-backward | 0 | 16752.00 ± 6.0% | not timed | not timed | 493.69 ± 1.1% | 68.44 ± 1.6% | not timed | not timed | 16780.85 ± 0.4% | | 1.00 | 33.93 | 244.77 |
| opt/reverse-inner/no-quadratic-forward | 0 | 573.87 ± 4.8% | not timed | not timed | 227.82 ± 0.7% | 25.23 ± 0.4% | not timed | not timed | 574.49 ± 5.0% | | 1.00 | 2.52 | 22.74 |
| opt/reverse-suffix/holmes | 4073 | 9602.03 ± 2.2% | not timed | not timed | 11290.16 ± 2.4% | 21.65 ± 0.9% | not timed | not timed | 9644.46 ± 1.1% | | 1.00 | 0.85 | 443.60 |
| opt/reverse-suffix/no-quadratic | 0 | 16804.22 ± 0.4% | not timed | not timed | 493.99 ± 0.5% | 67.39 ± 2.1% | not timed | not timed | 16785.57 ± 1.7% | | 1.00 | 34.02 | 249.35 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 150.81 ± 2.2% | not timed | not timed | 162.43 ± 1.8% | 12.83 ± 17.2% | not timed | not timed | 148.89 ± 8.2% | | 1.01 | 0.93 | 11.75 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 151.75 ± 3.5% | not timed | not timed | 163.61 ± 1.0% | 12.90 ± 36.1% | not timed | not timed | 151.30 ± 4.3% | | 1.00 | 0.93 | 11.76 |
| reported/i1095-word-repetition/unicode-search | 512 | 117.19 ± 64.0% | not timed | not timed | 0.46 ± 0.5% | 101.53 ± 9.5% | not timed | not timed | 118.44 ± 71.5% | | 0.99 | 252.40 | 1.15 |
| reported/i1095-word-repetition/ascii-search | 256 | 265.04 ± 0.3% | not timed | not timed | 246.84 ± 0.4% | 91.57 ± 1.8% | not timed | not timed | 264.29 ± 1.4% | | 1.00 | 1.07 | 2.89 |
| reported/i13-subset-regex/original-ascii | 4094 | 7683.89 ± 2.8% | not timed | not timed | 3370.23 ± 4.3% | 9.52 ± 0.8% | not timed | not timed | 7819.11 ± 3.0% | | 0.98 | 2.28 | 806.80 |
| reported/i13-subset-regex/original-unicode | 4094 | 7676.03 ± 2.0% | not timed | not timed | 190.75 ± 2.1% | 9.50 ± 1.1% | not timed | not timed | 7714.34 ± 2.2% | | 1.00 | 40.24 | 808.16 |
| reported/i13-subset-regex/big-ascii | 1955 | 7286.31 ± 1.6% | not timed | not timed | 50.83 ± 2.8% | 8.31 ± 0.5% | not timed | not timed | 7284.29 ± 2.6% | | 1.00 | 143.36 | 876.58 |
| reported/i13-subset-regex/big-unicode | 1955 | 7298.32 ± 2.6% | not timed | not timed | 9.08 ± 55.0% | 8.32 ± 0.2% | not timed | not timed | 7301.29 ± 3.4% | | 1.00 | 803.89 | 877.57 |
| reported/i13-subset-regex/huge-ascii | 55 | 6859.55 ± 3.3% | not timed | not timed | 8.44 ± 1.1% | 7.87 ± 0.5% | not timed | not timed | 6845.79 ± 5.8% | | 1.00 | 812.65 | 871.61 |
| reported/i13-subset-regex/huge-unicode | 55 | 6829.42 ± 1.9% | not timed | not timed | 8.53 ± 0.4% | 7.84 ± 0.8% | not timed | not timed | 6828.57 ± 1.9% | | 1.00 | 800.22 | 870.95 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.92 ± 0.5% | not timed | not timed | 8.60 ± 0.7% | 7.88 ± 1.2% | not timed | not timed | 5.79 ± 0.5% | | 1.02 | 0.69 | 0.75 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.91 ± 0.2% | not timed | not timed | 8.45 ± 0.4% | 7.87 ± 0.2% | not timed | not timed | 5.92 ± 0.7% | | 1.00 | 0.70 | 0.75 |
| reported/i787-keywords/ascii | 5674 | 442.18 ± 2.5% | not timed | not timed | 112.16 ± 0.3% | 6.33 ± 1.1% | not timed | not timed | 445.91 ± 1.7% | | 0.99 | 3.94 | 69.83 |
| reported/i787-keywords/opt-ascii | 5674 | 443.55 ± 2.4% | not timed | not timed | 230.16 ± 0.4% | 10.06 ± 1.6% | not timed | not timed | 446.41 ± 2.7% | | 0.99 | 1.93 | 44.07 |
| slow/quadratic-regex-1x | 100 | 7.00 ± 0.5% | not timed | not timed | 5.30 ± 1.1% | 0.05 ± 1.0% | not timed | not timed | 7.01 ± 0.4% | | 1.00 | 1.32 | 146.36 |
| slow/quadratic-regex-2x | 199 | 3.07 ± 0.1% | not timed | not timed | 2.59 ± 0.4% | 0.01 ± 1.1% | not timed | not timed | 3.07 ± 0.2% | | 1.00 | 1.19 | 247.79 |
| slow/quadratic-haystack-1x | 100 | 23.20 ± 1.4% | not timed | not timed | 10.55 ± 0.2% | 0.92 ± 17.0% | not timed | not timed | 23.13 ± 3.1% | | 1.00 | 2.20 | 25.10 |
| slow/quadratic-haystack-2x | 200 | 21.06 ± 11.1% | not timed | not timed | 5.14 ± 0.1% | 0.52 ± 17.7% | not timed | not timed | 21.04 ± 2.0% | | 1.00 | 4.10 | 40.81 |
| unicode/codepoints/any-one | 1112064 | 285.62 ± 1.5% | not timed | not timed | 239.17 ± 9.5% | 14.68 ± 2.2% | not timed | not timed | 285.24 ± 13.8% | | 1.00 | 1.19 | 19.46 |
| unicode/codepoints/any-all | 4382592 | 224.67 ± 0.4% | not timed | not timed | 224.23 ± 0.9% | 106.22 ± 1.8% | not timed | not timed | 225.10 ± 0.3% | | 1.00 | 1.00 | 2.12 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.40 ± 2.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 493.78 ± 0.3% | not timed | not timed | 493.51 ± 0.8% | 141.64 ± 0.5% | not timed | not timed | 493.81 ± 0.3% | | 1.00 | 1.00 | 3.49 |
| unicode/overlapping-words/ascii | 6156 | 34.34 ± 1.5% | not timed | not timed | 39.53 ± 0.6% | 3.90 ± 1.9% | not timed | not timed | 34.44 ± 3.7% | | 1.00 | 0.87 | 8.80 |
| unicode/overlapping-words/english | 6156 | 16.46 ± 1.6% | not timed | not timed | 2.15 ± 0.9% | 2.23 ± 1.0% | not timed | not timed | 16.13 ± 1.0% | | 1.02 | 7.66 | 7.36 |
| unicode/overlapping-words/russian | 5710 | 6.77 ± 10.4% | not timed | not timed | 2.74 ± 0.5% | 5.55 ± 10.7% | not timed | not timed | 4.61 ± 0.8% | | 1.47 | 2.48 | 1.22 |
| unicode/word/boundary-any-english | 450561 | 104.80 ± 2.2% | not timed | not timed | 71.71 ± 0.8% | 10.55 ± 17.4% | not timed | not timed | 105.18 ± 1.0% | | 1.00 | 1.46 | 9.93 |
| unicode/word/boundary-long-english | 3466 | 496.91 ± 0.2% | not timed | not timed | 486.20 ± 0.2% | 28.33 ± 0.4% | not timed | not timed | 496.92 ± 0.4% | | 1.00 | 1.02 | 17.54 |
| unicode/word/around-holmes-english | 27 | 27092.52 ± 0.5% | not timed | not timed | 25067.54 ± 5.1% | 19.01 ± 1.0% | not timed | not timed | 27103.69 ± 3.0% | | 1.00 | 1.08 | 1425.40 |
| wild/bibleref/long | 874 | 463.78 ± 1.0% | not timed | not timed | 470.78 ± 0.3% | 7.20 ± 1.8% | not timed | not timed | 464.63 ± 0.3% | | 1.00 | 0.99 | 64.45 |
| wild/bibleref/short | 30 | 21.72 ± 3.6% | not timed | not timed | 30.50 ± 0.4% | 13.04 ± 14.1% | not timed | not timed | 21.94 ± 3.1% | | 0.99 | 0.71 | 1.67 |
| wild/bibleref/line | 874 | 394.41 ± 1.6% | not timed | not timed | 224.65 ± 0.3% | 7.94 ± 8.5% | not timed | not timed | 394.28 ± 1.5% | | 1.00 | 1.76 | 49.69 |
| wild/caddy/caddy | 6 | 383.87 ± 10.2% | not timed | not timed | 225.11 ± 0.7% | 65.87 ± 30.8% | not timed | not timed | 391.97 ± 1.3% | | 0.98 | 1.71 | 5.83 |
| wild/dot-star-capture/rust-src-tools | 6 | 992.08 ± 9.0% | not timed | not timed | 281.62 ± 1.5% | 13.32 ± 1.0% | not timed | not timed | 1025.46 ± 11.6% | | 0.97 | 3.52 | 74.51 |
| wild/ruff/noqa | 84 | 435.36 ± 0.2% | not timed | not timed | 441.01 ± 1.4% | 19.24 ± 2.6% | not timed | not timed | 435.66 ± 7.7% | | 1.00 | 0.99 | 22.63 |
| wild/ruff/unnecessary-coding-comment | 16 | 865.93 ± 1.3% | not timed | not timed | 564.30 ± 2.0% | 121.51 ± 11.8% | not timed | not timed | 866.97 ± 0.8% | | 1.00 | 1.53 | 7.13 |
| wild/ruff/string-quote-prefix | 2972 | 1201.63 ± 4.1% | not timed | not timed | 457.13 ± 0.3% | 312.14 ± 27.5% | not timed | not timed | 1211.52 ± 6.7% | | 0.99 | 2.63 | 3.85 |
| wild/ruff/space-around-operator | 1224378 | 194.76 ± 1.8% | not timed | not timed | 189.85 ± 1.1% | 16.01 ± 2.2% | not timed | not timed | 194.76 ± 1.4% | | 1.00 | 1.03 | 12.16 |
| wild/ruff/shebang | 282 | 873.74 ± 0.8% | not timed | not timed | 335.27 ± 0.6% | 108.14 ± 12.8% | not timed | not timed | 877.36 ± 0.5% | | 1.00 | 2.61 | 8.08 |
| wild/rustsec-cargo-audit/original-unix | 471 | 12880.59 ± 0.8% | not timed | not timed | 13841.77 ± 7.6% | 6064.12 ± 1.4% | not timed | not timed | 12891.83 ± 0.6% | | 1.00 | 0.93 | 2.12 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12150.47 ± 5.5% | not timed | not timed | 13471.19 ± 2.5% | 5729.81 ± 1.1% | not timed | not timed | 12137.00 ± 0.4% | | 1.00 | 0.90 | 2.12 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12313.16 ± 9.9% | not timed | not timed | 13747.57 ± 0.2% | 5829.62 ± 0.3% | not timed | not timed | 12409.05 ± 0.9% | | 0.99 | 0.90 | 2.11 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 11136.21 ± 2.8% | not timed | not timed | 13707.29 ± 0.4% | 5934.47 ± 30.7% | not timed | not timed | 11144.03 ± 0.3% | | 1.00 | 0.81 | 1.88 |
| wild/url/search | 234965 | 368.27 ± 1.2% | not timed | not timed | 56.10 ± 0.9% | 2.03 ± 0.8% | not timed | not timed | 369.33 ± 0.5% | | 1.00 | 6.57 | 181.51 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 1.8% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 24.0% | not timed | not timed | 0.02 ± 48.8% | | 0.99 | 3.29 | 3.87 |
| dictionary/compile/english-15 | 1 | 0.28 ± 21.6% | not timed | not timed | 0.06 ± 0.8% | 0.10 ± 18.3% | not timed | not timed | 0.28 ± 9.0% | | 1.00 | 4.35 | 2.84 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.17 ± 9.4% | not timed | not timed | 0.02 ± 0.3% | 29.15 ± 18.0% | not timed | not timed | 0.17 ± 30.3% | | 0.99 | 9.46 | 0.0059 |
| reported/i1095-word-repetition/ascii-compile | 1 | 33.82 ± 14.2% | not timed | not timed | 11.78 ± 0.4% | 50.69 ± 14.0% | not timed | not timed | 33.21 ± 13.4% | | 1.02 | 2.87 | 0.67 |
| reported/i787-keywords/compile | 1 | 33.09 ± 4.2% | not timed | not timed | 1.71 ± 1.5% | 15.66 ± 31.5% | not timed | not timed | 33.09 ± 0.9% | | 1.00 | 19.40 | 2.11 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 385.77 ± 6.3% | not timed | not timed | 125.63 ± 0.5% | 532.28 ± 36.5% | not timed | not timed | 381.30 ± 4.2% | | 1.01 | 3.07 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.14 ± 3.1% | not timed | not timed | 3.59 ± 1.7% | 38.91 ± 28.8% | not timed | not timed | 48.60 ± 5.9% | | 0.99 | 13.41 | 1.24 |
| unicode/compile/one-letter | 53 | 5.62 ± 15.5% | not timed | not timed | 4.60 ± 0.4% | 51.76 ± 10.2% | not timed | not timed | 5.60 ± 2.5% | | 1.00 | 1.22 | 0.11 |
| unicode/compile/fifty-letters | 1 | 0.81 ± 9.7% | not timed | not timed | 0.10 ± 12.2% | 53.24 ± 18.9% | not timed | not timed | 0.84 ± 6.0% | | 0.96 | 7.88 | 0.0151 |
| unicode/compile/fifty-letters-ascii | 1 | 183.60 ± 26.0% | not timed | not timed | 52.05 ± 9.1% | 190.98 ± 35.8% | not timed | not timed | 183.63 ± 1.8% | | 1.00 | 3.53 | 0.96 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 397.50 ± 3.8% | not timed | not timed | 38.18 ± 1.0% | 619.60 ± 29.4% | not timed | not timed | 400.96 ± 11.3% | | 0.99 | 10.41 | 0.64 |
| unicode/compile/match-every-line-ascii | 4 | 689.69 ± 2.5% | not timed | not timed | 143.18 ± 0.9% | 586.31 ± 4.8% | not timed | not timed | 692.74 ± 1.6% | | 1.00 | 4.82 | 1.18 |
| unicode/compile/negated-class-matches-codepoint | 1 | 348.45 ± 1.4% | not timed | not timed | 41.38 ± 13.0% | 1099.89 ± 2.4% | not timed | not timed | 348.57 ± 1.3% | | 1.00 | 8.42 | 0.32 |
| wild/bibleref/compile | 3 | 4.69 ± 9.2% | not timed | not timed | 1.75 ± 0.5% | 26.92 ± 12.7% | not timed | not timed | 4.75 ± 25.6% | | 0.99 | 2.68 | 0.17 |
| wild/url/compile | 1 | 0.54 ± 14.5% | not timed | not timed | 0.13 ± 0.2% | 0.38 ± 12.4% | not timed | not timed | 0.54 ± 11.4% | | 1.00 | 4.02 | 1.42 |

