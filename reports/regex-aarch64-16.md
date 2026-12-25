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
| literal: a word | 217 | 18479.25 ± 1.0% | 10526.82 ± 1.2% | 33.99 ± 0.2% | 17572.61 ± 1.5% | 9208.15 ± 7.0% | 17.58 ± 0.3% | 85.64 ± 0.1% | 18543.23 ± 2.1% | 1.76 | 1.00 | 1.05 | 2.01 |
| literal: a word that is not there | 0 | 20805.46 ± 3.7% | 9661.48 ± 1.7% | 34.02 ± 0.4% | 19048.59 ± 3.2% | 27656.55 ± 1.9% | 17.42 ± 0.1% | 81.64 ± 0.4% | 20639.50 ± 1.1% | 2.15 | 1.01 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6411.70 ± 0.2% | 1766.62 ± 0.2% | 16.83 ± 0.5% | 3936.37 ± 0.5% | 21.87 ± 0.1% | 5.44 ± 0.1% | 6.73 ± 0.1% | 6406.55 ± 0.7% | 3.63 | 1.00 | 1.63 | 293.15 |
| literal: a word in any case | 217 | 14037.22 ± 1.3% | 1904.58 ± 0.2% | 24.33 ± 0.3% | 3971.64 ± 0.1% | 37.90 ± 0.3% | refused | differs | 14089.78 ± 0.9% | 7.37 | 1.00 | 3.53 | 370.37 |
| literal: an href attribute | 33 | 15396.15 ± 0.6% | 610.50 ± 0.3% | 31.07 ± 0.2% | 16696.53 ± 1.5% | 2257.32 ± 0.4% | 13.44 ± 0.1% | 74.82 ± 0.3% | 15452.91 ± 2.3% | 25.22 | 1.00 | 0.92 | 6.82 |
| literal: a word, second text | 123 | 19380.96 ± 1.8% | 4515.27 ± 0.3% | 33.34 ± 0.2% | 17933.79 ± 0.8% | 7507.58 ± 5.1% | 20.44 ± 0.5% | 68.42 ± 0.1% | 19384.72 ± 1.7% | 4.29 | 1.00 | 1.08 | 2.58 |
| class: two capitalized words | 1331 | 1153.45 ± 0.5% | 603.05 ± 0.3% | 31.32 ± 0.1% | 585.10 ± 0.4% | 40.69 ± 3.0% | 14.95 ± 0.5% | 68.24 ± 0.5% | 1152.17 ± 0.4% | 1.91 | 1.00 | 1.97 | 28.35 |
| class: a word that ends in ing | 3399 | 574.17 ± 0.4% | 574.03 ± 0.2% | 20.88 ± 0.1% | 546.96 ± 0.1% | 29.63 ± 5.1% | 8.25 ± 0.3% | 18.20 ± 0.1% | 575.32 ± 0.5% | 1.00 | 1.00 | 1.05 | 19.38 |
| class: a word in capitals | 2332 | 1529.57 ± 0.2% | 605.79 ± 0.2% | 33.30 ± 0.1% | 572.27 ± 0.4% | 43.43 ± 3.0% | 17.28 ± 0.3% | 82.69 ± 0.4% | 1527.82 ± 0.3% | 2.52 | 1.00 | 2.67 | 35.22 |
| class: a number | 8288 | 2579.21 ± 0.3% | 846.61 ± 0.1% | 32.93 ± 0.4% | 1724.89 ± 0.1% | 42.05 ± 16.4% | 0.55 ± 0.5% | 56.71 ± 0.2% | 2586.76 ± 1.1% | 3.05 | 1.00 | 1.50 | 61.34 |
| class: two capitalized words, second text | 5359 | 522.60 ± 0.5% | 528.11 ± 0.1% | 27.89 ± 0.1% | 484.86 ± 0.4% | 35.42 ± 14.3% | 17.39 ± 0.5% | 63.54 ± 0.1% | 521.29 ± 0.3% | 0.99 | 1.00 | 1.08 | 14.76 |
| other: a word between two words | 6104 | 782.81 ± 0.2% | 600.61 ± 0.2% | 28.14 ± 0.1% | 738.70 ± 0.1% | 110.11 ± 22.0% | 11.36 ± 0.2% | 68.98 ± 0.2% | 784.99 ± 0.2% | 1.30 | 1.00 | 1.06 | 7.11 |
| other: a number before a unit, second text | 1481 | 6074.78 ± 0.4% | 1121.55 ± 0.1% | 31.70 ± 0.2% | 5621.38 ± 0.5% | 40.67 ± 0.2% | 18.49 ± 0.1% | 66.80 ± 0.3% | 6066.06 ± 1.1% | 5.42 | 1.00 | 1.08 | 149.38 |
| other: a heading's start tag | 110 | 13889.37 ± 1.5% | 742.32 ± 0.4% | 32.72 ± 0.1% | 1708.56 ± 0.2% | 1581.53 ± 4.7% | 16.17 ± 0.5% | 88.21 ± 0.7% | 13929.28 ± 1.7% | 18.71 | 1.00 | 8.13 | 8.78 |
| other: a whole word | 217 | 15505.19 ± 0.7% | 597.85 ± 0.6% | 34.46 ± 0.6% | 14236.06 ± 0.9% | 49.40 ± 0.2% | 13.26 ± 0.1% | 55.80 ± 0.1% | 15506.68 ± 1.3% | 25.93 | 1.00 | 1.09 | 313.85 |
| other: a line's first word, second text | 3716 | 2582.99 ± 0.4% | 592.04 ± 0.2% | 36.51 ± 0.4% | 1708.15 ± 0.8% | 62.88 ± 6.7% | refused | refused | 2600.24 ± 1.2% | 4.36 | 0.99 | 1.51 | 41.08 |
| other: fourteen octets before an x | 87 | 21291.21 ± 2.6% | 238.83 ± 0.9% | 7.86 ± 0.2% | 3955.88 ± 1.4% | 10.65 ± 0.4% | differs | 17.66 ± 0.2% | 20892.82 ± 7.4% | 89.15 | 1.02 | 5.38 | 1999.81 |
| other: a Greek word | 21815 | 529.88 ± 0.2% | 424.00 ± 0.1% | 42.10 ± 0.1% | 283.97 ± 0.2% | 47.38 ± 9.6% | differs | refused | 528.90 ± 0.7% | 1.25 | 1.00 | 1.87 | 11.18 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.58 ± 0.3% | 29.61 ± 0.1% | 1.02 ± 0.4% | 19.82 ± 0.6% | 2.78 ± 0.4% | differs | 4.00 ± 0.1% | 29.64 ± 0.1% | 1.00 | 1.00 | 1.49 | 10.63 |
| a UUID | 32895 | 24.83 ± 0.2% | 24.60 ± 0.2% | 0.86 ± 0.4% | 15.17 ± 0.6% | 3.10 ± 0.5% | 0.75 ± 0.4% | 3.61 ± 0.2% | 24.67 ± 0.2% | 1.01 | 1.01 | 1.64 | 8.01 |
| an IPv4 address | 33176 | 39.15 ± 0.3% | 39.11 ± 0.2% | 2.35 ± 0.2% | 29.08 ± 0.4% | 6.66 ± 0.2% | differs | 4.16 ± 0.2% | 39.15 ± 0.3% | 1.00 | 1.00 | 1.35 | 5.88 |
| a date and time | 32954 | 34.09 ± 0.4% | 34.31 ± 0.2% | 1.66 ± 0.1% | 21.49 ± 0.8% | 7.03 ± 0.2% | 1.30 ± 0.1% | 7.14 ± 0.4% | 34.14 ± 0.2% | 0.99 | 1.00 | 1.59 | 4.85 |
| a field path | 32606 | 33.05 ± 0.3% | 33.07 ± 0.2% | 1.16 ± 0.1% | 23.26 ± 0.4% | 3.51 ± 1.6% | differs | 2.90 ± 0.4% | 33.05 ± 0.3% | 1.00 | 1.00 | 1.42 | 9.43 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.26 ± 0.9% | 11.27 ± 1.7% | 11.29 ± 1.3% | 11.94 ± 0.1% | 4.98 ± 1.5% | 0.98 ± 0.2% | none | 11.25 ± 4.2% | 1.00 | 1.00 | 0.94 | 2.26 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 275.08 ± 0.3% | 275.01 ± 0.2% | 329.29 ± 0.4% | 86.79 ± 0.9% | 219.29 ± 0.8% | 509.81 ± 0.6% | 3763.32 ± 0.3% | 275.18 ± 0.4% | 1.00 | 1.00 | 3.17 | 1.25 |
| a UUID | 62 | 190.88 ± 0.7% | 190.80 ± 0.1% | 216.27 ± 0.2% | 45.93 ± 0.7% | 97.78 ± 1.0% | 200.68 ± 2.3% | 4514.30 ± 0.7% | 190.86 ± 0.1% | 1.00 | 1.00 | 4.16 | 1.95 |
| an IPv4 address | 29 | 433.49 ± 0.6% | 433.03 ± 0.6% | 582.84 ± 1.1% | 79.24 ± 1.5% | 129.94 ± 1.7% | 322.79 ± 2.7% | 7653.16 ± 0.1% | 434.46 ± 0.7% | 1.00 | 1.00 | 5.47 | 3.34 |
| a date and time | 56 | 290.33 ± 0.5% | 290.24 ± 0.3% | 350.59 ± 0.4% | 73.98 ± 0.4% | 135.54 ± 1.5% | 347.65 ± 0.7% | 4981.11 ± 0.7% | 290.26 ± 0.2% | 1.00 | 1.00 | 3.92 | 2.14 |
| a field path | 39 | 299.98 ± 0.3% | 299.11 ± 0.3% | 363.04 ± 0.9% | 79.67 ± 0.6% | 201.84 ± 33.4% | 547.59 ± 2.3% | 4862.44 ± 0.2% | 299.94 ± 0.2% | 1.00 | 1.00 | 3.77 | 1.49 |
| literal: a word | 7 | 604.44 ± 0.4% | 648.79 ± 0.4% | 1057.71 ± 0.0% | 494.01 ± 0.4% | 623.52 ± 1.0% | 1002.53 ± 0.5% | 30658.12 ± 0.2% | 604.33 ± 0.3% | 0.93 | 1.00 | 1.22 | 0.97 |
| literal: a word that is not there | 8 | 574.11 ± 0.2% | 619.29 ± 0.2% | 985.22 ± 0.6% | 453.25 ± 0.2% | 596.20 ± 0.8% | 941.09 ± 0.7% | 29449.96 ± 0.3% | 574.47 ± 0.2% | 0.93 | 1.00 | 1.27 | 0.96 |
| literal: one of four words | 26 | 243.41 ± 0.3% | 366.21 ± 0.5% | 471.40 ± 0.5% | 51.04 ± 0.8% | 240.85 ± 1.2% | 386.57 ± 0.3% | 15635.12 ± 0.5% | 243.26 ± 0.6% | 0.66 | 1.00 | 4.77 | 1.01 |
| literal: a word in any case | 11 | 455.14 ± 0.3% | 487.00 ± 0.4% | 683.16 ± 0.1% | 15.59 ± 0.5% | 649.70 ± 2.3% | refused | 23764.30 ± 0.5% | 455.40 ± 0.1% | 0.93 | 1.00 | 29.20 | 0.70 |
| literal: an href attribute | 12 | 317.44 ± 0.4% | 327.78 ± 0.2% | 406.68 ± 0.4% | 45.52 ± 0.5% | 499.53 ± 1.1% | 801.28 ± 0.5% | 22437.61 ± 0.1% | 317.11 ± 0.4% | 0.97 | 1.00 | 6.97 | 0.64 |
| literal: a word, second text | 10 | 522.21 ± 0.4% | 572.09 ± 0.6% | 869.00 ± 0.7% | 399.76 ± 0.7% | 535.25 ± 2.0% | 827.81 ± 0.4% | 27577.72 ± 0.1% | 522.76 ± 0.7% | 0.91 | 1.00 | 1.31 | 0.98 |
| class: two capitalized words | 23 | 457.80 ± 0.2% | 480.33 ± 0.2% | 671.22 ± 0.3% | 100.77 ± 2.6% | 499.33 ± 1.2% | 787.01 ± 0.5% | 6383.98 ± 0.1% | 457.90 ± 0.2% | 0.95 | 1.00 | 4.54 | 0.92 |
| class: a word that ends in ing | 9 | 578.09 ± 0.5% | 637.65 ± 0.2% | 1023.51 ± 0.1% | 131.87 ± 0.5% | 754.13 ± 1.0% | 1134.32 ± 0.5% | 15965.85 ± 0.2% | 578.04 ± 0.3% | 0.91 | 1.00 | 4.38 | 0.77 |
| class: a word in capitals | 16 | 554.54 ± 0.3% | 587.12 ± 0.1% | 894.36 ± 0.1% | 134.92 ± 1.5% | 747.07 ± 1.4% | 1044.45 ± 1.5% | 8401.89 ± 0.1% | 554.38 ± 0.3% | 0.94 | 1.00 | 4.11 | 0.74 |
| class: a number | 6 | 708.59 ± 0.3% | 762.76 ± 0.3% | 1361.16 ± 0.2% | 41.43 ± 2.2% | 1395.91 ± 0.5% | 1927.38 ± 0.6% | 23186.26 ± 0.1% | 709.21 ± 0.3% | 0.93 | 1.00 | 17.11 | 0.51 |
| class: two capitalized words, second text | 23 | 457.19 ± 0.3% | 480.40 ± 0.7% | 670.15 ± 0.7% | 102.31 ± 2.8% | 501.60 ± 1.4% | 802.61 ± 0.4% | 6381.50 ± 0.1% | 458.06 ± 0.8% | 0.95 | 1.00 | 4.47 | 0.91 |
| other: a word between two words | 13 | 513.69 ± 0.4% | 533.15 ± 0.4% | 781.18 ± 0.5% | 132.65 ± 1.0% | 506.87 ± 1.1% | 827.33 ± 0.7% | 14783.79 ± 0.1% | 513.63 ± 0.5% | 0.96 | 1.00 | 3.87 | 1.01 |
| other: a number before a unit, second text | 15 | 467.14 ± 0.2% | 511.73 ± 0.3% | 734.22 ± 0.3% | 39.02 ± 1.1% | 631.74 ± 0.6% | 925.25 ± 0.7% | 15429.43 ± 0.1% | 467.06 ± 0.3% | 0.91 | 1.00 | 11.97 | 0.74 |
| other: a heading's start tag | 13 | 336.16 ± 0.4% | 341.54 ± 0.5% | 429.21 ± 0.2% | 43.70 ± 0.4% | 626.65 ± 0.6% | 900.51 ± 0.1% | 18600.89 ± 0.1% | 336.51 ± 0.2% | 0.98 | 1.00 | 7.69 | 0.54 |
| other: a whole word | 11 | 540.35 ± 0.4% | 576.12 ± 0.6% | 875.32 ± 0.4% | 118.99 ± 0.2% | 560.43 ± 1.7% | 860.97 ± 0.3% | 26907.72 ± 0.1% | 540.40 ± 0.1% | 0.94 | 1.00 | 4.54 | 0.96 |
| other: a line's first word, second text | 17 | 536.83 ± 0.3% | 572.99 ± 0.5% | 867.14 ± 0.5% | 128.55 ± 0.1% | 711.57 ± 1.3% | refused | refused | 536.72 ± 0.5% | 0.94 | 1.00 | 4.18 | 0.75 |
| other: fourteen octets before an x | 16 | 105.31 ± 0.9% | 151.44 ± 1.4% | 167.75 ± 1.1% | 14.99 ± 0.6% | 450.36 ± 1.8% | 446.50 ± 0.5% | 13014.80 ± 0.3% | 105.52 ± 0.6% | 0.70 | 1.00 | 7.02 | 0.23 |
| other: a Greek word | 8 | 533.38 ± 0.2% | 671.05 ± 0.4% | 1115.91 ± 0.1% | 59.19 ± 0.7% | 1386.83 ± 1.8% | 1955.97 ± 0.5% | refused | 533.00 ± 0.4% | 0.79 | 1.00 | 9.01 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17053.65 ± 1.6% | not timed | not timed | 15939.43 ± 1.8% | 2091.58 ± 17.0% | not timed | not timed | 17038.02 ± 1.2% | | 1.00 | 1.07 | 8.15 |
| 01-literal/sherlock-casei-en | 522 | 11732.34 ± 2.4% | not timed | not timed | 3590.96 ± 0.2% | 32.47 ± 0.2% | not timed | not timed | 11785.84 ± 1.7% | | 1.00 | 3.27 | 361.30 |
| 01-literal/sherlock-ru | 724 | 17978.68 ± 0.7% | not timed | not timed | 17292.45 ± 0.7% | 1489.59 ± 20.1% | not timed | not timed | 17986.33 ± 0.9% | | 1.00 | 1.04 | 12.07 |
| 01-literal/sherlock-casei-ru | 746 | 6168.89 ± 0.7% | not timed | not timed | 3326.83 ± 0.2% | 31.74 ± 1.3% | not timed | not timed | 6163.03 ± 0.2% | | 1.00 | 1.85 | 194.34 |
| 01-literal/sherlock-zh | 30 | 17968.85 ± 0.5% | not timed | not timed | 18244.17 ± 1.3% | 2761.31 ± 9.4% | not timed | not timed | 17883.06 ± 1.7% | | 1.00 | 0.98 | 6.51 |
| 02-literal-alternate/sherlock-en | 714 | 6126.62 ± 1.1% | not timed | not timed | 3929.48 ± 0.4% | 16.44 ± 6.3% | not timed | not timed | 6136.44 ± 0.4% | | 1.00 | 1.56 | 372.67 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1977.74 ± 0.9% | not timed | not timed | 698.75 ± 0.3% | 11.03 ± 0.1% | not timed | not timed | 1978.92 ± 0.7% | | 1.00 | 2.83 | 179.26 |
| 02-literal-alternate/sherlock-ru | 899 | 5554.70 ± 0.1% | not timed | not timed | 3251.10 ± 0.2% | 22.43 ± 0.1% | not timed | not timed | 5552.95 ± 0.3% | | 1.00 | 1.71 | 247.60 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.87 ± 0.6% | not timed | not timed | 1234.08 ± 0.1% | 9.15 ± 0.2% | not timed | not timed | 2054.60 ± 0.5% | | 1.00 | 1.67 | 224.75 |
| 02-literal-alternate/sherlock-zh | 207 | 7309.97 ± 0.9% | not timed | not timed | 4154.86 ± 0.2% | 31.53 ± 0.1% | not timed | not timed | 7309.20 ± 1.1% | | 1.00 | 1.76 | 231.84 |
| 03-date/ascii | 111817 | 132.17 ± 0.8% | not timed | not timed | 95.67 ± 0.1% | 0.20 ± 2.9% | not timed | not timed | 133.19 ± 0.8% | | 0.99 | 1.38 | 672.44 |
| 04-ruff-noqa/real | 84 | 444.83 ± 0.2% | not timed | not timed | 481.43 ± 0.1% | 19.65 ± 1.5% | not timed | not timed | 445.38 ± 0.1% | | 1.00 | 0.92 | 22.64 |
| 04-ruff-noqa/tweaked | 44 | 843.10 ± 0.2% | not timed | not timed | 472.73 ± 0.1% | 368.74 ± 1.0% | not timed | not timed | 841.52 ± 0.1% | | 1.00 | 1.78 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.89 ± 0.3% | not timed | not timed | 5.45 ± 0.3% | 0.21 ± 1.9% | not timed | not timed | 5.89 ± 0.2% | | 1.00 | 1.08 | 28.66 |
| 06-cloud-flare-redos/original | 107 | 445.29 ± 0.3% | not timed | not timed | 216.78 ± 0.0% | 22.89 ± 0.4% | not timed | not timed | 445.50 ± 0.1% | | 1.00 | 2.05 | 19.45 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.08 ± 0.2% | not timed | not timed | 227.94 ± 0.1% | 26.77 ± 0.5% | not timed | not timed | 445.56 ± 0.0% | | 1.00 | 1.96 | 16.66 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.03 ± 0.1% | not timed | not timed | 252.97 ± 0.8% | 28.95 ± 0.1% | not timed | not timed | 627.99 ± 0.1% | | 1.00 | 2.48 | 21.70 |
| 07-unicode-character-data/parse-line | 558784 | 235.24 ± 2.9% | not timed | not timed | 183.70 ± 0.1% | 42.45 ± 6.0% | not timed | not timed | 239.38 ± 1.9% | | 0.98 | 1.28 | 5.54 |
| 08-words/all-english | 56691 | 124.67 ± 0.3% | not timed | not timed | 82.91 ± 0.4% | 12.00 ± 11.5% | not timed | not timed | 125.36 ± 0.2% | | 0.99 | 1.50 | 10.39 |
| 08-words/long-english | 839 | 615.07 ± 0.5% | not timed | not timed | 597.54 ± 0.1% | 32.60 ± 0.7% | not timed | not timed | 616.64 ± 0.9% | | 1.00 | 1.03 | 18.87 |
| 09-aws-keys/full | 0 | 1001.17 ± 0.2% | not timed | not timed | 497.34 ± 0.3% | 64.75 ± 0.2% | not timed | not timed | 1002.31 ± 0.2% | | 1.00 | 2.01 | 15.46 |
| 09-aws-keys/quick | 0 | 956.50 ± 0.2% | not timed | not timed | 995.79 ± 0.1% | 418.03 ± 1.0% | not timed | not timed | 957.14 ± 0.2% | | 1.00 | 0.96 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 578.75 ± 2.7% | not timed | not timed | 517.53 ± 0.5% | 19.55 ± 0.6% | not timed | not timed | 577.47 ± 3.1% | | 1.00 | 1.12 | 29.61 |
| 10-bounded-repeat/letters-ru | 3475 | 505.81 ± 1.2% | not timed | not timed | 479.14 ± 0.1% | 21.88 ± 9.3% | not timed | not timed | 508.30 ± 0.9% | | 1.00 | 1.06 | 23.12 |
| 10-bounded-repeat/context | 53 | 105.91 ± 2.1% | not timed | not timed | 65.71 ± 0.3% | 19.84 ± 0.1% | not timed | not timed | 106.19 ± 1.8% | | 1.00 | 1.61 | 5.34 |
| 10-bounded-repeat/capitals | 11 | 634.89 ± 8.2% | not timed | not timed | 618.24 ± 0.1% | 35.39 ± 0.2% | not timed | not timed | 636.46 ± 8.1% | | 1.00 | 1.03 | 17.94 |
| 11-unstructured-to-json/extract | 600 | 90.65 ± 0.4% | not timed | not timed | 78.84 ± 0.3% | 45.85 ± 6.2% | not timed | not timed | 90.49 ± 0.2% | | 1.00 | 1.15 | 1.98 |
| 12-dictionary/single | 1 | 561.30 ± 1.6% | not timed | not timed | 562.86 ± 0.2% | 0.41 ± 0.1% | not timed | not timed | 561.53 ± 2.0% | | 1.00 | 1.00 | 1376.60 |
| 14-quadratic/1x | 100 | 22.74 ± 1.4% | not timed | not timed | 10.05 ± 0.3% | 0.98 ± 4.6% | not timed | not timed | 22.73 ± 3.3% | | 1.00 | 2.26 | 23.24 |
| 14-quadratic/2x | 200 | 20.12 ± 0.9% | not timed | not timed | 5.55 ± 0.2% | 0.53 ± 1.1% | not timed | not timed | 20.16 ± 0.5% | | 1.00 | 3.62 | 37.68 |
| 14-quadratic/10x | 1000 | 12.44 ± 1.1% | not timed | not timed | 1.21 ± 0.1% | 0.11 ± 1.7% | not timed | not timed | 12.42 ± 0.3% | | 1.00 | 10.25 | 108.39 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 0.7% | not timed | not timed | 0.34 ± 0.7% | 0.55 ± 4.4% | not timed | not timed | 1.11 ± 2.4% | | 1.01 | 3.26 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 121.22 ± 1.6% | not timed | not timed | 13.83 ± 0.4% | 139.58 ± 2.3% | not timed | not timed | 121.32 ± 1.2% | | 1.00 | 8.76 | 0.87 |
| 05-lexer-veryl/compile-single | 1 | 14.95 ± 1.3% | not timed | not timed | 2.50 ± 1.1% | 6.49 ± 2.5% | not timed | not timed | 14.85 ± 2.1% | | 1.01 | 5.97 | 2.30 |
| 07-unicode-character-data/compile | 1 | 126.20 ± 0.9% | not timed | not timed | 25.83 ± 0.5% | 36.25 ± 1.5% | not timed | not timed | 125.61 ± 0.5% | | 1.00 | 4.89 | 3.48 |
| 09-aws-keys/compile-full | 1 | 56.70 ± 0.3% | not timed | not timed | 8.29 ± 0.8% | 23.37 ± 0.6% | not timed | not timed | 56.44 ± 0.2% | | 1.00 | 6.84 | 2.43 |
| 09-aws-keys/compile-quick | 1 | 200.52 ± 0.4% | not timed | not timed | 47.33 ± 0.3% | 132.93 ± 2.9% | not timed | not timed | 200.51 ± 0.3% | | 1.00 | 4.24 | 1.51 |
| 10-bounded-repeat/compile-context | 1 | 68.19 ± 1.8% | not timed | not timed | 11.16 ± 0.1% | 16.07 ± 2.1% | not timed | not timed | 68.63 ± 1.0% | | 0.99 | 6.11 | 4.24 |
| 10-bounded-repeat/compile-capitals | 1 | 82.17 ± 2.1% | not timed | not timed | 8.08 ± 0.2% | 23.69 ± 1.9% | not timed | not timed | 81.42 ± 0.6% | | 1.01 | 10.17 | 3.47 |
| 11-unstructured-to-json/compile | 1 | 196.45 ± 0.3% | not timed | not timed | 41.72 ± 0.5% | 68.13 ± 2.8% | not timed | not timed | 196.25 ± 0.7% | | 1.00 | 4.71 | 2.88 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.3% | not timed | not timed | 0.07 ± 1.2% | 0.10 ± 16.0% | not timed | not timed | 0.35 ± 0.5% | | 1.00 | 5.13 | 3.58 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.83 ± 0.4% | not timed | not timed | 6.69 ± 0.5% | 0.57 ± 10.1% | not timed | not timed | 7.82 ± 0.3% | | 1.00 | 1.17 | 13.76 |
| dictionary/search/english-10 | 690 | 428.13 ± 6.4% | not timed | not timed | 165.11 ± 0.6% | 0.00 ± 0.5% | not timed | not timed | 425.28 ± 6.9% | | 1.01 | 2.59 | 166452.66 |
| dictionary/search/english-15 | 15 | 558.73 ± 1.7% | not timed | not timed | 558.52 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 561.64 ± 1.4% | | 0.99 | 1.00 | 1520.93 |
| folly/awyer-inn-busted | 1 | 21073.51 ± 0.1% | not timed | not timed | 143.54 ± 0.1% | 43.80 ± 0.1% | not timed | not timed | 21168.79 ± 0.0% | | 1.00 | 146.81 | 481.10 |
| folly/literal-never-match-rare | 0 | 21073.93 ± 0.5% | not timed | not timed | 19884.37 ± 0.4% | 40763.07 ± 1.0% | not timed | not timed | 21086.94 ± 0.7% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12808.49 ± 3.0% | not timed | not timed | 19822.83 ± 0.5% | 2186.05 ± 0.5% | not timed | not timed | 12810.78 ± 2.7% | | 1.00 | 0.65 | 5.86 |
| folly/literal-never-match-tricksy | 1 | 8956.36 ± 0.1% | not timed | not timed | 4407.07 ± 0.7% | 3040.93 ± 0.5% | not timed | not timed | 8973.65 ± 0.1% | | 1.00 | 2.03 | 2.95 |
| grep/every-line | 239963 | 1306.66 ± 0.5% | not timed | not timed | 954.85 ± 1.2% | 367.29 ± 18.3% | not timed | not timed | 1308.63 ± 0.5% | | 1.00 | 1.37 | 3.56 |
| grep/long-words-ascii | 5073 | 527.63 ± 0.3% | not timed | not timed | 469.98 ± 0.1% | 46.37 ± 6.3% | not timed | not timed | 525.28 ± 0.1% | | 1.00 | 1.12 | 11.38 |
| imported/leipzig/twain | 811 | 19004.31 ± 1.3% | not timed | not timed | 19594.88 ± 0.3% | 11958.14 ± 9.6% | not timed | not timed | 19023.18 ± 0.3% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9678.91 ± 2.4% | not timed | not timed | 4252.64 ± 0.7% | 37.69 ± 0.3% | not timed | not timed | 9731.72 ± 1.6% | | 0.99 | 2.28 | 256.82 |
| imported/leipzig/shing | 1540 | 14373.31 ± 3.1% | not timed | not timed | 13518.36 ± 0.5% | 34.09 ± 0.1% | not timed | not timed | 14742.41 ± 3.4% | | 0.97 | 1.06 | 421.69 |
| imported/leipzig/huck-saw | 262 | 8287.11 ± 2.5% | not timed | not timed | 5606.78 ± 0.1% | 30.42 ± 0.1% | not timed | not timed | 8445.84 ± 2.8% | | 0.98 | 1.48 | 272.45 |
| imported/leipzig/word-ending-nn | 262 | 603.91 ± 0.5% | not timed | not timed | 617.07 ± 0.5% | 24.30 ± 0.8% | not timed | not timed | 605.89 ± 0.5% | | 1.00 | 0.98 | 24.85 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10169.52 ± 1.1% | not timed | not timed | 4486.66 ± 0.6% | 11.52 ± 1.1% | not timed | not timed | 10208.48 ± 3.7% | | 1.00 | 2.27 | 882.99 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7857.90 ± 2.1% | not timed | not timed | 5489.38 ± 0.1% | 16.88 ± 0.0% | not timed | not timed | 7947.85 ± 1.5% | | 0.99 | 1.43 | 465.59 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4191.57 ± 0.6% | not timed | not timed | 417.23 ± 0.4% | 11.10 ± 0.1% | not timed | not timed | 4196.63 ± 0.8% | | 1.00 | 10.05 | 377.71 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7367.77 ± 2.2% | not timed | not timed | 615.18 ± 0.4% | 11.13 ± 0.1% | not timed | not timed | 7403.54 ± 2.5% | | 1.00 | 11.98 | 661.95 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7198.42 ± 2.9% | not timed | not timed | 615.39 ± 0.1% | 9.75 ± 0.0% | not timed | not timed | 7226.24 ± 11.4% | | 1.00 | 11.70 | 738.18 |
| imported/leipzig/tom-river | 2 | 6513.97 ± 1.8% | not timed | not timed | 5158.33 ± 0.0% | 30.84 ± 0.2% | not timed | not timed | 6612.06 ± 1.6% | | 0.99 | 1.26 | 211.21 |
| imported/leipzig/ing | 78424 | 604.81 ± 1.2% | not timed | not timed | 570.86 ± 0.0% | 28.28 ± 2.8% | not timed | not timed | 602.68 ± 0.9% | | 1.00 | 1.06 | 21.39 |
| imported/leipzig/ing-whitespace | 55248 | 1945.58 ± 1.2% | not timed | not timed | 2058.26 ± 0.2% | 20.55 ± 2.9% | not timed | not timed | 1951.74 ± 1.3% | | 1.00 | 0.95 | 94.68 |
| imported/leipzig/awyer-inn | 209 | 6359.09 ± 1.1% | not timed | not timed | 4282.79 ± 0.2% | 22.68 ± 0.1% | not timed | not timed | 6399.59 ± 1.1% | | 0.99 | 1.48 | 280.44 |
| imported/leipzig/quotes-bounded | 8886 | 2402.85 ± 1.0% | not timed | not timed | 3030.17 ± 0.3% | 38.29 ± 0.2% | not timed | not timed | 2411.82 ± 1.0% | | 1.00 | 0.79 | 62.76 |
| imported/leipzig/non-ascii-alternate | 2 | 12852.58 ± 2.9% | not timed | not timed | 5671.19 ± 0.1% | 50.72 ± 0.1% | not timed | not timed | 13106.73 ± 2.0% | | 0.98 | 2.27 | 253.40 |
| imported/leipzig/math-symbols | 69 | 1986.88 ± 0.9% | not timed | not timed | 614.34 ± 0.5% | 36.53 ± 0.1% | not timed | not timed | 1983.92 ± 1.4% | | 1.00 | 3.23 | 54.39 |
| imported/leipzig/bounded-strings-ending-z | 0 | 567.76 ± 0.6% | not timed | not timed | 616.21 ± 0.1% | 22.47 ± 0.1% | not timed | not timed | 573.77 ± 0.4% | | 0.99 | 0.92 | 25.27 |
| imported/lh3lh3-reb/uri | 17549 | 913.68 ± 0.1% | not timed | not timed | 1070.03 ± 0.2% | 27.89 ± 2.1% | not timed | not timed | 915.02 ± 0.6% | | 1.00 | 0.85 | 32.76 |
| imported/lh3lh3-reb/email | 15057 | 1320.84 ± 0.1% | not timed | not timed | 1169.57 ± 0.2% | 31.12 ± 3.9% | not timed | not timed | 1325.44 ± 0.1% | | 1.00 | 1.13 | 42.44 |
| imported/lh3lh3-reb/date | 668 | 1100.27 ± 0.2% | not timed | not timed | 1042.42 ± 0.6% | 51.23 ± 3.9% | not timed | not timed | 1102.74 ± 0.2% | | 1.00 | 1.06 | 21.48 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.32 ± 0.2% | not timed | not timed | 423.90 ± 0.1% | 15.78 ± 1.3% | not timed | not timed | 658.55 ± 0.2% | | 1.00 | 1.55 | 41.72 |
| imported/mariomka/email | 92 | 23550.22 ± 1.2% | not timed | not timed | 29441.44 ± 2.0% | 32.76 ± 0.1% | not timed | not timed | 23578.86 ± 1.1% | | 1.00 | 0.80 | 718.91 |
| imported/mariomka/uri | 5301 | 5583.52 ± 0.8% | not timed | not timed | 6108.48 ± 0.2% | 32.60 ± 0.4% | not timed | not timed | 5631.55 ± 0.7% | | 0.99 | 0.91 | 171.28 |
| imported/mariomka/ip | 5 | 2574.16 ± 2.7% | not timed | not timed | 2968.41 ± 0.2% | 21.08 ± 0.3% | not timed | not timed | 2570.03 ± 3.5% | | 1.00 | 0.87 | 122.13 |
| imported/rsc/no-exponential | 0 | 601.98 ± 0.2% | not timed | not timed | 324.20 ± 0.2% | 23.82 ± 0.3% | not timed | not timed | 608.02 ± 0.2% | | 0.99 | 1.86 | 25.27 |
| imported/rsc/literal | 1 | 2374.50 ± 2.5% | not timed | not timed | 1598.59 ± 7.7% | 189.31 ± 15.1% | not timed | not timed | 2380.93 ± 2.9% | | 1.00 | 1.49 | 12.54 |
| imported/rsc/not-literal | 2 | 876.24 ± 0.5% | not timed | not timed | 719.48 ± 0.2% | 46.41 ± 9.0% | not timed | not timed | 878.26 ± 2.2% | | 1.00 | 1.22 | 18.88 |
| imported/rsc/match-class | 1 | 1718.14 ± 2.5% | not timed | not timed | 1680.72 ± 0.3% | 58.36 ± 6.6% | not timed | not timed | 1722.66 ± 0.4% | | 1.00 | 1.02 | 29.44 |
| imported/rsc/match-class-in-range | 1 | 1723.49 ± 3.5% | not timed | not timed | 2341.44 ± 6.8% | 59.99 ± 7.1% | not timed | not timed | 1717.04 ± 0.6% | | 1.00 | 0.74 | 28.73 |
| imported/rsc/match-class-unicode | 1 | 551.70 ± 0.6% | not timed | not timed | 511.55 ± 0.0% | 72.70 ± 0.3% | not timed | not timed | 550.24 ± 0.3% | | 1.00 | 1.08 | 7.59 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1445.23 ± 0.1% | not timed | not timed | 950.32 ± 0.1% | 228.78 ± 1.0% | not timed | not timed | 1448.25 ± 0.1% | | 1.00 | 1.52 | 6.32 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21640.52 ± 0.1% | not timed | not timed | 14175.15 ± 0.1% | 3421.71 ± 1.1% | not timed | not timed | 21740.63 ± 0.4% | | 1.00 | 1.53 | 6.32 |
| imported/rsc/anchored-literal-short-match | 4 | 707.35 ± 1.7% | not timed | not timed | 486.16 ± 0.1% | 82.29 ± 9.0% | not timed | not timed | 718.21 ± 1.7% | | 0.98 | 1.45 | 8.60 |
| imported/rsc/anchored-literal-long-match | 4 | 10734.21 ± 1.5% | not timed | not timed | 7229.77 ± 0.2% | 1240.91 ± 6.6% | not timed | not timed | 10784.71 ± 1.9% | | 1.00 | 1.48 | 8.65 |
| imported/rsc/one-pass-short | 17 | 428.72 ± 5.8% | not timed | not timed | 217.34 ± 0.1% | 30.05 ± 10.3% | not timed | not timed | 426.55 ± 1.6% | | 1.01 | 1.97 | 14.26 |
| imported/rsc/one-pass-short-not | 17 | 280.93 ± 1.8% | not timed | not timed | 225.01 ± 0.2% | 31.47 ± 12.6% | not timed | not timed | 281.16 ± 0.3% | | 1.00 | 1.25 | 8.93 |
| imported/rsc/one-pass-long-prefix | 26 | 377.23 ± 1.8% | not timed | not timed | 283.61 ± 0.3% | 97.19 ± 14.5% | not timed | not timed | 386.65 ± 0.4% | | 0.98 | 1.33 | 3.88 |
| imported/rsc/one-pass-long-prefix-not | 26 | 381.75 ± 2.1% | not timed | not timed | 286.70 ± 0.4% | 64.33 ± 22.2% | not timed | not timed | 382.66 ± 6.3% | | 1.00 | 1.33 | 5.93 |
| imported/rsc/long-needle1 | 31 | 21902.83 ± 0.2% | not timed | not timed | 20135.23 ± 0.1% | 3.76 ± 0.2% | not timed | not timed | 21897.81 ± 0.2% | | 1.00 | 1.09 | 5826.15 |
| imported/rsc/long-needle2 | 31 | 22080.22 ± 0.1% | not timed | not timed | 216.65 ± 0.2% | 3.75 ± 0.3% | not timed | not timed | 22083.66 ± 0.1% | | 1.00 | 101.91 | 5882.72 |
| imported/rsc/easy0-32 | 26 | 1402.28 ± 1.9% | not timed | not timed | 1527.43 ± 1.0% | 148.73 ± 18.3% | not timed | not timed | 1407.51 ± 1.1% | | 1.00 | 0.92 | 9.43 |
| imported/rsc/easy0-1k | 26 | 12873.45 ± 1.5% | not timed | not timed | 12496.24 ± 0.5% | 2307.88 ± 15.6% | not timed | not timed | 12872.80 ± 0.7% | | 1.00 | 1.03 | 5.58 |
| imported/rsc/easy0-32k | 26 | 22688.73 ± 1.7% | not timed | not timed | 20391.66 ± 0.1% | 18723.22 ± 30.9% | not timed | not timed | 22691.71 ± 0.0% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 20231.01 ± 3.4% | not timed | not timed | 18699.10 ± 2.6% | 32792.61 ± 11.8% | not timed | not timed | 20095.13 ± 5.3% | | 1.01 | 1.08 | 0.62 |
| imported/rsc/easy1-32 | 19 | 810.63 ± 2.3% | not timed | not timed | 627.56 ± 0.3% | 125.89 ± 17.4% | not timed | not timed | 814.31 ± 2.0% | | 1.00 | 1.29 | 6.44 |
| imported/rsc/easy1-1k | 19 | 16614.33 ± 2.6% | not timed | not timed | 12534.50 ± 0.2% | 2473.61 ± 16.2% | not timed | not timed | 16691.90 ± 0.4% | | 1.00 | 1.33 | 6.72 |
| imported/rsc/easy1-32k | 19 | 522608.57 ± 0.2% | not timed | not timed | 398061.90 ± 0.5% | 20474.69 ± 0.2% | not timed | not timed | 523507.84 ± 0.1% | | 1.00 | 1.31 | 25.52 |
| imported/rsc/easy1-1mb | 19 | 16741174.40 ± 0.1% | not timed | not timed | 12873917.68 ± 0.4% | 37199.23 ± 3.6% | not timed | not timed | 16750419.26 ± 0.2% | | 1.00 | 1.30 | 450.04 |
| imported/rsc/medium-32 | 27 | 783.33 ± 2.6% | not timed | not timed | 632.10 ± 0.4% | 70.03 ± 12.1% | not timed | not timed | 787.11 ± 0.3% | | 1.00 | 1.24 | 11.19 |
| imported/rsc/medium-1k | 27 | 13925.00 ± 0.3% | not timed | not timed | 11231.81 ± 0.1% | 72.22 ± 0.0% | not timed | not timed | 14009.91 ± 0.2% | | 0.99 | 1.24 | 192.81 |
| imported/rsc/medium-32k | 27 | 434836.69 ± 1.1% | not timed | not timed | 349326.54 ± 0.2% | 48.63 ± 0.1% | not timed | not timed | 436429.79 ± 0.2% | | 1.00 | 1.24 | 8942.27 |
| imported/rsc/medium-1mb | 27 | 13997036.97 ± 0.3% | not timed | not timed | 11142920.17 ± 0.2% | 48.49 ± 0.4% | not timed | not timed | 13974934.17 ± 0.5% | | 1.00 | 1.26 | 288653.28 |
| imported/rsc/hard-32 | 58 | 423.00 ± 2.1% | not timed | not timed | 366.27 ± 0.2% | 49.53 ± 7.3% | not timed | not timed | 421.70 ± 0.6% | | 1.00 | 1.15 | 8.54 |
| imported/rsc/hard-1k | 27 | 13521.43 ± 0.6% | not timed | not timed | 11436.92 ± 0.1% | 40.82 ± 0.2% | not timed | not timed | 13513.37 ± 0.4% | | 1.00 | 1.18 | 331.24 |
| imported/rsc/hard-32k | 27 | 423194.96 ± 0.7% | not timed | not timed | 365880.87 ± 0.2% | 29.45 ± 0.0% | not timed | not timed | 423287.31 ± 0.4% | | 1.00 | 1.16 | 14371.50 |
| imported/rsc/hard-1mb | 51 | 8418527.93 ± 0.5% | not timed | not timed | 7247443.44 ± 0.1% | 29.46 ± 0.0% | not timed | not timed | 8292452.37 ± 0.1% | | 1.02 | 1.16 | 285725.19 |
| imported/rsc/reallyhard0-32 | 58 | 267.94 ± 0.3% | not timed | not timed | 222.87 ± 0.1% | 43.42 ± 3.1% | not timed | not timed | 267.36 ± 8.1% | | 1.00 | 1.20 | 6.17 |
| imported/rsc/reallyhard0-1k | 27 | 583.45 ± 0.5% | not timed | not timed | 583.57 ± 0.2% | 36.70 ± 0.0% | not timed | not timed | 581.24 ± 0.6% | | 1.00 | 1.00 | 15.90 |
| imported/rsc/reallyhard0-32k | 27 | 604.67 ± 1.0% | not timed | not timed | 617.73 ± 0.1% | 29.43 ± 0.1% | not timed | not timed | 597.84 ± 0.7% | | 1.01 | 0.98 | 20.55 |
| imported/rsc/reallyhard0-1mb | 51 | 567.20 ± 1.7% | not timed | not timed | 617.64 ± 0.7% | 29.40 ± 0.1% | not timed | not timed | 562.09 ± 0.2% | | 1.01 | 0.92 | 19.30 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.91 ± 2.1% | not timed | not timed | 196.81 ± 0.1% | 60.83 ± 7.7% | not timed | not timed | 291.83 ± 7.2% | | 1.00 | 1.48 | 4.80 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6904.15 ± 0.1% | not timed | not timed | 5974.33 ± 0.3% | 34.18 ± 1.4% | not timed | not timed | 6927.10 ± 0.1% | | 1.00 | 1.16 | 201.97 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21743.00 ± 0.1% | not timed | not timed | 19289.44 ± 0.0% | 24.80 ± 0.8% | not timed | not timed | 21754.11 ± 0.1% | | 1.00 | 1.13 | 876.85 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 20873.16 ± 2.2% | not timed | not timed | 19035.33 ± 1.5% | 24.91 ± 0.4% | not timed | not timed | 20672.26 ± 1.3% | | 1.01 | 1.10 | 838.06 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.07 ± 1.8% | not timed | not timed | 212.67 ± 0.1% | 61.53 ± 14.2% | not timed | not timed | 285.28 ± 1.8% | | 1.00 | 1.34 | 4.63 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5862.80 ± 0.2% | not timed | not timed | 6200.90 ± 0.2% | 34.47 ± 1.4% | not timed | not timed | 5871.94 ± 0.3% | | 1.00 | 0.95 | 170.08 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21019.84 ± 0.1% | not timed | not timed | 19338.15 ± 0.1% | 24.98 ± 0.7% | not timed | not timed | 21130.75 ± 0.1% | | 0.99 | 1.09 | 841.44 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20254.89 ± 2.2% | not timed | not timed | 18705.10 ± 1.7% | 24.74 ± 3.8% | not timed | not timed | 20322.52 ± 0.4% | | 1.00 | 1.08 | 818.84 |
| imported/sherlock/name-sherlock | 776 | 19424.09 ± 4.7% | not timed | not timed | 18496.99 ± 0.6% | 8776.25 ± 25.5% | not timed | not timed | 19400.45 ± 2.5% | | 1.00 | 1.05 | 2.21 |
| imported/sherlock/name-holmes | 2766 | 14242.59 ± 4.8% | not timed | not timed | 15453.44 ± 0.5% | 3290.83 ± 6.0% | not timed | not timed | 14675.04 ± 5.5% | | 0.97 | 0.92 | 4.33 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19366.88 ± 1.3% | not timed | not timed | 18443.19 ± 0.5% | 7986.79 ± 14.2% | not timed | not timed | 19419.87 ± 0.4% | | 1.00 | 1.05 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15298.69 ± 0.3% | not timed | not timed | 4014.45 ± 0.2% | 32.48 ± 0.6% | not timed | not timed | 15300.38 ± 0.7% | | 1.00 | 3.81 | 471.09 |
| imported/sherlock/name-holmes-casei | 2802 | 9284.15 ± 5.1% | not timed | not timed | 3311.45 ± 0.2% | 37.35 ± 0.4% | not timed | not timed | 9286.55 ± 2.8% | | 1.00 | 2.80 | 248.54 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12234.14 ± 0.2% | not timed | not timed | 3940.12 ± 0.2% | 32.44 ± 0.2% | not timed | not timed | 12218.34 ± 0.3% | | 1.00 | 3.11 | 377.18 |
| imported/sherlock/name-whitespace | 1461 | 15027.39 ± 0.4% | not timed | not timed | 14439.08 ± 0.3% | 7355.47 ± 26.7% | not timed | not timed | 15037.00 ± 1.4% | | 1.00 | 1.04 | 2.04 |
| imported/sherlock/name-alt1 | 1142 | 11439.31 ± 3.1% | not timed | not timed | 16430.93 ± 1.2% | 4129.79 ± 16.5% | not timed | not timed | 11484.62 ± 0.9% | | 1.00 | 0.70 | 2.77 |
| imported/sherlock/name-alt2 | 3542 | 8782.35 ± 0.5% | not timed | not timed | 3823.00 ± 0.2% | 31.18 ± 0.2% | not timed | not timed | 8804.13 ± 0.6% | | 1.00 | 2.30 | 281.68 |
| imported/sherlock/name-alt3 | 4507 | 5528.99 ± 0.4% | not timed | not timed | 3626.74 ± 0.2% | 9.96 ± 1.1% | not timed | not timed | 5540.43 ± 0.5% | | 1.00 | 1.52 | 555.15 |
| imported/sherlock/name-alt3-casei | 4593 | 1522.67 ± 2.5% | not timed | not timed | 285.66 ± 0.4% | 6.43 ± 0.2% | not timed | not timed | 1523.58 ± 2.1% | | 1.00 | 5.33 | 236.75 |
| imported/sherlock/name-alt4 | 3686 | 6344.01 ± 0.4% | not timed | not timed | 3778.84 ± 0.2% | 31.25 ± 0.3% | not timed | not timed | 6341.45 ± 0.4% | | 1.00 | 1.68 | 203.03 |
| imported/sherlock/name-alt4-casei | 4254 | 2781.53 ± 2.5% | not timed | not timed | 2577.98 ± 0.2% | 19.84 ± 0.1% | not timed | not timed | 2792.07 ± 1.3% | | 1.00 | 1.08 | 140.20 |
| imported/sherlock/name-alt5 | 4028 | 6311.40 ± 0.6% | not timed | not timed | 3741.49 ± 0.2% | 21.83 ± 0.2% | not timed | not timed | 6303.10 ± 0.4% | | 1.00 | 1.69 | 289.14 |
| imported/sherlock/name-alt5-casei | 4104 | 3471.76 ± 1.7% | not timed | not timed | 2221.45 ± 0.3% | 14.33 ± 0.1% | not timed | not timed | 3484.76 ± 0.4% | | 1.00 | 1.56 | 242.25 |
| imported/sherlock/no-match-uncommon | 0 | 21267.56 ± 0.5% | not timed | not timed | 19424.79 ± 0.7% | 35455.55 ± 1.4% | not timed | not timed | 21288.54 ± 0.7% | | 1.00 | 1.09 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19160.68 ± 0.8% | not timed | not timed | 19396.28 ± 0.4% | 1278.31 ± 0.3% | not timed | not timed | 19160.80 ± 0.4% | | 1.00 | 0.99 | 14.99 |
| imported/sherlock/no-match-really-common | 0 | 15087.90 ± 0.3% | not timed | not timed | 18568.13 ± 0.8% | 1277.92 ± 1.5% | not timed | not timed | 15132.55 ± 0.6% | | 1.00 | 0.81 | 11.81 |
| imported/sherlock/the-lower | 21654 | 2236.07 ± 7.4% | not timed | not timed | 2325.80 ± 0.1% | 241.06 ± 11.1% | not timed | not timed | 2238.40 ± 0.9% | | 1.00 | 0.96 | 9.28 |
| imported/sherlock/the-upper | 2223 | 12125.02 ± 0.5% | not timed | not timed | 13571.14 ± 0.6% | 2704.27 ± 7.7% | not timed | not timed | 12145.30 ± 0.8% | | 1.00 | 0.89 | 4.48 |
| imported/sherlock/the-casei | 23961 | 1934.24 ± 1.2% | not timed | not timed | 1310.01 ± 0.6% | 34.98 ± 38.7% | not timed | not timed | 1933.11 ± 0.4% | | 1.00 | 1.48 | 55.29 |
| imported/sherlock/everything-greedy | 581881 | 276.49 ± 1.1% | not timed | not timed | 164.43 ± 0.3% | 28.86 ± 21.7% | not timed | not timed | 279.36 ± 0.3% | | 0.99 | 1.68 | 9.58 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.95 ± 0.2% | not timed | not timed | 213.30 ± 0.1% | 32.93 ± 0.1% | not timed | not timed | 490.62 ± 0.1% | | 1.00 | 2.31 | 14.94 |
| imported/sherlock/letters | 447175 | 59.18 ± 7.3% | not timed | not timed | 32.88 ± 0.1% | 5.25 ± 15.7% | not timed | not timed | 60.15 ± 7.1% | | 0.98 | 1.80 | 11.27 |
| imported/sherlock/letters-upper | 14180 | 442.50 ± 0.2% | not timed | not timed | 367.63 ± 0.1% | 28.99 ± 30.5% | not timed | not timed | 445.34 ± 0.9% | | 0.99 | 1.20 | 15.27 |
| imported/sherlock/letters-lower | 432995 | 60.82 ± 0.9% | not timed | not timed | 33.93 ± 0.1% | 8.08 ± 56.3% | not timed | not timed | 61.34 ± 0.4% | | 0.99 | 1.79 | 7.52 |
| imported/sherlock/words | 447639 | 112.85 ± 0.6% | not timed | not timed | 82.88 ± 0.1% | 14.09 ± 32.0% | not timed | not timed | 112.92 ± 0.3% | | 1.00 | 1.36 | 8.01 |
| imported/sherlock/before-holmes | 4073 | 10295.54 ± 0.5% | not timed | not timed | 8410.25 ± 0.6% | 24.14 ± 1.5% | not timed | not timed | 10274.26 ± 0.6% | | 1.00 | 1.22 | 426.52 |
| imported/sherlock/before-after-holmes | 2593 | 9611.15 ± 0.7% | not timed | not timed | 9452.91 ± 0.6% | 24.07 ± 1.1% | not timed | not timed | 9698.18 ± 0.7% | | 0.99 | 1.02 | 399.36 |
| imported/sherlock/holmes-cochar-watson | 150 | 5207.24 ± 0.5% | not timed | not timed | 3427.42 ± 0.2% | 30.92 ± 0.1% | not timed | not timed | 5198.62 ± 0.4% | | 1.00 | 1.52 | 168.41 |
| imported/sherlock/holmes-coword-watson | 14309 | 1187.84 ± 4.5% | not timed | not timed | 1125.29 ± 0.2% | 6.67 ± 0.1% | not timed | not timed | 1188.47 ± 4.0% | | 1.00 | 1.06 | 178.05 |
| imported/sherlock/quotes | 14437 | 1455.45 ± 0.3% | not timed | not timed | 1765.30 ± 0.9% | 35.13 ± 0.3% | not timed | not timed | 1453.84 ± 0.1% | | 1.00 | 0.82 | 41.43 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17038.62 ± 0.4% | not timed | not timed | 15959.33 ± 0.4% | 36.75 ± 0.2% | not timed | not timed | 17074.67 ± 0.6% | | 1.00 | 1.07 | 463.60 |
| imported/sherlock/word-ending-n | 35297 | 471.26 ± 0.2% | not timed | not timed | 410.04 ± 0.1% | 23.44 ± 22.4% | not timed | not timed | 472.47 ± 1.0% | | 1.00 | 1.15 | 20.11 |
| imported/sherlock/repeated-class-negation | 2130 | 12312.50 ± 0.6% | not timed | not timed | 10647.38 ± 0.5% | 11.59 ± 0.2% | not timed | not timed | 12314.03 ± 0.5% | | 1.00 | 1.16 | 1062.67 |
| imported/sherlock/ing-suffix | 20547 | 560.08 ± 0.4% | not timed | not timed | 517.11 ± 0.1% | 28.88 ± 0.4% | not timed | not timed | 559.88 ± 0.5% | | 1.00 | 1.08 | 19.39 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1661.24 ± 0.6% | not timed | not timed | 2091.46 ± 0.4% | 20.56 ± 0.2% | not timed | not timed | 1659.59 ± 0.4% | | 1.00 | 0.79 | 80.79 |
| opt/accelerate/whole-line | 239963 | 458.31 ± 0.3% | not timed | not timed | 373.30 ± 0.2% | 92.74 ± 16.4% | not timed | not timed | 456.96 ± 0.1% | | 1.00 | 1.23 | 4.94 |
| opt/accelerate/non-dna | 16745 | 427.86 ± 0.3% | not timed | not timed | 398.44 ± 1.6% | 29.44 ± 20.8% | not timed | not timed | 429.72 ± 8.0% | | 1.00 | 1.07 | 14.53 |
| opt/backtrack/words-english | 40536 | 134.48 ± 0.1% | not timed | not timed | 98.18 ± 0.2% | 19.98 ± 5.8% | not timed | not timed | 134.54 ± 6.0% | | 1.00 | 1.37 | 6.73 |
| opt/fixed-length/too-small-ascii | 0 | 1320.40 ± 1.7% | not timed | not timed | 652.97 ± 1.3% | 80.07 ± 0.8% | not timed | not timed | 1349.21 ± 1.6% | | 0.98 | 2.02 | 16.49 |
| opt/fixed-length/too-big-ascii | 0 | 10460.64 ± 0.6% | not timed | not timed | 5728.25 ± 0.1% | 122.71 ± 0.4% | not timed | not timed | 10370.89 ± 0.9% | | 1.01 | 1.83 | 85.25 |
| opt/fixed-length/go33484-1 | 0 | 2010572.80 ± 0.4% | not timed | not timed | 1111319.23 ± 0.3% | 61638.82 ± 0.5% | not timed | not timed | 1999669.02 ± 1.0% | | 1.01 | 1.81 | 32.62 |
| opt/fixed-length/go33484-2 | 0 | 2008777.06 ± 0.2% | not timed | not timed | 1098152.07 ± 0.2% | 32292.89 ± 1.7% | not timed | not timed | 2005568.36 ± 0.9% | | 1.00 | 1.83 | 62.20 |
| opt/fixed-length/go33484-3 | 0 | 200805.15 ± 0.8% | not timed | not timed | 110827.05 ± 0.3% | 764.56 ± 0.5% | not timed | not timed | 199343.97 ± 1.4% | | 1.01 | 1.81 | 262.64 |
| opt/literal-alt/one-pattern | 1 | 562.02 ± 1.6% | not timed | not timed | 544.00 ± 0.1% | 0.39 ± 0.2% | not timed | not timed | 558.91 ± 1.7% | | 1.01 | 1.03 | 1426.43 |
| opt/onepass/fn-predicate | 916 | 378.38 ± 1.4% | not timed | not timed | 343.07 ± 0.1% | 201.16 ± 12.6% | not timed | not timed | 380.06 ± 0.7% | | 1.00 | 1.10 | 1.88 |
| opt/onepass/first-three-words-english | 35128 | 185.21 ± 12.0% | not timed | not timed | 204.37 ± 0.1% | 82.26 ± 11.1% | not timed | not timed | 185.93 ± 7.9% | | 1.00 | 0.91 | 2.25 |
| opt/prefilter/literal-english | 1 | 18888.08 ± 0.9% | not timed | not timed | 19101.74 ± 1.0% | 17166.69 ± 0.6% | not timed | not timed | 18879.29 ± 0.5% | | 1.00 | 0.99 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13343.80 ± 0.5% | not timed | not timed | 4313.14 ± 0.2% | 32.81 ± 0.3% | not timed | not timed | 13345.85 ± 0.5% | | 1.00 | 3.09 | 406.67 |
| opt/prefilter/literal-russian | 1 | 21156.08 ± 0.3% | not timed | not timed | 19831.05 ± 0.5% | 3330.05 ± 0.2% | not timed | not timed | 21172.48 ± 0.6% | | 1.00 | 1.07 | 6.35 |
| opt/prefilter/literal-casei-russian | 1 | 8569.01 ± 0.5% | not timed | not timed | 3889.95 ± 0.2% | 31.80 ± 0.3% | not timed | not timed | 8573.82 ± 0.1% | | 1.00 | 2.20 | 269.50 |
| opt/prefilter/rust-functions | 948 | 6819.71 ± 0.1% | not timed | not timed | 8973.14 ± 0.4% | 1874.77 ± 0.3% | not timed | not timed | 6822.17 ± 0.6% | | 1.00 | 0.76 | 3.64 |
| opt/reverse-anchored/word-end | 1 | 29603567.40 ± 0.0% | not timed | not timed | 20879120.84 ± 0.3% | 50.22 ± 0.2% | not timed | not timed | 29569979.92 ± 0.1% | | 1.00 | 1.42 | 589488.82 |
| opt/reverse-inner/holmes | 2593 | 9585.39 ± 0.9% | not timed | not timed | 9458.47 ± 0.4% | 24.00 ± 1.9% | not timed | not timed | 9711.08 ± 0.4% | | 0.99 | 1.01 | 399.41 |
| opt/reverse-inner/email | 47 | 35490.83 ± 2.2% | not timed | not timed | 44845.26 ± 1.4% | 32.33 ± 0.7% | not timed | not timed | 36190.21 ± 2.6% | | 0.98 | 0.79 | 1097.80 |
| opt/reverse-inner/factored-prefix | 3542 | 592.07 ± 0.3% | not timed | not timed | 596.23 ± 0.1% | 12.55 ± 0.2% | not timed | not timed | 592.30 ± 0.5% | | 1.00 | 0.99 | 47.18 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20333.84 ± 0.2% | not timed | not timed | 619.06 ± 0.1% | 75.08 ± 0.1% | not timed | not timed | 20590.87 ± 0.1% | | 0.99 | 32.85 | 270.82 |
| opt/reverse-inner/no-quadratic-forward | 0 | 598.56 ± 5.6% | not timed | not timed | 289.21 ± 0.4% | 24.87 ± 0.1% | not timed | not timed | 664.56 ± 4.3% | | 0.90 | 2.07 | 24.07 |
| opt/reverse-suffix/holmes | 4073 | 10270.48 ± 0.6% | not timed | not timed | 8423.35 ± 0.3% | 23.89 ± 1.7% | not timed | not timed | 10271.03 ± 0.2% | | 1.00 | 1.22 | 429.99 |
| opt/reverse-suffix/no-quadratic | 0 | 20483.58 ± 0.1% | not timed | not timed | 614.28 ± 0.3% | 74.95 ± 0.1% | not timed | not timed | 20607.98 ± 0.2% | | 0.99 | 33.35 | 273.28 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.66 ± 7.6% | not timed | not timed | 132.34 ± 0.1% | 13.67 ± 17.3% | not timed | not timed | 160.53 ± 3.1% | | 1.00 | 1.21 | 11.75 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.19 ± 3.9% | not timed | not timed | 131.41 ± 0.1% | 13.25 ± 15.4% | not timed | not timed | 161.59 ± 0.4% | | 0.98 | 1.20 | 11.93 |
| reported/i1095-word-repetition/unicode-search | 512 | 202.35 ± 25.1% | not timed | not timed | 0.55 ± 0.2% | 112.80 ± 2.6% | not timed | not timed | 206.74 ± 22.3% | | 0.98 | 370.27 | 1.79 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.65 ± 0.5% | not timed | not timed | 294.95 ± 0.1% | 103.54 ± 7.2% | not timed | not timed | 321.25 ± 3.1% | | 1.00 | 1.09 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10189.42 ± 1.1% | not timed | not timed | 4485.70 ± 0.6% | 11.49 ± 0.1% | not timed | not timed | 10202.68 ± 1.1% | | 1.00 | 2.27 | 886.84 |
| reported/i13-subset-regex/original-unicode | 4094 | 10172.96 ± 0.8% | not timed | not timed | 252.35 ± 3.3% | 11.51 ± 0.2% | not timed | not timed | 10212.97 ± 0.8% | | 1.00 | 40.31 | 883.92 |
| reported/i13-subset-regex/big-ascii | 1955 | 9708.19 ± 1.9% | not timed | not timed | 68.06 ± 3.6% | 9.89 ± 0.1% | not timed | not timed | 9709.73 ± 2.2% | | 1.00 | 142.63 | 981.56 |
| reported/i13-subset-regex/big-unicode | 1955 | 9662.74 ± 2.3% | not timed | not timed | 12.20 ± 54.8% | 9.85 ± 0.1% | not timed | not timed | 9699.09 ± 2.0% | | 1.00 | 792.09 | 981.35 |
| reported/i13-subset-regex/huge-ascii | 55 | 9236.70 ± 2.3% | not timed | not timed | 10.99 ± 0.1% | 8.78 ± 0.2% | not timed | not timed | 9249.41 ± 2.1% | | 1.00 | 840.19 | 1052.18 |
| reported/i13-subset-regex/huge-unicode | 55 | 9196.83 ± 2.1% | not timed | not timed | 10.99 ± 0.3% | 8.78 ± 0.1% | not timed | not timed | 9266.13 ± 2.1% | | 0.99 | 837.10 | 1047.25 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.08 ± 0.0% | not timed | not timed | 11.06 ± 0.0% | 8.76 ± 0.9% | not timed | not timed | 6.04 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 11.01 ± 0.4% | 8.78 ± 0.2% | not timed | not timed | 6.03 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 480.57 ± 0.2% | not timed | not timed | 104.56 ± 0.3% | 6.65 ± 0.0% | not timed | not timed | 480.43 ± 0.3% | | 1.00 | 4.60 | 72.31 |
| reported/i787-keywords/opt-ascii | 5674 | 481.67 ± 0.2% | not timed | not timed | 273.22 ± 0.2% | 10.36 ± 0.1% | not timed | not timed | 481.89 ± 0.5% | | 1.00 | 1.76 | 46.51 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.97 ± 0.3% | 0.05 ± 0.2% | not timed | not timed | 7.10 ± 0.2% | | 1.01 | 1.44 | 145.53 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.41 ± 0.4% | | 1.01 | 1.25 | 269.91 |
| slow/quadratic-haystack-1x | 100 | 22.48 ± 0.9% | not timed | not timed | 10.06 ± 0.2% | 0.90 ± 24.1% | not timed | not timed | 22.53 ± 2.2% | | 1.00 | 2.24 | 24.99 |
| slow/quadratic-haystack-2x | 200 | 20.17 ± 1.1% | not timed | not timed | 5.55 ± 0.0% | 0.47 ± 0.5% | not timed | not timed | 20.15 ± 0.6% | | 1.00 | 3.64 | 42.61 |
| unicode/codepoints/any-one | 1112064 | 292.04 ± 0.4% | not timed | not timed | 176.17 ± 0.1% | 18.24 ± 14.6% | not timed | not timed | 292.56 ± 0.5% | | 1.00 | 1.66 | 16.01 |
| unicode/codepoints/any-all | 4382592 | 291.82 ± 0.6% | not timed | not timed | 246.70 ± 0.2% | 117.92 ± 0.2% | not timed | not timed | 291.69 ± 0.3% | | 1.00 | 1.18 | 2.47 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.76 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 605.22 ± 0.4% | not timed | not timed | 616.59 ± 0.3% | 135.73 ± 0.2% | not timed | not timed | 604.35 ± 0.6% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.41 ± 0.2% | not timed | not timed | 39.33 ± 0.1% | 3.93 ± 1.4% | not timed | not timed | 45.42 ± 0.3% | | 1.00 | 1.15 | 11.57 |
| unicode/overlapping-words/english | 6156 | 26.48 ± 3.3% | not timed | not timed | 6.15 ± 0.1% | 2.35 ± 0.2% | not timed | not timed | 26.15 ± 3.6% | | 1.01 | 4.31 | 11.26 |
| unicode/overlapping-words/russian | 5710 | 13.05 ± 10.4% | not timed | not timed | 5.39 ± 0.2% | 6.12 ± 8.7% | not timed | not timed | 12.79 ± 0.2% | | 1.02 | 2.42 | 2.13 |
| unicode/word/boundary-any-english | 450561 | 124.87 ± 2.6% | not timed | not timed | 82.88 ± 2.2% | 11.26 ± 17.7% | not timed | not timed | 125.74 ± 0.4% | | 0.99 | 1.51 | 11.09 |
| unicode/word/boundary-long-english | 3466 | 606.87 ± 0.4% | not timed | not timed | 606.74 ± 0.4% | 32.63 ± 0.6% | not timed | not timed | 607.88 ± 2.1% | | 1.00 | 1.00 | 18.60 |
| unicode/word/around-holmes-english | 27 | 17722.37 ± 0.6% | not timed | not timed | 18833.90 ± 0.4% | 22.34 ± 1.5% | not timed | not timed | 17692.73 ± 0.4% | | 1.00 | 0.94 | 793.15 |
| wild/bibleref/long | 874 | 568.72 ± 0.5% | not timed | not timed | 583.12 ± 0.1% | 6.81 ± 0.1% | not timed | not timed | 567.13 ± 0.3% | | 1.00 | 0.98 | 83.52 |
| wild/bibleref/short | 30 | 29.19 ± 8.5% | not timed | not timed | 32.21 ± 0.4% | 14.54 ± 10.7% | not timed | not timed | 29.70 ± 5.8% | | 0.98 | 0.91 | 2.01 |
| wild/bibleref/line | 874 | 396.64 ± 0.1% | not timed | not timed | 224.11 ± 0.1% | 9.14 ± 0.3% | not timed | not timed | 396.83 ± 0.2% | | 1.00 | 1.77 | 43.38 |
| wild/caddy/caddy | 6 | 417.88 ± 8.9% | not timed | not timed | 249.85 ± 0.1% | 68.23 ± 15.3% | not timed | not timed | 419.23 ± 0.6% | | 1.00 | 1.67 | 6.12 |
| wild/dot-star-capture/rust-src-tools | 6 | 1058.90 ± 1.1% | not timed | not timed | 344.82 ± 0.7% | 12.88 ± 0.3% | not timed | not timed | 1052.90 ± 1.0% | | 1.01 | 3.07 | 82.24 |
| wild/ruff/noqa | 84 | 444.72 ± 0.1% | not timed | not timed | 478.63 ± 0.1% | 19.68 ± 1.6% | not timed | not timed | 445.22 ± 0.1% | | 1.00 | 0.93 | 22.60 |
| wild/ruff/unnecessary-coding-comment | 16 | 980.38 ± 0.4% | not timed | not timed | 700.64 ± 0.2% | 125.10 ± 10.0% | not timed | not timed | 978.85 ± 0.5% | | 1.00 | 1.40 | 7.84 |
| wild/ruff/string-quote-prefix | 2972 | 1414.20 ± 0.8% | not timed | not timed | 500.53 ± 0.1% | 318.72 ± 25.4% | not timed | not timed | 1414.05 ± 0.5% | | 1.00 | 2.83 | 4.44 |
| wild/ruff/space-around-operator | 1224378 | 226.35 ± 1.9% | not timed | not timed | 190.02 ± 0.0% | 18.46 ± 1.8% | not timed | not timed | 226.40 ± 1.9% | | 1.00 | 1.19 | 12.26 |
| wild/ruff/shebang | 282 | 1018.58 ± 0.4% | not timed | not timed | 329.07 ± 0.1% | 111.91 ± 11.7% | not timed | not timed | 1018.89 ± 0.5% | | 1.00 | 3.10 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13527.09 ± 0.7% | not timed | not timed | 13776.54 ± 0.6% | 6743.65 ± 1.3% | not timed | not timed | 13513.08 ± 0.2% | | 1.00 | 0.98 | 2.01 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12827.89 ± 0.3% | not timed | not timed | 13436.08 ± 0.6% | 6268.67 ± 1.0% | not timed | not timed | 12866.58 ± 0.5% | | 1.00 | 0.95 | 2.05 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12670.23 ± 0.6% | not timed | not timed | 13630.11 ± 0.4% | 6477.55 ± 0.5% | not timed | not timed | 12679.30 ± 0.4% | | 1.00 | 0.93 | 1.96 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9747.19 ± 1.1% | not timed | not timed | 13557.79 ± 0.4% | 6554.04 ± 0.4% | not timed | not timed | 9738.90 ± 0.5% | | 1.00 | 0.72 | 1.49 |
| wild/url/search | 234965 | 458.81 ± 5.5% | not timed | not timed | 64.73 ± 0.7% | 2.21 ± 0.1% | not timed | not timed | 461.29 ± 0.6% | | 0.99 | 7.09 | 207.51 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.8% | not timed | not timed | 0.01 ± 1.5% | 0.01 ± 23.9% | not timed | not timed | 0.03 ± 35.4% | | 1.00 | 3.11 | 4.08 |
| dictionary/compile/english-15 | 1 | 0.34 ± 22.8% | not timed | not timed | 0.07 ± 2.0% | 0.10 ± 10.1% | not timed | not timed | 0.35 ± 1.1% | | 0.97 | 4.90 | 3.26 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 1.6% | not timed | not timed | 0.02 ± 0.9% | 34.70 ± 10.0% | not timed | not timed | 0.23 ± 3.6% | | 1.00 | 12.43 | 0.0067 |
| reported/i1095-word-repetition/ascii-compile | 1 | 48.07 ± 2.3% | not timed | not timed | 11.54 ± 0.2% | 51.74 ± 19.4% | not timed | not timed | 47.97 ± 2.2% | | 1.00 | 4.16 | 0.93 |
| reported/i787-keywords/compile | 1 | 36.43 ± 5.3% | not timed | not timed | 2.12 ± 0.7% | 17.19 ± 40.5% | not timed | not timed | 35.87 ± 6.0% | | 1.02 | 17.16 | 2.12 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 421.97 ± 6.2% | not timed | not timed | 121.69 ± 0.5% | 579.70 ± 30.1% | not timed | not timed | 427.73 ± 5.3% | | 0.99 | 3.47 | 0.73 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.42 ± 2.1% | not timed | not timed | 4.10 ± 0.5% | 43.55 ± 5.9% | not timed | not timed | 49.60 ± 23.6% | | 1.00 | 12.07 | 1.13 |
| unicode/compile/one-letter | 53 | 6.60 ± 10.2% | not timed | not timed | 4.54 ± 0.6% | 63.80 ± 5.6% | not timed | not timed | 6.62 ± 12.9% | | 1.00 | 1.45 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.03 ± 13.4% | not timed | not timed | 0.10 ± 1.2% | 63.67 ± 8.8% | not timed | not timed | 1.05 ± 18.7% | | 0.97 | 10.44 | 0.0161 |
| unicode/compile/fifty-letters-ascii | 1 | 244.65 ± 8.0% | not timed | not timed | 53.13 ± 0.2% | 192.53 ± 15.1% | not timed | not timed | 247.43 ± 14.8% | | 0.99 | 4.60 | 1.27 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 375.97 ± 17.8% | not timed | not timed | 46.93 ± 0.6% | 674.14 ± 20.4% | not timed | not timed | 376.67 ± 7.1% | | 1.00 | 8.01 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 681.08 ± 12.4% | not timed | not timed | 144.15 ± 0.2% | 656.40 ± 19.9% | not timed | not timed | 685.63 ± 25.2% | | 0.99 | 4.72 | 1.04 |
| unicode/compile/negated-class-matches-codepoint | 1 | 335.45 ± 5.5% | not timed | not timed | 50.82 ± 0.5% | 1244.43 ± 6.6% | not timed | not timed | 340.86 ± 5.6% | | 0.98 | 6.60 | 0.27 |
| wild/bibleref/compile | 3 | 5.73 ± 22.0% | not timed | not timed | 1.91 ± 1.0% | 31.11 ± 17.9% | not timed | not timed | 5.93 ± 4.3% | | 0.97 | 3.01 | 0.18 |
| wild/url/compile | 1 | 0.49 ± 12.9% | not timed | not timed | 0.14 ± 0.5% | 0.45 ± 11.8% | not timed | not timed | 0.55 ± 15.2% | | 0.90 | 3.42 | 1.08 |

