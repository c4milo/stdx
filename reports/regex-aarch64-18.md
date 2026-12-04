# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 18738.14 ± 1.6% | 10736.62 ± 1.9% | 29.39 ± 0.6% | 17766.46 ± 2.3% | 9124.52 ± 9.5% | 16.79 ± 0.2% | 86.90 ± 0.2% | 18588.09 ± 1.7% | 1.75 | 1.01 | 1.05 | 2.05 |
| literal: a word that is not there | 0 | 20885.60 ± 2.2% | 9852.35 ± 0.6% | 29.42 ± 0.3% | 19154.41 ± 2.8% | 26446.87 ± 2.8% | 16.72 ± 0.2% | 83.43 ± 0.3% | 20689.15 ± 1.4% | 2.12 | 1.01 | 1.09 | 0.79 |
| literal: one of four words | 661 | 6381.48 ± 0.3% | 1775.44 ± 0.2% | 15.65 ± 0.3% | 3946.74 ± 0.3% | 21.90 ± 0.1% | 5.20 ± 0.2% | 6.72 ± 0.4% | 6387.44 ± 0.4% | 3.59 | 1.00 | 1.62 | 291.37 |
| literal: a word in any case | 217 | 14114.12 ± 0.6% | 1911.94 ± 0.1% | 22.03 ± 0.3% | 3967.46 ± 0.1% | 38.07 ± 0.5% | refused | differs | 14154.35 ± 0.4% | 7.38 | 1.00 | 3.56 | 370.77 |
| literal: an href attribute | 33 | 15714.71 ± 0.8% | 617.94 ± 0.1% | 27.23 ± 0.3% | 17126.39 ± 2.5% | 2262.60 ± 0.6% | 13.07 ± 0.3% | 76.05 ± 0.1% | 15807.65 ± 1.2% | 25.43 | 0.99 | 0.92 | 6.95 |
| literal: a word, second text | 123 | 19767.30 ± 2.6% | 4572.40 ± 0.5% | 28.93 ± 0.3% | 18074.57 ± 2.6% | 7694.67 ± 8.4% | 18.02 ± 0.3% | 71.14 ± 0.4% | 19459.89 ± 3.4% | 4.32 | 1.02 | 1.09 | 2.57 |
| class: two capitalized words | 1331 | 1155.37 ± 0.6% | 608.91 ± 0.1% | 27.31 ± 0.3% | 586.48 ± 0.0% | 40.62 ± 0.2% | 14.33 ± 0.1% | 69.26 ± 0.1% | 1153.99 ± 0.4% | 1.90 | 1.00 | 1.97 | 28.44 |
| class: a word that ends in ing | 3399 | 581.37 ± 0.1% | 581.16 ± 0.1% | 18.85 ± 0.2% | 548.41 ± 0.1% | 29.65 ± 12.4% | 7.72 ± 0.1% | 18.43 ± 0.2% | 582.02 ± 0.2% | 1.00 | 1.00 | 1.06 | 19.61 |
| class: a word in capitals | 2332 | 1537.24 ± 0.3% | 611.84 ± 0.1% | 28.75 ± 0.6% | 572.94 ± 0.1% | 43.63 ± 10.6% | 16.32 ± 0.2% | 84.12 ± 0.7% | 1541.02 ± 0.2% | 2.51 | 1.00 | 2.68 | 35.23 |
| class: a number | 8288 | 2622.35 ± 0.3% | 841.09 ± 0.1% | 28.29 ± 0.4% | 1738.31 ± 0.2% | 43.18 ± 14.6% | 0.53 ± 0.8% | 57.42 ± 0.5% | 2632.56 ± 0.2% | 3.12 | 1.00 | 1.51 | 60.73 |
| class: two capitalized words, second text | 5359 | 525.98 ± 0.2% | 532.13 ± 0.0% | 24.71 ± 0.1% | 485.15 ± 0.0% | 32.74 ± 12.6% | 15.49 ± 0.1% | 64.34 ± 0.4% | 524.52 ± 0.1% | 0.99 | 1.00 | 1.08 | 16.06 |
| other: a word between two words | 6104 | 781.83 ± 0.3% | 602.88 ± 0.1% | 24.72 ± 0.6% | 735.36 ± 0.2% | 107.52 ± 10.5% | 10.98 ± 0.1% | 70.29 ± 0.3% | 782.26 ± 0.6% | 1.30 | 1.00 | 1.06 | 7.27 |
| other: a number before a unit, second text | 1481 | 6192.25 ± 0.7% | 1145.08 ± 0.2% | 27.63 ± 0.3% | 5689.15 ± 0.4% | 40.75 ± 5.9% | 16.47 ± 0.2% | 67.55 ± 0.1% | 6181.61 ± 0.6% | 5.41 | 1.00 | 1.09 | 151.95 |
| other: a heading's start tag | 110 | 13981.00 ± 1.0% | 749.87 ± 0.1% | 28.38 ± 0.2% | 1715.96 ± 0.4% | 1588.42 ± 7.0% | 15.83 ± 0.2% | 89.95 ± 0.3% | 14031.82 ± 0.4% | 18.64 | 1.00 | 8.15 | 8.80 |
| other: a whole word | 217 | 15932.92 ± 1.3% | 606.46 ± 0.6% | 29.56 ± 0.5% | 14485.35 ± 1.5% | 49.51 ± 0.1% | 13.16 ± 0.1% | 56.58 ± 0.4% | 15933.61 ± 0.8% | 26.27 | 1.00 | 1.10 | 321.80 |
| other: a line's first word, second text | 3716 | 2582.53 ± 0.8% | 598.25 ± 0.1% | 31.40 ± 0.1% | 1728.85 ± 0.9% | 61.20 ± 8.1% | refused | refused | 2587.49 ± 0.6% | 4.32 | 1.00 | 1.49 | 42.20 |
| other: fourteen octets before an x | 87 | 21566.68 ± 3.1% | 228.15 ± 0.6% | 7.58 ± 0.1% | 4074.77 ± 1.0% | 10.65 ± 0.2% | differs | 17.88 ± 0.1% | 20962.72 ± 6.0% | 94.53 | 1.03 | 5.29 | 2025.51 |
| other: a Greek word | 21815 | 531.80 ± 0.3% | 421.59 ± 0.1% | 39.05 ± 0.3% | 290.02 ± 0.3% | 49.55 ± 9.9% | differs | refused | 532.38 ± 0.2% | 1.26 | 1.00 | 1.83 | 10.73 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.69 ± 0.2% | 29.72 ± 0.1% | 1.01 ± 0.6% | 19.70 ± 0.2% | 2.74 ± 1.2% | differs | 4.02 ± 0.2% | 29.73 ± 0.2% | 1.00 | 1.00 | 1.51 | 10.85 |
| a UUID | 32895 | 24.30 ± 0.1% | 24.27 ± 0.2% | 0.84 ± 0.4% | 15.12 ± 0.4% | 3.11 ± 0.6% | 0.72 ± 0.4% | 3.63 ± 0.4% | 24.26 ± 0.1% | 1.00 | 1.00 | 1.61 | 7.82 |
| an IPv4 address | 33176 | 39.22 ± 0.3% | 39.22 ± 0.3% | 2.30 ± 0.1% | 29.31 ± 0.3% | 6.68 ± 0.1% | differs | 4.14 ± 0.1% | 39.20 ± 0.2% | 1.00 | 1.00 | 1.34 | 5.88 |
| a date and time | 32954 | 34.34 ± 0.1% | 34.20 ± 0.1% | 1.61 ± 0.5% | 21.39 ± 0.4% | 7.04 ± 0.1% | 1.20 ± 0.3% | 7.13 ± 0.3% | 34.20 ± 0.1% | 1.00 | 1.00 | 1.61 | 4.88 |
| a field path | 32606 | 33.02 ± 0.1% | 33.04 ± 0.2% | 1.14 ± 0.1% | 23.06 ± 0.3% | 3.48 ± 0.6% | differs | 2.95 ± 0.2% | 32.96 ± 0.1% | 1.00 | 1.00 | 1.43 | 9.48 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.32 ± 0.4% | 10.34 ± 0.2% | 10.31 ± 0.0% | 11.37 ± 0.1% | 5.03 ± 2.0% | 0.91 ± 0.6% | none | 10.33 ± 0.3% | 1.00 | 1.00 | 0.91 | 2.05 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 214.31 ± 0.3% | 214.49 ± 0.2% | 256.20 ± 0.5% | 87.10 ± 0.2% | 224.76 ± 1.2% | 487.31 ± 3.1% | 3813.76 ± 0.6% | 214.28 ± 0.3% | 1.00 | 1.00 | 2.46 | 0.95 |
| a UUID | 62 | 148.35 ± 0.1% | 148.51 ± 0.2% | 167.42 ± 0.3% | 45.81 ± 0.3% | 100.31 ± 0.8% | 189.44 ± 2.8% | 4324.52 ± 0.5% | 148.47 ± 0.2% | 1.00 | 1.00 | 3.24 | 1.48 |
| an IPv4 address | 29 | 397.58 ± 0.4% | 398.79 ± 0.4% | 570.24 ± 0.6% | 78.09 ± 0.5% | 132.19 ± 1.0% | 303.71 ± 0.5% | 7633.37 ± 0.5% | 396.81 ± 0.1% | 1.00 | 1.00 | 5.09 | 3.01 |
| a date and time | 56 | 275.03 ± 0.3% | 275.02 ± 0.3% | 346.14 ± 0.3% | 73.54 ± 0.6% | 139.75 ± 1.1% | 327.50 ± 1.5% | 4907.56 ± 0.5% | 275.05 ± 0.2% | 1.00 | 1.00 | 3.74 | 1.97 |
| a field path | 39 | 216.16 ± 0.4% | 216.11 ± 0.2% | 258.42 ± 0.3% | 82.67 ± 2.0% | 207.15 ± 1.7% | 533.06 ± 2.0% | 4883.17 ± 3.3% | 216.06 ± 0.2% | 1.00 | 1.00 | 2.61 | 1.04 |
| literal: a word | 7 | 538.63 ± 0.7% | 575.50 ± 0.4% | 1024.32 ± 0.6% | 528.03 ± 0.6% | 638.14 ± 1.6% | 956.28 ± 0.4% | 30391.23 ± 0.1% | 540.04 ± 0.8% | 0.94 | 1.00 | 1.02 | 0.84 |
| literal: a word that is not there | 8 | 513.61 ± 0.8% | 550.71 ± 0.6% | 951.76 ± 0.6% | 476.37 ± 0.1% | 612.25 ± 2.2% | 904.84 ± 0.3% | 29142.32 ± 0.1% | 514.59 ± 0.4% | 0.93 | 1.00 | 1.08 | 0.84 |
| literal: one of four words | 26 | 222.24 ± 0.3% | 342.24 ± 0.7% | 464.55 ± 0.3% | 50.59 ± 0.4% | 245.92 ± 4.5% | 385.06 ± 0.4% | 15823.90 ± 0.2% | 222.42 ± 0.2% | 0.65 | 1.00 | 4.39 | 0.90 |
| literal: a word in any case | 11 | 414.61 ± 0.3% | 441.09 ± 0.2% | 660.56 ± 0.3% | 15.79 ± 0.8% | 668.67 ± 0.8% | refused | 23582.58 ± 0.2% | 415.35 ± 0.4% | 0.94 | 1.00 | 26.26 | 0.62 |
| literal: an href attribute | 12 | 290.02 ± 0.4% | 297.80 ± 0.7% | 385.11 ± 0.7% | 45.41 ± 0.5% | 506.24 ± 0.9% | 767.04 ± 0.5% | 21579.82 ± 0.1% | 289.56 ± 0.3% | 0.97 | 1.00 | 6.39 | 0.57 |
| literal: a word, second text | 10 | 472.89 ± 0.3% | 513.17 ± 0.2% | 843.53 ± 0.7% | 419.07 ± 0.3% | 546.24 ± 1.3% | 797.85 ± 0.4% | 27116.74 ± 0.2% | 473.26 ± 0.6% | 0.92 | 1.00 | 1.13 | 0.87 |
| class: two capitalized words | 23 | 414.12 ± 0.6% | 440.42 ± 0.3% | 654.96 ± 0.7% | 100.93 ± 3.1% | 507.39 ± 1.9% | 738.63 ± 1.9% | 6490.54 ± 0.3% | 414.04 ± 0.4% | 0.94 | 1.00 | 4.10 | 0.82 |
| class: a word that ends in ing | 9 | 505.10 ± 0.4% | 560.79 ± 0.9% | 986.71 ± 0.2% | 133.52 ± 0.5% | 765.59 ± 1.0% | 1112.23 ± 0.5% | 15959.45 ± 0.2% | 505.13 ± 0.5% | 0.90 | 1.00 | 3.78 | 0.66 |
| class: a word in capitals | 16 | 477.80 ± 0.4% | 512.15 ± 0.3% | 852.42 ± 0.2% | 137.89 ± 1.8% | 765.53 ± 1.7% | 1027.29 ± 0.5% | 8529.79 ± 0.4% | 477.74 ± 0.2% | 0.93 | 1.00 | 3.46 | 0.62 |
| class: a number | 6 | 601.28 ± 0.3% | 656.53 ± 0.7% | 1294.21 ± 0.0% | 41.99 ± 0.6% | 1424.88 ± 4.1% | 1947.58 ± 3.0% | 22859.11 ± 0.3% | 601.74 ± 0.3% | 0.92 | 1.00 | 14.32 | 0.42 |
| class: two capitalized words, second text | 23 | 414.89 ± 0.3% | 440.69 ± 0.4% | 654.58 ± 0.6% | 102.70 ± 2.8% | 504.65 ± 1.0% | 730.92 ± 0.6% | 6509.53 ± 0.5% | 414.43 ± 0.3% | 0.94 | 1.00 | 4.04 | 0.82 |
| other: a word between two words | 13 | 469.09 ± 0.4% | 485.53 ± 0.2% | 763.57 ± 0.4% | 135.89 ± 0.3% | 508.99 ± 0.9% | 810.44 ± 0.2% | 14775.92 ± 0.3% | 469.46 ± 0.4% | 0.97 | 1.00 | 3.45 | 0.92 |
| other: a number before a unit, second text | 15 | 376.06 ± 0.3% | 410.83 ± 0.6% | 600.09 ± 0.6% | 39.73 ± 0.4% | 645.56 ± 0.7% | 887.79 ± 0.4% | 15208.86 ± 0.3% | 375.47 ± 0.5% | 0.92 | 1.00 | 9.47 | 0.58 |
| other: a heading's start tag | 13 | 304.86 ± 0.2% | 309.63 ± 0.3% | 405.90 ± 0.7% | 44.02 ± 0.4% | 638.87 ± 0.4% | 866.48 ± 0.3% | 18061.86 ± 0.3% | 305.12 ± 0.4% | 0.98 | 1.00 | 6.92 | 0.48 |
| other: a whole word | 11 | 490.02 ± 0.3% | 517.38 ± 0.4% | 855.09 ± 0.1% | 121.84 ± 0.3% | 572.48 ± 3.1% | 831.72 ± 0.2% | 27080.81 ± 0.2% | 489.37 ± 0.2% | 0.95 | 1.00 | 4.02 | 0.86 |
| other: a line's first word, second text | 17 | 480.61 ± 0.8% | 508.81 ± 0.4% | 835.52 ± 0.7% | 129.85 ± 0.2% | 712.74 ± 2.1% | refused | refused | 481.47 ± 0.5% | 0.94 | 1.00 | 3.70 | 0.67 |
| other: fourteen octets before an x | 16 | 100.91 ± 0.5% | 143.56 ± 0.8% | 164.00 ± 0.6% | 15.12 ± 0.4% | 462.87 ± 1.3% | 413.36 ± 0.3% | 12724.92 ± 0.3% | 100.93 ± 0.5% | 0.70 | 1.00 | 6.67 | 0.22 |
| other: a Greek word | 8 | 411.31 ± 0.3% | 556.66 ± 0.2% | 989.31 ± 0.3% | 59.19 ± 0.6% | 1402.05 ± 1.6% | 1835.82 ± 0.4% | refused | 411.37 ± 0.2% | 0.74 | 1.00 | 6.95 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17368.36 ± 0.7% | not timed | not timed | 16373.22 ± 1.7% | 1962.44 ± 17.4% | not timed | not timed | 17373.23 ± 1.0% | | 1.00 | 1.06 | 8.85 |
| 01-literal/sherlock-casei-en | 522 | 11884.31 ± 2.7% | not timed | not timed | 3589.42 ± 0.4% | 32.57 ± 0.2% | not timed | not timed | 11885.43 ± 1.4% | | 1.00 | 3.31 | 364.94 |
| 01-literal/sherlock-ru | 724 | 18024.49 ± 0.7% | not timed | not timed | 17252.74 ± 0.6% | 1584.48 ± 2.7% | not timed | not timed | 18042.25 ± 0.5% | | 1.00 | 1.04 | 11.38 |
| 01-literal/sherlock-casei-ru | 746 | 6171.10 ± 0.2% | not timed | not timed | 3330.49 ± 0.1% | 31.72 ± 0.2% | not timed | not timed | 6166.72 ± 0.1% | | 1.00 | 1.85 | 194.56 |
| 01-literal/sherlock-zh | 30 | 18717.28 ± 0.5% | not timed | not timed | 18885.58 ± 0.6% | 2609.06 ± 15.4% | not timed | not timed | 18616.83 ± 0.9% | | 1.01 | 0.99 | 7.17 |
| 02-literal-alternate/sherlock-en | 714 | 6093.82 ± 0.5% | not timed | not timed | 3941.29 ± 0.7% | 16.63 ± 0.1% | not timed | not timed | 6100.09 ± 0.8% | | 1.00 | 1.55 | 366.45 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1970.40 ± 1.6% | not timed | not timed | 698.56 ± 0.1% | 11.11 ± 0.1% | not timed | not timed | 1977.13 ± 1.0% | | 1.00 | 2.82 | 177.33 |
| 02-literal-alternate/sherlock-ru | 899 | 5530.68 ± 0.6% | not timed | not timed | 3253.72 ± 0.2% | 22.64 ± 0.1% | not timed | not timed | 5540.76 ± 0.1% | | 1.00 | 1.70 | 244.31 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2048.56 ± 0.4% | not timed | not timed | 1231.94 ± 0.2% | 9.15 ± 0.2% | not timed | not timed | 2051.46 ± 0.6% | | 1.00 | 1.66 | 223.95 |
| 02-literal-alternate/sherlock-zh | 207 | 7303.81 ± 0.4% | not timed | not timed | 4159.22 ± 0.2% | 31.49 ± 0.1% | not timed | not timed | 7318.26 ± 0.2% | | 1.00 | 1.76 | 231.92 |
| 03-date/ascii | 111817 | 131.89 ± 0.5% | not timed | not timed | 96.10 ± 0.2% | 0.21 ± 6.2% | not timed | not timed | 132.05 ± 0.8% | | 1.00 | 1.37 | 640.96 |
| 04-ruff-noqa/real | 84 | 441.73 ± 0.2% | not timed | not timed | 456.46 ± 0.3% | 19.63 ± 1.4% | not timed | not timed | 441.75 ± 0.1% | | 1.00 | 0.97 | 22.50 |
| 04-ruff-noqa/tweaked | 44 | 835.69 ± 0.1% | not timed | not timed | 456.55 ± 0.0% | 364.70 ± 0.5% | not timed | not timed | 834.23 ± 0.2% | | 1.00 | 1.83 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.53 ± 0.3% | not timed | not timed | 5.05 ± 0.1% | 0.21 ± 2.2% | not timed | not timed | 5.57 ± 0.5% | | 0.99 | 1.09 | 26.66 |
| 06-cloud-flare-redos/original | 107 | 445.22 ± 0.2% | not timed | not timed | 216.53 ± 0.2% | 24.88 ± 0.2% | not timed | not timed | 445.21 ± 0.1% | | 1.00 | 2.06 | 17.89 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.99 ± 0.2% | not timed | not timed | 227.52 ± 0.0% | 26.67 ± 0.1% | not timed | not timed | 446.79 ± 0.1% | | 1.00 | 1.96 | 16.76 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.97 ± 0.1% | not timed | not timed | 254.58 ± 0.2% | 28.73 ± 0.1% | not timed | not timed | 627.96 ± 0.0% | | 1.00 | 2.47 | 21.85 |
| 07-unicode-character-data/parse-line | 558784 | 240.85 ± 2.3% | not timed | not timed | 170.42 ± 0.1% | 42.47 ± 14.1% | not timed | not timed | 238.41 ± 2.2% | | 1.01 | 1.41 | 5.67 |
| 08-words/all-english | 56691 | 125.78 ± 0.8% | not timed | not timed | 83.33 ± 0.2% | 12.07 ± 12.5% | not timed | not timed | 125.99 ± 0.8% | | 1.00 | 1.51 | 10.42 |
| 08-words/long-english | 839 | 622.27 ± 0.2% | not timed | not timed | 596.32 ± 0.1% | 32.70 ± 0.3% | not timed | not timed | 624.13 ± 0.2% | | 1.00 | 1.04 | 19.03 |
| 09-aws-keys/full | 0 | 991.39 ± 0.1% | not timed | not timed | 462.14 ± 0.3% | 64.44 ± 0.2% | not timed | not timed | 990.61 ± 0.1% | | 1.00 | 2.15 | 15.39 |
| 09-aws-keys/quick | 0 | 963.55 ± 0.1% | not timed | not timed | 985.86 ± 0.2% | 421.74 ± 2.9% | not timed | not timed | 964.42 ± 0.2% | | 1.00 | 0.98 | 2.28 |
| 10-bounded-repeat/letters-en | 1833 | 578.78 ± 1.9% | not timed | not timed | 515.08 ± 0.6% | 19.57 ± 0.5% | not timed | not timed | 588.47 ± 2.6% | | 0.98 | 1.12 | 29.58 |
| 10-bounded-repeat/letters-ru | 3475 | 503.03 ± 1.4% | not timed | not timed | 478.09 ± 0.1% | 22.09 ± 9.7% | not timed | not timed | 503.21 ± 0.5% | | 1.00 | 1.05 | 22.77 |
| 10-bounded-repeat/context | 53 | 108.21 ± 2.0% | not timed | not timed | 66.33 ± 0.4% | 19.83 ± 0.2% | not timed | not timed | 107.59 ± 2.1% | | 1.01 | 1.63 | 5.46 |
| 10-bounded-repeat/capitals | 11 | 634.56 ± 8.3% | not timed | not timed | 615.94 ± 0.1% | 36.54 ± 0.1% | not timed | not timed | 636.09 ± 8.3% | | 1.00 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 89.56 ± 0.3% | not timed | not timed | 77.56 ± 0.5% | 49.31 ± 0.2% | not timed | not timed | 89.23 ± 0.2% | | 1.00 | 1.15 | 1.82 |
| 12-dictionary/single | 1 | 560.61 ± 1.7% | not timed | not timed | 561.87 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 561.02 ± 1.2% | | 1.00 | 1.00 | 1394.22 |
| 14-quadratic/1x | 100 | 22.62 ± 4.7% | not timed | not timed | 10.05 ± 0.2% | 0.97 ± 2.7% | not timed | not timed | 22.70 ± 4.8% | | 1.00 | 2.25 | 23.31 |
| 14-quadratic/2x | 200 | 20.11 ± 1.2% | not timed | not timed | 5.55 ± 0.4% | 0.54 ± 2.0% | not timed | not timed | 20.05 ± 0.8% | | 1.00 | 3.62 | 37.56 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.9% | not timed | not timed | 12.44 ± 0.9% | | 1.00 | 10.24 | 107.39 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 2.3% | not timed | not timed | 0.34 ± 0.8% | 0.56 ± 3.0% | not timed | not timed | 1.12 ± 0.5% | | 1.00 | 3.24 | 2.00 |
| 04-ruff-noqa/compile-real | 1 | 104.38 ± 1.4% | not timed | not timed | 13.94 ± 0.5% | 140.95 ± 4.2% | not timed | not timed | 104.45 ± 1.1% | | 1.00 | 7.49 | 0.74 |
| 05-lexer-veryl/compile-single | 1 | 14.53 ± 1.3% | not timed | not timed | 2.52 ± 1.2% | 6.54 ± 2.9% | not timed | not timed | 14.50 ± 0.6% | | 1.00 | 5.77 | 2.22 |
| 07-unicode-character-data/compile | 1 | 115.83 ± 1.4% | not timed | not timed | 26.09 ± 0.1% | 36.49 ± 11.1% | not timed | not timed | 115.67 ± 1.0% | | 1.00 | 4.44 | 3.17 |
| 09-aws-keys/compile-full | 1 | 53.78 ± 0.7% | not timed | not timed | 8.29 ± 0.3% | 23.52 ± 2.0% | not timed | not timed | 53.96 ± 0.5% | | 1.00 | 6.49 | 2.29 |
| 09-aws-keys/compile-quick | 1 | 181.58 ± 1.2% | not timed | not timed | 47.79 ± 0.2% | 136.06 ± 3.6% | not timed | not timed | 181.85 ± 0.2% | | 1.00 | 3.80 | 1.33 |
| 10-bounded-repeat/compile-context | 1 | 63.57 ± 1.5% | not timed | not timed | 11.25 ± 0.3% | 16.18 ± 3.7% | not timed | not timed | 63.90 ± 1.0% | | 0.99 | 5.65 | 3.93 |
| 10-bounded-repeat/compile-capitals | 1 | 77.88 ± 0.9% | not timed | not timed | 8.16 ± 0.4% | 24.25 ± 1.6% | not timed | not timed | 78.12 ± 2.2% | | 1.00 | 9.55 | 3.21 |
| 11-unstructured-to-json/compile | 1 | 179.56 ± 0.2% | not timed | not timed | 40.81 ± 0.4% | 69.94 ± 5.1% | not timed | not timed | 178.77 ± 1.2% | | 1.00 | 4.40 | 2.57 |
| 12-dictionary/compile-single | 1 | 0.35 ± 2.3% | not timed | not timed | 0.07 ± 38.3% | 0.10 ± 10.4% | not timed | not timed | 0.35 ± 1.4% | | 1.00 | 5.00 | 3.48 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.79 ± 2.2% | not timed | not timed | 6.48 ± 0.1% | 0.62 ± 30.3% | not timed | not timed | 7.81 ± 0.3% | | 1.00 | 1.20 | 12.50 |
| dictionary/search/english-10 | 690 | 431.50 ± 6.7% | not timed | not timed | 166.95 ± 0.6% | 0.00 ± 2.2% | not timed | not timed | 430.84 ± 7.0% | | 1.00 | 2.58 | 154409.67 |
| dictionary/search/english-15 | 15 | 565.35 ± 2.0% | not timed | not timed | 560.02 ± 0.2% | 0.37 ± 0.3% | not timed | not timed | 565.66 ± 1.3% | | 1.00 | 1.01 | 1536.47 |
| folly/awyer-inn-busted | 1 | 21547.53 ± 0.1% | not timed | not timed | 143.42 ± 0.1% | 43.82 ± 0.1% | not timed | not timed | 21564.25 ± 0.2% | | 1.00 | 150.24 | 491.68 |
| folly/literal-never-match-rare | 0 | 21087.27 ± 0.4% | not timed | not timed | 19903.89 ± 0.3% | 40957.30 ± 0.7% | not timed | not timed | 21113.77 ± 0.2% | | 1.00 | 1.06 | 0.51 |
| folly/literal-never-match-frequent | 0 | 12913.05 ± 3.3% | not timed | not timed | 19868.80 ± 0.2% | 2196.12 ± 0.8% | not timed | not timed | 12918.88 ± 3.2% | | 1.00 | 0.65 | 5.88 |
| folly/literal-never-match-tricksy | 1 | 8860.39 ± 0.3% | not timed | not timed | 4413.57 ± 0.2% | 3054.94 ± 0.7% | not timed | not timed | 8857.31 ± 0.4% | | 1.00 | 2.01 | 2.90 |
| grep/every-line | 239963 | 1300.17 ± 0.5% | not timed | not timed | 949.73 ± 1.8% | 387.50 ± 17.8% | not timed | not timed | 1306.26 ± 0.3% | | 1.00 | 1.37 | 3.36 |
| grep/long-words-ascii | 5073 | 525.22 ± 0.1% | not timed | not timed | 469.80 ± 0.2% | 46.15 ± 8.2% | not timed | not timed | 525.96 ± 0.4% | | 1.00 | 1.12 | 11.38 |
| imported/leipzig/twain | 811 | 18880.00 ± 1.5% | not timed | not timed | 19486.55 ± 1.6% | 11938.40 ± 22.6% | not timed | not timed | 18954.30 ± 2.9% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9615.40 ± 1.8% | not timed | not timed | 4247.18 ± 0.5% | 38.64 ± 2.5% | not timed | not timed | 9724.80 ± 1.6% | | 0.99 | 2.26 | 248.83 |
| imported/leipzig/shing | 1540 | 13824.23 ± 9.9% | not timed | not timed | 12917.17 ± 9.9% | 34.03 ± 4.1% | not timed | not timed | 14231.53 ± 10.8% | | 0.97 | 1.07 | 406.21 |
| imported/leipzig/huck-saw | 262 | 8162.06 ± 25.2% | not timed | not timed | 5594.67 ± 1.3% | 31.90 ± 0.5% | not timed | not timed | 8224.91 ± 10.2% | | 0.99 | 1.46 | 255.86 |
| imported/leipzig/word-ending-nn | 262 | 603.94 ± 0.2% | not timed | not timed | 616.29 ± 0.3% | 24.79 ± 0.3% | not timed | not timed | 605.35 ± 0.1% | | 1.00 | 0.98 | 24.36 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10199.67 ± 0.8% | not timed | not timed | 4541.31 ± 0.9% | 11.52 ± 0.1% | not timed | not timed | 10232.27 ± 1.5% | | 1.00 | 2.25 | 885.01 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7803.94 ± 2.2% | not timed | not timed | 5488.51 ± 0.1% | 16.84 ± 0.0% | not timed | not timed | 7923.51 ± 2.1% | | 0.98 | 1.42 | 463.40 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4129.62 ± 2.3% | not timed | not timed | 415.09 ± 1.9% | 11.11 ± 0.0% | not timed | not timed | 4069.60 ± 4.1% | | 1.01 | 9.95 | 371.57 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7014.86 ± 12.9% | not timed | not timed | 614.79 ± 0.1% | 11.11 ± 0.2% | not timed | not timed | 7064.28 ± 23.9% | | 0.99 | 11.41 | 631.19 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7177.73 ± 3.3% | not timed | not timed | 615.96 ± 0.1% | 9.73 ± 0.0% | not timed | not timed | 7175.77 ± 3.5% | | 1.00 | 11.65 | 737.59 |
| imported/leipzig/tom-river | 2 | 6513.97 ± 2.0% | not timed | not timed | 5144.96 ± 0.1% | 30.89 ± 0.1% | not timed | not timed | 6600.27 ± 1.8% | | 0.99 | 1.27 | 210.84 |
| imported/leipzig/ing | 78424 | 603.28 ± 0.7% | not timed | not timed | 570.92 ± 0.1% | 28.00 ± 3.8% | not timed | not timed | 602.81 ± 0.8% | | 1.00 | 1.06 | 21.54 |
| imported/leipzig/ing-whitespace | 55248 | 1938.95 ± 1.6% | not timed | not timed | 2087.80 ± 0.7% | 20.55 ± 2.8% | not timed | not timed | 1939.84 ± 0.6% | | 1.00 | 0.93 | 94.33 |
| imported/leipzig/awyer-inn | 209 | 6350.68 ± 1.4% | not timed | not timed | 4284.54 ± 0.2% | 22.71 ± 0.1% | not timed | not timed | 6380.46 ± 1.2% | | 1.00 | 1.48 | 279.69 |
| imported/leipzig/quotes-bounded | 8886 | 2393.05 ± 0.8% | not timed | not timed | 3014.77 ± 0.5% | 38.18 ± 0.1% | not timed | not timed | 2406.62 ± 0.7% | | 0.99 | 0.79 | 62.68 |
| imported/leipzig/non-ascii-alternate | 2 | 12808.75 ± 2.4% | not timed | not timed | 5671.35 ± 0.1% | 51.06 ± 0.2% | not timed | not timed | 13063.85 ± 2.2% | | 0.98 | 2.26 | 250.84 |
| imported/leipzig/math-symbols | 69 | 1982.81 ± 1.0% | not timed | not timed | 613.62 ± 0.1% | 36.51 ± 0.3% | not timed | not timed | 1975.38 ± 0.8% | | 1.00 | 3.23 | 54.31 |
| imported/leipzig/bounded-strings-ending-z | 0 | 559.75 ± 0.4% | not timed | not timed | 618.08 ± 0.0% | 22.55 ± 0.3% | not timed | not timed | 562.22 ± 0.7% | | 1.00 | 0.91 | 24.83 |
| imported/lh3lh3-reb/uri | 17549 | 912.98 ± 0.2% | not timed | not timed | 1065.83 ± 0.2% | 28.33 ± 2.1% | not timed | not timed | 912.90 ± 0.2% | | 1.00 | 0.86 | 32.23 |
| imported/lh3lh3-reb/email | 15057 | 1308.77 ± 0.1% | not timed | not timed | 1163.96 ± 0.3% | 31.11 ± 2.4% | not timed | not timed | 1309.78 ± 0.2% | | 1.00 | 1.12 | 42.06 |
| imported/lh3lh3-reb/date | 668 | 1092.35 ± 0.2% | not timed | not timed | 1035.54 ± 0.2% | 51.27 ± 3.8% | not timed | not timed | 1092.75 ± 0.2% | | 1.00 | 1.05 | 21.31 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 654.74 ± 0.2% | not timed | not timed | 422.15 ± 0.2% | 15.80 ± 1.3% | not timed | not timed | 653.88 ± 0.2% | | 1.00 | 1.55 | 41.44 |
| imported/mariomka/email | 92 | 23595.77 ± 0.8% | not timed | not timed | 29543.83 ± 0.5% | 32.86 ± 0.1% | not timed | not timed | 23692.93 ± 1.2% | | 1.00 | 0.80 | 717.98 |
| imported/mariomka/uri | 5301 | 5565.99 ± 0.8% | not timed | not timed | 6089.06 ± 0.2% | 32.78 ± 0.3% | not timed | not timed | 5603.35 ± 0.8% | | 0.99 | 0.91 | 169.79 |
| imported/mariomka/ip | 5 | 2585.20 ± 2.6% | not timed | not timed | 2965.21 ± 0.1% | 21.09 ± 0.2% | not timed | not timed | 2583.97 ± 3.2% | | 1.00 | 0.87 | 122.60 |
| imported/rsc/no-exponential | 0 | 598.78 ± 0.2% | not timed | not timed | 322.36 ± 0.2% | 23.89 ± 0.1% | not timed | not timed | 600.03 ± 0.1% | | 1.00 | 1.86 | 25.07 |
| imported/rsc/literal | 1 | 2399.50 ± 12.5% | not timed | not timed | 1573.14 ± 5.2% | 181.54 ± 22.2% | not timed | not timed | 2401.96 ± 12.7% | | 1.00 | 1.53 | 13.22 |
| imported/rsc/not-literal | 2 | 888.17 ± 2.0% | not timed | not timed | 728.65 ± 0.3% | 46.40 ± 8.0% | not timed | not timed | 888.67 ± 0.3% | | 1.00 | 1.22 | 19.14 |
| imported/rsc/match-class | 1 | 1748.56 ± 0.6% | not timed | not timed | 1623.10 ± 0.2% | 58.66 ± 14.0% | not timed | not timed | 1741.35 ± 3.1% | | 1.00 | 1.08 | 29.81 |
| imported/rsc/match-class-in-range | 1 | 1742.43 ± 10.1% | not timed | not timed | 2337.97 ± 3.2% | 59.97 ± 2.5% | not timed | not timed | 1740.64 ± 0.4% | | 1.00 | 0.75 | 29.05 |
| imported/rsc/match-class-unicode | 1 | 558.27 ± 0.1% | not timed | not timed | 511.60 ± 0.2% | 72.51 ± 0.4% | not timed | not timed | 557.89 ± 0.3% | | 1.00 | 1.09 | 7.70 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.82 ± 9.9% | not timed | not timed | 953.64 ± 0.1% | 227.68 ± 0.5% | not timed | not timed | 1440.45 ± 0.1% | | 1.00 | 1.51 | 6.34 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21602.67 ± 0.1% | not timed | not timed | 14263.72 ± 0.1% | 3415.17 ± 0.8% | not timed | not timed | 21632.02 ± 0.1% | | 1.00 | 1.51 | 6.33 |
| imported/rsc/anchored-literal-short-match | 4 | 718.39 ± 1.3% | not timed | not timed | 494.31 ± 0.4% | 84.28 ± 8.6% | not timed | not timed | 720.63 ± 1.7% | | 1.00 | 1.45 | 8.52 |
| imported/rsc/anchored-literal-long-match | 4 | 10767.22 ± 0.8% | not timed | not timed | 7363.73 ± 0.7% | 1232.98 ± 1.6% | not timed | not timed | 10812.22 ± 0.8% | | 1.00 | 1.46 | 8.73 |
| imported/rsc/one-pass-short | 17 | 416.96 ± 5.7% | not timed | not timed | 216.61 ± 0.5% | 31.17 ± 12.7% | not timed | not timed | 416.14 ± 1.4% | | 1.00 | 1.92 | 13.38 |
| imported/rsc/one-pass-short-not | 17 | 278.35 ± 1.7% | not timed | not timed | 224.75 ± 0.1% | 32.69 ± 13.5% | not timed | not timed | 280.02 ± 2.1% | | 0.99 | 1.24 | 8.52 |
| imported/rsc/one-pass-long-prefix | 26 | 377.56 ± 1.7% | not timed | not timed | 281.33 ± 0.2% | 97.43 ± 12.6% | not timed | not timed | 385.44 ± 0.9% | | 0.98 | 1.34 | 3.88 |
| imported/rsc/one-pass-long-prefix-not | 26 | 384.23 ± 2.2% | not timed | not timed | 283.13 ± 0.3% | 62.49 ± 16.3% | not timed | not timed | 386.92 ± 5.7% | | 0.99 | 1.36 | 6.15 |
| imported/rsc/long-needle1 | 31 | 21869.64 ± 0.1% | not timed | not timed | 20118.21 ± 0.0% | 3.76 ± 0.1% | not timed | not timed | 21874.01 ± 0.1% | | 1.00 | 1.09 | 5811.46 |
| imported/rsc/long-needle2 | 31 | 22096.04 ± 0.1% | not timed | not timed | 216.05 ± 0.3% | 3.75 ± 0.2% | not timed | not timed | 22084.40 ± 0.1% | | 1.00 | 102.27 | 5888.07 |
| imported/rsc/easy0-32 | 26 | 1378.64 ± 1.9% | not timed | not timed | 1601.25 ± 2.3% | 148.39 ± 18.3% | not timed | not timed | 1382.15 ± 0.3% | | 1.00 | 0.86 | 9.29 |
| imported/rsc/easy0-1k | 26 | 12856.34 ± 1.9% | not timed | not timed | 12592.71 ± 1.2% | 2305.24 ± 11.7% | not timed | not timed | 12857.28 ± 0.1% | | 1.00 | 1.02 | 5.58 |
| imported/rsc/easy0-32k | 26 | 22673.32 ± 0.2% | not timed | not timed | 20314.90 ± 0.1% | 18845.25 ± 0.5% | not timed | not timed | 22711.28 ± 0.2% | | 1.00 | 1.12 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21356.97 ± 1.2% | not timed | not timed | 19588.66 ± 1.8% | 36373.75 ± 1.4% | not timed | not timed | 21353.36 ± 3.0% | | 1.00 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 796.21 ± 2.2% | not timed | not timed | 645.26 ± 0.3% | 129.26 ± 19.8% | not timed | not timed | 801.83 ± 6.9% | | 0.99 | 1.23 | 6.16 |
| imported/rsc/easy1-1k | 19 | 16408.02 ± 2.5% | not timed | not timed | 12915.35 ± 0.0% | 2490.02 ± 16.4% | not timed | not timed | 16437.05 ± 0.0% | | 1.00 | 1.27 | 6.59 |
| imported/rsc/easy1-32k | 19 | 512435.41 ± 0.1% | not timed | not timed | 411875.44 ± 0.1% | 20565.78 ± 0.5% | not timed | not timed | 515430.76 ± 0.0% | | 0.99 | 1.24 | 24.92 |
| imported/rsc/easy1-1mb | 19 | 16476184.12 ± 0.1% | not timed | not timed | 13153299.37 ± 0.4% | 38504.94 ± 1.3% | not timed | not timed | 16514874.26 ± 0.1% | | 1.00 | 1.25 | 427.90 |
| imported/rsc/medium-32 | 27 | 776.46 ± 2.3% | not timed | not timed | 637.82 ± 0.3% | 70.03 ± 13.3% | not timed | not timed | 765.78 ± 0.6% | | 1.01 | 1.22 | 11.09 |
| imported/rsc/medium-1k | 27 | 13829.06 ± 0.6% | not timed | not timed | 11347.93 ± 0.2% | 72.29 ± 0.2% | not timed | not timed | 13625.60 ± 0.4% | | 1.01 | 1.22 | 191.29 |
| imported/rsc/medium-32k | 27 | 431804.01 ± 0.2% | not timed | not timed | 355592.94 ± 0.3% | 48.64 ± 0.1% | not timed | not timed | 423548.78 ± 0.9% | | 1.02 | 1.21 | 8877.63 |
| imported/rsc/medium-1mb | 27 | 13887901.97 ± 0.5% | not timed | not timed | 11399762.18 ± 0.1% | 48.60 ± 0.1% | not timed | not timed | 13604348.40 ± 0.8% | | 1.02 | 1.22 | 285780.65 |
| imported/rsc/hard-32 | 58 | 423.69 ± 2.0% | not timed | not timed | 366.92 ± 0.0% | 49.64 ± 8.7% | not timed | not timed | 423.00 ± 0.2% | | 1.00 | 1.15 | 8.54 |
| imported/rsc/hard-1k | 27 | 13567.78 ± 0.1% | not timed | not timed | 11578.12 ± 0.1% | 40.74 ± 0.2% | not timed | not timed | 13420.88 ± 0.3% | | 1.01 | 1.17 | 333.05 |
| imported/rsc/hard-32k | 27 | 423727.25 ± 0.1% | not timed | not timed | 367205.93 ± 0.5% | 29.35 ± 0.0% | not timed | not timed | 419649.11 ± 0.3% | | 1.01 | 1.15 | 14436.68 |
| imported/rsc/hard-1mb | 51 | 8468701.01 ± 0.1% | not timed | not timed | 7262713.48 ± 0.1% | 29.42 ± 0.1% | not timed | not timed | 8359597.66 ± 0.1% | | 1.01 | 1.17 | 287859.96 |
| imported/rsc/reallyhard0-32 | 58 | 269.13 ± 2.3% | not timed | not timed | 223.06 ± 0.1% | 49.45 ± 7.2% | not timed | not timed | 269.70 ± 0.2% | | 1.00 | 1.21 | 5.44 |
| imported/rsc/reallyhard0-1k | 27 | 591.32 ± 0.2% | not timed | not timed | 583.41 ± 0.1% | 40.80 ± 0.2% | not timed | not timed | 588.62 ± 0.5% | | 1.00 | 1.01 | 14.49 |
| imported/rsc/reallyhard0-32k | 27 | 609.51 ± 0.3% | not timed | not timed | 617.44 ± 0.3% | 29.38 ± 0.1% | not timed | not timed | 605.89 ± 0.0% | | 1.01 | 0.99 | 20.75 |
| imported/rsc/reallyhard0-1mb | 51 | 565.81 ± 0.4% | not timed | not timed | 613.37 ± 0.2% | 29.37 ± 0.1% | not timed | not timed | 552.52 ± 0.6% | | 1.02 | 0.92 | 19.27 |
| imported/rsc/reallyreallyhard0-32 | 47 | 295.10 ± 2.0% | not timed | not timed | 195.58 ± 1.2% | 60.96 ± 11.5% | not timed | not timed | 294.87 ± 2.0% | | 1.00 | 1.51 | 4.84 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6928.10 ± 0.3% | not timed | not timed | 5941.52 ± 0.2% | 34.22 ± 3.1% | not timed | not timed | 6942.30 ± 0.1% | | 1.00 | 1.17 | 202.46 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21794.92 ± 0.0% | not timed | not timed | 19229.04 ± 0.1% | 24.89 ± 4.7% | not timed | not timed | 21805.41 ± 0.1% | | 1.00 | 1.13 | 875.51 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21758.75 ± 2.7% | not timed | not timed | 19738.88 ± 1.6% | 25.02 ± 3.0% | not timed | not timed | 21625.20 ± 2.8% | | 1.01 | 1.10 | 869.48 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 287.57 ± 1.7% | not timed | not timed | 213.48 ± 0.2% | 60.79 ± 9.5% | not timed | not timed | 287.17 ± 1.8% | | 1.00 | 1.35 | 4.73 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5903.44 ± 0.1% | not timed | not timed | 6198.62 ± 0.1% | 33.86 ± 1.6% | not timed | not timed | 5894.96 ± 0.3% | | 1.00 | 0.95 | 174.35 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21046.49 ± 0.1% | not timed | not timed | 19298.52 ± 0.1% | 24.81 ± 0.9% | not timed | not timed | 21059.41 ± 0.1% | | 1.00 | 1.09 | 848.44 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20857.02 ± 0.9% | not timed | not timed | 19283.59 ± 1.2% | 24.28 ± 3.2% | not timed | not timed | 20818.25 ± 0.2% | | 1.00 | 1.08 | 859.04 |
| imported/sherlock/name-sherlock | 776 | 19642.18 ± 3.9% | not timed | not timed | 18685.32 ± 0.5% | 8993.83 ± 23.3% | not timed | not timed | 19606.21 ± 2.4% | | 1.00 | 1.05 | 2.18 |
| imported/sherlock/name-holmes | 2766 | 14560.00 ± 5.0% | not timed | not timed | 15645.01 ± 0.8% | 3249.76 ± 6.4% | not timed | not timed | 14777.92 ± 6.0% | | 0.99 | 0.93 | 4.48 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19649.28 ± 2.3% | not timed | not timed | 18638.47 ± 0.6% | 8120.82 ± 35.3% | not timed | not timed | 19650.95 ± 0.7% | | 1.00 | 1.05 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15372.39 ± 0.2% | not timed | not timed | 4014.49 ± 0.1% | 32.61 ± 0.3% | not timed | not timed | 15385.17 ± 0.5% | | 1.00 | 3.83 | 471.41 |
| imported/sherlock/name-holmes-casei | 2802 | 9269.65 ± 3.8% | not timed | not timed | 3327.86 ± 0.1% | 37.75 ± 3.5% | not timed | not timed | 9254.44 ± 1.8% | | 1.00 | 2.79 | 245.58 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12258.80 ± 0.6% | not timed | not timed | 3949.40 ± 0.2% | 32.61 ± 0.2% | not timed | not timed | 12248.35 ± 0.2% | | 1.00 | 3.10 | 375.94 |
| imported/sherlock/name-whitespace | 1461 | 15245.24 ± 1.3% | not timed | not timed | 14524.91 ± 0.1% | 7440.81 ± 20.0% | not timed | not timed | 15258.31 ± 1.4% | | 1.00 | 1.05 | 2.05 |
| imported/sherlock/name-alt1 | 1142 | 11619.00 ± 2.3% | not timed | not timed | 16168.47 ± 1.5% | 4179.81 ± 57.0% | not timed | not timed | 11611.96 ± 0.3% | | 1.00 | 0.72 | 2.78 |
| imported/sherlock/name-alt2 | 3542 | 8844.23 ± 0.4% | not timed | not timed | 3830.77 ± 0.0% | 31.45 ± 0.1% | not timed | not timed | 8840.65 ± 0.2% | | 1.00 | 2.31 | 281.18 |
| imported/sherlock/name-alt3 | 4507 | 5520.83 ± 0.6% | not timed | not timed | 3631.91 ± 0.5% | 9.97 ± 0.2% | not timed | not timed | 5535.90 ± 0.4% | | 1.00 | 1.52 | 553.88 |
| imported/sherlock/name-alt3-casei | 4593 | 1531.49 ± 2.3% | not timed | not timed | 285.27 ± 0.5% | 6.48 ± 0.1% | not timed | not timed | 1529.80 ± 2.0% | | 1.00 | 5.37 | 236.36 |
| imported/sherlock/name-alt4 | 3686 | 6393.44 ± 0.3% | not timed | not timed | 3787.85 ± 0.2% | 31.15 ± 0.5% | not timed | not timed | 6401.16 ± 0.3% | | 1.00 | 1.69 | 205.28 |
| imported/sherlock/name-alt4-casei | 4254 | 2801.80 ± 2.2% | not timed | not timed | 2584.26 ± 0.2% | 19.88 ± 21.3% | not timed | not timed | 2807.70 ± 3.9% | | 1.00 | 1.08 | 140.97 |
| imported/sherlock/name-alt5 | 4028 | 6366.46 ± 0.2% | not timed | not timed | 3749.93 ± 0.4% | 21.80 ± 0.1% | not timed | not timed | 6361.80 ± 0.4% | | 1.00 | 1.70 | 292.05 |
| imported/sherlock/name-alt5-casei | 4104 | 3463.00 ± 1.8% | not timed | not timed | 2234.12 ± 0.2% | 14.39 ± 0.1% | not timed | not timed | 3469.59 ± 0.9% | | 1.00 | 1.55 | 240.59 |
| imported/sherlock/no-match-uncommon | 0 | 21647.72 ± 0.4% | not timed | not timed | 19678.56 ± 0.7% | 36483.10 ± 0.7% | not timed | not timed | 21590.90 ± 0.4% | | 1.00 | 1.10 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19577.73 ± 0.5% | not timed | not timed | 19652.15 ± 0.4% | 1295.51 ± 0.2% | not timed | not timed | 19575.38 ± 0.3% | | 1.00 | 1.00 | 15.11 |
| imported/sherlock/no-match-really-common | 0 | 15227.28 ± 0.3% | not timed | not timed | 18822.12 ± 0.8% | 1293.09 ± 0.6% | not timed | not timed | 15206.21 ± 0.4% | | 1.00 | 0.81 | 11.78 |
| imported/sherlock/the-lower | 21654 | 2207.17 ± 0.7% | not timed | not timed | 2334.67 ± 0.4% | 246.28 ± 20.4% | not timed | not timed | 2223.40 ± 1.0% | | 0.99 | 0.95 | 8.96 |
| imported/sherlock/the-upper | 2223 | 12227.49 ± 2.1% | not timed | not timed | 13671.61 ± 0.7% | 2694.19 ± 17.4% | not timed | not timed | 12263.01 ± 1.6% | | 1.00 | 0.89 | 4.54 |
| imported/sherlock/the-casei | 23961 | 1915.74 ± 6.9% | not timed | not timed | 1320.08 ± 0.3% | 34.63 ± 10.3% | not timed | not timed | 1918.62 ± 0.3% | | 1.00 | 1.45 | 55.32 |
| imported/sherlock/everything-greedy | 581881 | 279.67 ± 0.9% | not timed | not timed | 163.36 ± 0.4% | 28.94 ± 22.7% | not timed | not timed | 279.79 ± 0.2% | | 1.00 | 1.71 | 9.66 |
| imported/sherlock/everything-greedy-nl | 594933 | 493.49 ± 0.1% | not timed | not timed | 212.60 ± 0.3% | 33.04 ± 0.1% | not timed | not timed | 491.88 ± 0.1% | | 1.00 | 2.32 | 14.93 |
| imported/sherlock/letters | 447175 | 61.01 ± 8.1% | not timed | not timed | 32.94 ± 0.1% | 5.71 ± 32.9% | not timed | not timed | 60.97 ± 0.5% | | 1.00 | 1.85 | 10.68 |
| imported/sherlock/letters-upper | 14180 | 447.07 ± 1.2% | not timed | not timed | 371.50 ± 0.1% | 29.58 ± 26.5% | not timed | not timed | 450.79 ± 0.3% | | 0.99 | 1.20 | 15.11 |
| imported/sherlock/letters-lower | 432995 | 62.07 ± 0.9% | not timed | not timed | 33.88 ± 0.3% | 5.83 ± 38.4% | not timed | not timed | 62.13 ± 0.7% | | 1.00 | 1.83 | 10.65 |
| imported/sherlock/words | 447639 | 110.22 ± 2.0% | not timed | not timed | 82.72 ± 0.3% | 14.42 ± 5.0% | not timed | not timed | 109.92 ± 0.7% | | 1.00 | 1.33 | 7.64 |
| imported/sherlock/before-holmes | 4073 | 10330.25 ± 0.4% | not timed | not timed | 8528.64 ± 0.5% | 24.02 ± 1.7% | not timed | not timed | 10321.66 ± 0.2% | | 1.00 | 1.21 | 430.05 |
| imported/sherlock/before-after-holmes | 2593 | 9761.69 ± 0.8% | not timed | not timed | 9545.98 ± 0.3% | 24.07 ± 0.4% | not timed | not timed | 9750.88 ± 0.7% | | 1.00 | 1.02 | 405.51 |
| imported/sherlock/holmes-cochar-watson | 150 | 5230.03 ± 0.2% | not timed | not timed | 3425.22 ± 0.1% | 31.03 ± 0.1% | not timed | not timed | 5220.97 ± 0.3% | | 1.00 | 1.53 | 168.55 |
| imported/sherlock/holmes-coword-watson | 14309 | 1261.47 ± 4.8% | not timed | not timed | 1124.76 ± 0.1% | 6.79 ± 0.3% | not timed | not timed | 1256.85 ± 7.4% | | 1.00 | 1.12 | 185.89 |
| imported/sherlock/quotes | 14437 | 1464.46 ± 0.3% | not timed | not timed | 1758.40 ± 0.4% | 35.14 ± 0.4% | not timed | not timed | 1468.48 ± 0.3% | | 1.00 | 0.83 | 41.67 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17274.81 ± 0.4% | not timed | not timed | 16068.93 ± 0.2% | 36.89 ± 0.1% | not timed | not timed | 17304.80 ± 0.5% | | 1.00 | 1.08 | 468.31 |
| imported/sherlock/word-ending-n | 35297 | 478.70 ± 0.2% | not timed | not timed | 409.54 ± 0.1% | 23.53 ± 0.8% | not timed | not timed | 477.39 ± 0.2% | | 1.00 | 1.17 | 20.35 |
| imported/sherlock/repeated-class-negation | 2130 | 12331.52 ± 0.7% | not timed | not timed | 11047.42 ± 0.6% | 11.58 ± 0.1% | not timed | not timed | 12331.46 ± 0.6% | | 1.00 | 1.12 | 1064.49 |
| imported/sherlock/ing-suffix | 20547 | 562.59 ± 1.3% | not timed | not timed | 517.11 ± 0.1% | 28.78 ± 33.0% | not timed | not timed | 562.58 ± 0.2% | | 1.00 | 1.09 | 19.55 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1661.66 ± 0.2% | not timed | not timed | 2100.53 ± 0.7% | 20.43 ± 0.1% | not timed | not timed | 1661.66 ± 0.3% | | 1.00 | 0.79 | 81.35 |
| opt/accelerate/whole-line | 239963 | 457.37 ± 0.1% | not timed | not timed | 375.15 ± 0.5% | 92.38 ± 15.8% | not timed | not timed | 457.94 ± 0.3% | | 1.00 | 1.22 | 4.95 |
| opt/accelerate/non-dna | 16745 | 420.81 ± 0.8% | not timed | not timed | 401.16 ± 0.1% | 29.45 ± 15.0% | not timed | not timed | 422.59 ± 7.1% | | 1.00 | 1.05 | 14.29 |
| opt/backtrack/words-english | 40536 | 129.82 ± 5.7% | not timed | not timed | 94.00 ± 0.2% | 19.87 ± 7.9% | not timed | not timed | 129.85 ± 0.9% | | 1.00 | 1.38 | 6.53 |
| opt/fixed-length/too-small-ascii | 0 | 1339.76 ± 0.6% | not timed | not timed | 706.26 ± 0.9% | 79.65 ± 0.4% | not timed | not timed | 1334.91 ± 0.6% | | 1.00 | 1.90 | 16.82 |
| opt/fixed-length/too-big-ascii | 0 | 10578.75 ± 0.6% | not timed | not timed | 5727.50 ± 0.5% | 125.10 ± 0.6% | not timed | not timed | 10547.93 ± 0.8% | | 1.00 | 1.85 | 84.56 |
| opt/fixed-length/go33484-1 | 0 | 2042507.81 ± 1.0% | not timed | not timed | 1109532.42 ± 0.6% | 61470.48 ± 0.5% | not timed | not timed | 2016182.13 ± 0.4% | | 1.01 | 1.84 | 33.23 |
| opt/fixed-length/go33484-2 | 0 | 2042500.85 ± 0.7% | not timed | not timed | 1089443.36 ± 0.7% | 32336.23 ± 1.7% | not timed | not timed | 2019754.45 ± 0.7% | | 1.01 | 1.87 | 63.16 |
| opt/fixed-length/go33484-3 | 0 | 204273.67 ± 1.0% | not timed | not timed | 109166.63 ± 0.6% | 760.93 ± 0.2% | not timed | not timed | 202494.76 ± 1.3% | | 1.01 | 1.87 | 268.45 |
| opt/literal-alt/one-pattern | 1 | 561.24 ± 1.2% | not timed | not timed | 542.17 ± 0.1% | 0.40 ± 0.3% | not timed | not timed | 562.57 ± 1.6% | | 1.00 | 1.04 | 1402.59 |
| opt/onepass/fn-predicate | 916 | 376.91 ± 0.9% | not timed | not timed | 338.15 ± 0.2% | 201.27 ± 15.4% | not timed | not timed | 377.88 ± 0.5% | | 1.00 | 1.11 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 182.23 ± 1.6% | not timed | not timed | 201.85 ± 0.1% | 78.15 ± 14.6% | not timed | not timed | 183.49 ± 1.6% | | 0.99 | 0.90 | 2.33 |
| opt/prefilter/literal-english | 1 | 19489.67 ± 0.2% | not timed | not timed | 19636.10 ± 0.3% | 17376.56 ± 0.4% | not timed | not timed | 19475.17 ± 0.2% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13513.48 ± 0.2% | not timed | not timed | 4316.11 ± 0.1% | 32.48 ± 0.7% | not timed | not timed | 13523.96 ± 0.5% | | 1.00 | 3.13 | 416.10 |
| opt/prefilter/literal-russian | 1 | 20843.64 ± 0.8% | not timed | not timed | 19409.19 ± 0.3% | 3328.60 ± 0.4% | not timed | not timed | 20870.32 ± 1.0% | | 1.00 | 1.07 | 6.26 |
| opt/prefilter/literal-casei-russian | 1 | 8529.71 ± 1.0% | not timed | not timed | 3894.77 ± 0.2% | 31.71 ± 0.3% | not timed | not timed | 8595.60 ± 1.0% | | 0.99 | 2.19 | 268.97 |
| opt/prefilter/rust-functions | 948 | 6809.80 ± 0.2% | not timed | not timed | 8985.14 ± 0.3% | 1876.05 ± 17.1% | not timed | not timed | 6813.56 ± 5.9% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29302062.10 ± 0.1% | not timed | not timed | 21678011.51 ± 0.1% | 50.47 ± 0.2% | not timed | not timed | 29251740.80 ± 0.1% | | 1.00 | 1.35 | 580630.23 |
| opt/reverse-inner/holmes | 2593 | 9772.15 ± 0.7% | not timed | not timed | 9521.91 ± 0.5% | 24.08 ± 0.6% | not timed | not timed | 9781.31 ± 0.6% | | 1.00 | 1.03 | 405.77 |
| opt/reverse-inner/email | 47 | 35826.66 ± 1.7% | not timed | not timed | 45005.16 ± 0.2% | 32.36 ± 0.6% | not timed | not timed | 36410.44 ± 2.2% | | 0.98 | 0.80 | 1107.05 |
| opt/reverse-inner/factored-prefix | 3542 | 600.64 ± 0.3% | not timed | not timed | 595.09 ± 0.1% | 12.50 ± 1.6% | not timed | not timed | 600.61 ± 0.1% | | 1.00 | 1.01 | 48.07 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20899.29 ± 0.1% | not timed | not timed | 613.19 ± 0.1% | 75.20 ± 0.2% | not timed | not timed | 20537.09 ± 0.1% | | 1.02 | 34.08 | 277.93 |
| opt/reverse-inner/no-quadratic-forward | 0 | 637.08 ± 5.4% | not timed | not timed | 287.57 ± 0.2% | 24.58 ± 0.1% | not timed | not timed | 658.43 ± 4.1% | | 0.97 | 2.22 | 25.92 |
| opt/reverse-suffix/holmes | 4073 | 10331.05 ± 0.2% | not timed | not timed | 8498.20 ± 0.4% | 24.06 ± 1.1% | not timed | not timed | 10314.70 ± 0.3% | | 1.00 | 1.22 | 429.44 |
| opt/reverse-suffix/no-quadratic | 0 | 20558.05 ± 0.1% | not timed | not timed | 615.70 ± 0.4% | 75.27 ± 0.1% | not timed | not timed | 20805.64 ± 0.1% | | 0.99 | 33.39 | 273.12 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.40 ± 2.5% | not timed | not timed | 130.65 ± 0.1% | 14.15 ± 11.5% | not timed | not timed | 159.38 ± 9.4% | | 1.00 | 1.22 | 11.26 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.54 ± 9.9% | not timed | not timed | 129.72 ± 0.2% | 12.89 ± 14.6% | not timed | not timed | 159.77 ± 3.1% | | 1.00 | 1.23 | 12.38 |
| reported/i1095-word-repetition/unicode-search | 512 | 198.10 ± 23.5% | not timed | not timed | 0.55 ± 0.4% | 111.75 ± 0.9% | not timed | not timed | 202.48 ± 22.0% | | 0.98 | 363.47 | 1.77 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.41 ± 0.5% | not timed | not timed | 294.78 ± 0.2% | 90.66 ± 13.1% | not timed | not timed | 319.31 ± 0.4% | | 1.01 | 1.09 | 3.56 |
| reported/i13-subset-regex/original-ascii | 4094 | 10220.63 ± 1.2% | not timed | not timed | 4553.17 ± 0.5% | 11.52 ± 0.1% | not timed | not timed | 10287.55 ± 1.3% | | 0.99 | 2.24 | 887.22 |
| reported/i13-subset-regex/original-unicode | 4094 | 10204.13 ± 1.0% | not timed | not timed | 253.84 ± 2.9% | 11.52 ± 1.4% | not timed | not timed | 10185.42 ± 4.8% | | 1.00 | 40.20 | 885.65 |
| reported/i13-subset-regex/big-ascii | 1955 | 9753.17 ± 3.0% | not timed | not timed | 67.97 ± 3.6% | 9.85 ± 0.2% | not timed | not timed | 9685.35 ± 2.7% | | 1.01 | 143.50 | 989.98 |
| reported/i13-subset-regex/big-unicode | 1955 | 9673.25 ± 2.6% | not timed | not timed | 12.29 ± 54.9% | 9.83 ± 0.2% | not timed | not timed | 9726.62 ± 2.6% | | 0.99 | 787.19 | 983.83 |
| reported/i13-subset-regex/huge-ascii | 55 | 9205.85 ± 2.6% | not timed | not timed | 11.03 ± 0.1% | 8.77 ± 0.0% | not timed | not timed | 9204.96 ± 3.0% | | 1.00 | 834.74 | 1049.92 |
| reported/i13-subset-regex/huge-unicode | 55 | 9169.75 ± 2.7% | not timed | not timed | 11.05 ± 0.3% | 8.74 ± 0.3% | not timed | not timed | 9226.63 ± 2.5% | | 0.99 | 829.92 | 1049.22 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.04 ± 0.1% | 8.73 ± 1.1% | not timed | not timed | 5.87 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 10.98 ± 0.3% | 8.73 ± 0.0% | not timed | not timed | 5.86 ± 0.0% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 488.09 ± 0.2% | not timed | not timed | 104.41 ± 0.3% | 6.64 ± 0.2% | not timed | not timed | 488.62 ± 0.3% | | 1.00 | 4.67 | 73.54 |
| reported/i787-keywords/opt-ascii | 5674 | 488.40 ± 0.1% | not timed | not timed | 275.72 ± 0.3% | 10.30 ± 0.4% | not timed | not timed | 488.17 ± 0.3% | | 1.00 | 1.77 | 47.41 |
| slow/quadratic-regex-1x | 100 | 7.21 ± 0.3% | not timed | not timed | 4.95 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.20 ± 0.1% | | 1.00 | 1.45 | 145.83 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.2% | not timed | not timed | 2.75 ± 0.3% | 0.01 ± 0.4% | not timed | not timed | 3.45 ± 0.2% | | 1.00 | 1.25 | 270.14 |
| slow/quadratic-haystack-1x | 100 | 22.61 ± 7.9% | not timed | not timed | 10.03 ± 0.2% | 1.02 ± 13.5% | not timed | not timed | 22.63 ± 1.6% | | 1.00 | 2.25 | 22.19 |
| slow/quadratic-haystack-2x | 200 | 20.08 ± 0.6% | not timed | not timed | 5.54 ± 0.1% | 0.54 ± 1.1% | not timed | not timed | 20.04 ± 6.9% | | 1.00 | 3.62 | 36.93 |
| unicode/codepoints/any-one | 1112064 | 288.65 ± 0.3% | not timed | not timed | 175.12 ± 0.1% | 18.58 ± 3.3% | not timed | not timed | 289.10 ± 0.4% | | 1.00 | 1.65 | 15.54 |
| unicode/codepoints/any-all | 4382592 | 287.47 ± 0.3% | not timed | not timed | 247.12 ± 0.2% | 117.39 ± 0.0% | not timed | not timed | 287.36 ± 0.4% | | 1.00 | 1.16 | 2.45 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.70 ± 1.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.74 ± 0.8% | not timed | not timed | 615.80 ± 0.4% | 135.44 ± 0.5% | not timed | not timed | 602.70 ± 0.7% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.89 ± 0.2% | not timed | not timed | 38.99 ± 0.1% | 3.91 ± 1.2% | not timed | not timed | 44.92 ± 0.2% | | 1.00 | 1.15 | 11.47 |
| unicode/overlapping-words/english | 6156 | 16.37 ± 0.2% | not timed | not timed | 4.46 ± 0.3% | 2.35 ± 0.2% | not timed | not timed | 14.85 ± 0.2% | | 1.10 | 3.67 | 6.98 |
| unicode/overlapping-words/russian | 5710 | 7.98 ± 9.4% | not timed | not timed | 4.11 ± 0.2% | 6.30 ± 10.5% | not timed | not timed | 6.66 ± 0.1% | | 1.20 | 1.94 | 1.27 |
| unicode/word/boundary-any-english | 450561 | 125.42 ± 7.8% | not timed | not timed | 82.63 ± 0.2% | 11.60 ± 19.6% | not timed | not timed | 126.01 ± 1.4% | | 1.00 | 1.52 | 10.82 |
| unicode/word/boundary-long-english | 3466 | 615.45 ± 0.2% | not timed | not timed | 606.22 ± 0.3% | 32.71 ± 0.3% | not timed | not timed | 615.20 ± 0.2% | | 1.00 | 1.02 | 18.81 |
| unicode/word/around-holmes-english | 27 | 18104.45 ± 0.3% | not timed | not timed | 19483.13 ± 0.4% | 22.27 ± 0.9% | not timed | not timed | 18077.05 ± 0.3% | | 1.00 | 0.93 | 812.78 |
| wild/bibleref/long | 874 | 567.10 ± 0.3% | not timed | not timed | 581.31 ± 0.1% | 6.84 ± 0.1% | not timed | not timed | 568.10 ± 0.2% | | 1.00 | 0.98 | 82.90 |
| wild/bibleref/short | 30 | 28.93 ± 1.6% | not timed | not timed | 30.73 ± 0.7% | 14.59 ± 13.6% | not timed | not timed | 28.70 ± 8.8% | | 1.01 | 0.94 | 1.98 |
| wild/bibleref/line | 874 | 394.00 ± 1.7% | not timed | not timed | 210.92 ± 0.3% | 9.23 ± 11.4% | not timed | not timed | 392.89 ± 0.1% | | 1.00 | 1.87 | 42.71 |
| wild/caddy/caddy | 6 | 411.69 ± 6.0% | not timed | not timed | 248.45 ± 0.3% | 67.62 ± 11.3% | not timed | not timed | 414.55 ± 0.3% | | 0.99 | 1.66 | 6.09 |
| wild/dot-star-capture/rust-src-tools | 6 | 1052.02 ± 0.3% | not timed | not timed | 344.63 ± 0.5% | 13.50 ± 0.5% | not timed | not timed | 1052.48 ± 0.1% | | 1.00 | 3.05 | 77.95 |
| wild/ruff/noqa | 84 | 440.86 ± 0.1% | not timed | not timed | 458.31 ± 0.1% | 19.63 ± 2.1% | not timed | not timed | 440.62 ± 2.0% | | 1.00 | 0.96 | 22.45 |
| wild/ruff/unnecessary-coding-comment | 16 | 973.34 ± 0.5% | not timed | not timed | 701.69 ± 0.2% | 135.52 ± 19.2% | not timed | not timed | 973.54 ± 0.5% | | 1.00 | 1.39 | 7.18 |
| wild/ruff/string-quote-prefix | 2972 | 1417.99 ± 0.8% | not timed | not timed | 403.27 ± 0.1% | 317.01 ± 25.3% | not timed | not timed | 1417.05 ± 0.8% | | 1.00 | 3.52 | 4.47 |
| wild/ruff/space-around-operator | 1224378 | 222.17 ± 1.9% | not timed | not timed | 186.73 ± 0.1% | 18.47 ± 1.7% | not timed | not timed | 222.08 ± 1.9% | | 1.00 | 1.19 | 12.03 |
| wild/ruff/shebang | 282 | 1021.37 ± 0.5% | not timed | not timed | 325.87 ± 0.1% | 112.06 ± 11.5% | not timed | not timed | 1021.96 ± 0.4% | | 1.00 | 3.13 | 9.11 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13597.71 ± 0.1% | not timed | not timed | 13656.83 ± 0.4% | 6937.78 ± 0.6% | not timed | not timed | 13590.09 ± 0.2% | | 1.00 | 1.00 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12890.72 ± 0.6% | not timed | not timed | 13472.64 ± 0.4% | 6405.58 ± 0.4% | not timed | not timed | 12871.47 ± 0.3% | | 1.00 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12746.04 ± 0.3% | not timed | not timed | 13663.98 ± 1.0% | 6669.81 ± 1.6% | not timed | not timed | 12703.63 ± 0.7% | | 1.00 | 0.93 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9762.71 ± 0.1% | not timed | not timed | 13635.96 ± 0.2% | 6737.66 ± 0.5% | not timed | not timed | 9757.02 ± 0.3% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 467.69 ± 0.6% | not timed | not timed | 65.83 ± 0.4% | 2.21 ± 0.8% | not timed | not timed | 470.07 ± 0.3% | | 0.99 | 7.10 | 211.46 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 55.7% | not timed | not timed | 0.01 ± 1.4% | 0.01 ± 25.8% | not timed | not timed | 0.03 ± 66.9% | | 0.99 | 3.06 | 3.88 |
| dictionary/compile/english-15 | 1 | 0.35 ± 0.7% | not timed | not timed | 0.07 ± 0.3% | 0.10 ± 13.1% | not timed | not timed | 0.35 ± 23.6% | | 1.00 | 5.00 | 3.42 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.7% | not timed | not timed | 0.02 ± 0.8% | 35.69 ± 1.7% | not timed | not timed | 0.23 ± 1.2% | | 1.02 | 12.09 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.91 ± 2.4% | not timed | not timed | 11.64 ± 0.3% | 52.76 ± 19.8% | not timed | not timed | 46.20 ± 2.8% | | 0.99 | 3.94 | 0.87 |
| reported/i787-keywords/compile | 1 | 35.74 ± 6.0% | not timed | not timed | 2.13 ± 0.8% | 17.20 ± 35.5% | not timed | not timed | 35.81 ± 5.2% | | 1.00 | 16.76 | 2.08 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 341.63 ± 6.9% | not timed | not timed | 123.58 ± 0.2% | 586.03 ± 28.5% | not timed | not timed | 344.44 ± 2.4% | | 0.99 | 2.76 | 0.58 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.89 ± 18.8% | not timed | not timed | 4.13 ± 0.6% | 41.64 ± 13.5% | not timed | not timed | 46.11 ± 2.5% | | 1.00 | 11.12 | 1.10 |
| unicode/compile/one-letter | 53 | 6.55 ± 3.4% | not timed | not timed | 4.57 ± 0.4% | 65.52 ± 5.2% | not timed | not timed | 6.60 ± 11.7% | | 0.99 | 1.43 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.02 ± 6.2% | not timed | not timed | 0.10 ± 1.0% | 67.15 ± 16.3% | not timed | not timed | 1.04 ± 17.4% | | 0.98 | 10.21 | 0.0152 |
| unicode/compile/fifty-letters-ascii | 1 | 214.51 ± 3.1% | not timed | not timed | 52.86 ± 0.2% | 186.21 ± 16.6% | not timed | not timed | 216.32 ± 7.6% | | 0.99 | 4.06 | 1.15 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 338.66 ± 24.8% | not timed | not timed | 47.10 ± 0.6% | 678.42 ± 23.0% | not timed | not timed | 337.44 ± 4.3% | | 1.00 | 7.19 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 572.31 ± 14.3% | not timed | not timed | 146.06 ± 0.3% | 672.60 ± 19.5% | not timed | not timed | 576.21 ± 3.8% | | 0.99 | 3.92 | 0.85 |
| unicode/compile/negated-class-matches-codepoint | 1 | 286.15 ± 12.8% | not timed | not timed | 51.24 ± 0.3% | 1168.88 ± 27.2% | not timed | not timed | 290.56 ± 6.1% | | 0.98 | 5.58 | 0.24 |
| wild/bibleref/compile | 3 | 5.65 ± 21.6% | not timed | not timed | 1.95 ± 0.3% | 32.52 ± 15.2% | not timed | not timed | 5.82 ± 5.8% | | 0.97 | 2.89 | 0.17 |
| wild/url/compile | 1 | 0.48 ± 15.6% | not timed | not timed | 0.14 ± 0.4% | 0.46 ± 9.8% | not timed | not timed | 0.56 ± 14.4% | | 0.86 | 3.35 | 1.06 |

