# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 18755.51 ± 2.7% | 10592.51 ± 0.4% | 33.89 ± 0.4% | 17682.63 ± 0.9% | 9160.92 ± 6.4% | 17.87 ± 0.3% | 85.94 ± 0.3% | 18719.26 ± 1.5% | 1.77 | 1.00 | 1.06 | 2.05 |
| literal: a word that is not there | 0 | 21114.87 ± 2.9% | 9707.11 ± 1.1% | 33.93 ± 0.3% | 19191.18 ± 1.7% | 28153.33 ± 1.1% | 17.66 ± 0.2% | 81.78 ± 0.2% | 20830.27 ± 1.4% | 2.18 | 1.01 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6434.86 ± 0.5% | 1771.47 ± 0.3% | 16.85 ± 0.2% | 3944.40 ± 0.2% | 21.89 ± 0.1% | 5.47 ± 0.1% | 6.75 ± 0.2% | 6441.69 ± 0.3% | 3.63 | 1.00 | 1.63 | 293.90 |
| literal: a word in any case | 217 | 14103.01 ± 0.3% | 1897.83 ± 0.2% | 24.31 ± 0.2% | 3965.97 ± 0.1% | 38.06 ± 1.2% | refused | differs | 14142.44 ± 0.7% | 7.43 | 1.00 | 3.56 | 370.54 |
| literal: an href attribute | 33 | 15373.55 ± 1.5% | 610.62 ± 0.4% | 31.10 ± 0.1% | 16546.89 ± 1.2% | 2257.15 ± 0.6% | 13.68 ± 0.5% | 75.12 ± 0.2% | 15412.63 ± 1.5% | 25.18 | 1.00 | 0.93 | 6.81 |
| literal: a word, second text | 123 | 19784.03 ± 2.5% | 4526.68 ± 0.3% | 33.23 ± 0.3% | 18267.00 ± 3.6% | 7652.20 ± 6.3% | 20.50 ± 0.2% | 68.86 ± 0.2% | 19644.99 ± 2.4% | 4.37 | 1.01 | 1.08 | 2.59 |
| class: two capitalized words | 1331 | 1152.31 ± 0.6% | 602.96 ± 0.7% | 31.28 ± 0.1% | 585.14 ± 0.1% | 40.66 ± 8.2% | 15.19 ± 0.4% | 68.27 ± 0.6% | 1149.36 ± 0.1% | 1.91 | 1.00 | 1.97 | 28.34 |
| class: a word that ends in ing | 3399 | 575.81 ± 0.3% | 576.55 ± 0.5% | 20.86 ± 0.1% | 547.91 ± 0.1% | 29.62 ± 6.1% | 8.37 ± 0.1% | 18.22 ± 0.4% | 577.82 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1536.34 ± 0.2% | 606.39 ± 0.3% | 33.30 ± 0.1% | 572.61 ± 0.1% | 43.48 ± 17.6% | 17.45 ± 0.4% | 82.93 ± 0.4% | 1535.24 ± 0.0% | 2.53 | 1.00 | 2.68 | 35.34 |
| class: a number | 8288 | 2568.33 ± 0.3% | 847.68 ± 0.0% | 32.83 ± 0.1% | 1725.82 ± 0.2% | 42.05 ± 16.1% | 0.58 ± 0.1% | 56.76 ± 0.2% | 2590.74 ± 0.3% | 3.03 | 0.99 | 1.49 | 61.08 |
| class: two capitalized words, second text | 5359 | 522.31 ± 0.2% | 527.89 ± 0.1% | 27.78 ± 0.2% | 484.63 ± 0.1% | 35.47 ± 14.3% | 17.47 ± 0.3% | 63.62 ± 0.2% | 521.96 ± 0.2% | 0.99 | 1.00 | 1.08 | 14.73 |
| other: a word between two words | 6104 | 774.19 ± 0.2% | 601.10 ± 0.4% | 28.09 ± 0.1% | 729.81 ± 0.3% | 111.47 ± 15.0% | 11.51 ± 0.2% | 69.25 ± 0.3% | 779.55 ± 0.2% | 1.29 | 0.99 | 1.06 | 6.95 |
| other: a number before a unit, second text | 1481 | 6146.70 ± 0.8% | 1133.16 ± 0.2% | 31.56 ± 0.2% | 5644.67 ± 0.4% | 40.76 ± 0.2% | 18.58 ± 0.1% | 66.91 ± 0.3% | 6124.84 ± 0.6% | 5.42 | 1.00 | 1.09 | 150.81 |
| other: a heading's start tag | 110 | 13753.97 ± 1.3% | 742.95 ± 0.2% | 32.76 ± 0.2% | 1710.34 ± 0.1% | 1579.83 ± 4.5% | 16.66 ± 0.5% | 88.27 ± 0.3% | 13846.59 ± 1.1% | 18.51 | 0.99 | 8.04 | 8.71 |
| other: a whole word | 217 | 15749.67 ± 3.5% | 598.45 ± 1.2% | 34.30 ± 0.2% | 14262.19 ± 1.4% | 49.33 ± 0.3% | 13.85 ± 0.2% | 55.36 ± 0.2% | 15984.28 ± 2.0% | 26.32 | 0.99 | 1.10 | 319.27 |
| other: a line's first word, second text | 3716 | 2580.95 ± 0.6% | 591.84 ± 0.1% | 36.52 ± 0.5% | 1715.26 ± 0.7% | 62.72 ± 6.2% | refused | refused | 2602.63 ± 1.3% | 4.36 | 0.99 | 1.50 | 41.15 |
| other: fourteen octets before an x | 87 | 21353.45 ± 2.7% | 241.73 ± 0.4% | 7.84 ± 0.1% | 3679.71 ± 0.8% | 10.64 ± 0.1% | differs | 17.67 ± 0.4% | 21282.42 ± 4.4% | 88.33 | 1.00 | 5.80 | 2007.74 |
| other: a Greek word | 21815 | 529.42 ± 0.5% | 424.43 ± 0.3% | 42.07 ± 0.2% | 289.57 ± 0.1% | 47.27 ± 10.4% | differs | refused | 528.77 ± 0.7% | 1.25 | 1.00 | 1.83 | 11.20 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.60 ± 0.2% | 29.61 ± 0.3% | 1.03 ± 0.4% | 19.70 ± 0.2% | 2.78 ± 0.7% | differs | 3.99 ± 0.3% | 29.61 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.64 |
| a UUID | 32895 | 24.80 ± 0.2% | 24.62 ± 0.2% | 0.86 ± 0.2% | 15.13 ± 0.5% | 3.09 ± 0.4% | 0.76 ± 0.5% | 3.59 ± 0.8% | 24.62 ± 0.4% | 1.01 | 1.01 | 1.64 | 8.02 |
| an IPv4 address | 33176 | 39.04 ± 0.2% | 39.06 ± 0.2% | 2.36 ± 0.1% | 28.96 ± 0.4% | 6.60 ± 0.1% | differs | 4.16 ± 0.1% | 38.98 ± 0.3% | 1.00 | 1.00 | 1.35 | 5.92 |
| a date and time | 32954 | 34.06 ± 0.2% | 34.26 ± 0.6% | 1.66 ± 0.1% | 21.15 ± 0.7% | 7.02 ± 0.2% | 1.33 ± 0.3% | 7.03 ± 0.2% | 34.07 ± 0.1% | 0.99 | 1.00 | 1.61 | 4.85 |
| a field path | 32606 | 32.97 ± 0.2% | 33.00 ± 0.2% | 1.16 ± 0.0% | 22.93 ± 0.3% | 3.51 ± 0.3% | differs | 2.90 ± 0.2% | 32.98 ± 0.2% | 1.00 | 1.00 | 1.44 | 9.40 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.27 ± 0.2% | 11.34 ± 0.4% | 11.28 ± 0.4% | 12.22 ± 0.1% | 4.96 ± 1.2% | 1.00 ± 0.9% | none | 11.33 ± 0.6% | 0.99 | 0.99 | 0.92 | 2.27 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 273.40 ± 0.3% | 273.34 ± 0.4% | 327.26 ± 0.3% | 86.45 ± 0.6% | 219.37 ± 0.6% | 507.59 ± 0.4% | 3748.84 ± 0.8% | 273.77 ± 0.3% | 1.00 | 1.00 | 3.16 | 1.25 |
| a UUID | 62 | 189.75 ± 0.3% | 189.73 ± 0.2% | 214.67 ± 0.3% | 46.21 ± 1.1% | 97.99 ± 3.1% | 205.20 ± 2.4% | 4472.13 ± 0.9% | 189.84 ± 0.1% | 1.00 | 1.00 | 4.11 | 1.94 |
| an IPv4 address | 29 | 431.41 ± 0.1% | 431.47 ± 0.4% | 579.82 ± 0.4% | 78.07 ± 0.8% | 130.41 ± 2.8% | 314.48 ± 0.7% | 7631.83 ± 0.2% | 431.83 ± 0.2% | 1.00 | 1.00 | 5.53 | 3.31 |
| a date and time | 56 | 289.03 ± 0.5% | 289.21 ± 0.3% | 348.86 ± 0.4% | 72.90 ± 0.3% | 134.87 ± 1.6% | 350.68 ± 2.2% | 4951.38 ± 0.3% | 289.15 ± 0.3% | 1.00 | 1.00 | 3.96 | 2.14 |
| a field path | 39 | 294.45 ± 0.4% | 295.35 ± 0.5% | 358.57 ± 0.7% | 79.65 ± 1.2% | 201.79 ± 2.4% | 536.10 ± 4.7% | 4827.54 ± 0.4% | 295.48 ± 0.7% | 1.00 | 1.00 | 3.70 | 1.46 |
| literal: a word | 7 | 595.47 ± 0.5% | 639.38 ± 0.3% | 1035.79 ± 0.3% | 519.28 ± 0.1% | 619.81 ± 13.3% | 1005.18 ± 0.8% | 29554.69 ± 0.2% | 596.01 ± 0.5% | 0.93 | 1.00 | 1.15 | 0.96 |
| literal: a word that is not there | 8 | 565.32 ± 0.2% | 608.46 ± 0.3% | 963.73 ± 0.2% | 475.61 ± 0.4% | 593.29 ± 3.1% | 942.84 ± 0.8% | 28439.88 ± 0.1% | 565.90 ± 0.2% | 0.93 | 1.00 | 1.19 | 0.95 |
| literal: one of four words | 26 | 241.79 ± 0.2% | 361.04 ± 0.7% | 460.77 ± 0.3% | 50.02 ± 0.9% | 236.94 ± 3.0% | 383.20 ± 0.5% | 15430.80 ± 0.1% | 241.52 ± 0.2% | 0.67 | 1.00 | 4.83 | 1.02 |
| literal: a word in any case | 11 | 453.11 ± 0.2% | 484.84 ± 0.1% | 679.83 ± 0.1% | 15.66 ± 0.2% | 641.49 ± 1.3% | refused | 23345.03 ± 0.2% | 453.16 ± 0.2% | 0.93 | 1.00 | 28.93 | 0.71 |
| literal: an href attribute | 12 | 312.93 ± 0.4% | 322.93 ± 0.6% | 400.67 ± 1.0% | 44.70 ± 0.8% | 493.69 ± 1.5% | 788.77 ± 0.5% | 21513.49 ± 0.2% | 312.87 ± 0.8% | 0.97 | 1.00 | 7.00 | 0.63 |
| literal: a word, second text | 10 | 512.00 ± 0.5% | 559.14 ± 0.7% | 848.42 ± 0.4% | 404.16 ± 1.0% | 533.02 ± 2.7% | 811.60 ± 0.5% | 26450.81 ± 0.2% | 512.91 ± 0.7% | 0.92 | 1.00 | 1.27 | 0.96 |
| class: two capitalized words | 23 | 453.38 ± 0.3% | 476.88 ± 0.2% | 663.77 ± 0.4% | 101.14 ± 0.4% | 491.32 ± 3.6% | 779.01 ± 2.0% | 6339.19 ± 0.1% | 452.76 ± 0.2% | 0.95 | 1.00 | 4.48 | 0.92 |
| class: a word that ends in ing | 9 | 572.38 ± 0.2% | 629.41 ± 0.5% | 1008.99 ± 0.1% | 134.68 ± 1.5% | 748.50 ± 1.0% | 1165.82 ± 0.4% | 15690.61 ± 0.1% | 572.37 ± 0.2% | 0.91 | 1.00 | 4.25 | 0.76 |
| class: a word in capitals | 16 | 547.59 ± 0.2% | 579.80 ± 0.2% | 882.41 ± 0.1% | 137.29 ± 0.6% | 744.13 ± 1.2% | 1083.75 ± 1.5% | 8321.06 ± 0.1% | 547.33 ± 0.2% | 0.94 | 1.00 | 3.99 | 0.74 |
| class: a number | 6 | 696.91 ± 0.2% | 751.20 ± 0.4% | 1336.37 ± 0.2% | 42.45 ± 0.6% | 1382.89 ± 1.5% | 2011.15 ± 1.3% | 22391.49 ± 0.2% | 696.22 ± 0.4% | 0.93 | 1.00 | 16.42 | 0.50 |
| class: two capitalized words, second text | 23 | 453.25 ± 0.2% | 477.48 ± 0.4% | 665.09 ± 0.6% | 104.17 ± 0.3% | 499.30 ± 1.0% | 793.17 ± 1.3% | 6338.75 ± 0.1% | 452.41 ± 0.6% | 0.95 | 1.00 | 4.35 | 0.91 |
| other: a word between two words | 13 | 508.46 ± 1.0% | 528.94 ± 0.3% | 770.43 ± 0.1% | 133.58 ± 0.8% | 498.48 ± 1.5% | 849.11 ± 0.2% | 14555.88 ± 0.1% | 509.45 ± 0.5% | 0.96 | 1.00 | 3.81 | 1.02 |
| other: a number before a unit, second text | 15 | 460.39 ± 0.3% | 506.21 ± 0.1% | 723.39 ± 0.4% | 39.80 ± 0.2% | 626.37 ± 1.7% | 947.36 ± 0.7% | 15134.19 ± 0.2% | 460.55 ± 0.3% | 0.91 | 1.00 | 11.57 | 0.74 |
| other: a heading's start tag | 13 | 332.53 ± 0.4% | 338.31 ± 0.5% | 422.73 ± 0.3% | 43.78 ± 0.3% | 624.83 ± 0.8% | 907.52 ± 0.2% | 17913.21 ± 0.1% | 332.33 ± 0.2% | 0.98 | 1.00 | 7.60 | 0.53 |
| other: a whole word | 11 | 533.30 ± 0.1% | 568.62 ± 0.3% | 858.35 ± 0.2% | 120.73 ± 0.5% | 561.47 ± 2.0% | 845.73 ± 1.7% | 26432.61 ± 0.2% | 533.31 ± 0.2% | 0.94 | 1.00 | 4.42 | 0.95 |
| other: a line's first word, second text | 17 | 531.80 ± 0.4% | 569.59 ± 0.5% | 858.77 ± 0.3% | 129.57 ± 0.2% | 704.74 ± 0.8% | refused | refused | 532.55 ± 0.4% | 0.93 | 1.00 | 4.10 | 0.75 |
| other: fourteen octets before an x | 16 | 105.40 ± 0.1% | 150.47 ± 1.0% | 167.11 ± 0.6% | 14.99 ± 0.4% | 453.38 ± 1.8% | 445.73 ± 1.4% | 12750.23 ± 0.2% | 105.47 ± 0.4% | 0.70 | 1.00 | 7.03 | 0.23 |
| other: a Greek word | 8 | 525.00 ± 0.4% | 661.07 ± 0.5% | 1096.16 ± 0.6% | 59.13 ± 0.4% | 1381.68 ± 0.6% | 1888.94 ± 0.8% | refused | 526.12 ± 0.7% | 0.79 | 1.00 | 8.88 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16957.48 ± 1.0% | not timed | not timed | 15961.19 ± 1.1% | 2082.64 ± 10.6% | not timed | not timed | 16898.03 ± 1.0% | | 1.00 | 1.06 | 8.14 |
| 01-literal/sherlock-casei-en | 522 | 11822.63 ± 2.5% | not timed | not timed | 3596.27 ± 0.2% | 32.45 ± 0.5% | not timed | not timed | 11834.29 ± 1.6% | | 1.00 | 3.29 | 364.37 |
| 01-literal/sherlock-ru | 724 | 17973.71 ± 1.1% | not timed | not timed | 17244.11 ± 0.2% | 1533.72 ± 9.6% | not timed | not timed | 17991.83 ± 0.4% | | 1.00 | 1.04 | 11.72 |
| 01-literal/sherlock-casei-ru | 746 | 6139.58 ± 0.3% | not timed | not timed | 3325.90 ± 0.2% | 31.66 ± 0.9% | not timed | not timed | 6160.78 ± 0.3% | | 1.00 | 1.85 | 193.91 |
| 01-literal/sherlock-zh | 30 | 18133.17 ± 0.5% | not timed | not timed | 18466.58 ± 2.4% | 2583.77 ± 11.3% | not timed | not timed | 18087.91 ± 0.4% | | 1.00 | 0.98 | 7.02 |
| 02-literal-alternate/sherlock-en | 714 | 6125.72 ± 0.3% | not timed | not timed | 3913.55 ± 0.3% | 16.63 ± 0.3% | not timed | not timed | 6131.80 ± 0.4% | | 1.00 | 1.57 | 368.28 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1975.93 ± 1.3% | not timed | not timed | 698.04 ± 0.1% | 11.03 ± 0.1% | not timed | not timed | 1982.39 ± 0.9% | | 1.00 | 2.83 | 179.08 |
| 02-literal-alternate/sherlock-ru | 899 | 5493.47 ± 0.5% | not timed | not timed | 3250.10 ± 0.1% | 22.64 ± 0.2% | not timed | not timed | 5552.91 ± 0.2% | | 0.99 | 1.69 | 242.63 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.63 ± 0.6% | not timed | not timed | 1231.80 ± 0.1% | 9.14 ± 0.1% | not timed | not timed | 2055.58 ± 0.4% | | 1.00 | 1.67 | 224.81 |
| 02-literal-alternate/sherlock-zh | 207 | 7319.83 ± 0.1% | not timed | not timed | 4160.59 ± 0.3% | 31.49 ± 0.1% | not timed | not timed | 7326.88 ± 0.3% | | 1.00 | 1.76 | 232.47 |
| 03-date/ascii | 111817 | 132.50 ± 1.2% | not timed | not timed | 95.56 ± 0.2% | 0.20 ± 4.6% | not timed | not timed | 133.30 ± 0.8% | | 0.99 | 1.39 | 665.39 |
| 04-ruff-noqa/real | 84 | 444.50 ± 0.1% | not timed | not timed | 481.37 ± 0.2% | 19.50 ± 1.3% | not timed | not timed | 444.50 ± 0.2% | | 1.00 | 0.92 | 22.79 |
| 04-ruff-noqa/tweaked | 44 | 843.31 ± 0.3% | not timed | not timed | 469.70 ± 0.1% | 364.94 ± 1.2% | not timed | not timed | 842.02 ± 0.2% | | 1.00 | 1.80 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.89 ± 0.3% | not timed | not timed | 5.42 ± 0.3% | 0.21 ± 3.2% | not timed | not timed | 5.88 ± 0.3% | | 1.00 | 1.09 | 28.52 |
| 06-cloud-flare-redos/original | 107 | 445.56 ± 0.3% | not timed | not timed | 215.49 ± 0.2% | 24.96 ± 0.4% | not timed | not timed | 445.82 ± 0.2% | | 1.00 | 2.07 | 17.85 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.00 ± 0.3% | not timed | not timed | 227.88 ± 0.1% | 26.81 ± 0.4% | not timed | not timed | 445.51 ± 0.2% | | 1.00 | 1.96 | 16.64 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.99 ± 0.2% | not timed | not timed | 257.26 ± 0.2% | 28.92 ± 0.1% | not timed | not timed | 627.97 ± 0.0% | | 1.00 | 2.44 | 21.71 |
| 07-unicode-character-data/parse-line | 558784 | 236.80 ± 2.6% | not timed | not timed | 184.68 ± 0.1% | 42.96 ± 4.6% | not timed | not timed | 239.13 ± 0.8% | | 0.99 | 1.28 | 5.51 |
| 08-words/all-english | 56691 | 124.70 ± 0.3% | not timed | not timed | 82.72 ± 0.1% | 12.98 ± 4.5% | not timed | not timed | 125.66 ± 0.8% | | 0.99 | 1.51 | 9.61 |
| 08-words/long-english | 839 | 616.39 ± 0.6% | not timed | not timed | 595.07 ± 0.1% | 32.59 ± 0.5% | not timed | not timed | 617.01 ± 0.8% | | 1.00 | 1.04 | 18.91 |
| 09-aws-keys/full | 0 | 1002.66 ± 0.1% | not timed | not timed | 503.30 ± 0.3% | 66.94 ± 3.7% | not timed | not timed | 1003.63 ± 0.2% | | 1.00 | 1.99 | 14.98 |
| 09-aws-keys/quick | 0 | 960.57 ± 0.1% | not timed | not timed | 987.99 ± 0.2% | 415.99 ± 1.4% | not timed | not timed | 961.50 ± 0.1% | | 1.00 | 0.97 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 585.29 ± 3.3% | not timed | not timed | 517.48 ± 0.8% | 19.49 ± 0.8% | not timed | not timed | 576.43 ± 2.1% | | 1.02 | 1.13 | 30.04 |
| 10-bounded-repeat/letters-ru | 3475 | 505.58 ± 1.2% | not timed | not timed | 477.74 ± 0.1% | 21.86 ± 9.6% | not timed | not timed | 508.71 ± 0.8% | | 0.99 | 1.06 | 23.13 |
| 10-bounded-repeat/context | 53 | 105.61 ± 2.4% | not timed | not timed | 65.01 ± 0.6% | 19.83 ± 0.1% | not timed | not timed | 106.32 ± 2.1% | | 0.99 | 1.62 | 5.32 |
| 10-bounded-repeat/capitals | 11 | 633.81 ± 8.0% | not timed | not timed | 618.14 ± 0.3% | 36.48 ± 0.1% | not timed | not timed | 638.97 ± 8.3% | | 0.99 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 90.60 ± 0.9% | not timed | not timed | 78.93 ± 0.2% | 48.71 ± 6.9% | not timed | not timed | 90.66 ± 0.2% | | 1.00 | 1.15 | 1.86 |
| 12-dictionary/single | 1 | 558.09 ± 1.4% | not timed | not timed | 561.22 ± 0.1% | 0.41 ± 0.2% | not timed | not timed | 560.02 ± 1.2% | | 1.00 | 0.99 | 1371.34 |
| 14-quadratic/1x | 100 | 22.47 ± 1.3% | not timed | not timed | 10.03 ± 0.4% | 0.96 ± 2.9% | not timed | not timed | 22.60 ± 2.9% | | 0.99 | 2.24 | 23.37 |
| 14-quadratic/2x | 200 | 20.15 ± 0.8% | not timed | not timed | 5.54 ± 0.2% | 0.46 ± 12.9% | not timed | not timed | 20.18 ± 0.7% | | 1.00 | 3.63 | 43.62 |
| 14-quadratic/10x | 1000 | 12.44 ± 1.0% | not timed | not timed | 1.21 ± 0.0% | 0.09 ± 1.4% | not timed | not timed | 12.41 ± 0.5% | | 1.00 | 10.26 | 132.46 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.13 ± 1.6% | not timed | not timed | 0.34 ± 1.4% | 0.53 ± 4.8% | not timed | not timed | 1.14 ± 0.6% | | 1.00 | 3.33 | 2.12 |
| 04-ruff-noqa/compile-real | 1 | 118.93 ± 1.2% | not timed | not timed | 13.79 ± 0.3% | 136.69 ± 3.2% | not timed | not timed | 118.71 ± 0.1% | | 1.00 | 8.63 | 0.87 |
| 05-lexer-veryl/compile-single | 1 | 15.03 ± 0.7% | not timed | not timed | 2.52 ± 0.7% | 6.30 ± 1.7% | not timed | not timed | 14.97 ± 2.0% | | 1.00 | 5.97 | 2.38 |
| 07-unicode-character-data/compile | 1 | 124.24 ± 2.9% | not timed | not timed | 25.95 ± 0.3% | 34.95 ± 13.9% | not timed | not timed | 123.87 ± 0.4% | | 1.00 | 4.79 | 3.55 |
| 09-aws-keys/compile-full | 1 | 56.27 ± 0.5% | not timed | not timed | 8.29 ± 0.8% | 22.82 ± 1.7% | not timed | not timed | 56.33 ± 0.5% | | 1.00 | 6.79 | 2.47 |
| 09-aws-keys/compile-quick | 1 | 199.21 ± 1.9% | not timed | not timed | 47.65 ± 0.5% | 132.00 ± 3.1% | not timed | not timed | 200.08 ± 1.6% | | 1.00 | 4.18 | 1.51 |
| 10-bounded-repeat/compile-context | 1 | 69.56 ± 2.1% | not timed | not timed | 11.19 ± 0.2% | 15.55 ± 3.1% | not timed | not timed | 69.21 ± 2.7% | | 1.00 | 6.21 | 4.47 |
| 10-bounded-repeat/compile-capitals | 1 | 82.53 ± 0.6% | not timed | not timed | 8.13 ± 0.4% | 23.11 ± 2.5% | not timed | not timed | 82.22 ± 0.9% | | 1.00 | 10.15 | 3.57 |
| 11-unstructured-to-json/compile | 1 | 193.49 ± 0.4% | not timed | not timed | 40.70 ± 1.0% | 66.51 ± 1.7% | not timed | not timed | 193.54 ± 0.9% | | 1.00 | 4.75 | 2.91 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.6% | not timed | not timed | 0.07 ± 1.4% | 0.10 ± 11.4% | not timed | not timed | 0.35 ± 1.7% | | 1.00 | 5.16 | 3.61 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.78 ± 2.9% | not timed | not timed | 6.71 ± 0.2% | 0.58 ± 17.5% | not timed | not timed | 7.83 ± 2.1% | | 0.99 | 1.16 | 13.43 |
| dictionary/search/english-10 | 690 | 379.14 ± 12.6% | not timed | not timed | 164.32 ± 1.1% | 0.00 ± 0.4% | not timed | not timed | 398.43 ± 12.0% | | 0.95 | 2.31 | 148095.92 |
| dictionary/search/english-15 | 15 | 558.28 ± 1.2% | not timed | not timed | 561.57 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 560.07 ± 1.7% | | 1.00 | 0.99 | 1516.49 |
| folly/awyer-inn-busted | 1 | 21099.77 ± 0.1% | not timed | not timed | 142.28 ± 0.2% | 43.86 ± 0.1% | not timed | not timed | 21170.87 ± 0.1% | | 1.00 | 148.29 | 481.02 |
| folly/literal-never-match-rare | 0 | 20938.55 ± 0.5% | not timed | not timed | 19784.52 ± 0.5% | 40465.25 ± 0.8% | not timed | not timed | 20994.36 ± 0.7% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12736.34 ± 1.4% | not timed | not timed | 19789.45 ± 0.6% | 2187.36 ± 0.8% | not timed | not timed | 12738.03 ± 1.0% | | 1.00 | 0.64 | 5.82 |
| folly/literal-never-match-tricksy | 1 | 8937.74 ± 0.4% | not timed | not timed | 4409.80 ± 0.1% | 2960.38 ± 0.8% | not timed | not timed | 8961.58 ± 0.1% | | 1.00 | 2.03 | 3.02 |
| grep/every-line | 239963 | 1308.65 ± 0.6% | not timed | not timed | 951.32 ± 0.4% | 382.58 ± 15.3% | not timed | not timed | 1313.27 ± 0.6% | | 1.00 | 1.38 | 3.42 |
| grep/long-words-ascii | 5073 | 527.14 ± 0.1% | not timed | not timed | 464.48 ± 0.2% | 46.35 ± 6.9% | not timed | not timed | 525.70 ± 0.2% | | 1.00 | 1.13 | 11.37 |
| imported/leipzig/twain | 811 | 18812.28 ± 4.7% | not timed | not timed | 19420.25 ± 2.1% | 11788.28 ± 11.5% | not timed | not timed | 18817.26 ± 1.3% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9592.20 ± 1.6% | not timed | not timed | 4239.28 ± 0.2% | 37.70 ± 1.8% | not timed | not timed | 9679.77 ± 1.8% | | 0.99 | 2.26 | 254.46 |
| imported/leipzig/shing | 1540 | 14177.35 ± 4.7% | not timed | not timed | 13391.09 ± 3.3% | 33.78 ± 0.2% | not timed | not timed | 14619.63 ± 3.8% | | 0.97 | 1.06 | 419.75 |
| imported/leipzig/huck-saw | 262 | 8288.28 ± 2.3% | not timed | not timed | 5589.79 ± 0.3% | 31.42 ± 0.2% | not timed | not timed | 8328.19 ± 2.8% | | 1.00 | 1.48 | 263.81 |
| imported/leipzig/word-ending-nn | 262 | 602.91 ± 0.1% | not timed | not timed | 616.97 ± 0.1% | 24.48 ± 0.7% | not timed | not timed | 604.28 ± 0.6% | | 1.00 | 0.98 | 24.62 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10139.16 ± 0.9% | not timed | not timed | 4423.54 ± 0.7% | 11.36 ± 0.1% | not timed | not timed | 10199.44 ± 1.1% | | 0.99 | 2.29 | 892.35 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7743.36 ± 2.2% | not timed | not timed | 5467.74 ± 0.1% | 16.73 ± 0.2% | not timed | not timed | 7772.14 ± 0.9% | | 1.00 | 1.42 | 462.89 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4182.64 ± 0.5% | not timed | not timed | 418.78 ± 0.2% | 10.95 ± 0.1% | not timed | not timed | 4177.31 ± 1.4% | | 1.00 | 9.99 | 381.91 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7197.12 ± 1.0% | not timed | not timed | 615.35 ± 0.1% | 10.88 ± 0.2% | not timed | not timed | 7235.78 ± 3.3% | | 0.99 | 11.70 | 661.73 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7093.11 ± 2.7% | not timed | not timed | 615.33 ± 0.1% | 9.62 ± 0.1% | not timed | not timed | 7076.74 ± 5.1% | | 1.00 | 11.53 | 737.70 |
| imported/leipzig/tom-river | 2 | 6416.48 ± 1.4% | not timed | not timed | 5100.25 ± 0.8% | 30.72 ± 0.1% | not timed | not timed | 6525.18 ± 2.0% | | 0.98 | 1.26 | 208.85 |
| imported/leipzig/ing | 78424 | 602.27 ± 0.4% | not timed | not timed | 570.06 ± 0.1% | 27.99 ± 3.3% | not timed | not timed | 601.60 ± 0.5% | | 1.00 | 1.06 | 21.52 |
| imported/leipzig/ing-whitespace | 55248 | 1919.02 ± 1.1% | not timed | not timed | 2053.90 ± 0.3% | 20.44 ± 2.7% | not timed | not timed | 1931.47 ± 0.4% | | 0.99 | 0.93 | 93.89 |
| imported/leipzig/awyer-inn | 209 | 6319.90 ± 1.4% | not timed | not timed | 4265.92 ± 0.8% | 22.49 ± 0.1% | not timed | not timed | 6324.05 ± 1.6% | | 1.00 | 1.48 | 281.01 |
| imported/leipzig/quotes-bounded | 8886 | 2377.92 ± 0.8% | not timed | not timed | 2958.41 ± 1.5% | 38.01 ± 0.1% | not timed | not timed | 2359.95 ± 0.8% | | 1.01 | 0.80 | 62.57 |
| imported/leipzig/non-ascii-alternate | 2 | 12651.95 ± 2.6% | not timed | not timed | 5655.48 ± 0.2% | 50.52 ± 0.1% | not timed | not timed | 12850.99 ± 1.3% | | 0.98 | 2.24 | 250.41 |
| imported/leipzig/math-symbols | 69 | 1984.47 ± 0.6% | not timed | not timed | 614.41 ± 0.1% | 36.45 ± 0.4% | not timed | not timed | 1983.43 ± 0.3% | | 1.00 | 3.23 | 54.44 |
| imported/leipzig/bounded-strings-ending-z | 0 | 573.34 ± 0.4% | not timed | not timed | 616.30 ± 0.2% | 22.19 ± 0.1% | not timed | not timed | 571.33 ± 0.3% | | 1.00 | 0.93 | 25.84 |
| imported/lh3lh3-reb/uri | 17549 | 916.32 ± 0.2% | not timed | not timed | 1059.23 ± 0.1% | 28.44 ± 5.9% | not timed | not timed | 917.96 ± 0.1% | | 1.00 | 0.87 | 32.22 |
| imported/lh3lh3-reb/email | 15057 | 1319.64 ± 0.3% | not timed | not timed | 1162.56 ± 0.1% | 30.21 ± 5.2% | not timed | not timed | 1323.26 ± 0.1% | | 1.00 | 1.14 | 43.69 |
| imported/lh3lh3-reb/date | 668 | 1100.50 ± 0.2% | not timed | not timed | 1034.44 ± 0.2% | 49.71 ± 3.8% | not timed | not timed | 1103.09 ± 0.2% | | 1.00 | 1.06 | 22.14 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.47 ± 0.1% | not timed | not timed | 423.35 ± 0.1% | 15.75 ± 1.3% | not timed | not timed | 657.52 ± 0.1% | | 1.00 | 1.55 | 41.74 |
| imported/mariomka/email | 92 | 23306.31 ± 1.3% | not timed | not timed | 29389.62 ± 0.6% | 32.74 ± 0.1% | not timed | not timed | 23580.79 ± 1.5% | | 0.99 | 0.79 | 711.81 |
| imported/mariomka/uri | 5301 | 5524.65 ± 1.1% | not timed | not timed | 6051.90 ± 1.7% | 32.62 ± 0.9% | not timed | not timed | 5550.52 ± 2.2% | | 1.00 | 0.91 | 169.37 |
| imported/mariomka/ip | 5 | 2567.12 ± 3.0% | not timed | not timed | 2959.03 ± 0.5% | 21.04 ± 0.3% | not timed | not timed | 2563.47 ± 3.7% | | 1.00 | 0.87 | 122.03 |
| imported/rsc/no-exponential | 0 | 599.49 ± 0.6% | not timed | not timed | 321.53 ± 0.1% | 23.84 ± 0.1% | not timed | not timed | 605.12 ± 0.3% | | 0.99 | 1.86 | 25.15 |
| imported/rsc/literal | 1 | 2412.32 ± 2.6% | not timed | not timed | 1563.07 ± 7.1% | 187.51 ± 17.9% | not timed | not timed | 2409.31 ± 5.3% | | 1.00 | 1.54 | 12.87 |
| imported/rsc/not-literal | 2 | 876.98 ± 0.1% | not timed | not timed | 727.11 ± 0.6% | 46.27 ± 2.8% | not timed | not timed | 878.56 ± 9.3% | | 1.00 | 1.21 | 18.95 |
| imported/rsc/match-class | 1 | 1726.15 ± 0.2% | not timed | not timed | 1614.25 ± 0.4% | 58.40 ± 14.4% | not timed | not timed | 1728.50 ± 3.1% | | 1.00 | 1.07 | 29.56 |
| imported/rsc/match-class-in-range | 1 | 1720.66 ± 0.2% | not timed | not timed | 2263.25 ± 6.6% | 59.74 ± 6.3% | not timed | not timed | 1720.58 ± 3.7% | | 1.00 | 0.76 | 28.80 |
| imported/rsc/match-class-unicode | 1 | 551.94 ± 0.4% | not timed | not timed | 508.70 ± 0.1% | 72.59 ± 0.3% | not timed | not timed | 550.78 ± 0.6% | | 1.00 | 1.09 | 7.60 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1450.34 ± 0.2% | not timed | not timed | 949.91 ± 0.1% | 228.94 ± 0.4% | not timed | not timed | 1451.61 ± 0.1% | | 1.00 | 1.53 | 6.34 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21635.01 ± 0.1% | not timed | not timed | 14184.91 ± 0.1% | 3434.32 ± 0.8% | not timed | not timed | 21723.13 ± 0.1% | | 1.00 | 1.53 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 708.17 ± 2.3% | not timed | not timed | 492.28 ± 0.7% | 82.43 ± 8.6% | not timed | not timed | 719.50 ± 5.8% | | 0.98 | 1.44 | 8.59 |
| imported/rsc/anchored-literal-long-match | 4 | 10780.67 ± 0.6% | not timed | not timed | 7282.76 ± 0.1% | 1221.43 ± 6.1% | not timed | not timed | 10814.65 ± 0.5% | | 1.00 | 1.48 | 8.83 |
| imported/rsc/one-pass-short | 17 | 430.21 ± 7.5% | not timed | not timed | 214.95 ± 0.0% | 29.91 ± 11.1% | not timed | not timed | 432.04 ± 2.1% | | 1.00 | 2.00 | 14.38 |
| imported/rsc/one-pass-short-not | 17 | 281.01 ± 2.7% | not timed | not timed | 224.75 ± 0.1% | 29.84 ± 11.4% | not timed | not timed | 280.01 ± 1.6% | | 1.00 | 1.25 | 9.42 |
| imported/rsc/one-pass-long-prefix | 26 | 376.38 ± 2.2% | not timed | not timed | 278.76 ± 0.2% | 104.46 ± 18.4% | not timed | not timed | 384.73 ± 8.5% | | 0.98 | 1.35 | 3.60 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.77 ± 2.2% | not timed | not timed | 281.69 ± 0.6% | 63.38 ± 21.7% | not timed | not timed | 381.93 ± 1.6% | | 1.00 | 1.36 | 6.04 |
| imported/rsc/long-needle1 | 31 | 21942.31 ± 0.3% | not timed | not timed | 20132.26 ± 0.0% | 3.76 ± 0.1% | not timed | not timed | 21912.57 ± 0.2% | | 1.00 | 1.09 | 5838.67 |
| imported/rsc/long-needle2 | 31 | 22085.62 ± 0.2% | not timed | not timed | 216.24 ± 0.4% | 3.76 ± 0.1% | not timed | not timed | 22092.16 ± 0.1% | | 1.00 | 102.13 | 5866.85 |
| imported/rsc/easy0-32 | 26 | 1402.44 ± 1.7% | not timed | not timed | 1551.35 ± 2.3% | 147.85 ± 16.2% | not timed | not timed | 1408.50 ± 1.6% | | 1.00 | 0.90 | 9.49 |
| imported/rsc/easy0-1k | 26 | 12942.62 ± 0.3% | not timed | not timed | 12717.32 ± 1.6% | 2306.12 ± 12.9% | not timed | not timed | 12887.55 ± 2.0% | | 1.00 | 1.02 | 5.61 |
| imported/rsc/easy0-32k | 26 | 22684.44 ± 1.7% | not timed | not timed | 20425.34 ± 0.0% | 18798.43 ± 24.2% | not timed | not timed | 22692.08 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 20885.79 ± 3.2% | not timed | not timed | 19366.49 ± 3.8% | 35472.06 ± 1.9% | not timed | not timed | 20878.33 ± 3.4% | | 1.00 | 1.08 | 0.59 |
| imported/rsc/easy1-32 | 19 | 809.54 ± 2.4% | not timed | not timed | 640.91 ± 0.9% | 128.27 ± 18.7% | not timed | not timed | 812.96 ± 3.3% | | 1.00 | 1.26 | 6.31 |
| imported/rsc/easy1-1k | 19 | 16601.18 ± 2.7% | not timed | not timed | 12789.17 ± 0.1% | 2485.04 ± 16.2% | not timed | not timed | 16642.83 ± 0.2% | | 1.00 | 1.30 | 6.68 |
| imported/rsc/easy1-32k | 19 | 521398.10 ± 0.1% | not timed | not timed | 411544.57 ± 0.1% | 20526.85 ± 0.1% | not timed | not timed | 522671.25 ± 0.1% | | 1.00 | 1.27 | 25.40 |
| imported/rsc/easy1-1mb | 19 | 16700586.15 ± 0.1% | not timed | not timed | 12976674.37 ± 0.1% | 37935.64 ± 1.9% | not timed | not timed | 16741920.52 ± 0.2% | | 1.00 | 1.29 | 440.23 |
| imported/rsc/medium-32 | 27 | 778.59 ± 2.2% | not timed | not timed | 631.22 ± 0.2% | 70.17 ± 13.3% | not timed | not timed | 787.32 ± 0.3% | | 0.99 | 1.23 | 11.10 |
| imported/rsc/medium-1k | 27 | 13784.77 ± 1.0% | not timed | not timed | 11326.90 ± 0.1% | 71.94 ± 0.1% | not timed | not timed | 14021.36 ± 0.2% | | 0.98 | 1.22 | 191.62 |
| imported/rsc/medium-32k | 27 | 428710.02 ± 0.9% | not timed | not timed | 350611.89 ± 0.1% | 48.52 ± 0.1% | not timed | not timed | 437691.81 ± 0.2% | | 0.98 | 1.22 | 8836.08 |
| imported/rsc/medium-1mb | 27 | 13898153.84 ± 0.1% | not timed | not timed | 11345650.35 ± 0.2% | 48.56 ± 0.1% | not timed | not timed | 14016195.35 ± 0.1% | | 0.99 | 1.22 | 286192.97 |
| imported/rsc/hard-32 | 58 | 422.71 ± 2.1% | not timed | not timed | 363.75 ± 0.3% | 47.38 ± 13.3% | not timed | not timed | 422.02 ± 0.4% | | 1.00 | 1.16 | 8.92 |
| imported/rsc/hard-1k | 27 | 13536.79 ± 0.1% | not timed | not timed | 11222.62 ± 0.0% | 40.67 ± 0.2% | not timed | not timed | 13568.11 ± 0.4% | | 1.00 | 1.21 | 332.81 |
| imported/rsc/hard-32k | 27 | 423545.96 ± 0.3% | not timed | not timed | 361018.68 ± 0.1% | 29.37 ± 0.1% | not timed | not timed | 423437.02 ± 0.4% | | 1.00 | 1.17 | 14421.94 |
| imported/rsc/hard-1mb | 51 | 8432513.04 ± 0.2% | not timed | not timed | 7196753.29 ± 0.1% | 29.42 ± 0.1% | not timed | not timed | 8444715.96 ± 0.1% | | 1.00 | 1.17 | 286656.11 |
| imported/rsc/reallyhard0-32 | 58 | 268.07 ± 2.5% | not timed | not timed | 224.31 ± 0.2% | 49.73 ± 7.4% | not timed | not timed | 267.76 ± 0.4% | | 1.00 | 1.20 | 5.39 |
| imported/rsc/reallyhard0-1k | 27 | 583.73 ± 0.5% | not timed | not timed | 582.63 ± 0.2% | 40.73 ± 0.1% | not timed | not timed | 579.56 ± 0.4% | | 1.01 | 1.00 | 14.33 |
| imported/rsc/reallyhard0-32k | 27 | 603.84 ± 0.3% | not timed | not timed | 616.53 ± 0.1% | 29.38 ± 0.1% | not timed | not timed | 599.53 ± 0.6% | | 1.01 | 0.98 | 20.55 |
| imported/rsc/reallyhard0-1mb | 51 | 569.50 ± 2.2% | not timed | not timed | 618.66 ± 0.2% | 29.39 ± 0.1% | not timed | not timed | 570.70 ± 1.1% | | 1.00 | 0.92 | 19.38 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.02 ± 2.0% | not timed | not timed | 196.03 ± 0.2% | 60.08 ± 12.5% | not timed | not timed | 292.12 ± 2.0% | | 1.00 | 1.49 | 4.86 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6918.39 ± 0.2% | not timed | not timed | 5936.05 ± 0.2% | 34.17 ± 7.1% | not timed | not timed | 6963.96 ± 0.2% | | 0.99 | 1.17 | 202.49 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21857.00 ± 0.0% | not timed | not timed | 19260.59 ± 0.1% | 24.73 ± 0.3% | not timed | not timed | 21771.77 ± 0.1% | | 1.00 | 1.13 | 883.68 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21198.54 ± 0.3% | not timed | not timed | 19399.12 ± 1.7% | 24.62 ± 0.8% | not timed | not timed | 21240.68 ± 0.7% | | 1.00 | 1.09 | 861.19 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.30 ± 1.8% | not timed | not timed | 214.45 ± 0.3% | 61.11 ± 14.6% | not timed | not timed | 285.68 ± 1.9% | | 1.00 | 1.33 | 4.67 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5858.47 ± 0.0% | not timed | not timed | 6211.37 ± 0.2% | 34.45 ± 4.7% | not timed | not timed | 5865.16 ± 0.0% | | 1.00 | 0.94 | 170.08 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21167.88 ± 0.1% | not timed | not timed | 19301.21 ± 0.2% | 24.76 ± 0.9% | not timed | not timed | 21156.54 ± 0.0% | | 1.00 | 1.10 | 854.84 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20848.43 ± 1.3% | not timed | not timed | 19183.28 ± 1.8% | 24.88 ± 0.1% | not timed | not timed | 20802.54 ± 1.9% | | 1.00 | 1.09 | 837.82 |
| imported/sherlock/name-sherlock | 776 | 19864.11 ± 0.3% | not timed | not timed | 18732.07 ± 4.0% | 9010.56 ± 26.7% | not timed | not timed | 19907.35 ± 2.8% | | 1.00 | 1.06 | 2.20 |
| imported/sherlock/name-holmes | 2766 | 14736.97 ± 1.3% | not timed | not timed | 15659.60 ± 0.3% | 3248.33 ± 11.3% | not timed | not timed | 14902.60 ± 1.4% | | 0.99 | 0.94 | 4.54 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19826.04 ± 1.8% | not timed | not timed | 18684.03 ± 0.2% | 7994.41 ± 48.3% | not timed | not timed | 19897.47 ± 2.2% | | 1.00 | 1.06 | 2.48 |
| imported/sherlock/name-sherlock-casei | 816 | 15453.85 ± 0.2% | not timed | not timed | 4006.08 ± 0.1% | 32.54 ± 0.1% | not timed | not timed | 15483.70 ± 0.3% | | 1.00 | 3.86 | 474.87 |
| imported/sherlock/name-holmes-casei | 2802 | 9303.06 ± 4.0% | not timed | not timed | 3309.35 ± 0.2% | 37.38 ± 0.9% | not timed | not timed | 9305.72 ± 2.9% | | 1.00 | 2.81 | 248.90 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12300.69 ± 0.6% | not timed | not timed | 3941.24 ± 0.1% | 32.49 ± 0.1% | not timed | not timed | 12305.90 ± 0.3% | | 1.00 | 3.12 | 378.58 |
| imported/sherlock/name-whitespace | 1461 | 15488.78 ± 1.8% | not timed | not timed | 14668.44 ± 0.1% | 6579.11 ± 20.6% | not timed | not timed | 15538.46 ± 1.7% | | 1.00 | 1.06 | 2.35 |
| imported/sherlock/name-alt1 | 1142 | 11588.18 ± 0.2% | not timed | not timed | 16646.48 ± 1.3% | 4118.88 ± 22.4% | not timed | not timed | 11590.00 ± 3.0% | | 1.00 | 0.70 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8842.55 ± 0.2% | not timed | not timed | 3825.80 ± 0.1% | 31.32 ± 0.2% | not timed | not timed | 8864.25 ± 0.2% | | 1.00 | 2.31 | 282.37 |
| imported/sherlock/name-alt3 | 4507 | 5534.90 ± 0.4% | not timed | not timed | 3633.04 ± 0.2% | 9.94 ± 3.4% | not timed | not timed | 5548.16 ± 0.6% | | 1.00 | 1.52 | 557.08 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.50 ± 1.4% | not timed | not timed | 285.48 ± 0.3% | 6.43 ± 0.2% | not timed | not timed | 1520.94 ± 1.3% | | 1.00 | 5.33 | 236.39 |
| imported/sherlock/name-alt4 | 3686 | 6412.98 ± 0.2% | not timed | not timed | 3785.57 ± 0.2% | 31.39 ± 0.1% | not timed | not timed | 6422.33 ± 0.2% | | 1.00 | 1.69 | 204.30 |
| imported/sherlock/name-alt4-casei | 4254 | 2791.27 ± 2.3% | not timed | not timed | 2585.51 ± 0.3% | 19.83 ± 0.3% | not timed | not timed | 2802.67 ± 1.0% | | 1.00 | 1.08 | 140.75 |
| imported/sherlock/name-alt5 | 4028 | 6340.49 ± 0.4% | not timed | not timed | 3741.86 ± 0.1% | 21.76 ± 0.2% | not timed | not timed | 6349.76 ± 0.2% | | 1.00 | 1.69 | 291.37 |
| imported/sherlock/name-alt5-casei | 4104 | 3490.99 ± 2.1% | not timed | not timed | 2204.10 ± 0.1% | 14.27 ± 0.2% | not timed | not timed | 3490.50 ± 0.9% | | 1.00 | 1.58 | 244.67 |
| imported/sherlock/no-match-uncommon | 0 | 21818.85 ± 0.3% | not timed | not timed | 19823.33 ± 0.4% | 37113.27 ± 0.6% | not timed | not timed | 21918.06 ± 0.1% | | 1.00 | 1.10 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19748.21 ± 0.1% | not timed | not timed | 19800.20 ± 0.7% | 1275.22 ± 0.8% | not timed | not timed | 19779.39 ± 0.3% | | 1.00 | 1.00 | 15.49 |
| imported/sherlock/no-match-really-common | 0 | 15345.58 ± 0.2% | not timed | not timed | 18949.17 ± 0.2% | 1275.22 ± 1.2% | not timed | not timed | 15338.53 ± 0.2% | | 1.00 | 0.81 | 12.03 |
| imported/sherlock/the-lower | 21654 | 2223.39 ± 0.7% | not timed | not timed | 2321.22 ± 0.4% | 236.31 ± 15.0% | not timed | not timed | 2226.08 ± 2.5% | | 1.00 | 0.96 | 9.41 |
| imported/sherlock/the-upper | 2223 | 12074.74 ± 2.5% | not timed | not timed | 13635.59 ± 0.4% | 2596.81 ± 14.7% | not timed | not timed | 12286.36 ± 2.1% | | 0.98 | 0.89 | 4.65 |
| imported/sherlock/the-casei | 23961 | 1933.05 ± 0.2% | not timed | not timed | 1319.02 ± 0.6% | 34.85 ± 0.6% | not timed | not timed | 1932.01 ± 0.5% | | 1.00 | 1.47 | 55.47 |
| imported/sherlock/everything-greedy | 581881 | 278.87 ± 0.9% | not timed | not timed | 164.74 ± 0.3% | 28.19 ± 34.5% | not timed | not timed | 279.21 ± 8.4% | | 1.00 | 1.69 | 9.89 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.67 ± 0.1% | not timed | not timed | 210.61 ± 1.0% | 32.99 ± 0.2% | not timed | not timed | 490.55 ± 0.1% | | 1.00 | 2.33 | 14.90 |
| imported/sherlock/letters | 447175 | 56.01 ± 9.6% | not timed | not timed | 31.64 ± 0.1% | 5.29 ± 18.2% | not timed | not timed | 60.28 ± 7.4% | | 0.93 | 1.77 | 10.59 |
| imported/sherlock/letters-upper | 14180 | 442.42 ± 0.4% | not timed | not timed | 370.65 ± 0.1% | 29.62 ± 22.2% | not timed | not timed | 445.67 ± 1.1% | | 0.99 | 1.19 | 14.94 |
| imported/sherlock/letters-lower | 432995 | 61.09 ± 1.1% | not timed | not timed | 33.91 ± 0.1% | 5.29 ± 34.1% | not timed | not timed | 61.40 ± 0.9% | | 0.99 | 1.80 | 11.54 |
| imported/sherlock/words | 447639 | 113.13 ± 0.8% | not timed | not timed | 82.60 ± 0.3% | 14.07 ± 26.5% | not timed | not timed | 112.97 ± 0.7% | | 1.00 | 1.37 | 8.04 |
| imported/sherlock/before-holmes | 4073 | 10307.63 ± 0.3% | not timed | not timed | 8463.58 ± 0.3% | 23.96 ± 2.2% | not timed | not timed | 10375.65 ± 0.3% | | 0.99 | 1.22 | 430.18 |
| imported/sherlock/before-after-holmes | 2593 | 9683.60 ± 0.6% | not timed | not timed | 9578.54 ± 0.2% | 23.78 ± 0.7% | not timed | not timed | 9767.30 ± 0.4% | | 0.99 | 1.01 | 407.19 |
| imported/sherlock/holmes-cochar-watson | 150 | 5227.59 ± 0.3% | not timed | not timed | 3430.91 ± 0.2% | 31.04 ± 0.1% | not timed | not timed | 5233.98 ± 0.3% | | 1.00 | 1.52 | 168.43 |
| imported/sherlock/holmes-coword-watson | 14309 | 1262.42 ± 5.0% | not timed | not timed | 1121.80 ± 0.1% | 6.79 ± 0.1% | not timed | not timed | 1261.77 ± 5.2% | | 1.00 | 1.13 | 186.01 |
| imported/sherlock/quotes | 14437 | 1457.95 ± 0.2% | not timed | not timed | 1765.76 ± 0.9% | 35.18 ± 0.2% | not timed | not timed | 1452.18 ± 0.3% | | 1.00 | 0.83 | 41.44 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17379.53 ± 0.3% | not timed | not timed | 16104.42 ± 0.9% | 36.67 ± 0.4% | not timed | not timed | 17426.84 ± 0.2% | | 1.00 | 1.08 | 473.95 |
| imported/sherlock/word-ending-n | 35297 | 473.25 ± 1.3% | not timed | not timed | 409.30 ± 0.1% | 23.54 ± 24.2% | not timed | not timed | 473.55 ± 0.2% | | 1.00 | 1.16 | 20.10 |
| imported/sherlock/repeated-class-negation | 2130 | 12614.55 ± 0.7% | not timed | not timed | 10832.96 ± 0.5% | 11.61 ± 0.2% | not timed | not timed | 12693.78 ± 0.7% | | 0.99 | 1.16 | 1086.78 |
| imported/sherlock/ing-suffix | 20547 | 559.96 ± 0.7% | not timed | not timed | 516.70 ± 0.1% | 28.84 ± 0.1% | not timed | not timed | 559.41 ± 0.5% | | 1.00 | 1.08 | 19.42 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1652.86 ± 0.3% | not timed | not timed | 2090.31 ± 0.3% | 20.50 ± 0.4% | not timed | not timed | 1657.90 ± 0.2% | | 1.00 | 0.79 | 80.62 |
| opt/accelerate/whole-line | 239963 | 457.40 ± 0.1% | not timed | not timed | 366.87 ± 0.7% | 91.49 ± 13.8% | not timed | not timed | 456.92 ± 0.3% | | 1.00 | 1.25 | 5.00 |
| opt/accelerate/non-dna | 16745 | 429.06 ± 0.8% | not timed | not timed | 402.52 ± 0.2% | 29.32 ± 20.4% | not timed | not timed | 430.41 ± 0.3% | | 1.00 | 1.07 | 14.63 |
| opt/backtrack/words-english | 40536 | 134.48 ± 0.2% | not timed | not timed | 97.87 ± 0.2% | 19.93 ± 9.3% | not timed | not timed | 134.27 ± 2.0% | | 1.00 | 1.37 | 6.75 |
| opt/fixed-length/too-small-ascii | 0 | 1320.62 ± 0.6% | not timed | not timed | 691.75 ± 1.8% | 80.17 ± 0.5% | not timed | not timed | 1333.24 ± 0.6% | | 0.99 | 1.91 | 16.47 |
| opt/fixed-length/too-big-ascii | 0 | 10305.50 ± 0.2% | not timed | not timed | 5703.11 ± 0.2% | 125.06 ± 0.8% | not timed | not timed | 10336.11 ± 0.4% | | 1.00 | 1.81 | 82.40 |
| opt/fixed-length/go33484-1 | 0 | 1986385.05 ± 0.2% | not timed | not timed | 1098953.68 ± 0.3% | 61537.00 ± 0.5% | not timed | not timed | 1975324.86 ± 0.4% | | 1.01 | 1.81 | 32.28 |
| opt/fixed-length/go33484-2 | 0 | 1979686.06 ± 0.4% | not timed | not timed | 1103369.40 ± 0.2% | 32432.55 ± 2.1% | not timed | not timed | 1978157.93 ± 0.4% | | 1.00 | 1.79 | 61.04 |
| opt/fixed-length/go33484-3 | 0 | 198020.56 ± 1.0% | not timed | not timed | 109039.05 ± 0.3% | 770.07 ± 0.5% | not timed | not timed | 197864.02 ± 0.6% | | 1.00 | 1.82 | 257.14 |
| opt/literal-alt/one-pattern | 1 | 560.73 ± 1.9% | not timed | not timed | 539.92 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 560.87 ± 1.6% | | 1.00 | 1.04 | 1411.94 |
| opt/onepass/fn-predicate | 916 | 380.42 ± 0.5% | not timed | not timed | 340.74 ± 0.2% | 198.04 ± 16.7% | not timed | not timed | 382.26 ± 0.8% | | 1.00 | 1.12 | 1.92 |
| opt/onepass/first-three-words-english | 35128 | 184.52 ± 3.1% | not timed | not timed | 202.51 ± 0.1% | 75.97 ± 13.8% | not timed | not timed | 185.40 ± 2.9% | | 1.00 | 0.91 | 2.43 |
| opt/prefilter/literal-english | 1 | 19573.85 ± 0.7% | not timed | not timed | 20177.64 ± 0.6% | 17666.39 ± 0.5% | not timed | not timed | 19582.92 ± 0.4% | | 1.00 | 0.97 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13525.01 ± 0.3% | not timed | not timed | 4317.53 ± 0.1% | 32.69 ± 0.3% | not timed | not timed | 13528.98 ± 0.2% | | 1.00 | 3.13 | 413.68 |
| opt/prefilter/literal-russian | 1 | 21150.07 ± 0.3% | not timed | not timed | 19723.04 ± 0.9% | 3320.86 ± 0.2% | not timed | not timed | 21161.49 ± 0.3% | | 1.00 | 1.07 | 6.37 |
| opt/prefilter/literal-casei-russian | 1 | 8580.67 ± 0.2% | not timed | not timed | 3894.69 ± 0.1% | 31.80 ± 0.2% | not timed | not timed | 8596.22 ± 0.1% | | 1.00 | 2.20 | 269.80 |
| opt/prefilter/rust-functions | 948 | 6795.09 ± 0.3% | not timed | not timed | 8922.52 ± 0.4% | 1877.89 ± 0.4% | not timed | not timed | 6802.17 ± 0.3% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29668275.28 ± 0.2% | not timed | not timed | 21383588.01 ± 0.2% | 50.25 ± 0.1% | not timed | not timed | 29494036.67 ± 0.0% | | 1.01 | 1.39 | 590412.77 |
| opt/reverse-inner/holmes | 2593 | 9667.94 ± 1.0% | not timed | not timed | 9399.98 ± 0.5% | 23.88 ± 1.2% | not timed | not timed | 9734.66 ± 0.8% | | 0.99 | 1.03 | 404.83 |
| opt/reverse-inner/email | 47 | 35525.13 ± 1.8% | not timed | not timed | 44940.98 ± 0.5% | 32.34 ± 0.2% | not timed | not timed | 36086.36 ± 1.9% | | 0.98 | 0.79 | 1098.66 |
| opt/reverse-inner/factored-prefix | 3542 | 593.63 ± 0.5% | not timed | not timed | 594.76 ± 0.1% | 12.54 ± 1.0% | not timed | not timed | 592.79 ± 0.7% | | 1.00 | 1.00 | 47.35 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20344.93 ± 0.2% | not timed | not timed | 618.32 ± 0.1% | 74.80 ± 0.1% | not timed | not timed | 20603.39 ± 0.1% | | 0.99 | 32.90 | 272.01 |
| opt/reverse-inner/no-quadratic-forward | 0 | 674.11 ± 5.5% | not timed | not timed | 286.37 ± 0.6% | 24.84 ± 0.0% | not timed | not timed | 669.44 ± 4.9% | | 1.01 | 2.35 | 27.13 |
| opt/reverse-suffix/holmes | 4073 | 10291.27 ± 0.4% | not timed | not timed | 8448.55 ± 0.4% | 23.92 ± 1.7% | not timed | not timed | 10341.55 ± 0.2% | | 1.00 | 1.22 | 430.22 |
| opt/reverse-suffix/no-quadratic | 0 | 20478.15 ± 0.2% | not timed | not timed | 619.05 ± 0.4% | 75.02 ± 0.1% | not timed | not timed | 20618.64 ± 0.5% | | 0.99 | 33.08 | 272.99 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.87 ± 5.4% | not timed | not timed | 132.33 ± 0.1% | 13.41 ± 15.8% | not timed | not timed | 158.74 ± 2.9% | | 1.01 | 1.21 | 11.92 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.47 ± 3.6% | not timed | not timed | 131.77 ± 0.2% | 12.86 ± 13.6% | not timed | not timed | 160.57 ± 0.3% | | 0.99 | 1.21 | 12.40 |
| reported/i1095-word-repetition/unicode-search | 512 | 201.18 ± 21.0% | not timed | not timed | 0.55 ± 0.3% | 112.22 ± 1.7% | not timed | not timed | 203.25 ± 21.8% | | 0.99 | 366.29 | 1.79 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.20 ± 0.4% | not timed | not timed | 290.38 ± 0.2% | 101.48 ± 7.2% | not timed | not timed | 321.99 ± 3.2% | | 1.00 | 1.11 | 3.17 |
| reported/i13-subset-regex/original-ascii | 4094 | 10169.95 ± 1.3% | not timed | not timed | 4471.02 ± 0.6% | 11.51 ± 0.1% | not timed | not timed | 10234.97 ± 2.1% | | 0.99 | 2.27 | 883.58 |
| reported/i13-subset-regex/original-unicode | 4094 | 10126.27 ± 1.3% | not timed | not timed | 249.99 ± 3.2% | 11.51 ± 0.1% | not timed | not timed | 10179.08 ± 1.7% | | 0.99 | 40.51 | 879.61 |
| reported/i13-subset-regex/big-ascii | 1955 | 9605.01 ± 3.4% | not timed | not timed | 68.10 ± 3.7% | 9.85 ± 0.2% | not timed | not timed | 9526.46 ± 3.2% | | 1.01 | 141.04 | 974.97 |
| reported/i13-subset-regex/big-unicode | 1955 | 9503.26 ± 3.7% | not timed | not timed | 12.29 ± 54.9% | 9.82 ± 0.2% | not timed | not timed | 9634.46 ± 2.8% | | 0.99 | 773.37 | 968.13 |
| reported/i13-subset-regex/huge-ascii | 55 | 9118.51 ± 3.3% | not timed | not timed | 11.07 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9132.84 ± 3.2% | | 1.00 | 824.08 | 1040.84 |
| reported/i13-subset-regex/huge-unicode | 55 | 9091.41 ± 3.4% | not timed | not timed | 11.01 ± 0.4% | 8.80 ± 0.1% | not timed | not timed | 9212.18 ± 3.3% | | 0.99 | 825.65 | 1033.53 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 11.07 ± 0.1% | 8.77 ± 0.9% | not timed | not timed | 6.04 ± 0.1% | | 1.00 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.06 ± 0.0% | not timed | not timed | 11.03 ± 0.3% | 8.79 ± 0.0% | not timed | not timed | 6.04 ± 0.1% | | 1.00 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 481.01 ± 0.2% | not timed | not timed | 104.29 ± 0.2% | 6.50 ± 0.1% | not timed | not timed | 479.74 ± 0.4% | | 1.00 | 4.61 | 73.96 |
| reported/i787-keywords/opt-ascii | 5674 | 481.36 ± 0.3% | not timed | not timed | 277.43 ± 0.4% | 10.34 ± 0.3% | not timed | not timed | 482.09 ± 0.2% | | 1.00 | 1.74 | 46.53 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.97 ± 0.1% | 0.05 ± 0.3% | not timed | not timed | 7.11 ± 0.1% | | 1.01 | 1.44 | 145.34 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.76 ± 0.2% | 0.01 ± 0.4% | not timed | not timed | 3.41 ± 0.1% | | 1.01 | 1.25 | 270.65 |
| slow/quadratic-haystack-1x | 100 | 22.81 ± 7.3% | not timed | not timed | 10.03 ± 0.3% | 1.01 ± 13.2% | not timed | not timed | 22.88 ± 1.9% | | 1.00 | 2.27 | 22.65 |
| slow/quadratic-haystack-2x | 200 | 20.22 ± 1.1% | not timed | not timed | 5.54 ± 0.4% | 0.54 ± 0.7% | not timed | not timed | 20.16 ± 7.4% | | 1.00 | 3.65 | 37.14 |
| unicode/codepoints/any-one | 1112064 | 293.35 ± 0.3% | not timed | not timed | 175.34 ± 0.2% | 17.98 ± 4.2% | not timed | not timed | 292.73 ± 0.5% | | 1.00 | 1.67 | 16.31 |
| unicode/codepoints/any-all | 4382592 | 292.30 ± 1.5% | not timed | not timed | 247.02 ± 0.2% | 117.48 ± 0.1% | not timed | not timed | 291.89 ± 0.3% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.73 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.41 ± 0.3% | not timed | not timed | 616.36 ± 0.2% | 135.38 ± 0.5% | not timed | not timed | 603.10 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.41 ± 0.3% | not timed | not timed | 39.37 ± 0.3% | 3.94 ± 0.8% | not timed | not timed | 45.38 ± 0.3% | | 1.00 | 1.15 | 11.51 |
| unicode/overlapping-words/english | 6156 | 26.48 ± 3.3% | not timed | not timed | 6.18 ± 0.2% | 2.35 ± 0.3% | not timed | not timed | 26.19 ± 3.5% | | 1.01 | 4.28 | 11.29 |
| unicode/overlapping-words/russian | 5710 | 13.05 ± 6.5% | not timed | not timed | 5.38 ± 0.1% | 6.23 ± 9.9% | not timed | not timed | 12.79 ± 0.2% | | 1.02 | 2.43 | 2.10 |
| unicode/word/boundary-any-english | 450561 | 121.15 ± 7.3% | not timed | not timed | 82.70 ± 0.1% | 11.62 ± 23.9% | not timed | not timed | 126.67 ± 0.9% | | 0.96 | 1.46 | 10.43 |
| unicode/word/boundary-long-english | 3466 | 609.15 ± 0.7% | not timed | not timed | 603.58 ± 0.0% | 32.74 ± 0.4% | not timed | not timed | 609.66 ± 1.0% | | 1.00 | 1.01 | 18.61 |
| unicode/word/around-holmes-english | 27 | 18346.14 ± 0.2% | not timed | not timed | 19798.02 ± 0.2% | 22.21 ± 0.8% | not timed | not timed | 18382.97 ± 0.3% | | 1.00 | 0.93 | 826.14 |
| wild/bibleref/long | 874 | 568.48 ± 0.3% | not timed | not timed | 586.01 ± 0.1% | 6.82 ± 0.1% | not timed | not timed | 566.94 ± 0.1% | | 1.00 | 0.97 | 83.31 |
| wild/bibleref/short | 30 | 29.44 ± 2.8% | not timed | not timed | 32.40 ± 0.2% | 14.07 ± 10.6% | not timed | not timed | 29.66 ± 2.7% | | 0.99 | 0.91 | 2.09 |
| wild/bibleref/line | 874 | 396.50 ± 1.9% | not timed | not timed | 222.97 ± 0.2% | 9.12 ± 8.3% | not timed | not timed | 396.05 ± 0.1% | | 1.00 | 1.78 | 43.49 |
| wild/caddy/caddy | 6 | 414.48 ± 2.3% | not timed | not timed | 246.47 ± 4.4% | 67.59 ± 12.9% | not timed | not timed | 419.83 ± 0.5% | | 0.99 | 1.68 | 6.13 |
| wild/dot-star-capture/rust-src-tools | 6 | 1055.10 ± 1.0% | not timed | not timed | 350.53 ± 0.4% | 13.50 ± 0.4% | not timed | not timed | 1060.53 ± 0.7% | | 0.99 | 3.01 | 78.16 |
| wild/ruff/noqa | 84 | 444.12 ± 0.1% | not timed | not timed | 475.86 ± 0.1% | 19.60 ± 2.3% | not timed | not timed | 443.77 ± 1.1% | | 1.00 | 0.93 | 22.66 |
| wild/ruff/unnecessary-coding-comment | 16 | 980.17 ± 0.5% | not timed | not timed | 701.39 ± 0.3% | 136.21 ± 11.1% | not timed | not timed | 978.40 ± 0.3% | | 1.00 | 1.40 | 7.20 |
| wild/ruff/string-quote-prefix | 2972 | 1418.66 ± 0.7% | not timed | not timed | 502.30 ± 0.1% | 313.60 ± 27.6% | not timed | not timed | 1419.93 ± 0.7% | | 1.00 | 2.82 | 4.52 |
| wild/ruff/space-around-operator | 1224378 | 226.10 ± 2.0% | not timed | not timed | 188.54 ± 0.0% | 18.40 ± 1.7% | not timed | not timed | 226.38 ± 2.2% | | 1.00 | 1.20 | 12.29 |
| wild/ruff/shebang | 282 | 1021.52 ± 0.4% | not timed | not timed | 328.06 ± 0.1% | 111.57 ± 9.1% | not timed | not timed | 1022.88 ± 0.4% | | 1.00 | 3.11 | 9.16 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13516.63 ± 0.4% | not timed | not timed | 13833.74 ± 0.6% | 6909.41 ± 0.5% | not timed | not timed | 13508.98 ± 0.2% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12851.02 ± 0.3% | not timed | not timed | 13496.74 ± 0.1% | 6393.35 ± 1.3% | not timed | not timed | 12841.84 ± 0.1% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12647.88 ± 0.4% | not timed | not timed | 13662.92 ± 0.5% | 6585.44 ± 0.5% | not timed | not timed | 12662.38 ± 0.7% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9722.67 ± 0.3% | not timed | not timed | 13615.90 ± 0.7% | 6712.24 ± 1.0% | not timed | not timed | 9710.30 ± 0.6% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 456.63 ± 0.5% | not timed | not timed | 64.63 ± 0.5% | 2.22 ± 0.5% | not timed | not timed | 460.05 ± 0.7% | | 0.99 | 7.06 | 205.82 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 55.3% | not timed | not timed | 0.01 ± 1.4% | 0.01 ± 24.2% | not timed | not timed | 0.03 ± 74.9% | | 0.99 | 3.07 | 3.86 |
| dictionary/compile/english-15 | 1 | 0.35 ± 0.9% | not timed | not timed | 0.07 ± 1.7% | 0.10 ± 12.5% | not timed | not timed | 0.35 ± 31.1% | | 1.00 | 5.10 | 3.44 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.0% | not timed | not timed | 0.02 ± 1.1% | 34.51 ± 7.3% | not timed | not timed | 0.23 ± 2.2% | | 1.00 | 12.50 | 0.0067 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.99 ± 6.7% | not timed | not timed | 11.57 ± 0.3% | 53.26 ± 19.4% | not timed | not timed | 47.87 ± 2.6% | | 1.00 | 4.15 | 0.90 |
| reported/i787-keywords/compile | 1 | 36.91 ± 15.8% | not timed | not timed | 2.11 ± 0.4% | 16.98 ± 28.1% | not timed | not timed | 36.87 ± 3.2% | | 1.00 | 17.48 | 2.17 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 403.19 ± 6.3% | not timed | not timed | 127.30 ± 0.2% | 561.73 ± 23.8% | not timed | not timed | 422.25 ± 6.8% | | 0.95 | 3.17 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.65 ± 2.3% | not timed | not timed | 4.06 ± 0.4% | 42.90 ± 14.3% | not timed | not timed | 49.73 ± 3.1% | | 1.00 | 12.24 | 1.16 |
| unicode/compile/one-letter | 53 | 6.60 ± 14.3% | not timed | not timed | 4.47 ± 0.2% | 63.95 ± 3.6% | not timed | not timed | 6.69 ± 14.1% | | 0.99 | 1.48 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.04 ± 4.1% | not timed | not timed | 0.10 ± 0.4% | 63.12 ± 14.2% | not timed | not timed | 1.04 ± 14.9% | | 1.00 | 10.69 | 0.0165 |
| unicode/compile/fifty-letters-ascii | 1 | 244.10 ± 4.4% | not timed | not timed | 52.57 ± 0.1% | 185.48 ± 14.9% | not timed | not timed | 245.98 ± 9.3% | | 0.99 | 4.64 | 1.32 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 371.52 ± 26.7% | not timed | not timed | 45.10 ± 0.4% | 659.46 ± 30.9% | not timed | not timed | 373.57 ± 2.5% | | 0.99 | 8.24 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 678.54 ± 1.3% | not timed | not timed | 146.71 ± 0.2% | 647.27 ± 31.3% | not timed | not timed | 677.30 ± 11.2% | | 1.00 | 4.63 | 1.05 |
| unicode/compile/negated-class-matches-codepoint | 1 | 326.44 ± 3.9% | not timed | not timed | 51.04 ± 0.3% | 1202.96 ± 4.5% | not timed | not timed | 334.99 ± 4.2% | | 0.97 | 6.40 | 0.27 |
| wild/bibleref/compile | 3 | 5.91 ± 2.6% | not timed | not timed | 1.90 ± 0.6% | 30.66 ± 5.0% | not timed | not timed | 5.97 ± 3.4% | | 0.99 | 3.12 | 0.19 |
| wild/url/compile | 1 | 0.56 ± 15.2% | not timed | not timed | 0.14 ± 0.4% | 0.41 ± 26.9% | not timed | not timed | 0.56 ± 18.1% | | 0.99 | 3.90 | 1.36 |

