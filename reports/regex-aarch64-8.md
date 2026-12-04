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
| literal: a word | 217 | 21872.56 ± 0.1% | 12564.91 ± 0.1% | 34.90 ± 0.1% | 19141.04 ± 0.2% | 12260.41 ± 3.4% | 20.09 ± 0.3% | 122.81 ± 0.1% | 21868.85 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.78 |
| literal: a word that is not there | 0 | 24710.95 ± 0.1% | 11899.42 ± 0.2% | 34.89 ± 0.1% | 20400.89 ± 0.2% | 28797.35 ± 0.3% | 19.81 ± 0.0% | 117.94 ± 0.1% | 24706.27 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7114.16 ± 1.1% | 2176.65 ± 1.4% | 18.00 ± 0.4% | 3839.58 ± 0.1% | 29.45 ± 1.9% | 6.07 ± 0.0% | 8.91 ± 4.9% | 7073.24 ± 0.7% | 3.27 | 1.01 | 1.85 | 241.59 |
| literal: a word in any case | 217 | 14283.79 ± 0.1% | 2318.02 ± 3.0% | 25.80 ± 0.6% | 3840.36 ± 0.0% | 56.34 ± 1.3% | refused | differs | 14282.51 ± 0.1% | 6.16 | 1.00 | 3.72 | 253.54 |
| literal: an href attribute | 33 | 19030.42 ± 0.2% | 632.39 ± 0.7% | 33.07 ± 0.2% | 18023.80 ± 1.3% | 2419.80 ± 7.0% | 15.20 ± 0.2% | 110.65 ± 0.3% | 19045.07 ± 0.4% | 30.09 | 1.00 | 1.06 | 7.86 |
| literal: a word, second text | 123 | 22775.55 ± 0.3% | 6182.97 ± 3.7% | 34.21 ± 0.1% | 18924.34 ± 0.2% | 9605.06 ± 6.9% | 23.63 ± 0.2% | 108.50 ± 0.6% | 22753.91 ± 0.1% | 3.68 | 1.00 | 1.20 | 2.37 |
| class: two capitalized words | 1331 | 1267.97 ± 2.1% | 627.64 ± 0.3% | 32.42 ± 0.0% | 570.68 ± 0.6% | 51.65 ± 16.1% | 16.97 ± 0.3% | 97.37 ± 0.2% | 1268.80 ± 1.3% | 2.02 | 1.00 | 2.22 | 24.55 |
| class: a word that ends in ing | 3399 | 595.42 ± 0.2% | 593.79 ± 0.3% | 23.08 ± 0.2% | 533.57 ± 0.2% | 37.72 ± 9.5% | 9.34 ± 0.1% | 27.96 ± 0.5% | 596.39 ± 0.2% | 1.00 | 1.00 | 1.12 | 15.79 |
| class: a word in capitals | 2332 | 1787.38 ± 1.1% | 623.39 ± 0.3% | 33.68 ± 0.4% | 560.27 ± 0.5% | 55.16 ± 0.2% | 19.57 ± 0.1% | 120.15 ± 1.1% | 1799.02 ± 1.4% | 2.87 | 0.99 | 3.19 | 32.40 |
| class: a number | 8288 | 3521.86 ± 0.3% | 846.48 ± 0.4% | 33.79 ± 0.1% | 1943.78 ± 0.4% | 51.02 ± 18.1% | 0.64 ± 0.0% | 84.67 ± 0.3% | 3533.57 ± 1.1% | 4.16 | 1.00 | 1.81 | 69.02 |
| class: two capitalized words, second text | 5359 | 543.42 ± 0.7% | 545.82 ± 0.3% | 30.24 ± 0.2% | 475.56 ± 0.2% | 44.83 ± 19.9% | 19.45 ± 0.3% | 89.83 ± 0.5% | 546.72 ± 1.3% | 1.00 | 0.99 | 1.14 | 12.12 |
| other: a word between two words | 6104 | 794.13 ± 0.4% | 629.22 ± 0.7% | 30.20 ± 0.3% | 778.46 ± 0.6% | 142.74 ± 5.6% | 13.00 ± 0.2% | 99.14 ± 0.3% | 798.18 ± 0.6% | 1.26 | 0.99 | 1.02 | 5.56 |
| other: a number before a unit, second text | 1481 | 7813.10 ± 1.0% | 1382.95 ± 0.4% | 33.01 ± 0.1% | 7495.84 ± 0.2% | 52.45 ± 12.7% | 20.58 ± 0.1% | 93.23 ± 1.8% | 7773.78 ± 1.0% | 5.65 | 1.01 | 1.04 | 148.97 |
| other: a heading's start tag | 110 | 15615.93 ± 0.2% | 754.48 ± 0.2% | 34.15 ± 0.4% | 1771.09 ± 0.1% | 1683.17 ± 1.4% | 18.68 ± 0.4% | 123.97 ± 0.1% | 16166.33 ± 0.2% | 20.70 | 0.97 | 8.82 | 9.28 |
| other: a whole word | 217 | 18843.40 ± 0.1% | 622.61 ± 0.6% | 34.54 ± 0.3% | 16142.09 ± 0.4% | 65.37 ± 13.7% | 17.45 ± 0.3% | 77.18 ± 0.2% | 18842.37 ± 0.2% | 30.27 | 1.00 | 1.17 | 288.27 |
| other: a line's first word, second text | 3716 | 3171.00 ± 2.2% | 621.67 ± 1.3% | 38.54 ± 0.2% | 2278.53 ± 1.3% | 85.82 ± 7.1% | refused | refused | 3183.29 ± 2.7% | 5.10 | 1.00 | 1.39 | 36.95 |
| other: fourteen octets before an x | 87 | 28743.09 ± 0.4% | 329.69 ± 0.1% | 10.23 ± 0.2% | 4444.31 ± 0.1% | 13.31 ± 0.4% | differs | 25.64 ± 1.5% | 28741.15 ± 0.2% | 87.18 | 1.00 | 6.47 | 2159.54 |
| other: a Greek word | 21815 | 542.93 ± 0.1% | 415.11 ± 0.1% | 47.39 ± 0.1% | 301.23 ± 0.2% | 54.13 ± 1.1% | differs | refused | 545.69 ± 0.6% | 1.31 | 0.99 | 1.80 | 10.03 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.64 ± 0.2% | 33.61 ± 0.1% | 1.31 ± 0.2% | 19.19 ± 2.3% | 3.44 ± 0.0% | differs | 5.71 ± 1.0% | 33.58 ± 1.2% | 1.00 | 1.00 | 1.75 | 9.78 |
| a UUID | 32895 | 28.00 ± 0.5% | 28.33 ± 0.1% | 1.07 ± 0.3% | 14.71 ± 0.1% | 3.50 ± 0.1% | 0.83 ± 0.1% | 4.62 ± 0.6% | 28.31 ± 0.4% | 0.99 | 0.99 | 1.90 | 8.00 |
| an IPv4 address | 33176 | 44.74 ± 0.3% | 44.75 ± 0.3% | 2.95 ± 0.4% | 28.65 ± 0.1% | 8.38 ± 0.1% | differs | 5.89 ± 0.2% | 44.69 ± 0.7% | 1.00 | 1.00 | 1.56 | 5.34 |
| a date and time | 32954 | 39.13 ± 0.6% | 39.27 ± 0.5% | 2.18 ± 0.1% | 21.00 ± 0.2% | 9.31 ± 2.4% | 1.44 ± 0.0% | 9.65 ± 0.7% | 39.15 ± 0.8% | 1.00 | 1.00 | 1.86 | 4.20 |
| a field path | 32606 | 37.48 ± 0.2% | 37.64 ± 0.3% | 1.50 ± 0.1% | 22.70 ± 0.2% | 4.32 ± 0.1% | differs | 3.92 ± 1.3% | 37.53 ± 0.5% | 1.00 | 1.00 | 1.65 | 8.68 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.32 ± 0.3% | 14.34 ± 0.2% | 14.29 ± 0.1% | 13.09 ± 0.1% | 6.61 ± 1.6% | 1.09 ± 0.4% | none | 14.32 ± 0.2% | 1.00 | 1.00 | 1.09 | 2.17 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 253.00 ± 0.3% | 253.36 ± 0.4% | 294.13 ± 0.4% | 112.94 ± 4.8% | 287.83 ± 1.0% | 583.16 ± 0.6% | 4540.79 ± 1.8% | 252.67 ± 1.4% | 1.00 | 1.00 | 2.24 | 0.88 |
| a UUID | 62 | 174.15 ± 0.3% | 174.05 ± 0.3% | 192.87 ± 0.1% | 56.74 ± 0.6% | 136.26 ± 1.7% | 214.94 ± 1.6% | 5904.37 ± 0.3% | 174.17 ± 0.3% | 1.00 | 1.00 | 3.07 | 1.28 |
| an IPv4 address | 29 | 500.24 ± 0.4% | 501.25 ± 0.5% | 697.37 ± 0.2% | 97.00 ± 0.3% | 181.90 ± 0.6% | 374.90 ± 0.1% | 10067.21 ± 0.9% | 501.23 ± 0.3% | 1.00 | 1.00 | 5.16 | 2.75 |
| a date and time | 56 | 328.40 ± 0.4% | 327.28 ± 0.5% | 401.73 ± 0.1% | 92.72 ± 0.9% | 190.67 ± 0.7% | 389.28 ± 0.7% | 7022.89 ± 1.2% | 327.90 ± 0.3% | 1.00 | 1.00 | 3.54 | 1.72 |
| a field path | 39 | 251.20 ± 0.3% | 251.46 ± 0.5% | 291.67 ± 0.2% | 102.52 ± 0.6% | 269.76 ± 1.6% | 600.89 ± 2.0% | 5899.14 ± 3.9% | 251.29 ± 0.4% | 1.00 | 1.00 | 2.45 | 0.93 |
| literal: a word | 7 | 665.42 ± 1.7% | 712.94 ± 0.6% | 1169.91 ± 0.7% | 620.85 ± 0.3% | 853.96 ± 1.5% | 1199.78 ± 0.6% | 33855.33 ± 0.1% | 664.47 ± 1.4% | 0.93 | 1.00 | 1.07 | 0.78 |
| literal: a word that is not there | 8 | 631.43 ± 0.4% | 681.90 ± 0.6% | 1092.63 ± 0.1% | 563.02 ± 0.2% | 811.04 ± 0.5% | 1113.29 ± 0.3% | 33424.15 ± 0.1% | 634.43 ± 1.3% | 0.93 | 1.00 | 1.12 | 0.78 |
| literal: one of four words | 26 | 272.40 ± 0.1% | 415.37 ± 0.9% | 539.94 ± 0.1% | 55.06 ± 0.2% | 321.54 ± 10.6% | 427.67 ± 0.8% | 22469.57 ± 2.2% | 272.45 ± 0.3% | 0.66 | 1.00 | 4.95 | 0.85 |
| literal: a word in any case | 11 | 506.74 ± 1.1% | 541.48 ± 0.4% | 776.80 ± 0.5% | 17.97 ± 0.3% | 888.24 ± 1.0% | refused | 29515.05 ± 0.1% | 506.38 ± 0.9% | 0.94 | 1.00 | 28.19 | 0.57 |
| literal: an href attribute | 12 | 357.03 ± 0.6% | 367.04 ± 0.4% | 466.85 ± 0.4% | 43.68 ± 1.5% | 653.84 ± 0.4% | 960.90 ± 0.4% | 26686.41 ± 0.2% | 357.21 ± 0.4% | 0.97 | 1.00 | 8.17 | 0.55 |
| literal: a word, second text | 10 | 576.12 ± 1.4% | 625.67 ± 1.6% | 961.73 ± 0.3% | 534.92 ± 0.3% | 718.82 ± 0.7% | 985.89 ± 0.3% | 32724.87 ± 0.1% | 575.90 ± 0.6% | 0.92 | 1.00 | 1.08 | 0.80 |
| class: two capitalized words | 23 | 521.68 ± 0.3% | 556.17 ± 1.0% | 798.01 ± 0.2% | 126.71 ± 0.8% | 678.97 ± 1.7% | 923.45 ± 0.3% | 7839.45 ± 0.8% | 521.91 ± 0.2% | 0.94 | 1.00 | 4.12 | 0.77 |
| class: a word that ends in ing | 9 | 629.04 ± 0.4% | 699.30 ± 0.9% | 1175.29 ± 0.3% | 168.14 ± 0.8% | 992.60 ± 0.7% | 1402.99 ± 0.6% | 20173.58 ± 2.3% | 629.77 ± 0.5% | 0.90 | 1.00 | 3.74 | 0.63 |
| class: a word in capitals | 16 | 595.84 ± 0.2% | 636.73 ± 0.5% | 1035.45 ± 0.1% | 177.12 ± 2.1% | 992.21 ± 0.3% | 1282.38 ± 0.7% | 10496.01 ± 2.6% | 596.68 ± 0.1% | 0.94 | 1.00 | 3.36 | 0.60 |
| class: a number | 6 | 744.69 ± 0.5% | 803.97 ± 0.1% | 1535.54 ± 0.2% | 47.87 ± 0.4% | 1838.01 ± 1.3% | 2317.06 ± 2.0% | 29821.50 ± 0.4% | 745.97 ± 0.2% | 0.93 | 1.00 | 15.56 | 0.41 |
| class: two capitalized words, second text | 23 | 521.46 ± 0.2% | 556.19 ± 1.0% | 797.82 ± 0.3% | 128.36 ± 2.0% | 678.60 ± 0.7% | 927.07 ± 0.9% | 7847.84 ± 3.6% | 522.15 ± 0.1% | 0.94 | 1.00 | 4.06 | 0.77 |
| other: a word between two words | 13 | 577.55 ± 0.6% | 595.14 ± 0.5% | 886.15 ± 0.2% | 166.69 ± 1.1% | 667.11 ± 2.1% | 996.41 ± 0.4% | 18567.95 ± 2.0% | 578.77 ± 0.7% | 0.97 | 1.00 | 3.46 | 0.87 |
| other: a number before a unit, second text | 15 | 454.23 ± 0.2% | 493.04 ± 1.7% | 696.91 ± 0.2% | 45.36 ± 0.4% | 843.35 ± 1.2% | 1117.87 ± 0.3% | 20479.06 ± 3.8% | 454.37 ± 0.1% | 0.92 | 1.00 | 10.01 | 0.54 |
| other: a heading's start tag | 13 | 378.28 ± 0.4% | 386.83 ± 0.3% | 494.94 ± 0.2% | 42.14 ± 3.2% | 818.72 ± 0.3% | 1108.49 ± 0.9% | 23586.57 ± 1.3% | 379.39 ± 0.4% | 0.98 | 1.00 | 8.98 | 0.46 |
| other: a whole word | 11 | 598.65 ± 1.3% | 635.19 ± 1.4% | 971.34 ± 0.1% | 151.66 ± 1.2% | 751.92 ± 1.5% | 1019.55 ± 3.7% | 33328.98 ± 1.1% | 598.85 ± 0.7% | 0.94 | 1.00 | 3.95 | 0.80 |
| other: a line's first word, second text | 17 | 599.86 ± 0.5% | 633.17 ± 0.7% | 1001.63 ± 0.2% | 165.41 ± 0.4% | 925.15 ± 1.1% | refused | refused | 601.20 ± 0.2% | 0.95 | 1.00 | 3.63 | 0.65 |
| other: fourteen octets before an x | 16 | 128.49 ± 0.1% | 173.35 ± 0.2% | 197.85 ± 0.2% | 16.06 ± 0.6% | 595.50 ± 0.9% | 504.75 ± 0.9% | 16728.02 ± 2.9% | 128.68 ± 0.2% | 0.74 | 1.00 | 8.00 | 0.22 |
| other: a Greek word | 8 | 526.05 ± 0.2% | 694.84 ± 1.1% | 1199.22 ± 2.4% | 53.51 ± 0.5% | 1831.23 ± 1.3% | 2173.70 ± 0.4% | refused | 526.35 ± 0.7% | 0.76 | 1.00 | 9.83 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22303.69 ± 0.3% | not timed | not timed | 17742.65 ± 0.1% | 3041.39 ± 16.2% | not timed | not timed | 22323.10 ± 0.1% | | 1.00 | 1.26 | 7.33 |
| 01-literal/sherlock-casei-en | 522 | 14033.20 ± 0.4% | not timed | not timed | 3615.40 ± 0.1% | 41.96 ± 0.1% | not timed | not timed | 14035.97 ± 0.3% | | 1.00 | 3.88 | 334.45 |
| 01-literal/sherlock-ru | 724 | 22381.84 ± 0.2% | not timed | not timed | 17978.50 ± 0.1% | 1902.52 ± 7.0% | not timed | not timed | 22400.20 ± 0.2% | | 1.00 | 1.24 | 11.76 |
| 01-literal/sherlock-casei-ru | 746 | 6167.86 ± 0.3% | not timed | not timed | 3396.06 ± 0.7% | 42.58 ± 0.1% | not timed | not timed | 6186.00 ± 0.1% | | 1.00 | 1.82 | 144.86 |
| 01-literal/sherlock-zh | 30 | 22961.34 ± 0.2% | not timed | not timed | 19820.98 ± 0.1% | 2361.33 ± 4.5% | not timed | not timed | 22967.44 ± 0.2% | | 1.00 | 1.16 | 9.72 |
| 02-literal-alternate/sherlock-en | 714 | 6896.32 ± 1.2% | not timed | not timed | 3801.62 ± 0.1% | 22.78 ± 0.8% | not timed | not timed | 6902.06 ± 0.4% | | 1.00 | 1.81 | 302.71 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2542.15 ± 17.1% | not timed | not timed | 796.32 ± 0.2% | 14.31 ± 0.5% | not timed | not timed | 2559.73 ± 7.0% | | 0.99 | 3.19 | 177.69 |
| 02-literal-alternate/sherlock-ru | 899 | 5777.71 ± 0.9% | not timed | not timed | 3154.14 ± 0.9% | 29.81 ± 0.1% | not timed | not timed | 5853.35 ± 0.4% | | 0.99 | 1.83 | 193.84 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2206.47 ± 4.2% | not timed | not timed | 1266.40 ± 0.5% | 11.95 ± 2.9% | not timed | not timed | 2205.00 ± 5.4% | | 1.00 | 1.74 | 184.61 |
| 02-literal-alternate/sherlock-zh | 207 | 7622.99 ± 0.2% | not timed | not timed | 3966.45 ± 0.0% | 42.29 ± 0.1% | not timed | not timed | 7627.71 ± 0.1% | | 1.00 | 1.92 | 180.25 |
| 03-date/ascii | 111817 | 141.02 ± 2.0% | not timed | not timed | 106.69 ± 0.3% | 0.30 ± 3.2% | not timed | not timed | 141.06 ± 1.5% | | 1.00 | 1.32 | 474.74 |
| 04-ruff-noqa/real | 84 | 544.22 ± 0.2% | not timed | not timed | 502.26 ± 0.5% | 24.03 ± 0.7% | not timed | not timed | 544.07 ± 0.1% | | 1.00 | 1.08 | 22.65 |
| 04-ruff-noqa/tweaked | 44 | 1029.45 ± 1.0% | not timed | not timed | 511.90 ± 0.6% | 410.76 ± 11.8% | not timed | not timed | 1031.72 ± 0.9% | | 1.00 | 2.01 | 2.51 |
| 05-lexer-veryl/single | 124800 | 6.59 ± 5.2% | not timed | not timed | 6.44 ± 0.2% | 0.30 ± 6.5% | not timed | not timed | 6.78 ± 0.7% | | 0.97 | 1.02 | 21.66 |
| 06-cloud-flare-redos/original | 107 | 469.65 ± 0.1% | not timed | not timed | 234.58 ± 0.1% | 29.14 ± 0.4% | not timed | not timed | 469.33 ± 0.3% | | 1.00 | 2.00 | 16.12 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.36 ± 0.1% | not timed | not timed | 238.85 ± 0.1% | 31.30 ± 0.3% | not timed | not timed | 467.50 ± 0.1% | | 1.01 | 1.97 | 15.06 |
| 06-cloud-flare-redos/simplified-long | 10000 | 571.63 ± 0.2% | not timed | not timed | 266.47 ± 0.4% | 32.95 ± 0.1% | not timed | not timed | 571.29 ± 0.2% | | 1.00 | 2.15 | 17.35 |
| 07-unicode-character-data/parse-line | 558784 | 299.57 ± 1.2% | not timed | not timed | 201.71 ± 0.1% | 56.55 ± 6.8% | not timed | not timed | 299.16 ± 1.1% | | 1.00 | 1.49 | 5.30 |
| 08-words/all-english | 56691 | 141.48 ± 0.9% | not timed | not timed | 86.68 ± 0.3% | 16.37 ± 2.6% | not timed | not timed | 141.03 ± 1.0% | | 1.00 | 1.63 | 8.64 |
| 08-words/long-english | 839 | 637.46 ± 0.3% | not timed | not timed | 577.00 ± 0.4% | 42.26 ± 0.1% | not timed | not timed | 639.92 ± 0.3% | | 1.00 | 1.10 | 15.08 |
| 09-aws-keys/full | 0 | 1080.28 ± 0.4% | not timed | not timed | 551.64 ± 0.6% | 77.94 ± 1.8% | not timed | not timed | 1081.84 ± 0.7% | | 1.00 | 1.96 | 13.86 |
| 09-aws-keys/quick | 0 | 1239.90 ± 0.6% | not timed | not timed | 1083.38 ± 0.7% | 524.12 ± 14.3% | not timed | not timed | 1241.94 ± 0.8% | | 1.00 | 1.14 | 2.37 |
| 10-bounded-repeat/letters-en | 1833 | 693.30 ± 2.3% | not timed | not timed | 583.77 ± 1.7% | 27.01 ± 0.4% | not timed | not timed | 695.03 ± 0.8% | | 1.00 | 1.19 | 25.66 |
| 10-bounded-repeat/letters-ru | 3475 | 562.32 ± 3.6% | not timed | not timed | 520.54 ± 8.5% | 28.91 ± 32.1% | not timed | not timed | 558.89 ± 2.8% | | 1.01 | 1.08 | 19.45 |
| 10-bounded-repeat/context | 53 | 137.26 ± 2.5% | not timed | not timed | 80.37 ± 0.7% | 26.49 ± 0.3% | not timed | not timed | 137.05 ± 2.9% | | 1.00 | 1.71 | 5.18 |
| 10-bounded-repeat/capitals | 11 | 645.96 ± 7.1% | not timed | not timed | 593.19 ± 0.4% | 46.47 ± 0.1% | not timed | not timed | 649.96 ± 6.0% | | 0.99 | 1.09 | 13.90 |
| 11-unstructured-to-json/extract | 600 | 114.18 ± 0.4% | not timed | not timed | 86.57 ± 0.3% | 59.20 ± 0.9% | not timed | not timed | 114.21 ± 0.6% | | 1.00 | 1.32 | 1.93 |
| 12-dictionary/single | 1 | 582.15 ± 1.7% | not timed | not timed | 546.04 ± 0.0% | 0.60 ± 0.2% | not timed | not timed | 581.50 ± 0.9% | | 1.00 | 1.07 | 977.05 |
| 14-quadratic/1x | 100 | 33.38 ± 0.3% | not timed | not timed | 12.37 ± 0.3% | 1.19 ± 2.0% | not timed | not timed | 33.12 ± 0.2% | | 1.01 | 2.70 | 28.13 |
| 14-quadratic/2x | 200 | 30.71 ± 0.3% | not timed | not timed | 6.16 ± 0.0% | 0.64 ± 0.2% | not timed | not timed | 30.50 ± 0.3% | | 1.01 | 4.99 | 47.69 |
| 14-quadratic/10x | 1000 | 17.80 ± 0.2% | not timed | not timed | 1.21 ± 0.2% | 0.14 ± 2.0% | not timed | not timed | 17.75 ± 1.2% | | 1.00 | 14.70 | 130.23 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.37 ± 0.3% | not timed | not timed | 0.39 ± 0.5% | 0.74 ± 4.3% | not timed | not timed | 1.37 ± 0.1% | | 1.00 | 3.47 | 1.85 |
| 04-ruff-noqa/compile-real | 1 | 115.55 ± 1.3% | not timed | not timed | 16.19 ± 0.4% | 191.60 ± 1.1% | not timed | not timed | 115.77 ± 1.0% | | 1.00 | 7.14 | 0.60 |
| 05-lexer-veryl/compile-single | 1 | 17.05 ± 1.5% | not timed | not timed | 3.11 ± 0.6% | 8.96 ± 2.9% | not timed | not timed | 17.08 ± 0.5% | | 1.00 | 5.49 | 1.90 |
| 07-unicode-character-data/compile | 1 | 135.89 ± 1.4% | not timed | not timed | 32.30 ± 0.5% | 49.69 ± 1.2% | not timed | not timed | 136.18 ± 0.2% | | 1.00 | 4.21 | 2.73 |
| 09-aws-keys/compile-full | 1 | 66.52 ± 0.3% | not timed | not timed | 9.62 ± 0.8% | 32.05 ± 1.7% | not timed | not timed | 66.52 ± 1.7% | | 1.00 | 6.91 | 2.08 |
| 09-aws-keys/compile-quick | 1 | 217.95 ± 1.0% | not timed | not timed | 57.47 ± 0.3% | 182.16 ± 2.2% | not timed | not timed | 219.05 ± 1.3% | | 0.99 | 3.79 | 1.20 |
| 10-bounded-repeat/compile-context | 1 | 82.06 ± 0.4% | not timed | not timed | 12.59 ± 0.5% | 21.40 ± 1.0% | not timed | not timed | 82.20 ± 0.2% | | 1.00 | 6.52 | 3.83 |
| 10-bounded-repeat/compile-capitals | 1 | 99.10 ± 0.5% | not timed | not timed | 9.20 ± 0.5% | 31.52 ± 2.2% | not timed | not timed | 99.86 ± 0.8% | | 0.99 | 10.77 | 3.14 |
| 11-unstructured-to-json/compile | 1 | 205.03 ± 0.4% | not timed | not timed | 51.21 ± 0.4% | 94.28 ± 1.7% | not timed | not timed | 205.52 ± 0.5% | | 1.00 | 4.00 | 2.17 |
| 12-dictionary/compile-single | 1 | 0.39 ± 2.0% | not timed | not timed | 0.08 ± 11.9% | 0.12 ± 3.6% | not timed | not timed | 0.39 ± 1.5% | | 1.00 | 5.08 | 3.36 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.83 ± 1.1% | not timed | not timed | 8.35 ± 0.2% | 0.78 ± 12.9% | not timed | not timed | 10.25 ± 0.4% | | 0.96 | 1.18 | 12.61 |
| dictionary/search/english-10 | 690 | 466.75 ± 6.5% | not timed | not timed | 246.04 ± 3.4% | 0.01 ± 0.2% | not timed | not timed | 479.33 ± 6.8% | | 0.97 | 1.90 | 41943.78 |
| dictionary/search/english-15 | 15 | 581.20 ± 1.2% | not timed | not timed | 541.16 ± 0.1% | 0.56 ± 0.3% | not timed | not timed | 582.21 ± 1.1% | | 1.00 | 1.07 | 1042.03 |
| folly/awyer-inn-busted | 1 | 32983.65 ± 0.4% | not timed | not timed | 148.91 ± 0.1% | 56.29 ± 4.5% | not timed | not timed | 32997.22 ± 0.1% | | 1.00 | 221.50 | 585.98 |
| folly/literal-never-match-rare | 0 | 24506.94 ± 1.6% | not timed | not timed | 20329.33 ± 0.3% | 38505.54 ± 0.8% | not timed | not timed | 24505.10 ± 3.0% | | 1.00 | 1.21 | 0.64 |
| folly/literal-never-match-frequent | 0 | 14816.03 ± 12.5% | not timed | not timed | 20265.22 ± 2.2% | 2024.77 ± 2.0% | not timed | not timed | 14984.30 ± 10.5% | | 0.99 | 0.73 | 7.32 |
| folly/literal-never-match-tricksy | 1 | 11219.67 ± 0.2% | not timed | not timed | 5795.83 ± 4.3% | 2508.11 ± 21.0% | not timed | not timed | 11222.02 ± 0.1% | | 1.00 | 1.94 | 4.47 |
| grep/every-line | 239963 | 1486.27 ± 2.4% | not timed | not timed | 1057.85 ± 0.2% | 422.98 ± 14.5% | not timed | not timed | 1488.19 ± 2.0% | | 1.00 | 1.40 | 3.51 |
| grep/long-words-ascii | 5073 | 583.11 ± 0.6% | not timed | not timed | 494.57 ± 1.7% | 59.53 ± 7.1% | not timed | not timed | 583.82 ± 8.6% | | 1.00 | 1.18 | 9.79 |
| imported/leipzig/twain | 811 | 22494.71 ± 384.2% | not timed | not timed | 19688.96 ± 31.2% | 12424.60 ± 3.6% | not timed | not timed | 22583.56 ± 4.1% | | 1.00 | 1.14 | 1.81 |
| imported/leipzig/twain-insensitive | 965 | 9548.27 ± 3.9% | not timed | not timed | 3961.84 ± 1.2% | 51.66 ± 0.7% | not timed | not timed | 9829.36 ± 4.2% | | 0.97 | 2.41 | 184.81 |
| imported/leipzig/shing | 1540 | 16677.62 ± 4.0% | not timed | not timed | 14349.39 ± 1.0% | 44.39 ± 4.7% | not timed | not timed | 17066.87 ± 7.9% | | 0.98 | 1.16 | 375.73 |
| imported/leipzig/huck-saw | 262 | 7778.68 ± 3.9% | not timed | not timed | 5245.96 ± 1.1% | 41.12 ± 7.0% | not timed | not timed | 7977.75 ± 3.7% | | 0.98 | 1.48 | 189.15 |
| imported/leipzig/word-ending-nn | 262 | 614.37 ± 0.6% | not timed | not timed | 590.23 ± 1.0% | 33.55 ± 0.1% | not timed | not timed | 616.03 ± 0.6% | | 1.00 | 1.04 | 18.31 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11527.13 ± 1.4% | not timed | not timed | 4697.83 ± 0.4% | 14.24 ± 0.1% | not timed | not timed | 11644.04 ± 1.4% | | 0.99 | 2.45 | 809.74 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7408.39 ± 3.9% | not timed | not timed | 5181.52 ± 2.1% | 22.76 ± 0.1% | not timed | not timed | 7648.14 ± 3.7% | | 0.97 | 1.43 | 325.46 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4007.31 ± 64.9% | not timed | not timed | 505.03 ± 0.8% | 14.21 ± 0.1% | not timed | not timed | 3984.63 ± 57.5% | | 1.01 | 7.93 | 282.00 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7044.19 ± 4.7% | not timed | not timed | 587.03 ± 0.5% | 14.71 ± 0.8% | not timed | not timed | 7086.52 ± 3.4% | | 0.99 | 12.00 | 478.84 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6920.54 ± 3.3% | not timed | not timed | 590.97 ± 1.5% | 12.37 ± 0.4% | not timed | not timed | 6944.65 ± 4.0% | | 1.00 | 11.71 | 559.68 |
| imported/leipzig/tom-river | 2 | 6349.79 ± 3.6% | not timed | not timed | 4946.86 ± 1.4% | 41.34 ± 1.3% | not timed | not timed | 6446.21 ± 3.3% | | 0.99 | 1.28 | 153.61 |
| imported/leipzig/ing | 78424 | 604.58 ± 1.0% | not timed | not timed | 546.45 ± 0.4% | 35.79 ± 4.5% | not timed | not timed | 605.15 ± 0.5% | | 1.00 | 1.11 | 16.89 |
| imported/leipzig/ing-whitespace | 55248 | 1944.81 ± 1.9% | not timed | not timed | 2256.78 ± 0.3% | 27.10 ± 4.2% | not timed | not timed | 1951.14 ± 1.0% | | 1.00 | 0.86 | 71.77 |
| imported/leipzig/awyer-inn | 209 | 6073.47 ± 1.2% | not timed | not timed | 4002.37 ± 0.6% | 30.00 ± 0.0% | not timed | not timed | 6137.21 ± 2.3% | | 0.99 | 1.52 | 202.43 |
| imported/leipzig/quotes-bounded | 8886 | 2452.64 ± 1.4% | not timed | not timed | 3071.36 ± 0.2% | 48.88 ± 0.4% | not timed | not timed | 2481.49 ± 1.1% | | 0.99 | 0.80 | 50.17 |
| imported/leipzig/non-ascii-alternate | 2 | 12041.29 ± 2.0% | not timed | not timed | 5302.68 ± 0.9% | 64.68 ± 0.2% | not timed | not timed | 12294.60 ± 2.6% | | 0.98 | 2.27 | 186.18 |
| imported/leipzig/math-symbols | 69 | 2774.07 ± 1.2% | not timed | not timed | 593.00 ± 0.7% | 45.52 ± 0.2% | not timed | not timed | 2788.08 ± 1.1% | | 0.99 | 4.68 | 60.94 |
| imported/leipzig/bounded-strings-ending-z | 0 | 593.61 ± 0.2% | not timed | not timed | 593.07 ± 0.3% | 30.84 ± 0.1% | not timed | not timed | 598.97 ± 0.7% | | 0.99 | 1.00 | 19.25 |
| imported/lh3lh3-reb/uri | 17549 | 1180.36 ± 0.6% | not timed | not timed | 1204.06 ± 0.5% | 35.89 ± 2.1% | not timed | not timed | 1178.55 ± 0.2% | | 1.00 | 0.98 | 32.89 |
| imported/lh3lh3-reb/email | 15057 | 1557.58 ± 1.0% | not timed | not timed | 1252.72 ± 0.2% | 38.64 ± 2.4% | not timed | not timed | 1553.37 ± 0.8% | | 1.00 | 1.24 | 40.31 |
| imported/lh3lh3-reb/date | 668 | 1296.43 ± 1.0% | not timed | not timed | 1107.25 ± 0.3% | 59.74 ± 12.0% | not timed | not timed | 1290.66 ± 7.0% | | 1.00 | 1.17 | 21.70 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 767.25 ± 0.3% | not timed | not timed | 441.12 ± 0.1% | 19.81 ± 1.3% | not timed | not timed | 766.17 ± 0.3% | | 1.00 | 1.74 | 38.73 |
| imported/mariomka/email | 92 | 31975.43 ± 2.7% | not timed | not timed | 33455.36 ± 0.5% | 42.40 ± 0.2% | not timed | not timed | 32517.24 ± 1.7% | | 0.98 | 0.96 | 754.20 |
| imported/mariomka/uri | 5301 | 6176.74 ± 1.4% | not timed | not timed | 6412.02 ± 0.2% | 42.42 ± 0.1% | not timed | not timed | 6208.09 ± 2.3% | | 0.99 | 0.96 | 145.59 |
| imported/mariomka/ip | 5 | 2926.48 ± 3.3% | not timed | not timed | 2993.89 ± 0.3% | 27.70 ± 0.3% | not timed | not timed | 2921.13 ± 5.0% | | 1.00 | 0.98 | 105.66 |
| imported/rsc/no-exponential | 0 | 817.96 ± 0.1% | not timed | not timed | 364.40 ± 0.1% | 29.63 ± 0.5% | not timed | not timed | 822.81 ± 0.1% | | 0.99 | 2.24 | 27.60 |
| imported/rsc/literal | 1 | 3021.98 ± 1.8% | not timed | not timed | 1721.57 ± 0.1% | 263.27 ± 27.8% | not timed | not timed | 3004.05 ± 7.0% | | 1.01 | 1.76 | 11.48 |
| imported/rsc/not-literal | 2 | 1190.75 ± 1.6% | not timed | not timed | 953.55 ± 0.2% | 59.34 ± 8.8% | not timed | not timed | 1186.16 ± 0.1% | | 1.00 | 1.25 | 20.07 |
| imported/rsc/match-class | 1 | 2327.16 ± 1.1% | not timed | not timed | 2137.38 ± 0.1% | 76.17 ± 7.1% | not timed | not timed | 2309.94 ± 0.1% | | 1.01 | 1.09 | 30.55 |
| imported/rsc/match-class-in-range | 1 | 2303.66 ± 1.2% | not timed | not timed | 2698.82 ± 0.1% | 78.03 ± 7.8% | not timed | not timed | 2300.83 ± 0.1% | | 1.00 | 0.85 | 29.52 |
| imported/rsc/match-class-unicode | 1 | 590.27 ± 1.3% | not timed | not timed | 510.07 ± 0.3% | 86.76 ± 7.1% | not timed | not timed | 588.92 ± 0.2% | | 1.00 | 1.16 | 6.80 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1826.23 ± 0.2% | not timed | not timed | 1008.33 ± 0.1% | 311.57 ± 0.3% | not timed | not timed | 1833.87 ± 0.6% | | 1.00 | 1.81 | 5.86 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27291.53 ± 0.4% | not timed | not timed | 15020.67 ± 0.0% | 4667.43 ± 0.3% | not timed | not timed | 27624.06 ± 0.3% | | 0.99 | 1.82 | 5.85 |
| imported/rsc/anchored-literal-short-match | 4 | 935.65 ± 9.6% | not timed | not timed | 502.33 ± 0.1% | 106.35 ± 4.4% | not timed | not timed | 925.92 ± 7.8% | | 1.01 | 1.86 | 8.80 |
| imported/rsc/anchored-literal-long-match | 4 | 13774.04 ± 7.1% | not timed | not timed | 7564.48 ± 0.2% | 1593.65 ± 2.1% | not timed | not timed | 13993.13 ± 1.2% | | 0.98 | 1.82 | 8.64 |
| imported/rsc/one-pass-short | 17 | 516.57 ± 1.6% | not timed | not timed | 232.52 ± 0.0% | 40.72 ± 15.7% | not timed | not timed | 513.70 ± 6.7% | | 1.01 | 2.22 | 12.68 |
| imported/rsc/one-pass-short-not | 17 | 309.92 ± 6.2% | not timed | not timed | 252.97 ± 0.1% | 40.07 ± 15.4% | not timed | not timed | 309.73 ± 1.4% | | 1.00 | 1.23 | 7.74 |
| imported/rsc/one-pass-long-prefix | 26 | 467.85 ± 5.6% | not timed | not timed | 290.19 ± 0.3% | 126.18 ± 9.5% | not timed | not timed | 481.14 ± 1.2% | | 0.97 | 1.61 | 3.71 |
| imported/rsc/one-pass-long-prefix-not | 26 | 468.19 ± 2.5% | not timed | not timed | 289.13 ± 0.1% | 88.14 ± 12.2% | not timed | not timed | 480.50 ± 2.1% | | 0.97 | 1.62 | 5.31 |
| imported/rsc/long-needle1 | 31 | 24569.53 ± 0.1% | not timed | not timed | 20292.06 ± 0.1% | 5.10 ± 0.6% | not timed | not timed | 24565.42 ± 0.1% | | 1.00 | 1.21 | 4813.99 |
| imported/rsc/long-needle2 | 31 | 24569.49 ± 0.1% | not timed | not timed | 297.89 ± 0.2% | 5.12 ± 0.3% | not timed | not timed | 24578.02 ± 0.0% | | 1.00 | 82.48 | 4801.09 |
| imported/rsc/easy0-32 | 26 | 1786.58 ± 1.4% | not timed | not timed | 1773.54 ± 0.2% | 178.94 ± 13.0% | not timed | not timed | 1783.95 ± 0.2% | | 1.00 | 1.01 | 9.98 |
| imported/rsc/easy0-1k | 26 | 15879.08 ± 1.7% | not timed | not timed | 13509.41 ± 0.1% | 2774.19 ± 17.3% | not timed | not timed | 15885.59 ± 1.6% | | 1.00 | 1.18 | 5.72 |
| imported/rsc/easy0-32k | 26 | 24333.90 ± 0.0% | not timed | not timed | 20096.08 ± 0.0% | 21714.29 ± 21.5% | not timed | not timed | 24327.46 ± 1.3% | | 1.00 | 1.21 | 1.12 |
| imported/rsc/easy0-1mb | 26 | 24617.21 ± 1.3% | not timed | not timed | 20366.10 ± 0.2% | 39225.05 ± 8.7% | not timed | not timed | 24629.34 ± 0.1% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 886.74 ± 1.9% | not timed | not timed | 681.61 ± 0.2% | 179.08 ± 6.9% | not timed | not timed | 889.18 ± 1.9% | | 1.00 | 1.30 | 4.95 |
| imported/rsc/easy1-1k | 19 | 18355.81 ± 3.9% | not timed | not timed | 14167.24 ± 0.2% | 2981.49 ± 9.7% | not timed | not timed | 18503.16 ± 1.7% | | 0.99 | 1.30 | 6.16 |
| imported/rsc/easy1-32k | 19 | 573872.28 ± 1.8% | not timed | not timed | 441996.19 ± 0.0% | 23451.21 ± 25.7% | not timed | not timed | 571202.75 ± 0.1% | | 1.00 | 1.30 | 24.47 |
| imported/rsc/easy1-1mb | 19 | 18709252.92 ± 1.9% | not timed | not timed | 14203914.29 ± 0.3% | 39591.35 ± 0.1% | not timed | not timed | 18640716.36 ± 0.1% | | 1.00 | 1.32 | 472.56 |
| imported/rsc/medium-32 | 27 | 814.02 ± 2.5% | not timed | not timed | 671.58 ± 0.3% | 91.76 ± 8.1% | not timed | not timed | 810.25 ± 5.9% | | 1.00 | 1.21 | 8.87 |
| imported/rsc/medium-1k | 27 | 14862.77 ± 0.7% | not timed | not timed | 11917.17 ± 0.1% | 91.93 ± 0.1% | not timed | not timed | 14731.10 ± 0.4% | | 1.01 | 1.25 | 161.67 |
| imported/rsc/medium-32k | 27 | 461997.81 ± 0.5% | not timed | not timed | 371105.67 ± 0.1% | 64.53 ± 0.2% | not timed | not timed | 458639.92 ± 0.3% | | 1.01 | 1.24 | 7159.87 |
| imported/rsc/medium-1mb | 27 | 14559640.81 ± 2.1% | not timed | not timed | 11811208.19 ± 0.1% | 64.63 ± 0.0% | not timed | not timed | 14452372.01 ± 0.1% | | 1.01 | 1.23 | 225271.02 |
| imported/rsc/hard-32 | 58 | 440.93 ± 1.7% | not timed | not timed | 405.27 ± 0.2% | 63.30 ± 7.9% | not timed | not timed | 440.81 ± 1.6% | | 1.00 | 1.09 | 6.97 |
| imported/rsc/hard-1k | 27 | 13972.34 ± 0.1% | not timed | not timed | 12078.83 ± 0.1% | 52.47 ± 0.3% | not timed | not timed | 14024.75 ± 0.2% | | 1.00 | 1.16 | 266.29 |
| imported/rsc/hard-32k | 27 | 437761.57 ± 0.3% | not timed | not timed | 376585.87 ± 0.2% | 39.19 ± 0.2% | not timed | not timed | 440727.57 ± 0.0% | | 0.99 | 1.16 | 11170.38 |
| imported/rsc/hard-1mb | 51 | 8657489.72 ± 0.1% | not timed | not timed | 8038583.39 ± 0.0% | 39.27 ± 0.0% | not timed | not timed | 8609253.43 ± 0.1% | | 1.01 | 1.08 | 220433.59 |
| imported/rsc/reallyhard0-32 | 58 | 294.77 ± 0.6% | not timed | not timed | 254.63 ± 0.2% | 63.57 ± 11.2% | not timed | not timed | 295.37 ± 0.4% | | 1.00 | 1.16 | 4.64 |
| imported/rsc/reallyhard0-1k | 27 | 614.02 ± 0.2% | not timed | not timed | 570.98 ± 0.1% | 52.42 ± 0.2% | not timed | not timed | 607.74 ± 0.4% | | 1.01 | 1.08 | 11.71 |
| imported/rsc/reallyhard0-32k | 27 | 621.09 ± 0.4% | not timed | not timed | 594.93 ± 0.0% | 39.17 ± 0.1% | not timed | not timed | 620.36 ± 0.6% | | 1.00 | 1.04 | 15.86 |
| imported/rsc/reallyhard0-1mb | 51 | 566.77 ± 0.7% | not timed | not timed | 593.29 ± 0.3% | 39.27 ± 0.2% | not timed | not timed | 598.47 ± 0.3% | | 0.95 | 0.96 | 14.43 |
| imported/rsc/reallyreallyhard0-32 | 47 | 343.70 ± 6.1% | not timed | not timed | 216.26 ± 0.1% | 80.47 ± 6.5% | not timed | not timed | 343.68 ± 3.7% | | 1.00 | 1.59 | 4.27 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8106.21 ± 0.3% | not timed | not timed | 6792.92 ± 0.1% | 44.28 ± 0.1% | not timed | not timed | 8105.14 ± 0.1% | | 1.00 | 1.19 | 183.07 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23241.15 ± 0.0% | not timed | not timed | 19214.95 ± 0.0% | 33.45 ± 0.2% | not timed | not timed | 23244.21 ± 0.1% | | 1.00 | 1.21 | 694.74 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24653.89 ± 0.1% | not timed | not timed | 20331.98 ± 0.1% | 33.50 ± 0.1% | not timed | not timed | 24655.41 ± 0.0% | | 1.00 | 1.21 | 735.96 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 332.78 ± 0.7% | not timed | not timed | 238.88 ± 0.1% | 79.76 ± 7.4% | not timed | not timed | 333.08 ± 2.5% | | 1.00 | 1.39 | 4.17 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6953.07 ± 0.2% | not timed | not timed | 6998.35 ± 1.2% | 43.71 ± 0.2% | not timed | not timed | 6934.26 ± 0.1% | | 1.00 | 0.99 | 159.08 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22849.58 ± 0.0% | not timed | not timed | 19242.60 ± 0.2% | 33.42 ± 0.1% | not timed | not timed | 22886.46 ± 0.0% | | 1.00 | 1.19 | 683.71 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24614.86 ± 0.0% | not timed | not timed | 20320.87 ± 0.0% | 33.51 ± 0.1% | not timed | not timed | 24614.48 ± 0.1% | | 1.00 | 1.21 | 734.58 |
| imported/sherlock/name-sherlock | 776 | 21833.47 ± 3.7% | not timed | not timed | 19048.96 ± 0.1% | 11308.88 ± 13.1% | not timed | not timed | 22284.75 ± 2.0% | | 0.98 | 1.15 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 15576.99 ± 5.0% | not timed | not timed | 16492.97 ± 0.3% | 4298.20 ± 4.9% | not timed | not timed | 16233.54 ± 4.5% | | 0.96 | 0.94 | 3.62 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22413.36 ± 1.8% | not timed | not timed | 19144.79 ± 0.0% | 10163.64 ± 21.1% | not timed | not timed | 22409.50 ± 0.1% | | 1.00 | 1.17 | 2.21 |
| imported/sherlock/name-sherlock-casei | 816 | 15134.67 ± 0.1% | not timed | not timed | 3867.57 ± 0.0% | 42.06 ± 0.1% | not timed | not timed | 15129.63 ± 0.1% | | 1.00 | 3.91 | 359.81 |
| imported/sherlock/name-holmes-casei | 2802 | 10652.79 ± 0.1% | not timed | not timed | 3309.71 ± 0.0% | 52.80 ± 0.8% | not timed | not timed | 10649.02 ± 0.1% | | 1.00 | 3.22 | 201.74 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12907.78 ± 0.0% | not timed | not timed | 3827.96 ± 0.0% | 41.91 ± 0.1% | not timed | not timed | 12910.26 ± 0.0% | | 1.00 | 3.37 | 307.99 |
| imported/sherlock/name-whitespace | 1461 | 18001.87 ± 1.3% | not timed | not timed | 15795.66 ± 0.3% | 9593.01 ± 17.7% | not timed | not timed | 18034.66 ± 1.3% | | 1.00 | 1.14 | 1.88 |
| imported/sherlock/name-alt1 | 1142 | 11442.88 ± 2.3% | not timed | not timed | 19724.27 ± 0.4% | 5685.65 ± 31.9% | not timed | not timed | 11441.36 ± 2.1% | | 1.00 | 0.58 | 2.01 |
| imported/sherlock/name-alt2 | 3542 | 9663.97 ± 0.1% | not timed | not timed | 3694.25 ± 0.1% | 42.61 ± 0.3% | not timed | not timed | 9669.59 ± 0.2% | | 1.00 | 2.62 | 226.80 |
| imported/sherlock/name-alt3 | 4507 | 6493.57 ± 1.1% | not timed | not timed | 3595.49 ± 0.1% | 13.44 ± 2.4% | not timed | not timed | 6494.98 ± 0.1% | | 1.00 | 1.81 | 483.10 |
| imported/sherlock/name-alt3-casei | 4593 | 2104.44 ± 9.7% | not timed | not timed | 332.58 ± 0.8% | 8.59 ± 0.3% | not timed | not timed | 2118.15 ± 4.3% | | 0.99 | 6.33 | 244.99 |
| imported/sherlock/name-alt4 | 3686 | 7287.99 ± 0.2% | not timed | not timed | 3936.63 ± 0.1% | 42.71 ± 4.4% | not timed | not timed | 7297.34 ± 0.2% | | 1.00 | 1.85 | 170.65 |
| imported/sherlock/name-alt4-casei | 4254 | 4139.18 ± 4.1% | not timed | not timed | 2873.55 ± 0.4% | 25.17 ± 0.1% | not timed | not timed | 4143.54 ± 1.9% | | 1.00 | 1.44 | 164.42 |
| imported/sherlock/name-alt5 | 4028 | 6789.68 ± 0.1% | not timed | not timed | 3652.78 ± 0.1% | 29.09 ± 5.6% | not timed | not timed | 6789.56 ± 0.1% | | 1.00 | 1.86 | 233.38 |
| imported/sherlock/name-alt5-casei | 4104 | 5010.90 ± 2.0% | not timed | not timed | 2412.49 ± 0.2% | 18.29 ± 0.1% | not timed | not timed | 5012.02 ± 1.0% | | 1.00 | 2.08 | 273.99 |
| imported/sherlock/no-match-uncommon | 0 | 24732.03 ± 0.1% | not timed | not timed | 20400.07 ± 0.0% | 36106.06 ± 0.0% | not timed | not timed | 24727.39 ± 0.0% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23291.60 ± 0.1% | not timed | not timed | 20401.55 ± 0.2% | 1220.84 ± 2.6% | not timed | not timed | 23293.85 ± 0.1% | | 1.00 | 1.14 | 19.08 |
| imported/sherlock/no-match-really-common | 0 | 18792.80 ± 0.0% | not timed | not timed | 20099.89 ± 1.7% | 1224.90 ± 0.5% | not timed | not timed | 18798.86 ± 0.1% | | 1.00 | 0.93 | 15.34 |
| imported/sherlock/the-lower | 21654 | 2340.11 ± 5.1% | not timed | not timed | 2942.51 ± 2.2% | 284.65 ± 20.9% | not timed | not timed | 2338.85 ± 9.1% | | 1.00 | 0.80 | 8.22 |
| imported/sherlock/the-upper | 2223 | 13340.96 ± 1.1% | not timed | not timed | 15097.39 ± 0.7% | 3136.62 ± 14.5% | not timed | not timed | 13426.96 ± 0.3% | | 0.99 | 0.88 | 4.25 |
| imported/sherlock/the-casei | 23961 | 2014.18 ± 4.9% | not timed | not timed | 1372.68 ± 0.2% | 48.03 ± 43.9% | not timed | not timed | 2023.42 ± 4.2% | | 1.00 | 1.47 | 41.93 |
| imported/sherlock/everything-greedy | 581881 | 312.04 ± 0.8% | not timed | not timed | 192.67 ± 0.1% | 35.34 ± 21.3% | not timed | not timed | 312.51 ± 0.5% | | 1.00 | 1.62 | 8.83 |
| imported/sherlock/everything-greedy-nl | 594933 | 508.83 ± 0.2% | not timed | not timed | 243.13 ± 0.1% | 45.12 ± 0.1% | not timed | not timed | 507.95 ± 0.2% | | 1.00 | 2.09 | 11.28 |
| imported/sherlock/letters | 447175 | 65.14 ± 6.5% | not timed | not timed | 36.91 ± 0.2% | 8.39 ± 52.3% | not timed | not timed | 65.00 ± 0.6% | | 1.00 | 1.76 | 7.76 |
| imported/sherlock/letters-upper | 14180 | 471.06 ± 2.5% | not timed | not timed | 362.87 ± 0.3% | 35.11 ± 23.5% | not timed | not timed | 473.06 ± 1.9% | | 1.00 | 1.30 | 13.42 |
| imported/sherlock/letters-lower | 432995 | 66.22 ± 0.9% | not timed | not timed | 37.62 ± 0.1% | 8.53 ± 53.0% | not timed | not timed | 66.24 ± 1.0% | | 1.00 | 1.76 | 7.76 |
| imported/sherlock/words | 447639 | 109.70 ± 0.6% | not timed | not timed | 87.68 ± 0.2% | 17.87 ± 14.2% | not timed | not timed | 109.15 ± 0.6% | | 1.01 | 1.25 | 6.14 |
| imported/sherlock/before-holmes | 4073 | 11979.72 ± 0.2% | not timed | not timed | 10808.53 ± 0.2% | 31.21 ± 0.3% | not timed | not timed | 11999.67 ± 0.1% | | 1.00 | 1.11 | 383.85 |
| imported/sherlock/before-after-holmes | 2593 | 12007.62 ± 0.2% | not timed | not timed | 11857.93 ± 0.7% | 31.23 ± 0.3% | not timed | not timed | 12015.63 ± 0.1% | | 1.00 | 1.01 | 384.45 |
| imported/sherlock/holmes-cochar-watson | 150 | 5932.16 ± 0.7% | not timed | not timed | 3493.64 ± 0.1% | 42.09 ± 4.0% | not timed | not timed | 5962.85 ± 0.2% | | 0.99 | 1.70 | 140.96 |
| imported/sherlock/holmes-coword-watson | 14309 | 1147.14 ± 0.1% | not timed | not timed | 1116.95 ± 0.2% | 9.00 ± 0.9% | not timed | not timed | 1154.25 ± 0.2% | | 0.99 | 1.03 | 127.43 |
| imported/sherlock/quotes | 14437 | 1743.32 ± 3.1% | not timed | not timed | 1898.42 ± 1.0% | 45.30 ± 0.4% | not timed | not timed | 1741.34 ± 1.7% | | 1.00 | 0.92 | 38.48 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20164.77 ± 0.1% | not timed | not timed | 17309.00 ± 0.2% | 50.37 ± 1.7% | not timed | not timed | 20224.54 ± 0.1% | | 1.00 | 1.16 | 400.35 |
| imported/sherlock/word-ending-n | 35297 | 503.24 ± 1.8% | not timed | not timed | 407.00 ± 1.8% | 32.01 ± 24.4% | not timed | not timed | 505.47 ± 2.3% | | 1.00 | 1.24 | 15.72 |
| imported/sherlock/repeated-class-negation | 2130 | 15725.96 ± 1.3% | not timed | not timed | 14049.23 ± 0.6% | 14.39 ± 0.2% | not timed | not timed | 15759.80 ± 0.4% | | 1.00 | 1.12 | 1092.87 |
| imported/sherlock/ing-suffix | 20547 | 581.04 ± 1.8% | not timed | not timed | 509.15 ± 0.4% | 36.76 ± 12.4% | not timed | not timed | 583.12 ± 0.6% | | 1.00 | 1.14 | 15.81 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1911.55 ± 3.6% | not timed | not timed | 3170.65 ± 1.1% | 27.07 ± 0.2% | not timed | not timed | 1916.63 ± 2.4% | | 1.00 | 0.60 | 70.62 |
| opt/accelerate/whole-line | 239963 | 534.75 ± 0.1% | not timed | not timed | 407.07 ± 0.2% | 104.06 ± 15.7% | not timed | not timed | 534.60 ± 0.4% | | 1.00 | 1.31 | 5.14 |
| opt/accelerate/non-dna | 16745 | 426.36 ± 0.7% | not timed | not timed | 410.81 ± 0.1% | 39.48 ± 24.6% | not timed | not timed | 430.48 ± 0.3% | | 0.99 | 1.04 | 10.80 |
| opt/backtrack/words-english | 40536 | 189.08 ± 1.7% | not timed | not timed | 117.28 ± 0.2% | 26.55 ± 7.9% | not timed | not timed | 189.76 ± 0.8% | | 1.00 | 1.61 | 7.12 |
| opt/fixed-length/too-small-ascii | 0 | 1544.63 ± 1.4% | not timed | not timed | 685.91 ± 0.2% | 100.20 ± 0.4% | not timed | not timed | 1520.91 ± 2.0% | | 1.02 | 2.25 | 15.42 |
| opt/fixed-length/too-big-ascii | 0 | 13389.24 ± 0.1% | not timed | not timed | 5898.58 ± 0.2% | 168.22 ± 0.5% | not timed | not timed | 13314.88 ± 0.1% | | 1.01 | 2.27 | 79.59 |
| opt/fixed-length/go33484-1 | 0 | 2583009.64 ± 0.1% | not timed | not timed | 1131464.53 ± 0.1% | 84357.08 ± 0.3% | not timed | not timed | 2548044.89 ± 0.3% | | 1.01 | 2.28 | 30.62 |
| opt/fixed-length/go33484-2 | 0 | 2583875.82 ± 0.3% | not timed | not timed | 1137347.10 ± 0.2% | 39632.95 ± 1.0% | not timed | not timed | 2548365.33 ± 0.8% | | 1.01 | 2.27 | 65.20 |
| opt/fixed-length/go33484-3 | 0 | 259165.99 ± 0.6% | not timed | not timed | 114177.55 ± 0.5% | 984.87 ± 0.6% | not timed | not timed | 257058.87 ± 1.0% | | 1.01 | 2.27 | 263.15 |
| opt/literal-alt/one-pattern | 1 | 641.59 ± 1.8% | not timed | not timed | 566.09 ± 0.0% | 0.58 ± 0.3% | not timed | not timed | 638.77 ± 1.8% | | 1.00 | 1.13 | 1105.31 |
| opt/onepass/fn-predicate | 916 | 475.14 ± 0.5% | not timed | not timed | 381.47 ± 0.4% | 254.00 ± 14.5% | not timed | not timed | 479.54 ± 0.2% | | 0.99 | 1.25 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 257.31 ± 2.2% | not timed | not timed | 241.81 ± 0.2% | 100.81 ± 11.1% | not timed | not timed | 259.57 ± 1.8% | | 0.99 | 1.06 | 2.55 |
| opt/prefilter/literal-english | 1 | 23824.06 ± 0.4% | not timed | not timed | 20391.98 ± 0.1% | 17536.53 ± 0.1% | not timed | not timed | 23827.75 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13999.65 ± 1.1% | not timed | not timed | 4083.89 ± 0.1% | 42.28 ± 0.3% | not timed | not timed | 14002.64 ± 0.0% | | 1.00 | 3.43 | 331.11 |
| opt/prefilter/literal-russian | 1 | 24687.70 ± 0.1% | not timed | not timed | 20389.77 ± 0.1% | 3168.39 ± 0.1% | not timed | not timed | 24685.82 ± 0.1% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8134.30 ± 0.1% | not timed | not timed | 3794.91 ± 0.1% | 42.21 ± 0.1% | not timed | not timed | 8135.86 ± 0.0% | | 1.00 | 2.14 | 192.70 |
| opt/prefilter/rust-functions | 948 | 6909.33 ± 83.9% | not timed | not timed | 10078.08 ± 13.8% | 2126.23 ± 32.2% | not timed | not timed | 6924.99 ± 72.7% | | 1.00 | 0.69 | 3.25 |
| opt/reverse-anchored/word-end | 1 | 39524395.05 ± 0.3% | not timed | not timed | 24009534.98 ± 0.2% | 66.45 ± 2.5% | not timed | not timed | 39562485.14 ± 0.3% | | 1.00 | 1.65 | 594794.18 |
| opt/reverse-inner/holmes | 2593 | 12016.30 ± 0.2% | not timed | not timed | 11845.21 ± 0.7% | 30.84 ± 0.3% | not timed | not timed | 12023.46 ± 0.1% | | 1.00 | 1.01 | 389.64 |
| opt/reverse-inner/email | 47 | 44799.86 ± 4.5% | not timed | not timed | 43847.44 ± 0.3% | 41.04 ± 0.1% | not timed | not timed | 44903.82 ± 2.9% | | 1.00 | 1.02 | 1091.55 |
| opt/reverse-inner/factored-prefix | 3542 | 612.89 ± 0.2% | not timed | not timed | 576.87 ± 0.1% | 16.64 ± 0.4% | not timed | not timed | 613.72 ± 0.2% | | 1.00 | 1.06 | 36.84 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31309.25 ± 0.2% | not timed | not timed | 589.43 ± 1.7% | 97.53 ± 0.2% | not timed | not timed | 31320.15 ± 0.2% | | 1.00 | 53.12 | 321.02 |
| opt/reverse-inner/no-quadratic-forward | 0 | 700.90 ± 2.0% | not timed | not timed | 276.24 ± 0.6% | 31.01 ± 0.1% | not timed | not timed | 696.07 ± 1.9% | | 1.01 | 2.54 | 22.60 |
| opt/reverse-suffix/holmes | 4073 | 11978.97 ± 0.1% | not timed | not timed | 10792.70 ± 0.2% | 30.92 ± 0.1% | not timed | not timed | 12003.29 ± 0.1% | | 1.00 | 1.11 | 387.36 |
| opt/reverse-suffix/no-quadratic | 0 | 31275.36 ± 0.3% | not timed | not timed | 590.63 ± 0.4% | 97.70 ± 0.2% | not timed | not timed | 31301.61 ± 0.3% | | 1.00 | 52.95 | 320.11 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 212.16 ± 1.9% | not timed | not timed | 201.57 ± 0.1% | 17.38 ± 18.2% | not timed | not timed | 212.54 ± 0.2% | | 1.00 | 1.05 | 12.21 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 214.00 ± 7.6% | not timed | not timed | 201.62 ± 0.1% | 17.40 ± 17.4% | not timed | not timed | 209.06 ± 1.5% | | 1.02 | 1.06 | 12.30 |
| reported/i1095-word-repetition/unicode-search | 512 | 256.93 ± 26.5% | not timed | not timed | 0.76 ± 0.6% | 142.26 ± 1.0% | not timed | not timed | 255.31 ± 23.6% | | 1.01 | 339.97 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 316.46 ± 0.3% | not timed | not timed | 291.77 ± 0.1% | 133.17 ± 0.3% | not timed | not timed | 316.63 ± 0.5% | | 1.00 | 1.08 | 2.38 |
| reported/i13-subset-regex/original-ascii | 4094 | 11532.19 ± 1.5% | not timed | not timed | 4696.30 ± 0.5% | 14.27 ± 0.2% | not timed | not timed | 11639.68 ± 1.5% | | 0.99 | 2.46 | 808.23 |
| reported/i13-subset-regex/original-unicode | 4094 | 11473.29 ± 1.6% | not timed | not timed | 327.98 ± 3.1% | 14.15 ± 0.1% | not timed | not timed | 11515.71 ± 2.1% | | 1.00 | 34.98 | 810.77 |
| reported/i13-subset-regex/big-ascii | 1955 | 10901.21 ± 1.0% | not timed | not timed | 89.49 ± 3.9% | 12.27 ± 0.1% | not timed | not timed | 10926.69 ± 2.0% | | 1.00 | 121.81 | 888.61 |
| reported/i13-subset-regex/big-unicode | 1955 | 10882.20 ± 0.7% | not timed | not timed | 16.26 ± 55.0% | 12.25 ± 0.2% | not timed | not timed | 10871.79 ± 2.2% | | 1.00 | 669.44 | 888.24 |
| reported/i13-subset-regex/huge-ascii | 55 | 10207.13 ± 1.8% | not timed | not timed | 15.05 ± 0.1% | 11.31 ± 0.3% | not timed | not timed | 10240.37 ± 1.8% | | 1.00 | 678.09 | 902.17 |
| reported/i13-subset-regex/huge-unicode | 55 | 10194.40 ± 0.8% | not timed | not timed | 15.29 ± 0.3% | 11.34 ± 0.4% | not timed | not timed | 10223.96 ± 1.2% | | 1.00 | 666.82 | 898.67 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.97 ± 0.1% | not timed | not timed | 15.30 ± 0.1% | 11.32 ± 0.0% | not timed | not timed | 7.94 ± 0.1% | | 1.00 | 0.52 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.93 ± 0.0% | not timed | not timed | 15.03 ± 0.4% | 11.31 ± 0.2% | not timed | not timed | 7.93 ± 0.1% | | 1.00 | 0.53 | 0.70 |
| reported/i787-keywords/ascii | 5674 | 590.34 ± 1.9% | not timed | not timed | 125.15 ± 0.3% | 8.96 ± 0.3% | not timed | not timed | 590.14 ± 1.3% | | 1.00 | 4.72 | 65.89 |
| reported/i787-keywords/opt-ascii | 5674 | 588.61 ± 1.8% | not timed | not timed | 309.26 ± 0.6% | 14.68 ± 27.6% | not timed | not timed | 582.95 ± 3.4% | | 1.01 | 1.90 | 40.11 |
| slow/quadratic-regex-1x | 100 | 8.35 ± 0.4% | not timed | not timed | 6.10 ± 0.1% | 0.06 ± 0.3% | not timed | not timed | 8.34 ± 0.3% | | 1.00 | 1.37 | 141.69 |
| slow/quadratic-regex-2x | 199 | 3.78 ± 0.1% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.2% | not timed | not timed | 3.76 ± 0.2% | | 1.00 | 1.24 | 247.71 |
| slow/quadratic-haystack-1x | 100 | 33.14 ± 8.5% | not timed | not timed | 12.38 ± 0.0% | 1.22 ± 33.6% | not timed | not timed | 33.23 ± 10.1% | | 1.00 | 2.68 | 27.19 |
| slow/quadratic-haystack-2x | 200 | 30.71 ± 2.0% | not timed | not timed | 6.16 ± 0.2% | 0.66 ± 6.4% | not timed | not timed | 30.60 ± 0.4% | | 1.00 | 4.99 | 46.58 |
| unicode/codepoints/any-one | 1112064 | 399.80 ± 0.9% | not timed | not timed | 261.59 ± 0.2% | 23.89 ± 2.1% | not timed | not timed | 398.37 ± 1.0% | | 1.00 | 1.53 | 16.74 |
| unicode/codepoints/any-all | 4382592 | 280.27 ± 0.4% | not timed | not timed | 259.10 ± 0.3% | 162.79 ± 0.5% | not timed | not timed | 280.67 ± 0.1% | | 1.00 | 1.08 | 1.72 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.80 ± 2.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 624.65 ± 0.4% | not timed | not timed | 594.39 ± 0.8% | 180.01 ± 0.4% | not timed | not timed | 623.85 ± 0.4% | | 1.00 | 1.05 | 3.47 |
| unicode/overlapping-words/ascii | 6156 | 63.62 ± 0.4% | not timed | not timed | 46.91 ± 0.1% | 5.26 ± 0.9% | not timed | not timed | 63.62 ± 0.5% | | 1.00 | 1.36 | 12.09 |
| unicode/overlapping-words/english | 6156 | 23.94 ± 2.8% | not timed | not timed | 3.66 ± 0.2% | 3.17 ± 1.4% | not timed | not timed | 20.84 ± 2.4% | | 1.15 | 6.54 | 7.55 |
| unicode/overlapping-words/russian | 5710 | 10.43 ± 7.3% | not timed | not timed | 3.24 ± 0.3% | 8.32 ± 10.7% | not timed | not timed | 9.31 ± 0.1% | | 1.12 | 3.21 | 1.25 |
| unicode/word/boundary-any-english | 450561 | 140.79 ± 0.6% | not timed | not timed | 86.52 ± 0.2% | 16.95 ± 7.6% | not timed | not timed | 139.65 ± 0.7% | | 1.01 | 1.63 | 8.31 |
| unicode/word/boundary-long-english | 3466 | 627.40 ± 0.3% | not timed | not timed | 583.13 ± 0.3% | 42.51 ± 0.1% | not timed | not timed | 626.17 ± 0.3% | | 1.00 | 1.08 | 14.76 |
| unicode/word/around-holmes-english | 27 | 22442.99 ± 0.1% | not timed | not timed | 20186.44 ± 0.1% | 29.04 ± 0.2% | not timed | not timed | 22451.23 ± 0.1% | | 1.00 | 1.11 | 772.95 |
| wild/bibleref/long | 874 | 595.60 ± 0.3% | not timed | not timed | 570.85 ± 0.2% | 9.26 ± 0.3% | not timed | not timed | 596.59 ± 0.5% | | 1.00 | 1.04 | 64.31 |
| wild/bibleref/short | 30 | 36.82 ± 2.3% | not timed | not timed | 36.10 ± 0.2% | 19.26 ± 8.7% | not timed | not timed | 36.98 ± 6.5% | | 1.00 | 1.02 | 1.91 |
| wild/bibleref/line | 874 | 559.77 ± 0.3% | not timed | not timed | 262.03 ± 0.2% | 11.09 ± 0.4% | not timed | not timed | 558.56 ± 0.4% | | 1.00 | 2.14 | 50.46 |
| wild/caddy/caddy | 6 | 556.31 ± 5.9% | not timed | not timed | 292.28 ± 0.1% | 82.38 ± 5.5% | not timed | not timed | 556.79 ± 3.0% | | 1.00 | 1.90 | 6.75 |
| wild/dot-star-capture/rust-src-tools | 6 | 1555.00 ± 1.4% | not timed | not timed | 387.65 ± 0.1% | 17.56 ± 0.4% | not timed | not timed | 1557.24 ± 1.1% | | 1.00 | 4.01 | 88.53 |
| wild/ruff/noqa | 84 | 546.00 ± 0.2% | not timed | not timed | 515.82 ± 0.1% | 22.75 ± 1.6% | not timed | not timed | 545.67 ± 0.2% | | 1.00 | 1.06 | 24.00 |
| wild/ruff/unnecessary-coding-comment | 16 | 1100.49 ± 0.9% | not timed | not timed | 754.54 ± 0.2% | 171.92 ± 12.2% | not timed | not timed | 1100.23 ± 5.0% | | 1.00 | 1.46 | 6.40 |
| wild/ruff/string-quote-prefix | 2972 | 1681.55 ± 1.9% | not timed | not timed | 480.32 ± 0.3% | 438.40 ± 30.1% | not timed | not timed | 1690.20 ± 0.6% | | 0.99 | 3.50 | 3.84 |
| wild/ruff/space-around-operator | 1224378 | 288.20 ± 1.9% | not timed | not timed | 228.96 ± 0.2% | 22.64 ± 2.4% | not timed | not timed | 287.91 ± 2.0% | | 1.00 | 1.26 | 12.73 |
| wild/ruff/shebang | 282 | 1167.36 ± 0.9% | not timed | not timed | 380.42 ± 1.2% | 136.63 ± 10.6% | not timed | not timed | 1171.26 ± 0.6% | | 1.00 | 3.07 | 8.54 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15884.53 ± 0.6% | not timed | not timed | 14544.15 ± 0.1% | 8465.61 ± 0.9% | not timed | not timed | 15904.01 ± 0.4% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15329.40 ± 0.3% | not timed | not timed | 14098.40 ± 0.1% | 8105.46 ± 1.4% | not timed | not timed | 15348.14 ± 0.4% | | 1.00 | 1.09 | 1.89 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15523.52 ± 0.5% | not timed | not timed | 14367.25 ± 0.2% | 8271.54 ± 1.0% | not timed | not timed | 15542.71 ± 0.1% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9780.21 ± 5.0% | not timed | not timed | 14495.96 ± 0.1% | 8292.11 ± 19.0% | not timed | not timed | 9788.50 ± 0.1% | | 1.00 | 0.67 | 1.18 |
| wild/url/search | 234965 | 488.49 ± 0.9% | not timed | not timed | 77.07 ± 0.4% | 3.01 ± 0.8% | not timed | not timed | 487.86 ± 0.9% | | 1.00 | 6.34 | 162.04 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.8% | not timed | not timed | 0.01 ± 1.9% | 0.01 ± 33.3% | not timed | not timed | 0.03 ± 14.9% | | 0.99 | 3.14 | 3.98 |
| dictionary/compile/english-15 | 1 | 0.39 ± 2.3% | not timed | not timed | 0.08 ± 0.6% | 0.13 ± 25.7% | not timed | not timed | 0.39 ± 3.3% | | 1.00 | 5.02 | 3.09 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.26 ± 15.3% | not timed | not timed | 0.02 ± 1.8% | 45.29 ± 12.2% | not timed | not timed | 0.29 ± 14.2% | | 0.91 | 11.91 | 0.0057 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.66 ± 7.6% | not timed | not timed | 12.52 ± 0.3% | 69.70 ± 20.2% | not timed | not timed | 62.15 ± 2.5% | | 0.99 | 4.92 | 0.88 |
| reported/i787-keywords/compile | 1 | 40.66 ± 4.3% | not timed | not timed | 2.62 ± 0.8% | 20.24 ± 20.9% | not timed | not timed | 41.45 ± 2.0% | | 0.98 | 15.53 | 2.01 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 413.25 ± 4.3% | not timed | not timed | 139.44 ± 0.3% | 688.22 ± 13.9% | not timed | not timed | 424.03 ± 3.8% | | 0.97 | 2.96 | 0.60 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.76 ± 4.7% | not timed | not timed | 4.88 ± 1.0% | 55.17 ± 6.2% | not timed | not timed | 52.09 ± 6.6% | | 0.97 | 10.40 | 0.92 |
| unicode/compile/one-letter | 53 | 7.98 ± 13.9% | not timed | not timed | 5.54 ± 0.2% | 81.36 ± 6.6% | not timed | not timed | 8.02 ± 2.8% | | 1.00 | 1.44 | 0.0981 |
| unicode/compile/fifty-letters | 1 | 1.31 ± 18.0% | not timed | not timed | 0.11 ± 0.4% | 79.97 ± 13.8% | not timed | not timed | 1.32 ± 12.6% | | 1.00 | 11.55 | 0.0164 |
| unicode/compile/fifty-letters-ascii | 1 | 265.07 ± 3.6% | not timed | not timed | 61.09 ± 0.1% | 221.44 ± 18.3% | not timed | not timed | 270.84 ± 6.6% | | 0.98 | 4.34 | 1.20 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 407.42 ± 3.6% | not timed | not timed | 45.03 ± 0.3% | 801.81 ± 3.3% | not timed | not timed | 419.75 ± 3.9% | | 0.97 | 9.05 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 716.22 ± 3.4% | not timed | not timed | 181.41 ± 0.2% | 797.10 ± 2.8% | not timed | not timed | 724.48 ± 2.1% | | 0.99 | 3.95 | 0.90 |
| unicode/compile/negated-class-matches-codepoint | 1 | 362.22 ± 2.9% | not timed | not timed | 47.61 ± 2.8% | 1451.93 ± 76.9% | not timed | not timed | 369.09 ± 6.3% | | 0.98 | 7.61 | 0.25 |
| wild/bibleref/compile | 3 | 7.07 ± 3.6% | not timed | not timed | 2.43 ± 0.5% | 40.71 ± 10.5% | not timed | not timed | 7.12 ± 4.1% | | 0.99 | 2.91 | 0.17 |
| wild/url/compile | 1 | 0.71 ± 0.9% | not timed | not timed | 0.16 ± 0.3% | 0.47 ± 21.0% | not timed | not timed | 0.71 ± 1.4% | | 1.00 | 4.46 | 1.50 |

