# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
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
| literal: a word | 217 | 21745.27 ± 0.1% | 12569.88 ± 0.1% | 42.97 ± 0.3% | 19155.97 ± 0.1% | 12186.44 ± 1.8% | 21.18 ± 0.1% | 122.75 ± 0.0% | 21732.80 ± 0.1% | 1.73 | 1.00 | 1.14 | 1.78 |
| literal: a word that is not there | 0 | 24716.24 ± 0.0% | 11904.82 ± 0.2% | 43.07 ± 0.3% | 20398.24 ± 0.0% | 28798.34 ± 0.2% | 21.07 ± 0.1% | 117.91 ± 0.1% | 24712.01 ± 0.1% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7102.87 ± 0.7% | 2182.09 ± 1.5% | 20.53 ± 0.3% | 3848.22 ± 0.1% | 29.80 ± 3.9% | 6.25 ± 0.0% | 8.12 ± 3.4% | 7085.11 ± 0.5% | 3.26 | 1.00 | 1.85 | 238.35 |
| literal: a word in any case | 217 | 14239.35 ± 0.1% | 2360.42 ± 3.7% | 30.28 ± 0.2% | 3845.14 ± 0.1% | 56.01 ± 1.4% | refused | differs | 14247.52 ± 0.1% | 6.03 | 1.00 | 3.70 | 254.23 |
| literal: an href attribute | 33 | 19076.15 ± 0.1% | 629.93 ± 0.4% | 40.39 ± 0.9% | 18106.35 ± 0.9% | 2504.32 ± 3.3% | 16.28 ± 0.3% | 110.33 ± 0.2% | 19057.76 ± 0.1% | 30.28 | 1.00 | 1.05 | 7.62 |
| literal: a word, second text | 123 | 22726.38 ± 0.2% | 6811.22 ± 1.8% | 42.60 ± 0.3% | 18967.94 ± 0.1% | 9630.55 ± 3.2% | 24.20 ± 0.1% | 105.89 ± 2.4% | 22727.22 ± 0.1% | 3.34 | 1.00 | 1.20 | 2.36 |
| class: two capitalized words | 1331 | 1268.74 ± 1.1% | 625.42 ± 0.3% | 39.91 ± 0.1% | 569.80 ± 0.2% | 51.77 ± 0.5% | 17.74 ± 0.2% | 96.60 ± 1.0% | 1274.86 ± 1.0% | 2.03 | 1.00 | 2.23 | 24.51 |
| class: a word that ends in ing | 3399 | 594.56 ± 0.3% | 592.60 ± 0.2% | 27.26 ± 0.1% | 534.25 ± 0.1% | 37.65 ± 1.1% | 9.61 ± 0.1% | 27.86 ± 0.9% | 596.23 ± 0.5% | 1.00 | 1.00 | 1.11 | 15.79 |
| class: a word in capitals | 2332 | 1789.22 ± 0.8% | 624.66 ± 0.2% | 42.40 ± 0.3% | 560.10 ± 0.1% | 55.23 ± 0.2% | 20.22 ± 0.1% | 118.45 ± 0.6% | 1790.52 ± 0.4% | 2.86 | 1.00 | 3.19 | 32.40 |
| class: a number | 8288 | 3484.39 ± 0.1% | 842.89 ± 0.2% | 42.31 ± 0.1% | 1962.47 ± 0.3% | 52.62 ± 19.1% | 0.68 ± 0.0% | 83.23 ± 0.8% | 3488.75 ± 1.0% | 4.13 | 1.00 | 1.78 | 66.22 |
| class: two capitalized words, second text | 5359 | 544.49 ± 0.9% | 545.86 ± 0.6% | 35.84 ± 0.1% | 479.06 ± 0.6% | 41.81 ± 17.3% | 20.19 ± 0.2% | 89.69 ± 0.7% | 544.81 ± 1.5% | 1.00 | 1.00 | 1.14 | 13.02 |
| other: a word between two words | 6104 | 797.56 ± 0.3% | 628.67 ± 0.2% | 35.69 ± 0.2% | 783.36 ± 0.5% | 134.00 ± 12.4% | 13.65 ± 0.5% | 98.80 ± 0.2% | 798.51 ± 0.8% | 1.27 | 1.00 | 1.02 | 5.95 |
| other: a number before a unit, second text | 1481 | 7797.52 ± 0.5% | 1401.52 ± 0.4% | 40.35 ± 0.3% | 7548.08 ± 0.3% | 52.60 ± 12.8% | 21.55 ± 0.1% | 93.12 ± 0.2% | 7777.52 ± 2.3% | 5.56 | 1.00 | 1.03 | 148.24 |
| other: a heading's start tag | 110 | 16190.41 ± 0.2% | 755.72 ± 0.8% | 42.59 ± 0.3% | 1768.02 ± 0.4% | 1751.14 ± 6.9% | 19.67 ± 0.3% | 123.76 ± 0.2% | 16160.49 ± 0.2% | 21.42 | 1.00 | 9.16 | 9.25 |
| other: a whole word | 217 | 18875.46 ± 0.3% | 620.48 ± 0.4% | 41.34 ± 0.4% | 16245.80 ± 0.3% | 65.69 ± 0.0% | 18.11 ± 0.2% | 77.02 ± 0.4% | 18879.15 ± 0.2% | 30.42 | 1.00 | 1.16 | 287.35 |
| other: a line's first word, second text | 3716 | 3425.99 ± 4.1% | 620.06 ± 0.2% | 46.16 ± 0.3% | 2235.41 ± 0.7% | 84.48 ± 5.0% | refused | refused | 3509.95 ± 2.2% | 5.53 | 0.98 | 1.53 | 40.55 |
| other: fourteen octets before an x | 87 | 28775.28 ± 0.9% | 337.78 ± 0.2% | 10.76 ± 0.2% | 4454.13 ± 0.2% | 13.32 ± 0.4% | differs | 25.76 ± 0.8% | 28779.79 ± 0.9% | 85.19 | 1.00 | 6.46 | 2160.52 |
| other: a Greek word | 21815 | 543.33 ± 0.1% | 411.94 ± 0.1% | 53.96 ± 0.2% | 301.95 ± 0.2% | 54.50 ± 1.9% | differs | refused | 543.83 ± 0.3% | 1.32 | 1.00 | 1.80 | 9.97 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.81 ± 0.1% | 33.75 ± 0.1% | 1.34 ± 0.2% | 19.05 ± 0.3% | 3.44 ± 0.1% | differs | 5.76 ± 0.5% | 33.82 ± 0.2% | 1.00 | 1.00 | 1.77 | 9.82 |
| a UUID | 32895 | 28.42 ± 0.2% | 28.46 ± 0.1% | 1.13 ± 0.1% | 14.45 ± 0.1% | 3.49 ± 1.2% | 0.87 ± 0.2% | 4.68 ± 0.4% | 28.39 ± 0.1% | 1.00 | 1.00 | 1.97 | 8.14 |
| an IPv4 address | 33176 | 44.86 ± 0.1% | 44.96 ± 0.3% | 3.04 ± 0.2% | 28.32 ± 0.2% | 8.36 ± 0.3% | differs | 5.79 ± 0.8% | 44.77 ± 0.8% | 1.00 | 1.00 | 1.58 | 5.36 |
| a date and time | 32954 | 39.38 ± 0.3% | 39.46 ± 0.2% | 2.24 ± 0.2% | 20.75 ± 0.3% | 9.37 ± 0.1% | 1.56 ± 0.1% | 9.75 ± 0.1% | 39.46 ± 0.2% | 1.00 | 1.00 | 1.90 | 4.20 |
| a field path | 32606 | 37.71 ± 0.1% | 37.77 ± 0.1% | 1.53 ± 0.1% | 22.35 ± 0.2% | 4.33 ± 0.1% | differs | 3.83 ± 1.7% | 37.77 ± 0.2% | 1.00 | 1.00 | 1.69 | 8.71 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.79 ± 0.3% | 13.87 ± 0.2% | 13.83 ± 0.6% | 13.70 ± 0.1% | 6.56 ± 0.9% | 1.18 ± 0.5% | none | 13.90 ± 0.1% | 0.99 | 0.99 | 1.01 | 2.10 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 314.40 ± 0.5% | 314.54 ± 0.5% | 370.57 ± 0.1% | 110.99 ± 0.2% | 291.64 ± 1.0% | 609.81 ± 0.4% | 5198.82 ± 0.4% | 314.81 ± 0.5% | 1.00 | 1.00 | 2.83 | 1.08 |
| a UUID | 62 | 219.61 ± 2.5% | 219.53 ± 0.8% | 246.68 ± 0.1% | 55.96 ± 0.9% | 135.07 ± 1.2% | 232.61 ± 1.2% | 6273.24 ± 0.2% | 219.83 ± 0.2% | 1.00 | 1.00 | 3.92 | 1.63 |
| an IPv4 address | 29 | 538.99 ± 0.9% | 540.48 ± 0.2% | 730.05 ± 0.1% | 95.83 ± 0.3% | 181.02 ± 0.9% | 393.03 ± 0.2% | 10191.23 ± 0.7% | 539.58 ± 0.8% | 1.00 | 1.00 | 5.62 | 2.98 |
| a date and time | 56 | 340.54 ± 0.7% | 341.85 ± 0.2% | 410.01 ± 0.1% | 91.35 ± 0.2% | 190.44 ± 1.0% | 399.82 ± 0.9% | 7028.60 ± 0.6% | 342.54 ± 0.3% | 1.00 | 0.99 | 3.73 | 1.79 |
| a field path | 39 | 333.03 ± 0.4% | 332.94 ± 0.4% | 396.01 ± 0.2% | 101.13 ± 0.2% | 269.39 ± 2.2% | 627.18 ± 1.3% | 6714.62 ± 0.4% | 332.70 ± 0.3% | 1.00 | 1.00 | 3.29 | 1.24 |
| literal: a word | 7 | 737.34 ± 0.8% | 786.90 ± 1.1% | 1255.87 ± 0.1% | 641.05 ± 0.3% | 850.37 ± 1.0% | 1229.34 ± 0.3% | 34673.10 ± 2.3% | 737.64 ± 0.8% | 0.94 | 1.00 | 1.15 | 0.87 |
| literal: a word that is not there | 8 | 683.96 ± 1.9% | 742.24 ± 1.2% | 1159.12 ± 0.0% | 578.90 ± 0.3% | 810.92 ± 1.7% | 1162.30 ± 0.3% | 33878.81 ± 0.1% | 686.07 ± 1.8% | 0.92 | 1.00 | 1.18 | 0.84 |
| literal: one of four words | 26 | 285.06 ± 0.4% | 434.04 ± 0.5% | 546.46 ± 0.1% | 55.65 ± 0.9% | 323.44 ± 2.0% | 451.72 ± 0.3% | 22063.28 ± 0.4% | 285.81 ± 0.1% | 0.66 | 1.00 | 5.12 | 0.88 |
| literal: a word in any case | 11 | 557.95 ± 1.7% | 598.00 ± 0.9% | 843.37 ± 0.5% | 18.23 ± 0.2% | 889.98 ± 0.9% | refused | 29575.99 ± 1.1% | 559.26 ± 2.6% | 0.93 | 1.00 | 30.61 | 0.63 |
| literal: an href attribute | 12 | 382.93 ± 0.1% | 394.12 ± 0.4% | 487.65 ± 0.2% | 22.81 ± 4.2% | 653.18 ± 1.1% | 1017.78 ± 1.9% | 26873.10 ± 0.1% | 382.91 ± 0.1% | 0.97 | 1.00 | 16.79 | 0.59 |
| literal: a word, second text | 10 | 627.00 ± 1.6% | 681.55 ± 1.6% | 1005.10 ± 0.7% | 526.69 ± 0.2% | 715.56 ± 0.6% | 1043.96 ± 0.4% | 32636.76 ± 0.1% | 627.75 ± 1.0% | 0.92 | 1.00 | 1.19 | 0.88 |
| class: two capitalized words | 23 | 570.33 ± 1.3% | 601.85 ± 1.2% | 841.59 ± 0.6% | 127.66 ± 0.7% | 671.19 ± 1.3% | 949.82 ± 1.0% | 8716.12 ± 0.2% | 570.93 ± 0.3% | 0.95 | 1.00 | 4.47 | 0.85 |
| class: a word that ends in ing | 9 | 707.22 ± 1.5% | 792.01 ± 1.0% | 1274.86 ± 0.8% | 169.84 ± 1.1% | 996.78 ± 1.2% | 1510.06 ± 0.9% | 21362.04 ± 0.7% | 707.32 ± 1.3% | 0.89 | 1.00 | 4.16 | 0.71 |
| class: a word in capitals | 16 | 689.84 ± 0.5% | 732.92 ± 0.4% | 1134.60 ± 0.8% | 173.61 ± 0.7% | 989.81 ± 1.1% | 1382.10 ± 1.8% | 11368.34 ± 0.7% | 689.14 ± 0.4% | 0.94 | 1.00 | 3.97 | 0.70 |
| class: a number | 6 | 882.40 ± 1.7% | 956.68 ± 0.5% | 1760.69 ± 0.1% | 47.24 ± 0.8% | 1826.33 ± 1.6% | 2550.80 ± 0.5% | 29748.32 ± 1.0% | 882.62 ± 0.1% | 0.92 | 1.00 | 18.68 | 0.48 |
| class: two capitalized words, second text | 23 | 570.46 ± 0.7% | 602.29 ± 0.4% | 841.88 ± 0.2% | 127.15 ± 1.4% | 674.08 ± 0.7% | 956.56 ± 0.5% | 8719.50 ± 0.8% | 570.78 ± 0.8% | 0.95 | 1.00 | 4.49 | 0.85 |
| other: a word between two words | 13 | 630.56 ± 1.0% | 653.71 ± 1.0% | 946.13 ± 0.1% | 169.94 ± 1.3% | 661.37 ± 2.3% | 1059.14 ± 0.8% | 19934.59 ± 0.3% | 631.17 ± 0.3% | 0.96 | 1.00 | 3.71 | 0.95 |
| other: a number before a unit, second text | 15 | 554.36 ± 0.3% | 607.98 ± 0.4% | 857.62 ± 0.1% | 45.42 ± 0.5% | 846.63 ± 0.7% | 1195.28 ± 0.5% | 20214.81 ± 2.9% | 554.25 ± 0.2% | 0.91 | 1.00 | 12.20 | 0.65 |
| other: a heading's start tag | 13 | 407.58 ± 0.2% | 415.14 ± 0.2% | 519.00 ± 0.3% | 21.78 ± 25.5% | 813.87 ± 0.6% | 1148.67 ± 0.6% | 23705.94 ± 0.5% | 407.70 ± 0.2% | 0.98 | 1.00 | 18.71 | 0.50 |
| other: a whole word | 11 | 645.31 ± 1.6% | 684.69 ± 0.9% | 1025.16 ± 0.4% | 150.50 ± 0.6% | 748.75 ± 2.2% | 1093.55 ± 1.4% | 34050.07 ± 0.3% | 649.37 ± 1.5% | 0.94 | 0.99 | 4.29 | 0.86 |
| other: a line's first word, second text | 17 | 676.46 ± 1.3% | 721.19 ± 2.5% | 1109.95 ± 0.3% | 164.16 ± 1.0% | 918.89 ± 1.1% | refused | refused | 676.81 ± 1.0% | 0.94 | 1.00 | 4.12 | 0.74 |
| other: fourteen octets before an x | 16 | 134.29 ± 0.3% | 183.63 ± 0.1% | 204.50 ± 0.1% | 11.70 ± 27.7% | 590.81 ± 1.5% | 543.14 ± 0.4% | 16992.84 ± 0.6% | 134.49 ± 0.2% | 0.73 | 1.00 | 11.48 | 0.23 |
| other: a Greek word | 8 | 637.87 ± 0.4% | 820.62 ± 0.7% | 1355.32 ± 0.9% | 24.21 ± 28.8% | 1808.36 ± 2.1% | 2273.95 ± 0.4% | refused | 640.44 ± 0.6% | 0.78 | 1.00 | 26.35 | 0.35 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22330.84 ± 0.2% | not timed | not timed | 17736.96 ± 0.1% | 3147.22 ± 16.9% | not timed | not timed | 22342.90 ± 0.1% | | 1.00 | 1.26 | 7.10 |
| 01-literal/sherlock-casei-en | 522 | 14037.57 ± 0.1% | not timed | not timed | 3617.19 ± 0.1% | 41.92 ± 0.3% | not timed | not timed | 14036.46 ± 0.2% | | 1.00 | 3.88 | 334.90 |
| 01-literal/sherlock-ru | 724 | 22341.64 ± 0.3% | not timed | not timed | 17952.94 ± 0.1% | 1901.51 ± 6.8% | not timed | not timed | 22357.55 ± 0.1% | | 1.00 | 1.24 | 11.75 |
| 01-literal/sherlock-casei-ru | 746 | 6190.84 ± 0.3% | not timed | not timed | 3396.16 ± 0.4% | 42.37 ± 0.5% | not timed | not timed | 6189.55 ± 0.3% | | 1.00 | 1.82 | 146.12 |
| 01-literal/sherlock-zh | 30 | 22958.54 ± 0.1% | not timed | not timed | 19807.09 ± 0.1% | 2999.34 ± 1.2% | not timed | not timed | 22962.15 ± 0.1% | | 1.00 | 1.16 | 7.65 |
| 02-literal-alternate/sherlock-en | 714 | 6912.23 ± 1.1% | not timed | not timed | 3810.06 ± 0.1% | 22.68 ± 4.4% | not timed | not timed | 6913.15 ± 0.5% | | 1.00 | 1.81 | 304.75 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2492.09 ± 14.8% | not timed | not timed | 797.54 ± 0.4% | 14.27 ± 0.3% | not timed | not timed | 2492.21 ± 7.4% | | 1.00 | 3.12 | 174.67 |
| 02-literal-alternate/sherlock-ru | 899 | 5791.50 ± 0.7% | not timed | not timed | 3193.92 ± 1.4% | 29.89 ± 0.9% | not timed | not timed | 5805.24 ± 0.3% | | 1.00 | 1.81 | 193.78 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2162.29 ± 6.3% | not timed | not timed | 1274.57 ± 0.8% | 11.93 ± 0.6% | not timed | not timed | 2203.66 ± 1.9% | | 0.98 | 1.70 | 181.29 |
| 02-literal-alternate/sherlock-zh | 207 | 7624.32 ± 0.3% | not timed | not timed | 3969.37 ± 0.2% | 42.20 ± 0.2% | not timed | not timed | 7627.61 ± 0.1% | | 1.00 | 1.92 | 180.68 |
| 03-date/ascii | 111817 | 142.60 ± 0.5% | not timed | not timed | 106.08 ± 0.2% | 0.30 ± 0.1% | not timed | not timed | 142.22 ± 0.5% | | 1.00 | 1.34 | 479.59 |
| 04-ruff-noqa/real | 84 | 545.21 ± 0.3% | not timed | not timed | 510.69 ± 0.2% | 23.46 ± 1.4% | not timed | not timed | 542.04 ± 0.3% | | 1.01 | 1.07 | 23.24 |
| 04-ruff-noqa/tweaked | 44 | 1015.64 ± 5.0% | not timed | not timed | 509.85 ± 1.4% | 474.09 ± 0.7% | not timed | not timed | 1017.06 ± 3.1% | | 1.00 | 1.99 | 2.14 |
| 05-lexer-veryl/single | 124800 | 6.97 ± 0.8% | not timed | not timed | 6.63 ± 0.9% | 0.30 ± 6.1% | not timed | not timed | 6.97 ± 0.7% | | 1.00 | 1.05 | 22.96 |
| 06-cloud-flare-redos/original | 107 | 471.74 ± 0.2% | not timed | not timed | 231.09 ± 0.1% | 29.09 ± 0.9% | not timed | not timed | 467.75 ± 0.4% | | 1.01 | 2.04 | 16.22 |
| 06-cloud-flare-redos/simplified-short | 102 | 472.00 ± 0.5% | not timed | not timed | 236.72 ± 0.1% | 31.25 ± 1.0% | not timed | not timed | 466.07 ± 0.3% | | 1.01 | 1.99 | 15.10 |
| 06-cloud-flare-redos/simplified-long | 10000 | 579.84 ± 0.7% | not timed | not timed | 264.18 ± 0.3% | 32.89 ± 0.9% | not timed | not timed | 579.95 ± 1.7% | | 1.00 | 2.19 | 17.63 |
| 07-unicode-character-data/parse-line | 558784 | 286.79 ± 1.3% | not timed | not timed | 207.28 ± 0.1% | 57.58 ± 4.2% | not timed | not timed | 285.81 ± 0.7% | | 1.00 | 1.38 | 4.98 |
| 08-words/all-english | 56691 | 144.16 ± 1.0% | not timed | not timed | 86.54 ± 0.4% | 16.28 ± 6.5% | not timed | not timed | 142.93 ± 1.0% | | 1.01 | 1.67 | 8.86 |
| 08-words/long-english | 839 | 638.23 ± 0.3% | not timed | not timed | 579.14 ± 0.5% | 42.26 ± 0.7% | not timed | not timed | 639.57 ± 0.3% | | 1.00 | 1.10 | 15.10 |
| 09-aws-keys/full | 0 | 1086.26 ± 0.4% | not timed | not timed | 568.60 ± 0.2% | 77.24 ± 0.3% | not timed | not timed | 1079.63 ± 0.6% | | 1.01 | 1.91 | 14.06 |
| 09-aws-keys/quick | 0 | 1234.94 ± 3.9% | not timed | not timed | 1059.88 ± 3.6% | 548.13 ± 1.1% | not timed | not timed | 1229.11 ± 3.7% | | 1.00 | 1.17 | 2.25 |
| 10-bounded-repeat/letters-en | 1833 | 686.00 ± 1.4% | not timed | not timed | 578.46 ± 1.7% | 26.54 ± 1.3% | not timed | not timed | 689.66 ± 1.4% | | 0.99 | 1.19 | 25.84 |
| 10-bounded-repeat/letters-ru | 3475 | 566.34 ± 3.1% | not timed | not timed | 530.16 ± 8.8% | 28.23 ± 23.8% | not timed | not timed | 569.49 ± 2.6% | | 0.99 | 1.07 | 20.06 |
| 10-bounded-repeat/context | 53 | 137.59 ± 3.1% | not timed | not timed | 80.09 ± 1.9% | 26.45 ± 2.2% | not timed | not timed | 137.32 ± 2.1% | | 1.00 | 1.72 | 5.20 |
| 10-bounded-repeat/capitals | 11 | 652.27 ± 6.2% | not timed | not timed | 589.22 ± 0.9% | 46.32 ± 0.5% | not timed | not timed | 655.49 ± 8.2% | | 1.00 | 1.11 | 14.08 |
| 11-unstructured-to-json/extract | 600 | 114.94 ± 0.3% | not timed | not timed | 87.50 ± 0.3% | 58.97 ± 1.1% | not timed | not timed | 114.84 ± 0.3% | | 1.00 | 1.31 | 1.95 |
| 12-dictionary/single | 1 | 583.78 ± 2.1% | not timed | not timed | 547.67 ± 0.3% | 0.58 ± 0.2% | not timed | not timed | 584.40 ± 2.4% | | 1.00 | 1.07 | 1012.14 |
| 14-quadratic/1x | 100 | 33.15 ± 0.6% | not timed | not timed | 12.37 ± 0.1% | 1.17 ± 1.1% | not timed | not timed | 33.06 ± 0.5% | | 1.00 | 2.68 | 28.36 |
| 14-quadratic/2x | 200 | 30.21 ± 1.3% | not timed | not timed | 6.16 ± 0.2% | 0.63 ± 1.0% | not timed | not timed | 30.18 ± 1.4% | | 1.00 | 4.90 | 47.85 |
| 14-quadratic/10x | 1000 | 17.64 ± 0.4% | not timed | not timed | 1.20 ± 0.2% | 0.14 ± 1.0% | not timed | not timed | 17.63 ± 0.6% | | 1.00 | 14.68 | 129.59 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.41 ± 0.8% | not timed | not timed | 0.39 ± 0.6% | 0.75 ± 1.3% | not timed | not timed | 1.40 ± 0.8% | | 1.01 | 3.59 | 1.89 |
| 04-ruff-noqa/compile-real | 1 | 136.82 ± 0.3% | not timed | not timed | 16.18 ± 0.5% | 193.89 ± 1.5% | not timed | not timed | 137.27 ± 0.8% | | 1.00 | 8.46 | 0.71 |
| 05-lexer-veryl/compile-single | 1 | 17.30 ± 1.2% | not timed | not timed | 3.12 ± 0.6% | 9.09 ± 1.3% | not timed | not timed | 17.35 ± 1.2% | | 1.00 | 5.55 | 1.90 |
| 07-unicode-character-data/compile | 1 | 146.22 ± 0.4% | not timed | not timed | 32.63 ± 0.3% | 49.91 ± 2.2% | not timed | not timed | 146.20 ± 0.3% | | 1.00 | 4.48 | 2.93 |
| 09-aws-keys/compile-full | 1 | 69.75 ± 0.4% | not timed | not timed | 9.73 ± 0.7% | 31.99 ± 2.0% | not timed | not timed | 69.30 ± 0.3% | | 1.01 | 7.17 | 2.18 |
| 09-aws-keys/compile-quick | 1 | 240.40 ± 1.5% | not timed | not timed | 58.22 ± 0.3% | 181.45 ± 1.2% | not timed | not timed | 239.52 ± 0.3% | | 1.00 | 4.13 | 1.32 |
| 10-bounded-repeat/compile-context | 1 | 91.89 ± 1.0% | not timed | not timed | 12.72 ± 0.3% | 21.56 ± 2.1% | not timed | not timed | 92.59 ± 0.5% | | 0.99 | 7.22 | 4.26 |
| 10-bounded-repeat/compile-capitals | 1 | 106.82 ± 0.3% | not timed | not timed | 9.26 ± 0.4% | 31.84 ± 2.6% | not timed | not timed | 107.00 ± 0.8% | | 1.00 | 11.53 | 3.36 |
| 11-unstructured-to-json/compile | 1 | 224.89 ± 1.0% | not timed | not timed | 51.25 ± 0.5% | 94.45 ± 1.2% | not timed | not timed | 225.15 ± 0.3% | | 1.00 | 4.39 | 2.38 |
| 12-dictionary/compile-single | 1 | 0.41 ± 1.3% | not timed | not timed | 0.08 ± 0.6% | 0.13 ± 15.7% | not timed | not timed | 0.41 ± 3.9% | | 1.00 | 5.25 | 3.09 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.88 ± 0.5% | not timed | not timed | 7.76 ± 0.6% | 0.71 ± 11.3% | not timed | not timed | 9.87 ± 0.6% | | 1.00 | 1.27 | 13.82 |
| dictionary/search/english-10 | 690 | 468.23 ± 6.6% | not timed | not timed | 192.89 ± 4.1% | 0.01 ± 0.3% | not timed | not timed | 468.42 ± 6.7% | | 1.00 | 2.43 | 40276.26 |
| dictionary/search/english-15 | 15 | 585.03 ± 1.6% | not timed | not timed | 543.91 ± 0.2% | 0.56 ± 0.6% | not timed | not timed | 585.20 ± 1.8% | | 1.00 | 1.08 | 1047.33 |
| folly/awyer-inn-busted | 1 | 32972.82 ± 0.5% | not timed | not timed | 149.26 ± 0.0% | 58.57 ± 0.3% | not timed | not timed | 32984.54 ± 0.5% | | 1.00 | 220.91 | 562.93 |
| folly/literal-never-match-rare | 0 | 24543.46 ± 0.8% | not timed | not timed | 20315.64 ± 0.7% | 38853.39 ± 0.6% | not timed | not timed | 24671.03 ± 1.4% | | 0.99 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 15055.83 ± 8.5% | not timed | not timed | 20296.17 ± 0.3% | 2038.30 ± 1.0% | not timed | not timed | 15259.53 ± 6.5% | | 0.99 | 0.74 | 7.39 |
| folly/literal-never-match-tricksy | 1 | 11224.23 ± 0.2% | not timed | not timed | 5875.85 ± 0.2% | 2474.78 ± 2.2% | not timed | not timed | 11225.92 ± 0.1% | | 1.00 | 1.91 | 4.54 |
| grep/every-line | 239963 | 1486.35 ± 3.0% | not timed | not timed | 1054.74 ± 0.2% | 438.63 ± 17.7% | not timed | not timed | 1476.77 ± 0.6% | | 1.01 | 1.41 | 3.39 |
| grep/long-words-ascii | 5073 | 584.51 ± 0.1% | not timed | not timed | 497.61 ± 0.3% | 60.00 ± 7.2% | not timed | not timed | 581.24 ± 0.3% | | 1.01 | 1.17 | 9.74 |
| imported/leipzig/twain | 811 | 22498.11 ± 1.3% | not timed | not timed | 19789.77 ± 0.9% | 12549.34 ± 9.8% | not timed | not timed | 22647.36 ± 0.5% | | 0.99 | 1.14 | 1.79 |
| imported/leipzig/twain-insensitive | 965 | 10108.91 ± 4.1% | not timed | not timed | 3986.68 ± 0.6% | 52.33 ± 0.1% | not timed | not timed | 10244.85 ± 2.1% | | 0.99 | 2.54 | 193.16 |
| imported/leipzig/shing | 1540 | 17000.50 ± 6.4% | not timed | not timed | 14392.41 ± 0.6% | 44.46 ± 0.4% | not timed | not timed | 17551.20 ± 5.3% | | 0.97 | 1.18 | 382.36 |
| imported/leipzig/huck-saw | 262 | 7818.85 ± 3.8% | not timed | not timed | 5255.23 ± 1.1% | 42.70 ± 6.9% | not timed | not timed | 7983.03 ± 2.3% | | 0.98 | 1.49 | 183.09 |
| imported/leipzig/word-ending-nn | 262 | 612.59 ± 1.2% | not timed | not timed | 589.51 ± 0.3% | 33.47 ± 0.3% | not timed | not timed | 618.14 ± 1.2% | | 0.99 | 1.04 | 18.30 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11453.79 ± 1.3% | not timed | not timed | 4700.91 ± 0.2% | 14.38 ± 0.1% | not timed | not timed | 11325.42 ± 1.9% | | 1.01 | 2.44 | 796.30 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7462.94 ± 3.7% | not timed | not timed | 5160.45 ± 1.0% | 22.84 ± 7.3% | not timed | not timed | 7598.59 ± 2.2% | | 0.98 | 1.45 | 326.78 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4068.24 ± 1.5% | not timed | not timed | 503.91 ± 0.7% | 14.20 ± 0.1% | not timed | not timed | 4095.11 ± 1.5% | | 0.99 | 8.07 | 286.44 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7105.30 ± 3.8% | not timed | not timed | 591.57 ± 0.5% | 14.70 ± 0.3% | not timed | not timed | 7207.75 ± 3.8% | | 0.99 | 12.01 | 483.19 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6938.26 ± 3.7% | not timed | not timed | 588.42 ± 3.0% | 12.33 ± 0.4% | not timed | not timed | 6919.25 ± 2.8% | | 1.00 | 11.79 | 562.92 |
| imported/leipzig/tom-river | 2 | 6208.69 ± 2.4% | not timed | not timed | 4872.64 ± 2.9% | 41.31 ± 0.1% | not timed | not timed | 6294.27 ± 3.3% | | 0.99 | 1.27 | 150.28 |
| imported/leipzig/ing | 78424 | 604.69 ± 1.0% | not timed | not timed | 547.41 ± 0.6% | 35.66 ± 3.7% | not timed | not timed | 604.95 ± 0.8% | | 1.00 | 1.10 | 16.96 |
| imported/leipzig/ing-whitespace | 55248 | 1967.36 ± 1.2% | not timed | not timed | 2238.22 ± 1.0% | 27.28 ± 3.2% | not timed | not timed | 1969.04 ± 0.5% | | 1.00 | 0.88 | 72.11 |
| imported/leipzig/awyer-inn | 209 | 6065.44 ± 2.8% | not timed | not timed | 3990.77 ± 2.1% | 29.83 ± 2.4% | not timed | not timed | 6062.33 ± 3.4% | | 1.00 | 1.52 | 203.35 |
| imported/leipzig/quotes-bounded | 8886 | 2547.64 ± 1.2% | not timed | not timed | 3040.88 ± 2.3% | 48.57 ± 1.7% | not timed | not timed | 2536.33 ± 1.2% | | 1.00 | 0.84 | 52.45 |
| imported/leipzig/non-ascii-alternate | 2 | 12071.54 ± 4.1% | not timed | not timed | 5247.56 ± 1.9% | 66.56 ± 0.9% | not timed | not timed | 12188.33 ± 3.6% | | 0.99 | 2.30 | 181.37 |
| imported/leipzig/math-symbols | 69 | 2696.16 ± 2.2% | not timed | not timed | 588.18 ± 2.2% | 45.88 ± 0.9% | not timed | not timed | 2690.42 ± 3.5% | | 1.00 | 4.58 | 58.77 |
| imported/leipzig/bounded-strings-ending-z | 0 | 607.02 ± 1.1% | not timed | not timed | 589.57 ± 3.9% | 30.66 ± 0.6% | not timed | not timed | 617.19 ± 2.2% | | 0.98 | 1.03 | 19.80 |
| imported/lh3lh3-reb/uri | 17549 | 1200.01 ± 0.7% | not timed | not timed | 1196.01 ± 1.9% | 36.10 ± 2.8% | not timed | not timed | 1198.41 ± 0.6% | | 1.00 | 1.00 | 33.24 |
| imported/lh3lh3-reb/email | 15057 | 1594.70 ± 1.3% | not timed | not timed | 1246.60 ± 0.2% | 39.61 ± 2.6% | not timed | not timed | 1587.80 ± 1.2% | | 1.00 | 1.28 | 40.26 |
| imported/lh3lh3-reb/date | 668 | 1308.98 ± 1.0% | not timed | not timed | 1106.75 ± 0.2% | 61.32 ± 3.9% | not timed | not timed | 1305.34 ± 1.0% | | 1.00 | 1.18 | 21.35 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 762.55 ± 0.2% | not timed | not timed | 439.64 ± 0.3% | 19.94 ± 1.2% | not timed | not timed | 757.41 ± 1.0% | | 1.01 | 1.73 | 38.24 |
| imported/mariomka/email | 92 | 31743.79 ± 3.1% | not timed | not timed | 33318.24 ± 2.3% | 42.34 ± 0.1% | not timed | not timed | 32325.38 ± 1.7% | | 0.98 | 0.95 | 749.80 |
| imported/mariomka/uri | 5301 | 6221.65 ± 0.8% | not timed | not timed | 6426.46 ± 0.6% | 42.65 ± 0.1% | not timed | not timed | 6174.58 ± 1.6% | | 1.01 | 0.97 | 145.88 |
| imported/mariomka/ip | 5 | 2889.86 ± 3.2% | not timed | not timed | 3063.45 ± 0.2% | 27.71 ± 0.1% | not timed | not timed | 2898.23 ± 5.0% | | 1.00 | 0.94 | 104.29 |
| imported/rsc/no-exponential | 0 | 824.50 ± 0.1% | not timed | not timed | 375.27 ± 0.0% | 29.59 ± 0.3% | not timed | not timed | 820.21 ± 0.2% | | 1.01 | 2.20 | 27.86 |
| imported/rsc/literal | 1 | 3163.15 ± 1.5% | not timed | not timed | 1801.75 ± 0.1% | 263.78 ± 18.7% | not timed | not timed | 3040.28 ± 6.2% | | 1.04 | 1.76 | 11.99 |
| imported/rsc/not-literal | 2 | 1175.65 ± 1.4% | not timed | not timed | 950.30 ± 0.2% | 59.24 ± 9.9% | not timed | not timed | 1131.29 ± 0.6% | | 1.04 | 1.24 | 19.85 |
| imported/rsc/match-class | 1 | 2299.04 ± 0.2% | not timed | not timed | 2115.31 ± 0.1% | 76.00 ± 0.6% | not timed | not timed | 2242.33 ± 6.0% | | 1.03 | 1.09 | 30.25 |
| imported/rsc/match-class-in-range | 1 | 2297.55 ± 1.3% | not timed | not timed | 2751.50 ± 0.1% | 77.95 ± 7.3% | not timed | not timed | 2271.30 ± 1.3% | | 1.01 | 0.84 | 29.48 |
| imported/rsc/match-class-unicode | 1 | 596.91 ± 0.2% | not timed | not timed | 512.98 ± 0.2% | 86.62 ± 0.2% | not timed | not timed | 594.89 ± 0.1% | | 1.00 | 1.16 | 6.89 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1867.89 ± 5.6% | not timed | not timed | 1034.31 ± 0.1% | 312.28 ± 0.5% | not timed | not timed | 1819.40 ± 0.8% | | 1.03 | 1.81 | 5.98 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28002.03 ± 0.1% | not timed | not timed | 15446.43 ± 0.1% | 4638.14 ± 0.5% | not timed | not timed | 27472.82 ± 0.1% | | 1.02 | 1.81 | 6.04 |
| imported/rsc/anchored-literal-short-match | 4 | 947.94 ± 6.3% | not timed | not timed | 510.78 ± 0.1% | 111.21 ± 9.5% | not timed | not timed | 917.47 ± 0.6% | | 1.03 | 1.86 | 8.52 |
| imported/rsc/anchored-literal-long-match | 4 | 14101.69 ± 1.3% | not timed | not timed | 7651.58 ± 0.1% | 1580.25 ± 2.3% | not timed | not timed | 13925.41 ± 5.7% | | 1.01 | 1.84 | 8.92 |
| imported/rsc/one-pass-short | 17 | 528.43 ± 1.7% | not timed | not timed | 234.74 ± 0.1% | 41.58 ± 16.9% | not timed | not timed | 500.88 ± 7.5% | | 1.06 | 2.25 | 12.71 |
| imported/rsc/one-pass-short-not | 17 | 311.95 ± 8.9% | not timed | not timed | 254.18 ± 0.2% | 39.78 ± 15.0% | not timed | not timed | 304.43 ± 2.2% | | 1.02 | 1.23 | 7.84 |
| imported/rsc/one-pass-long-prefix | 26 | 484.48 ± 2.2% | not timed | not timed | 292.51 ± 0.2% | 125.51 ± 7.5% | not timed | not timed | 479.06 ± 1.5% | | 1.01 | 1.66 | 3.86 |
| imported/rsc/one-pass-long-prefix-not | 26 | 484.46 ± 1.4% | not timed | not timed | 288.84 ± 0.2% | 88.99 ± 12.3% | not timed | not timed | 468.55 ± 6.9% | | 1.03 | 1.68 | 5.44 |
| imported/rsc/long-needle1 | 31 | 24573.19 ± 0.1% | not timed | not timed | 20305.43 ± 0.1% | 5.10 ± 0.2% | not timed | not timed | 24569.51 ± 0.1% | | 1.00 | 1.21 | 4815.46 |
| imported/rsc/long-needle2 | 31 | 24578.76 ± 0.0% | not timed | not timed | 297.87 ± 0.1% | 5.11 ± 0.4% | not timed | not timed | 24571.72 ± 1.1% | | 1.00 | 82.52 | 4809.22 |
| imported/rsc/easy0-32 | 26 | 1863.52 ± 1.4% | not timed | not timed | 1833.03 ± 0.1% | 185.36 ± 9.0% | not timed | not timed | 1785.02 ± 5.1% | | 1.04 | 1.02 | 10.05 |
| imported/rsc/easy0-1k | 26 | 16077.63 ± 1.9% | not timed | not timed | 13671.29 ± 0.1% | 2528.61 ± 15.7% | not timed | not timed | 15619.77 ± 0.8% | | 1.03 | 1.18 | 6.36 |
| imported/rsc/easy0-32k | 26 | 24352.66 ± 5.8% | not timed | not timed | 20112.35 ± 0.0% | 21978.41 ± 15.2% | not timed | not timed | 24317.20 ± 0.0% | | 1.00 | 1.21 | 1.11 |
| imported/rsc/easy0-1mb | 26 | 24732.61 ± 0.1% | not timed | not timed | 20412.80 ± 0.0% | 39528.91 ± 0.1% | not timed | not timed | 24739.00 ± 0.2% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 896.29 ± 1.4% | not timed | not timed | 696.31 ± 0.1% | 178.39 ± 8.5% | not timed | not timed | 873.98 ± 1.7% | | 1.03 | 1.29 | 5.02 |
| imported/rsc/easy1-1k | 19 | 18115.67 ± 8.1% | not timed | not timed | 14274.03 ± 0.1% | 3025.73 ± 8.6% | not timed | not timed | 17862.40 ± 1.6% | | 1.01 | 1.27 | 5.99 |
| imported/rsc/easy1-32k | 19 | 575243.81 ± 1.8% | not timed | not timed | 445415.65 ± 0.2% | 23325.61 ± 22.0% | not timed | not timed | 556492.45 ± 2.3% | | 1.03 | 1.29 | 24.66 |
| imported/rsc/easy1-1mb | 19 | 18438065.07 ± 0.2% | not timed | not timed | 14349742.05 ± 0.1% | 39571.02 ± 1.0% | not timed | not timed | 17938184.40 ± 0.5% | | 1.03 | 1.28 | 465.95 |
| imported/rsc/medium-32 | 27 | 810.90 ± 5.9% | not timed | not timed | 635.76 ± 1.2% | 91.83 ± 5.2% | not timed | not timed | 794.70 ± 0.7% | | 1.02 | 1.28 | 8.83 |
| imported/rsc/medium-1k | 27 | 14531.18 ± 0.5% | not timed | not timed | 12170.93 ± 0.1% | 92.13 ± 1.6% | not timed | not timed | 14202.35 ± 0.8% | | 1.02 | 1.19 | 157.72 |
| imported/rsc/medium-32k | 27 | 452396.85 ± 0.4% | not timed | not timed | 378883.58 ± 0.0% | 64.32 ± 0.3% | not timed | not timed | 441950.69 ± 0.6% | | 1.02 | 1.19 | 7033.04 |
| imported/rsc/medium-1mb | 27 | 14524628.44 ± 0.3% | not timed | not timed | 11941006.79 ± 0.1% | 64.50 ± 0.2% | not timed | not timed | 14166183.71 ± 0.6% | | 1.03 | 1.22 | 225195.87 |
| imported/rsc/hard-32 | 58 | 437.79 ± 4.4% | not timed | not timed | 407.24 ± 0.2% | 62.67 ± 5.9% | not timed | not timed | 430.34 ± 1.0% | | 1.02 | 1.08 | 6.99 |
| imported/rsc/hard-1k | 27 | 14141.77 ± 1.1% | not timed | not timed | 12177.54 ± 0.2% | 52.41 ± 1.0% | not timed | not timed | 13667.13 ± 0.0% | | 1.03 | 1.16 | 269.85 |
| imported/rsc/hard-32k | 27 | 440219.31 ± 0.1% | not timed | not timed | 377753.61 ± 0.1% | 39.16 ± 0.1% | not timed | not timed | 426218.06 ± 0.4% | | 1.03 | 1.17 | 11241.55 |
| imported/rsc/hard-1mb | 51 | 8696494.08 ± 0.0% | not timed | not timed | 8037798.43 ± 0.2% | 39.24 ± 0.2% | not timed | not timed | 8494616.93 ± 0.3% | | 1.02 | 1.08 | 221601.78 |
| imported/rsc/reallyhard0-32 | 58 | 296.50 ± 8.0% | not timed | not timed | 255.33 ± 0.2% | 62.99 ± 2.7% | not timed | not timed | 295.64 ± 0.3% | | 1.00 | 1.16 | 4.71 |
| imported/rsc/reallyhard0-1k | 27 | 614.34 ± 0.3% | not timed | not timed | 571.55 ± 0.2% | 52.20 ± 0.3% | not timed | not timed | 611.17 ± 0.0% | | 1.01 | 1.07 | 11.77 |
| imported/rsc/reallyhard0-32k | 27 | 623.14 ± 0.2% | not timed | not timed | 590.53 ± 0.3% | 39.18 ± 0.1% | not timed | not timed | 619.16 ± 0.2% | | 1.01 | 1.06 | 15.90 |
| imported/rsc/reallyhard0-1mb | 51 | 573.31 ± 0.0% | not timed | not timed | 593.28 ± 0.2% | 39.25 ± 0.1% | not timed | not timed | 614.34 ± 0.1% | | 0.93 | 0.97 | 14.61 |
| imported/rsc/reallyreallyhard0-32 | 47 | 331.37 ± 1.6% | not timed | not timed | 218.37 ± 0.1% | 79.95 ± 7.1% | not timed | not timed | 331.21 ± 1.5% | | 1.00 | 1.52 | 4.14 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8054.74 ± 0.1% | not timed | not timed | 6786.53 ± 0.1% | 44.25 ± 0.5% | not timed | not timed | 8003.25 ± 0.1% | | 1.01 | 1.19 | 182.04 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23164.61 ± 0.0% | not timed | not timed | 19219.94 ± 0.2% | 33.47 ± 0.1% | not timed | not timed | 23219.68 ± 0.1% | | 1.00 | 1.21 | 692.15 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24659.32 ± 0.0% | not timed | not timed | 20327.94 ± 0.1% | 33.45 ± 0.1% | not timed | not timed | 24659.01 ± 0.0% | | 1.00 | 1.21 | 737.12 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 324.87 ± 1.5% | not timed | not timed | 236.74 ± 2.1% | 80.11 ± 7.7% | not timed | not timed | 324.83 ± 2.0% | | 1.00 | 1.37 | 4.06 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6933.80 ± 0.0% | not timed | not timed | 7302.28 ± 0.0% | 44.41 ± 0.4% | not timed | not timed | 6855.02 ± 0.3% | | 1.01 | 0.95 | 156.14 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22772.18 ± 0.0% | not timed | not timed | 19254.62 ± 0.1% | 33.51 ± 0.1% | not timed | not timed | 22846.02 ± 0.0% | | 1.00 | 1.18 | 679.64 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24624.16 ± 0.1% | not timed | not timed | 20331.73 ± 0.2% | 33.52 ± 0.0% | not timed | not timed | 24619.84 ± 0.0% | | 1.00 | 1.21 | 734.71 |
| imported/sherlock/name-sherlock | 776 | 21968.05 ± 5.2% | not timed | not timed | 19087.38 ± 0.2% | 11712.04 ± 8.5% | not timed | not timed | 22382.51 ± 2.0% | | 0.98 | 1.15 | 1.88 |
| imported/sherlock/name-holmes | 2766 | 15965.28 ± 4.7% | not timed | not timed | 16505.37 ± 0.6% | 4191.86 ± 5.0% | not timed | not timed | 16495.64 ± 4.9% | | 0.97 | 0.97 | 3.81 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22507.39 ± 1.8% | not timed | not timed | 19182.55 ± 0.1% | 10272.91 ± 22.8% | not timed | not timed | 22503.16 ± 0.2% | | 1.00 | 1.17 | 2.19 |
| imported/sherlock/name-sherlock-casei | 816 | 15191.32 ± 0.1% | not timed | not timed | 3866.08 ± 0.0% | 41.98 ± 0.1% | not timed | not timed | 15192.76 ± 0.1% | | 1.00 | 3.93 | 361.88 |
| imported/sherlock/name-holmes-casei | 2802 | 10745.54 ± 0.1% | not timed | not timed | 3305.37 ± 0.1% | 52.90 ± 0.7% | not timed | not timed | 10746.60 ± 0.0% | | 1.00 | 3.25 | 203.11 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12936.78 ± 0.0% | not timed | not timed | 3831.47 ± 0.0% | 41.92 ± 0.3% | not timed | not timed | 12939.37 ± 0.0% | | 1.00 | 3.38 | 308.63 |
| imported/sherlock/name-whitespace | 1461 | 18055.36 ± 6.7% | not timed | not timed | 15989.39 ± 0.1% | 8995.96 ± 11.3% | not timed | not timed | 17966.31 ± 6.7% | | 1.00 | 1.13 | 2.01 |
| imported/sherlock/name-alt1 | 1142 | 11469.42 ± 0.1% | not timed | not timed | 19755.60 ± 0.2% | 5697.78 ± 26.6% | not timed | not timed | 11460.16 ± 2.2% | | 1.00 | 0.58 | 2.01 |
| imported/sherlock/name-alt2 | 3542 | 9728.57 ± 0.1% | not timed | not timed | 3706.37 ± 0.2% | 41.44 ± 3.9% | not timed | not timed | 9725.93 ± 0.1% | | 1.00 | 2.62 | 234.76 |
| imported/sherlock/name-alt3 | 4507 | 6509.17 ± 0.6% | not timed | not timed | 3609.26 ± 0.1% | 13.43 ± 0.1% | not timed | not timed | 6506.89 ± 0.1% | | 1.00 | 1.80 | 484.62 |
| imported/sherlock/name-alt3-casei | 4593 | 2034.25 ± 12.1% | not timed | not timed | 334.63 ± 0.4% | 8.61 ± 3.8% | not timed | not timed | 2026.45 ± 8.0% | | 1.00 | 6.08 | 236.27 |
| imported/sherlock/name-alt4 | 3686 | 7307.39 ± 0.2% | not timed | not timed | 3931.24 ± 0.8% | 42.88 ± 4.5% | not timed | not timed | 7291.58 ± 0.1% | | 1.00 | 1.86 | 170.43 |
| imported/sherlock/name-alt4-casei | 4254 | 4067.75 ± 3.1% | not timed | not timed | 2871.36 ± 0.8% | 25.28 ± 0.1% | not timed | not timed | 4049.88 ± 1.5% | | 1.00 | 1.42 | 160.88 |
| imported/sherlock/name-alt5 | 4028 | 6821.26 ± 0.1% | not timed | not timed | 3664.48 ± 0.1% | 29.78 ± 4.6% | not timed | not timed | 6820.93 ± 0.1% | | 1.00 | 1.86 | 229.07 |
| imported/sherlock/name-alt5-casei | 4104 | 5017.22 ± 2.2% | not timed | not timed | 2411.19 ± 0.3% | 18.32 ± 0.1% | not timed | not timed | 5006.35 ± 0.7% | | 1.00 | 2.08 | 273.83 |
| imported/sherlock/no-match-uncommon | 0 | 24722.48 ± 0.1% | not timed | not timed | 20393.87 ± 0.1% | 36114.99 ± 0.1% | not timed | not timed | 24723.24 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23297.42 ± 0.1% | not timed | not timed | 20391.63 ± 0.1% | 1216.71 ± 1.0% | not timed | not timed | 23302.85 ± 0.0% | | 1.00 | 1.14 | 19.15 |
| imported/sherlock/no-match-really-common | 0 | 18797.71 ± 0.0% | not timed | not timed | 20140.83 ± 3.0% | 1226.19 ± 0.4% | not timed | not timed | 18802.34 ± 0.1% | | 1.00 | 0.93 | 15.33 |
| imported/sherlock/the-lower | 21654 | 2365.54 ± 3.3% | not timed | not timed | 2951.00 ± 4.0% | 279.97 ± 21.8% | not timed | not timed | 2376.66 ± 5.5% | | 1.00 | 0.80 | 8.45 |
| imported/sherlock/the-upper | 2223 | 13674.58 ± 1.2% | not timed | not timed | 15326.51 ± 1.2% | 3137.00 ± 20.2% | not timed | not timed | 13747.09 ± 1.0% | | 0.99 | 0.89 | 4.36 |
| imported/sherlock/the-casei | 23961 | 2056.73 ± 5.0% | not timed | not timed | 1375.63 ± 0.1% | 48.19 ± 50.2% | not timed | not timed | 2064.92 ± 2.5% | | 1.00 | 1.50 | 42.68 |
| imported/sherlock/everything-greedy | 581881 | 312.95 ± 0.7% | not timed | not timed | 192.16 ± 0.1% | 33.88 ± 28.3% | not timed | not timed | 313.36 ± 0.6% | | 1.00 | 1.63 | 9.24 |
| imported/sherlock/everything-greedy-nl | 594933 | 509.19 ± 0.1% | not timed | not timed | 244.69 ± 0.1% | 45.10 ± 0.1% | not timed | not timed | 508.88 ± 0.2% | | 1.00 | 2.08 | 11.29 |
| imported/sherlock/letters | 447175 | 66.93 ± 1.0% | not timed | not timed | 36.93 ± 0.2% | 8.40 ± 32.5% | not timed | not timed | 66.79 ± 0.3% | | 1.00 | 1.81 | 7.96 |
| imported/sherlock/letters-upper | 14180 | 469.93 ± 3.1% | not timed | not timed | 365.22 ± 0.4% | 35.40 ± 32.4% | not timed | not timed | 477.28 ± 1.2% | | 0.98 | 1.29 | 13.27 |
| imported/sherlock/letters-lower | 432995 | 67.92 ± 0.2% | not timed | not timed | 37.95 ± 0.1% | 8.66 ± 6.0% | not timed | not timed | 67.64 ± 0.9% | | 1.00 | 1.79 | 7.84 |
| imported/sherlock/words | 447639 | 110.21 ± 1.0% | not timed | not timed | 88.73 ± 0.2% | 18.34 ± 12.0% | not timed | not timed | 109.97 ± 1.6% | | 1.00 | 1.24 | 6.01 |
| imported/sherlock/before-holmes | 4073 | 11962.34 ± 0.1% | not timed | not timed | 10796.74 ± 0.2% | 31.22 ± 0.2% | not timed | not timed | 11931.80 ± 0.1% | | 1.00 | 1.11 | 383.15 |
| imported/sherlock/before-after-holmes | 2593 | 11991.71 ± 0.1% | not timed | not timed | 11775.22 ± 1.0% | 31.29 ± 0.5% | not timed | not timed | 11966.85 ± 0.1% | | 1.00 | 1.02 | 383.20 |
| imported/sherlock/holmes-cochar-watson | 150 | 5928.81 ± 0.4% | not timed | not timed | 3491.91 ± 0.2% | 41.05 ± 4.2% | not timed | not timed | 5960.28 ± 0.2% | | 0.99 | 1.70 | 144.43 |
| imported/sherlock/holmes-coword-watson | 14309 | 1145.38 ± 0.1% | not timed | not timed | 1103.73 ± 0.5% | 9.04 ± 0.5% | not timed | not timed | 1155.14 ± 0.1% | | 0.99 | 1.04 | 126.77 |
| imported/sherlock/quotes | 14437 | 1781.78 ± 5.1% | not timed | not timed | 1878.28 ± 0.9% | 45.22 ± 0.5% | not timed | not timed | 1776.75 ± 3.0% | | 1.00 | 0.95 | 39.40 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20205.19 ± 0.2% | not timed | not timed | 17294.08 ± 0.0% | 50.58 ± 0.2% | not timed | not timed | 20145.48 ± 0.1% | | 1.00 | 1.17 | 399.45 |
| imported/sherlock/word-ending-n | 35297 | 508.38 ± 3.2% | not timed | not timed | 406.11 ± 0.9% | 31.93 ± 28.6% | not timed | not timed | 509.49 ± 3.0% | | 1.00 | 1.25 | 15.92 |
| imported/sherlock/repeated-class-negation | 2130 | 15809.54 ± 0.1% | not timed | not timed | 14023.24 ± 0.1% | 14.44 ± 0.3% | not timed | not timed | 15730.05 ± 0.1% | | 1.01 | 1.13 | 1094.58 |
| imported/sherlock/ing-suffix | 20547 | 580.08 ± 0.9% | not timed | not timed | 507.86 ± 0.8% | 36.77 ± 29.9% | not timed | not timed | 582.16 ± 0.8% | | 1.00 | 1.14 | 15.78 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1894.02 ± 3.0% | not timed | not timed | 3138.07 ± 0.3% | 27.04 ± 0.4% | not timed | not timed | 1897.95 ± 2.6% | | 1.00 | 0.60 | 70.04 |
| opt/accelerate/whole-line | 239963 | 534.60 ± 0.5% | not timed | not timed | 405.43 ± 0.2% | 104.00 ± 15.1% | not timed | not timed | 531.54 ± 0.3% | | 1.01 | 1.32 | 5.14 |
| opt/accelerate/non-dna | 16745 | 424.51 ± 0.5% | not timed | not timed | 410.76 ± 0.1% | 40.23 ± 28.2% | not timed | not timed | 424.19 ± 0.1% | | 1.00 | 1.03 | 10.55 |
| opt/backtrack/words-english | 40536 | 193.43 ± 1.3% | not timed | not timed | 124.90 ± 0.1% | 26.96 ± 7.7% | not timed | not timed | 193.37 ± 1.8% | | 1.00 | 1.55 | 7.18 |
| opt/fixed-length/too-small-ascii | 0 | 1596.80 ± 0.1% | not timed | not timed | 684.11 ± 0.5% | 98.98 ± 0.8% | not timed | not timed | 1595.97 ± 0.3% | | 1.00 | 2.33 | 16.13 |
| opt/fixed-length/too-big-ascii | 0 | 13807.67 ± 1.2% | not timed | not timed | 5913.00 ± 0.5% | 167.94 ± 0.3% | not timed | not timed | 13606.86 ± 0.6% | | 1.01 | 2.34 | 82.22 |
| opt/fixed-length/go33484-1 | 0 | 2650549.31 ± 3.0% | not timed | not timed | 1141606.84 ± 1.1% | 83835.29 ± 0.5% | not timed | not timed | 2637309.41 ± 1.1% | | 1.01 | 2.32 | 31.62 |
| opt/fixed-length/go33484-2 | 0 | 2652922.03 ± 0.2% | not timed | not timed | 1144555.70 ± 0.7% | 38765.84 ± 0.6% | not timed | not timed | 2635373.89 ± 0.5% | | 1.01 | 2.32 | 68.43 |
| opt/fixed-length/go33484-3 | 0 | 265462.70 ± 0.8% | not timed | not timed | 114430.77 ± 0.8% | 988.34 ± 0.2% | not timed | not timed | 265169.24 ± 0.6% | | 1.00 | 2.32 | 268.59 |
| opt/literal-alt/one-pattern | 1 | 644.06 ± 3.8% | not timed | not timed | 565.46 ± 0.1% | 0.57 ± 0.3% | not timed | not timed | 636.41 ± 1.9% | | 1.01 | 1.14 | 1128.56 |
| opt/onepass/fn-predicate | 916 | 496.43 ± 0.4% | not timed | not timed | 396.47 ± 0.3% | 253.92 ± 14.6% | not timed | not timed | 493.30 ± 0.9% | | 1.01 | 1.25 | 1.96 |
| opt/onepass/first-three-words-english | 35128 | 254.33 ± 1.7% | not timed | not timed | 252.75 ± 0.2% | 101.15 ± 9.7% | not timed | not timed | 255.60 ± 5.4% | | 1.00 | 1.01 | 2.51 |
| opt/prefilter/literal-english | 1 | 23826.26 ± 0.2% | not timed | not timed | 20401.52 ± 0.1% | 17548.85 ± 0.1% | not timed | not timed | 23826.33 ± 0.2% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13997.42 ± 0.2% | not timed | not timed | 4083.83 ± 0.1% | 42.39 ± 0.1% | not timed | not timed | 13999.97 ± 0.1% | | 1.00 | 3.43 | 330.19 |
| opt/prefilter/literal-russian | 1 | 24704.90 ± 0.2% | not timed | not timed | 20386.36 ± 0.0% | 3168.26 ± 0.1% | not timed | not timed | 24708.98 ± 0.1% | | 1.00 | 1.21 | 7.80 |
| opt/prefilter/literal-casei-russian | 1 | 8135.34 ± 0.1% | not timed | not timed | 3808.57 ± 0.1% | 42.69 ± 0.1% | not timed | not timed | 8136.04 ± 0.0% | | 1.00 | 2.14 | 190.56 |
| opt/prefilter/rust-functions | 948 | 6931.77 ± 0.7% | not timed | not timed | 10109.57 ± 0.5% | 2144.58 ± 1.5% | not timed | not timed | 6927.40 ± 1.2% | | 1.00 | 0.69 | 3.23 |
| opt/reverse-anchored/word-end | 1 | 40114131.14 ± 0.3% | not timed | not timed | 24517671.33 ± 0.2% | 66.99 ± 0.2% | not timed | not timed | 37373170.11 ± 0.4% | | 1.07 | 1.64 | 598783.29 |
| opt/reverse-inner/holmes | 2593 | 11985.10 ± 0.1% | not timed | not timed | 11893.57 ± 0.2% | 31.12 ± 0.3% | not timed | not timed | 11967.04 ± 0.1% | | 1.00 | 1.01 | 385.14 |
| opt/reverse-inner/email | 47 | 44095.26 ± 6.0% | not timed | not timed | 43734.31 ± 2.7% | 41.39 ± 0.2% | not timed | not timed | 44923.28 ± 5.1% | | 0.98 | 1.01 | 1065.37 |
| opt/reverse-inner/factored-prefix | 3542 | 613.87 ± 0.4% | not timed | not timed | 575.24 ± 0.5% | 16.79 ± 0.3% | not timed | not timed | 614.32 ± 0.2% | | 1.00 | 1.07 | 36.57 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31314.61 ± 0.3% | not timed | not timed | 591.63 ± 0.4% | 97.73 ± 0.2% | not timed | not timed | 31388.37 ± 0.3% | | 1.00 | 52.93 | 320.42 |
| opt/reverse-inner/no-quadratic-forward | 0 | 624.66 ± 4.5% | not timed | not timed | 271.00 ± 0.3% | 31.13 ± 0.0% | not timed | not timed | 713.94 ± 2.0% | | 0.87 | 2.31 | 20.07 |
| opt/reverse-suffix/holmes | 4073 | 11964.75 ± 0.2% | not timed | not timed | 10763.43 ± 0.2% | 31.12 ± 0.1% | not timed | not timed | 11929.12 ± 0.1% | | 1.00 | 1.11 | 384.42 |
| opt/reverse-suffix/no-quadratic | 0 | 31369.14 ± 0.3% | not timed | not timed | 591.62 ± 0.7% | 97.58 ± 0.1% | not timed | not timed | 31377.66 ± 0.4% | | 1.00 | 53.02 | 321.48 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 214.11 ± 2.5% | not timed | not timed | 201.18 ± 0.4% | 17.32 ± 15.5% | not timed | not timed | 205.95 ± 2.2% | | 1.04 | 1.06 | 12.36 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 216.83 ± 2.0% | not timed | not timed | 201.54 ± 0.2% | 17.72 ± 12.0% | not timed | not timed | 205.73 ± 2.3% | | 1.05 | 1.08 | 12.24 |
| reported/i1095-word-repetition/unicode-search | 512 | 245.45 ± 24.7% | not timed | not timed | 0.73 ± 0.5% | 141.62 ± 3.8% | not timed | not timed | 260.52 ± 25.4% | | 0.94 | 334.59 | 1.73 |
| reported/i1095-word-repetition/ascii-search | 256 | 319.59 ± 0.5% | not timed | not timed | 291.89 ± 0.2% | 134.05 ± 0.2% | not timed | not timed | 311.55 ± 0.2% | | 1.03 | 1.09 | 2.38 |
| reported/i13-subset-regex/original-ascii | 4094 | 11391.90 ± 1.4% | not timed | not timed | 4685.98 ± 0.2% | 14.24 ± 0.1% | not timed | not timed | 11340.89 ± 1.4% | | 1.00 | 2.43 | 799.89 |
| reported/i13-subset-regex/original-unicode | 4094 | 11409.36 ± 1.7% | not timed | not timed | 323.30 ± 3.0% | 14.37 ± 0.3% | not timed | not timed | 11303.29 ± 1.4% | | 1.01 | 35.29 | 793.95 |
| reported/i13-subset-regex/big-ascii | 1955 | 10851.67 ± 1.3% | not timed | not timed | 88.43 ± 3.9% | 12.33 ± 1.0% | not timed | not timed | 10725.30 ± 2.5% | | 1.01 | 122.72 | 880.11 |
| reported/i13-subset-regex/big-unicode | 1955 | 10893.63 ± 0.4% | not timed | not timed | 15.72 ± 54.9% | 12.28 ± 0.2% | not timed | not timed | 10768.58 ± 2.0% | | 1.01 | 692.92 | 886.82 |
| reported/i13-subset-regex/huge-ascii | 55 | 10256.15 ± 0.4% | not timed | not timed | 14.80 ± 0.1% | 11.30 ± 0.1% | not timed | not timed | 10259.06 ± 1.5% | | 1.00 | 692.86 | 907.28 |
| reported/i13-subset-regex/huge-unicode | 55 | 10182.76 ± 0.8% | not timed | not timed | 14.69 ± 0.4% | 11.30 ± 0.1% | not timed | not timed | 10205.55 ± 1.7% | | 1.00 | 693.21 | 901.26 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.29 ± 0.1% | not timed | not timed | 15.33 ± 0.0% | 11.29 ± 0.1% | not timed | not timed | 8.26 ± 0.1% | | 1.00 | 0.54 | 0.73 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.30 ± 0.1% | not timed | not timed | 15.36 ± 0.4% | 11.33 ± 1.1% | not timed | not timed | 8.24 ± 0.4% | | 1.01 | 0.54 | 0.73 |
| reported/i787-keywords/ascii | 5674 | 582.05 ± 2.2% | not timed | not timed | 125.04 ± 0.3% | 8.98 ± 0.3% | not timed | not timed | 580.53 ± 1.2% | | 1.00 | 4.65 | 64.81 |
| reported/i787-keywords/opt-ascii | 5674 | 584.73 ± 3.3% | not timed | not timed | 302.29 ± 0.5% | 14.64 ± 28.5% | not timed | not timed | 581.24 ± 1.4% | | 1.01 | 1.93 | 39.94 |
| slow/quadratic-regex-1x | 100 | 8.30 ± 0.6% | not timed | not timed | 6.10 ± 0.1% | 0.06 ± 0.8% | not timed | not timed | 8.33 ± 0.1% | | 1.00 | 1.36 | 139.80 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.3% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.2% | not timed | not timed | 3.76 ± 0.1% | | 1.00 | 1.23 | 245.19 |
| slow/quadratic-haystack-1x | 100 | 33.06 ± 2.4% | not timed | not timed | 12.37 ± 0.1% | 1.22 ± 6.2% | not timed | not timed | 33.11 ± 0.6% | | 1.00 | 2.67 | 27.13 |
| slow/quadratic-haystack-2x | 200 | 30.26 ± 2.0% | not timed | not timed | 6.15 ± 0.0% | 0.65 ± 6.6% | not timed | not timed | 30.03 ± 0.8% | | 1.01 | 4.92 | 46.38 |
| unicode/codepoints/any-one | 1112064 | 403.96 ± 0.8% | not timed | not timed | 260.06 ± 0.3% | 23.70 ± 1.6% | not timed | not timed | 402.40 ± 0.7% | | 1.00 | 1.55 | 17.04 |
| unicode/codepoints/any-all | 4382592 | 279.70 ± 0.3% | not timed | not timed | 259.73 ± 0.3% | 164.16 ± 0.3% | not timed | not timed | 279.71 ± 0.4% | | 1.00 | 1.08 | 1.70 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.69 ± 2.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 621.67 ± 1.1% | not timed | not timed | 592.44 ± 0.9% | 181.42 ± 0.6% | not timed | not timed | 622.58 ± 0.8% | | 1.00 | 1.05 | 3.43 |
| unicode/overlapping-words/ascii | 6156 | 64.91 ± 0.2% | not timed | not timed | 48.87 ± 0.2% | 5.26 ± 0.9% | not timed | not timed | 64.93 ± 0.3% | | 1.00 | 1.33 | 12.34 |
| unicode/overlapping-words/english | 6156 | 33.04 ± 3.9% | not timed | not timed | 7.14 ± 0.2% | 3.14 ± 2.4% | not timed | not timed | 32.65 ± 3.8% | | 1.01 | 4.63 | 10.52 |
| unicode/overlapping-words/russian | 5710 | 13.90 ± 6.0% | not timed | not timed | 6.05 ± 0.1% | 8.05 ± 13.4% | not timed | not timed | 13.83 ± 0.2% | | 1.00 | 2.30 | 1.73 |
| unicode/word/boundary-any-english | 450561 | 142.65 ± 17.8% | not timed | not timed | 86.36 ± 0.2% | 15.83 ± 40.6% | not timed | not timed | 141.98 ± 3.2% | | 1.00 | 1.65 | 9.01 |
| unicode/word/boundary-long-english | 3466 | 626.83 ± 0.1% | not timed | not timed | 588.02 ± 0.1% | 42.43 ± 0.3% | not timed | not timed | 627.70 ± 0.4% | | 1.00 | 1.07 | 14.77 |
| unicode/word/around-holmes-english | 27 | 22422.31 ± 0.1% | not timed | not timed | 20178.18 ± 0.0% | 29.18 ± 0.2% | not timed | not timed | 22418.07 ± 0.1% | | 1.00 | 1.11 | 768.48 |
| wild/bibleref/long | 874 | 593.44 ± 0.5% | not timed | not timed | 572.09 ± 0.1% | 9.27 ± 0.3% | not timed | not timed | 591.43 ± 0.2% | | 1.00 | 1.04 | 64.04 |
| wild/bibleref/short | 30 | 36.79 ± 2.0% | not timed | not timed | 37.28 ± 0.4% | 19.59 ± 8.3% | not timed | not timed | 36.62 ± 2.4% | | 1.00 | 0.99 | 1.88 |
| wild/bibleref/line | 874 | 555.44 ± 0.5% | not timed | not timed | 266.88 ± 0.1% | 11.11 ± 8.9% | not timed | not timed | 516.83 ± 2.3% | | 1.07 | 2.08 | 50.00 |
| wild/caddy/caddy | 6 | 551.21 ± 1.4% | not timed | not timed | 295.87 ± 0.1% | 85.95 ± 8.2% | not timed | not timed | 551.06 ± 6.4% | | 1.00 | 1.86 | 6.41 |
| wild/dot-star-capture/rust-src-tools | 6 | 1568.56 ± 0.1% | not timed | not timed | 383.73 ± 0.4% | 17.77 ± 0.2% | not timed | not timed | 1569.49 ± 0.4% | | 1.00 | 4.09 | 88.26 |
| wild/ruff/noqa | 84 | 545.65 ± 0.4% | not timed | not timed | 510.52 ± 0.3% | 22.31 ± 1.7% | not timed | not timed | 541.71 ± 0.5% | | 1.01 | 1.07 | 24.45 |
| wild/ruff/unnecessary-coding-comment | 16 | 1104.45 ± 0.6% | not timed | not timed | 750.13 ± 0.1% | 164.93 ± 11.3% | not timed | not timed | 1102.39 ± 0.6% | | 1.00 | 1.47 | 6.70 |
| wild/ruff/string-quote-prefix | 2972 | 1689.82 ± 0.9% | not timed | not timed | 558.34 ± 0.1% | 373.58 ± 25.4% | not timed | not timed | 1679.90 ± 0.7% | | 1.01 | 3.03 | 4.52 |
| wild/ruff/space-around-operator | 1224378 | 291.75 ± 2.2% | not timed | not timed | 233.27 ± 0.1% | 22.57 ± 1.9% | not timed | not timed | 289.81 ± 1.9% | | 1.01 | 1.25 | 12.92 |
| wild/ruff/shebang | 282 | 1179.08 ± 0.7% | not timed | not timed | 403.84 ± 0.1% | 144.73 ± 9.6% | not timed | not timed | 1170.27 ± 0.7% | | 1.01 | 2.92 | 8.15 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15919.72 ± 0.7% | not timed | not timed | 14517.90 ± 0.2% | 8690.82 ± 0.6% | not timed | not timed | 15887.60 ± 0.1% | | 1.00 | 1.10 | 1.83 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15286.97 ± 0.3% | not timed | not timed | 14087.59 ± 0.1% | 8260.83 ± 0.7% | not timed | not timed | 15293.33 ± 0.3% | | 1.00 | 1.09 | 1.85 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15522.98 ± 0.4% | not timed | not timed | 14409.49 ± 0.2% | 8422.87 ± 0.9% | not timed | not timed | 15498.66 ± 0.2% | | 1.00 | 1.08 | 1.84 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9781.31 ± 4.3% | not timed | not timed | 14473.36 ± 0.1% | 8493.48 ± 20.7% | not timed | not timed | 9755.44 ± 0.1% | | 1.00 | 0.68 | 1.15 |
| wild/url/search | 234965 | 492.54 ± 0.7% | not timed | not timed | 77.19 ± 0.3% | 3.03 ± 1.0% | not timed | not timed | 494.19 ± 0.4% | | 1.00 | 6.38 | 162.53 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 8.7% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 14.0% | not timed | not timed | 0.03 ± 18.7% | | 0.98 | 3.17 | 3.46 |
| dictionary/compile/english-15 | 1 | 0.38 ± 11.6% | not timed | not timed | 0.08 ± 0.8% | 0.14 ± 4.3% | not timed | not timed | 0.41 ± 8.7% | | 0.93 | 4.83 | 2.66 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 4.5% | not timed | not timed | 0.02 ± 0.5% | 44.39 ± 15.3% | not timed | not timed | 0.30 ± 13.0% | | 0.96 | 13.11 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 64.02 ± 8.4% | not timed | not timed | 12.55 ± 0.3% | 69.28 ± 14.5% | not timed | not timed | 65.02 ± 2.1% | | 0.98 | 5.10 | 0.92 |
| reported/i787-keywords/compile | 1 | 41.31 ± 3.5% | not timed | not timed | 2.63 ± 0.8% | 22.44 ± 32.8% | not timed | not timed | 41.15 ± 2.3% | | 1.00 | 15.74 | 1.84 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 513.38 ± 2.8% | not timed | not timed | 152.19 ± 0.5% | 736.90 ± 10.3% | not timed | not timed | 522.85 ± 8.4% | | 0.98 | 3.37 | 0.70 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 55.25 ± 6.9% | not timed | not timed | 4.93 ± 0.9% | 59.56 ± 14.9% | not timed | not timed | 58.11 ± 5.7% | | 0.95 | 11.20 | 0.93 |
| unicode/compile/one-letter | 53 | 8.13 ± 3.7% | not timed | not timed | 5.54 ± 0.5% | 83.84 ± 5.0% | not timed | not timed | 8.29 ± 3.2% | | 0.98 | 1.47 | 0.0969 |
| unicode/compile/fifty-letters | 1 | 1.34 ± 17.6% | not timed | not timed | 0.11 ± 55.9% | 78.62 ± 137.1% | not timed | not timed | 1.34 ± 14.1% | | 1.00 | 11.63 | 0.0170 |
| unicode/compile/fifty-letters-ascii | 1 | 299.09 ± 14.0% | not timed | not timed | 59.70 ± 0.3% | 247.25 ± 26.6% | not timed | not timed | 308.16 ± 1.0% | | 0.97 | 5.01 | 1.21 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 447.04 ± 12.4% | not timed | not timed | 44.65 ± 0.6% | 832.36 ± 4.0% | not timed | not timed | 452.49 ± 3.2% | | 0.99 | 10.01 | 0.54 |
| unicode/compile/match-every-line-ascii | 4 | 852.25 ± 8.4% | not timed | not timed | 183.55 ± 0.1% | 829.58 ± 8.2% | not timed | not timed | 865.70 ± 2.9% | | 0.98 | 4.64 | 1.03 |
| unicode/compile/negated-class-matches-codepoint | 1 | 403.41 ± 2.8% | not timed | not timed | 47.72 ± 0.4% | 1536.80 ± 2.1% | not timed | not timed | 411.86 ± 3.0% | | 0.98 | 8.45 | 0.26 |
| wild/bibleref/compile | 3 | 7.42 ± 3.7% | not timed | not timed | 2.42 ± 0.7% | 42.99 ± 16.2% | not timed | not timed | 7.46 ± 2.5% | | 0.99 | 3.07 | 0.17 |
| wild/url/compile | 1 | 0.72 ± 7.2% | not timed | not timed | 0.16 ± 0.6% | 0.57 ± 17.1% | not timed | not timed | 0.72 ± 5.5% | | 1.01 | 4.59 | 1.27 |

