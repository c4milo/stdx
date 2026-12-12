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
| literal: a word | 217 | 21880.88 ± 0.1% | 12575.82 ± 0.2% | 35.08 ± 0.1% | 19158.33 ± 0.4% | 12124.86 ± 2.4% | 20.95 ± 0.2% | 122.70 ± 0.1% | 21885.83 ± 0.0% | 1.74 | 1.00 | 1.14 | 1.80 |
| literal: a word that is not there | 0 | 24715.61 ± 0.1% | 11899.38 ± 0.3% | 35.21 ± 0.2% | 20397.55 ± 0.2% | 28796.76 ± 0.2% | 20.81 ± 0.1% | 117.73 ± 0.1% | 24716.78 ± 0.2% | 2.08 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7125.34 ± 1.2% | 2176.10 ± 1.6% | 17.98 ± 0.3% | 3846.47 ± 0.3% | 29.82 ± 3.5% | 6.08 ± 0.0% | 8.34 ± 3.9% | 7118.01 ± 0.7% | 3.27 | 1.00 | 1.85 | 238.91 |
| literal: a word in any case | 217 | 14288.68 ± 0.2% | 2335.12 ± 2.9% | 26.06 ± 0.4% | 3837.82 ± 0.1% | 56.34 ± 1.3% | refused | differs | 14292.24 ± 0.0% | 6.12 | 1.00 | 3.72 | 253.61 |
| literal: an href attribute | 33 | 19086.31 ± 0.3% | 626.36 ± 0.4% | 33.65 ± 0.1% | 18136.40 ± 0.6% | 2446.94 ± 7.3% | 16.01 ± 0.4% | 109.88 ± 0.1% | 19093.73 ± 0.3% | 30.47 | 1.00 | 1.05 | 7.80 |
| literal: a word, second text | 123 | 22807.49 ± 0.1% | 6308.21 ± 2.4% | 34.99 ± 0.2% | 18934.38 ± 0.1% | 9567.81 ± 4.4% | 23.45 ± 0.2% | 107.33 ± 0.6% | 22806.56 ± 0.2% | 3.62 | 1.00 | 1.20 | 2.38 |
| class: two capitalized words | 1331 | 1268.41 ± 0.9% | 627.87 ± 0.5% | 33.06 ± 0.3% | 571.36 ± 0.4% | 51.83 ± 0.6% | 17.50 ± 0.0% | 96.30 ± 0.6% | 1276.37 ± 1.3% | 2.02 | 0.99 | 2.22 | 24.47 |
| class: a word that ends in ing | 3399 | 596.45 ± 0.3% | 595.25 ± 0.1% | 23.60 ± 0.2% | 534.82 ± 0.2% | 37.61 ± 7.3% | 9.41 ± 0.1% | 27.67 ± 0.5% | 597.79 ± 0.3% | 1.00 | 1.00 | 1.12 | 15.86 |
| class: a word in capitals | 2332 | 1793.48 ± 0.6% | 626.12 ± 0.2% | 34.49 ± 0.4% | 562.41 ± 0.4% | 55.22 ± 9.0% | 19.91 ± 0.2% | 117.35 ± 0.4% | 1803.02 ± 1.6% | 2.86 | 0.99 | 3.19 | 32.48 |
| class: a number | 8288 | 3504.13 ± 0.5% | 848.21 ± 0.2% | 34.46 ± 0.2% | 1928.31 ± 0.1% | 53.44 ± 8.4% | 0.67 ± 0.0% | 83.17 ± 0.4% | 3504.04 ± 1.0% | 4.13 | 1.00 | 1.82 | 65.57 |
| class: two capitalized words, second text | 5359 | 545.67 ± 1.1% | 546.90 ± 0.8% | 30.06 ± 0.1% | 478.26 ± 0.1% | 44.98 ± 15.5% | 19.25 ± 0.1% | 88.64 ± 0.2% | 548.48 ± 1.8% | 1.00 | 0.99 | 1.14 | 12.13 |
| other: a word between two words | 6104 | 790.01 ± 0.5% | 631.56 ± 0.2% | 30.40 ± 0.2% | 778.11 ± 0.2% | 135.73 ± 7.9% | 13.41 ± 0.2% | 98.12 ± 0.2% | 792.22 ± 0.7% | 1.25 | 1.00 | 1.02 | 5.82 |
| other: a number before a unit, second text | 1481 | 7850.66 ± 0.7% | 1386.46 ± 0.4% | 33.44 ± 0.3% | 7570.08 ± 0.4% | 52.40 ± 1.2% | 20.82 ± 0.1% | 92.21 ± 0.1% | 7807.06 ± 1.0% | 5.66 | 1.01 | 1.04 | 149.83 |
| other: a heading's start tag | 110 | 16098.11 ± 0.1% | 754.38 ± 0.4% | 34.51 ± 0.2% | 1765.04 ± 0.2% | 1674.47 ± 3.3% | 19.40 ± 0.2% | 123.64 ± 0.1% | 16113.34 ± 0.1% | 21.34 | 1.00 | 9.12 | 9.61 |
| other: a whole word | 217 | 18906.50 ± 0.3% | 624.89 ± 0.3% | 35.12 ± 0.2% | 16188.19 ± 0.3% | 65.76 ± 4.9% | 17.71 ± 0.3% | 75.85 ± 0.3% | 18895.80 ± 0.3% | 30.26 | 1.00 | 1.17 | 287.52 |
| other: a line's first word, second text | 3716 | 3170.09 ± 1.1% | 619.26 ± 0.9% | 39.45 ± 0.5% | 2299.58 ± 1.2% | 85.44 ± 3.7% | refused | refused | 3199.56 ± 1.9% | 5.12 | 0.99 | 1.38 | 37.10 |
| other: fourteen octets before an x | 87 | 28592.30 ± 0.1% | 325.46 ± 0.4% | 10.27 ± 0.1% | 4456.28 ± 0.2% | 13.33 ± 0.4% | differs | 25.84 ± 0.1% | 28574.12 ± 0.4% | 87.85 | 1.00 | 6.42 | 2144.34 |
| other: a Greek word | 21815 | 545.17 ± 0.3% | 414.48 ± 0.1% | 47.95 ± 0.3% | 299.66 ± 0.4% | 66.64 ± 7.3% | differs | refused | 546.34 ± 0.4% | 1.32 | 1.00 | 1.82 | 8.18 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.73 ± 0.3% | 33.85 ± 0.3% | 1.32 ± 0.1% | 19.20 ± 0.3% | 3.44 ± 0.3% | differs | 5.64 ± 0.1% | 33.78 ± 0.5% | 1.00 | 1.00 | 1.76 | 9.80 |
| a UUID | 32895 | 27.97 ± 0.1% | 28.27 ± 0.1% | 1.10 ± 0.1% | 14.72 ± 0.1% | 3.51 ± 1.2% | 0.82 ± 0.2% | 4.67 ± 0.9% | 28.21 ± 0.3% | 0.99 | 0.99 | 1.90 | 7.96 |
| an IPv4 address | 33176 | 44.95 ± 0.3% | 44.93 ± 0.2% | 2.99 ± 0.1% | 28.48 ± 0.2% | 8.34 ± 0.1% | differs | 5.66 ± 0.4% | 45.00 ± 0.5% | 1.00 | 1.00 | 1.58 | 5.39 |
| a date and time | 32954 | 39.37 ± 0.3% | 39.43 ± 0.2% | 2.19 ± 0.1% | 21.03 ± 0.2% | 9.05 ± 2.8% | 1.37 ± 0.0% | 9.72 ± 0.7% | 39.41 ± 0.3% | 1.00 | 1.00 | 1.87 | 4.35 |
| a field path | 32606 | 37.75 ± 0.1% | 37.84 ± 0.3% | 1.51 ± 0.2% | 22.79 ± 0.1% | 4.33 ± 0.3% | differs | 3.79 ± 1.1% | 37.82 ± 0.6% | 1.00 | 1.00 | 1.66 | 8.72 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.39 ± 0.5% | 14.44 ± 0.9% | 14.44 ± 1.2% | 13.81 ± 0.1% | 6.60 ± 2.9% | 1.04 ± 0.5% | none | 14.42 ± 1.3% | 1.00 | 1.00 | 1.04 | 2.18 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 250.51 ± 0.6% | 250.33 ± 0.4% | 299.53 ± 1.3% | 109.75 ± 0.2% | 287.51 ± 2.4% | 583.96 ± 0.4% | 5201.46 ± 1.2% | 250.40 ± 1.1% | 1.00 | 1.00 | 2.28 | 0.87 |
| a UUID | 62 | 172.25 ± 0.8% | 172.11 ± 1.2% | 193.92 ± 0.8% | 55.56 ± 0.8% | 133.51 ± 1.3% | 207.83 ± 1.8% | 6288.01 ± 1.6% | 171.37 ± 0.6% | 1.00 | 1.01 | 3.10 | 1.29 |
| an IPv4 address | 29 | 490.05 ± 0.6% | 488.86 ± 0.9% | 721.99 ± 0.1% | 95.09 ± 0.4% | 179.84 ± 1.0% | 365.48 ± 0.1% | 10072.46 ± 3.6% | 488.59 ± 0.7% | 1.00 | 1.00 | 5.15 | 2.72 |
| a date and time | 56 | 322.71 ± 0.4% | 322.78 ± 0.3% | 408.23 ± 0.0% | 90.17 ± 0.2% | 187.62 ± 1.5% | 381.00 ± 1.2% | 7004.07 ± 0.5% | 322.83 ± 0.4% | 1.00 | 1.00 | 3.58 | 1.72 |
| a field path | 39 | 250.08 ± 0.6% | 249.70 ± 0.7% | 297.84 ± 0.7% | 100.54 ± 0.2% | 263.54 ± 1.3% | 589.76 ± 1.2% | 6329.07 ± 8.6% | 249.39 ± 1.2% | 1.00 | 1.00 | 2.49 | 0.95 |
| literal: a word | 7 | 653.71 ± 0.8% | 693.84 ± 1.2% | 1252.73 ± 0.8% | 638.47 ± 0.3% | 836.72 ± 1.8% | 1152.65 ± 0.5% | 32139.86 ± 0.1% | 653.08 ± 0.4% | 0.94 | 1.00 | 1.02 | 0.78 |
| literal: a word that is not there | 8 | 617.82 ± 0.7% | 663.44 ± 0.9% | 1155.75 ± 0.5% | 577.38 ± 0.2% | 795.28 ± 1.0% | 1084.83 ± 0.5% | 32443.08 ± 0.1% | 617.43 ± 1.4% | 0.93 | 1.00 | 1.07 | 0.78 |
| literal: one of four words | 26 | 259.66 ± 0.2% | 403.01 ± 0.2% | 546.48 ± 0.0% | 55.33 ± 0.5% | 316.63 ± 2.9% | 420.63 ± 0.5% | 21469.25 ± 4.0% | 259.85 ± 0.1% | 0.64 | 1.00 | 4.69 | 0.82 |
| literal: a word in any case | 11 | 502.33 ± 0.7% | 531.60 ± 0.2% | 815.00 ± 0.1% | 18.25 ± 0.3% | 875.34 ± 1.8% | refused | 28832.10 ± 1.0% | 502.56 ± 0.1% | 0.94 | 1.00 | 27.52 | 0.57 |
| literal: an href attribute | 12 | 350.62 ± 0.2% | 359.49 ± 0.3% | 473.08 ± 0.1% | 43.62 ± 0.5% | 642.36 ± 1.6% | 955.77 ± 1.4% | 26422.91 ± 0.2% | 350.90 ± 0.1% | 0.98 | 1.00 | 8.04 | 0.55 |
| literal: a word, second text | 10 | 565.37 ± 1.0% | 612.32 ± 0.9% | 1003.25 ± 0.7% | 522.82 ± 1.6% | 704.86 ± 1.5% | 971.33 ± 0.2% | 31985.41 ± 0.1% | 565.44 ± 0.5% | 0.92 | 1.00 | 1.08 | 0.80 |
| class: two capitalized words | 23 | 504.02 ± 0.4% | 548.22 ± 0.1% | 839.06 ± 0.2% | 123.08 ± 0.5% | 663.70 ± 9.4% | 911.45 ± 0.8% | 8706.46 ± 0.3% | 504.55 ± 0.4% | 0.92 | 1.00 | 4.09 | 0.76 |
| class: a word that ends in ing | 9 | 597.15 ± 0.5% | 680.87 ± 0.3% | 1266.59 ± 1.0% | 166.32 ± 1.5% | 980.54 ± 2.3% | 1370.40 ± 0.9% | 21058.50 ± 0.8% | 598.80 ± 0.7% | 0.88 | 1.00 | 3.59 | 0.61 |
| class: a word in capitals | 16 | 560.13 ± 0.1% | 611.84 ± 0.3% | 1095.54 ± 0.1% | 171.14 ± 2.2% | 971.63 ± 1.5% | 1256.43 ± 1.8% | 11355.21 ± 0.4% | 560.43 ± 0.2% | 0.92 | 1.00 | 3.27 | 0.58 |
| class: a number | 6 | 702.75 ± 0.2% | 784.87 ± 0.3% | 1701.94 ± 0.0% | 46.90 ± 0.9% | 1791.68 ± 4.1% | 2229.51 ± 0.9% | 29265.36 ± 0.5% | 703.02 ± 0.1% | 0.90 | 1.00 | 14.98 | 0.39 |
| class: two capitalized words, second text | 23 | 504.09 ± 0.1% | 548.45 ± 0.3% | 839.27 ± 0.0% | 124.28 ± 0.7% | 666.85 ± 3.3% | 916.65 ± 1.2% | 8733.13 ± 0.5% | 504.55 ± 0.2% | 0.92 | 1.00 | 4.06 | 0.76 |
| other: a word between two words | 13 | 573.51 ± 0.7% | 590.25 ± 0.5% | 949.90 ± 0.1% | 166.27 ± 2.0% | 644.57 ± 1.5% | 982.21 ± 0.5% | 19555.94 ± 1.9% | 573.05 ± 0.8% | 0.97 | 1.00 | 3.45 | 0.89 |
| other: a number before a unit, second text | 15 | 435.06 ± 0.5% | 482.86 ± 0.3% | 723.42 ± 0.5% | 45.01 ± 0.5% | 833.50 ± 1.6% | 1118.05 ± 0.3% | 20309.36 ± 1.0% | 434.62 ± 0.7% | 0.90 | 1.00 | 9.67 | 0.52 |
| other: a heading's start tag | 13 | 371.13 ± 0.4% | 375.48 ± 0.3% | 501.85 ± 0.2% | 41.33 ± 2.9% | 805.76 ± 0.7% | 1078.68 ± 0.3% | 23436.93 ± 0.1% | 371.25 ± 0.2% | 0.99 | 1.00 | 8.98 | 0.46 |
| other: a whole word | 11 | 591.45 ± 0.3% | 620.66 ± 0.6% | 1025.92 ± 0.2% | 150.60 ± 2.2% | 737.13 ± 1.8% | 1032.38 ± 1.1% | 31994.77 ± 0.2% | 592.09 ± 0.1% | 0.95 | 1.00 | 3.93 | 0.80 |
| other: a line's first word, second text | 17 | 587.22 ± 0.4% | 623.61 ± 0.7% | 1083.01 ± 0.2% | 163.13 ± 0.4% | 907.07 ± 2.0% | refused | refused | 589.14 ± 0.1% | 0.94 | 1.00 | 3.60 | 0.65 |
| other: fourteen octets before an x | 16 | 126.50 ± 0.1% | 170.83 ± 0.2% | 199.50 ± 0.2% | 15.91 ± 0.4% | 577.70 ± 3.1% | 495.61 ± 0.4% | 16785.98 ± 2.0% | 126.57 ± 0.2% | 0.74 | 1.00 | 7.95 | 0.22 |
| other: a Greek word | 8 | 478.20 ± 0.4% | 654.45 ± 0.8% | 1261.17 ± 1.0% | 53.53 ± 0.1% | 1810.95 ± 1.7% | 2065.43 ± 0.8% | refused | 477.86 ± 0.5% | 0.73 | 1.00 | 8.93 | 0.26 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22329.66 ± 0.4% | not timed | not timed | 17715.21 ± 0.1% | 3176.42 ± 19.2% | not timed | not timed | 22328.99 ± 0.2% | | 1.00 | 1.26 | 7.03 |
| 01-literal/sherlock-casei-en | 522 | 14027.40 ± 0.3% | not timed | not timed | 3614.88 ± 0.1% | 41.99 ± 0.1% | not timed | not timed | 14033.13 ± 0.4% | | 1.00 | 3.88 | 334.03 |
| 01-literal/sherlock-ru | 724 | 22332.50 ± 0.2% | not timed | not timed | 17915.02 ± 0.2% | 1911.00 ± 9.0% | not timed | not timed | 22363.81 ± 0.1% | | 1.00 | 1.25 | 11.69 |
| 01-literal/sherlock-casei-ru | 746 | 6172.15 ± 0.5% | not timed | not timed | 3403.36 ± 0.2% | 42.56 ± 0.1% | not timed | not timed | 6170.28 ± 0.1% | | 1.00 | 1.81 | 145.03 |
| 01-literal/sherlock-zh | 30 | 22958.89 ± 0.3% | not timed | not timed | 19835.38 ± 0.1% | 2237.29 ± 29.9% | not timed | not timed | 22962.22 ± 0.1% | | 1.00 | 1.16 | 10.26 |
| 02-literal-alternate/sherlock-en | 714 | 6902.00 ± 0.6% | not timed | not timed | 3808.49 ± 0.1% | 22.79 ± 0.1% | not timed | not timed | 6911.51 ± 0.1% | | 1.00 | 1.81 | 302.85 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2492.21 ± 14.0% | not timed | not timed | 797.21 ± 0.3% | 14.32 ± 0.2% | not timed | not timed | 2526.97 ± 5.3% | | 0.99 | 3.13 | 174.00 |
| 02-literal-alternate/sherlock-ru | 899 | 5831.85 ± 0.7% | not timed | not timed | 3206.25 ± 0.7% | 29.96 ± 0.2% | not timed | not timed | 5835.42 ± 0.4% | | 1.00 | 1.82 | 194.65 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2177.40 ± 5.9% | not timed | not timed | 1275.26 ± 0.8% | 11.96 ± 0.5% | not timed | not timed | 2207.71 ± 1.8% | | 0.99 | 1.71 | 182.12 |
| 02-literal-alternate/sherlock-zh | 207 | 7621.06 ± 0.4% | not timed | not timed | 3969.99 ± 0.0% | 42.08 ± 22.6% | not timed | not timed | 7629.51 ± 0.1% | | 1.00 | 1.92 | 181.09 |
| 03-date/ascii | 111817 | 140.92 ± 2.3% | not timed | not timed | 107.84 ± 0.2% | 0.31 ± 4.8% | not timed | not timed | 142.27 ± 1.9% | | 0.99 | 1.31 | 455.38 |
| 04-ruff-noqa/real | 84 | 545.29 ± 0.2% | not timed | not timed | 491.63 ± 0.3% | 23.88 ± 0.8% | not timed | not timed | 546.58 ± 0.4% | | 1.00 | 1.11 | 22.83 |
| 04-ruff-noqa/tweaked | 44 | 1037.30 ± 0.2% | not timed | not timed | 516.96 ± 0.1% | 457.95 ± 13.1% | not timed | not timed | 1036.34 ± 0.3% | | 1.00 | 2.01 | 2.27 |
| 05-lexer-veryl/single | 124800 | 6.61 ± 4.8% | not timed | not timed | 6.27 ± 0.1% | 0.30 ± 5.4% | not timed | not timed | 6.65 ± 0.4% | | 0.99 | 1.05 | 21.75 |
| 06-cloud-flare-redos/original | 107 | 470.76 ± 0.2% | not timed | not timed | 234.25 ± 0.1% | 29.34 ± 0.4% | not timed | not timed | 471.26 ± 0.2% | | 1.00 | 2.01 | 16.04 |
| 06-cloud-flare-redos/simplified-short | 102 | 471.26 ± 0.3% | not timed | not timed | 236.98 ± 0.1% | 31.34 ± 0.3% | not timed | not timed | 469.86 ± 0.2% | | 1.00 | 1.99 | 15.04 |
| 06-cloud-flare-redos/simplified-long | 10000 | 579.49 ± 0.1% | not timed | not timed | 265.02 ± 0.2% | 32.90 ± 0.2% | not timed | not timed | 578.97 ± 0.2% | | 1.00 | 2.19 | 17.61 |
| 07-unicode-character-data/parse-line | 558784 | 295.33 ± 1.3% | not timed | not timed | 201.13 ± 0.1% | 55.93 ± 5.3% | not timed | not timed | 295.55 ± 1.4% | | 1.00 | 1.47 | 5.28 |
| 08-words/all-english | 56691 | 143.77 ± 0.7% | not timed | not timed | 87.67 ± 0.2% | 16.18 ± 20.5% | not timed | not timed | 143.39 ± 1.3% | | 1.00 | 1.64 | 8.89 |
| 08-words/long-english | 839 | 637.90 ± 0.4% | not timed | not timed | 577.82 ± 0.2% | 42.27 ± 0.1% | not timed | not timed | 639.79 ± 0.2% | | 1.00 | 1.10 | 15.09 |
| 09-aws-keys/full | 0 | 1089.01 ± 0.4% | not timed | not timed | 512.34 ± 0.3% | 76.73 ± 3.8% | not timed | not timed | 1086.94 ± 0.3% | | 1.00 | 2.13 | 14.19 |
| 09-aws-keys/quick | 0 | 1255.96 ± 0.6% | not timed | not timed | 1075.41 ± 0.1% | 462.50 ± 14.2% | not timed | not timed | 1256.68 ± 0.6% | | 1.00 | 1.17 | 2.72 |
| 10-bounded-repeat/letters-en | 1833 | 689.05 ± 1.7% | not timed | not timed | 576.73 ± 2.0% | 27.01 ± 0.4% | not timed | not timed | 690.62 ± 1.3% | | 1.00 | 1.19 | 25.51 |
| 10-bounded-repeat/letters-ru | 3475 | 570.39 ± 3.4% | not timed | not timed | 519.85 ± 7.8% | 26.84 ± 6.9% | not timed | not timed | 571.34 ± 4.3% | | 1.00 | 1.10 | 21.25 |
| 10-bounded-repeat/context | 53 | 134.91 ± 2.4% | not timed | not timed | 80.02 ± 0.3% | 26.54 ± 0.5% | not timed | not timed | 134.48 ± 3.2% | | 1.00 | 1.69 | 5.08 |
| 10-bounded-repeat/capitals | 11 | 652.78 ± 6.4% | not timed | not timed | 593.71 ± 0.8% | 46.34 ± 0.2% | not timed | not timed | 652.97 ± 7.3% | | 1.00 | 1.10 | 14.09 |
| 11-unstructured-to-json/extract | 600 | 113.91 ± 0.6% | not timed | not timed | 87.77 ± 0.1% | 58.93 ± 1.2% | not timed | not timed | 113.16 ± 0.4% | | 1.01 | 1.30 | 1.93 |
| 12-dictionary/single | 1 | 583.39 ± 1.8% | not timed | not timed | 541.89 ± 0.1% | 0.58 ± 0.1% | not timed | not timed | 581.65 ± 1.3% | | 1.00 | 1.08 | 999.18 |
| 14-quadratic/1x | 100 | 33.02 ± 0.5% | not timed | not timed | 12.36 ± 0.1% | 1.17 ± 1.2% | not timed | not timed | 32.53 ± 4.3% | | 1.02 | 2.67 | 28.20 |
| 14-quadratic/2x | 200 | 30.34 ± 1.5% | not timed | not timed | 6.15 ± 0.1% | 0.64 ± 0.9% | not timed | not timed | 29.75 ± 1.0% | | 1.02 | 4.93 | 47.39 |
| 14-quadratic/10x | 1000 | 17.73 ± 0.6% | not timed | not timed | 1.21 ± 0.1% | 0.14 ± 0.9% | not timed | not timed | 17.66 ± 1.7% | | 1.00 | 14.65 | 129.46 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 1.7% | not timed | not timed | 0.39 ± 0.6% | 0.74 ± 4.1% | not timed | not timed | 1.38 ± 0.5% | | 1.00 | 3.52 | 1.87 |
| 04-ruff-noqa/compile-real | 1 | 118.24 ± 0.3% | not timed | not timed | 16.00 ± 0.5% | 186.77 ± 1.1% | not timed | not timed | 117.63 ± 0.3% | | 1.01 | 7.39 | 0.63 |
| 05-lexer-veryl/compile-single | 1 | 16.93 ± 0.6% | not timed | not timed | 3.10 ± 0.6% | 8.89 ± 2.7% | not timed | not timed | 16.99 ± 0.9% | | 1.00 | 5.46 | 1.90 |
| 07-unicode-character-data/compile | 1 | 137.41 ± 1.4% | not timed | not timed | 32.29 ± 0.2% | 49.88 ± 1.1% | not timed | not timed | 136.80 ± 1.6% | | 1.00 | 4.26 | 2.75 |
| 09-aws-keys/compile-full | 1 | 66.18 ± 0.6% | not timed | not timed | 9.59 ± 0.7% | 31.73 ± 1.9% | not timed | not timed | 66.27 ± 1.1% | | 1.00 | 6.90 | 2.09 |
| 09-aws-keys/compile-quick | 1 | 215.66 ± 0.3% | not timed | not timed | 56.43 ± 0.2% | 178.93 ± 136.8% | not timed | not timed | 214.11 ± 0.4% | | 1.01 | 3.82 | 1.21 |
| 10-bounded-repeat/compile-context | 1 | 82.82 ± 0.5% | not timed | not timed | 12.75 ± 0.5% | 21.39 ± 1.0% | not timed | not timed | 82.56 ± 1.7% | | 1.00 | 6.50 | 3.87 |
| 10-bounded-repeat/compile-capitals | 1 | 100.59 ± 0.6% | not timed | not timed | 9.15 ± 0.3% | 31.44 ± 2.1% | not timed | not timed | 100.34 ± 1.2% | | 1.00 | 10.99 | 3.20 |
| 11-unstructured-to-json/compile | 1 | 209.85 ± 0.6% | not timed | not timed | 51.08 ± 0.4% | 93.74 ± 0.8% | not timed | not timed | 207.12 ± 0.5% | | 1.01 | 4.11 | 2.24 |
| 12-dictionary/compile-single | 1 | 0.41 ± 1.4% | not timed | not timed | 0.08 ± 7.7% | 0.13 ± 3.7% | not timed | not timed | 0.41 ± 1.4% | | 1.00 | 5.30 | 3.26 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.69 ± 0.9% | not timed | not timed | 7.54 ± 0.1% | 0.77 ± 10.7% | not timed | not timed | 9.70 ± 1.2% | | 1.00 | 1.29 | 12.62 |
| dictionary/search/english-10 | 690 | 465.91 ± 6.6% | not timed | not timed | 248.08 ± 2.8% | 0.01 ± 0.3% | not timed | not timed | 478.61 ± 6.8% | | 0.97 | 1.88 | 42021.95 |
| dictionary/search/english-15 | 15 | 584.38 ± 4.2% | not timed | not timed | 544.85 ± 0.2% | 0.55 ± 3.8% | not timed | not timed | 583.64 ± 2.0% | | 1.00 | 1.07 | 1054.45 |
| folly/awyer-inn-busted | 1 | 32672.65 ± 0.4% | not timed | not timed | 145.37 ± 0.1% | 58.48 ± 4.8% | not timed | not timed | 33031.92 ± 1.0% | | 0.99 | 224.76 | 558.73 |
| folly/literal-never-match-rare | 0 | 24634.45 ± 0.5% | not timed | not timed | 20356.50 ± 0.1% | 38906.27 ± 0.2% | not timed | not timed | 24605.74 ± 0.6% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 16142.76 ± 5.8% | not timed | not timed | 20282.83 ± 0.2% | 2023.11 ± 1.6% | not timed | not timed | 16237.34 ± 4.9% | | 0.99 | 0.80 | 7.98 |
| folly/literal-never-match-tricksy | 1 | 11226.51 ± 0.1% | not timed | not timed | 5886.81 ± 0.6% | 2904.93 ± 0.1% | not timed | not timed | 11229.23 ± 0.0% | | 1.00 | 1.91 | 3.86 |
| grep/every-line | 239963 | 1492.88 ± 2.6% | not timed | not timed | 1041.63 ± 0.2% | 421.72 ± 19.8% | not timed | not timed | 1498.73 ± 0.9% | | 1.00 | 1.43 | 3.54 |
| grep/long-words-ascii | 5073 | 585.75 ± 0.5% | not timed | not timed | 492.76 ± 0.2% | 59.57 ± 6.8% | not timed | not timed | 585.21 ± 0.3% | | 1.00 | 1.19 | 9.83 |
| imported/leipzig/twain | 811 | 22262.33 ± 3.7% | not timed | not timed | 19394.96 ± 2.9% | 12027.84 ± 10.5% | not timed | not timed | 22315.01 ± 0.8% | | 1.00 | 1.15 | 1.85 |
| imported/leipzig/twain-insensitive | 965 | 9263.67 ± 6.7% | not timed | not timed | 3905.95 ± 1.2% | 51.92 ± 0.8% | not timed | not timed | 9689.71 ± 6.8% | | 0.96 | 2.37 | 178.42 |
| imported/leipzig/shing | 1540 | 16451.84 ± 5.4% | not timed | not timed | 14275.91 ± 1.4% | 44.49 ± 0.1% | not timed | not timed | 16948.42 ± 8.0% | | 0.97 | 1.15 | 369.80 |
| imported/leipzig/huck-saw | 262 | 7304.47 ± 6.6% | not timed | not timed | 5006.72 ± 2.0% | 42.88 ± 9.4% | not timed | not timed | 7522.39 ± 6.1% | | 0.97 | 1.46 | 170.36 |
| imported/leipzig/word-ending-nn | 262 | 616.56 ± 0.9% | not timed | not timed | 590.70 ± 0.6% | 33.52 ± 0.1% | not timed | not timed | 617.30 ± 0.8% | | 1.00 | 1.04 | 18.40 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11435.08 ± 2.1% | not timed | not timed | 4656.97 ± 0.8% | 14.22 ± 0.3% | not timed | not timed | 11612.00 ± 2.7% | | 0.98 | 2.46 | 804.39 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 6829.00 ± 25.0% | not timed | not timed | 4763.49 ± 12.6% | 22.83 ± 2.4% | not timed | not timed | 6268.84 ± 27.6% | | 1.09 | 1.43 | 299.11 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 3898.97 ± 5.2% | not timed | not timed | 505.22 ± 0.8% | 14.22 ± 0.2% | not timed | not timed | 3907.68 ± 6.5% | | 1.00 | 7.72 | 274.17 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 6658.90 ± 25.9% | not timed | not timed | 587.54 ± 0.8% | 14.65 ± 0.1% | not timed | not timed | 6614.03 ± 22.3% | | 1.01 | 11.33 | 454.39 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6421.96 ± 26.6% | not timed | not timed | 586.53 ± 0.8% | 12.30 ± 1.2% | not timed | not timed | 6445.73 ± 15.5% | | 1.00 | 10.95 | 522.20 |
| imported/leipzig/tom-river | 2 | 6061.55 ± 7.0% | not timed | not timed | 4795.18 ± 5.0% | 41.84 ± 0.1% | not timed | not timed | 6247.28 ± 7.1% | | 0.97 | 1.26 | 144.86 |
| imported/leipzig/ing | 78424 | 602.92 ± 0.7% | not timed | not timed | 548.49 ± 0.8% | 35.28 ± 4.6% | not timed | not timed | 604.94 ± 0.4% | | 1.00 | 1.10 | 17.09 |
| imported/leipzig/ing-whitespace | 55248 | 1962.14 ± 1.7% | not timed | not timed | 2227.27 ± 0.5% | 27.30 ± 4.1% | not timed | not timed | 1970.23 ± 0.5% | | 1.00 | 0.88 | 71.86 |
| imported/leipzig/awyer-inn | 209 | 5845.52 ± 10.0% | not timed | not timed | 3902.30 ± 1.6% | 29.90 ± 0.4% | not timed | not timed | 5910.61 ± 11.5% | | 0.99 | 1.50 | 195.51 |
| imported/leipzig/quotes-bounded | 8886 | 2472.76 ± 1.0% | not timed | not timed | 2984.45 ± 0.8% | 48.95 ± 0.1% | not timed | not timed | 2490.92 ± 1.2% | | 0.99 | 0.83 | 50.52 |
| imported/leipzig/non-ascii-alternate | 2 | 11738.82 ± 6.6% | not timed | not timed | 5186.61 ± 3.8% | 67.45 ± 0.1% | not timed | not timed | 12043.63 ± 4.8% | | 0.97 | 2.26 | 174.03 |
| imported/leipzig/math-symbols | 69 | 2741.12 ± 2.2% | not timed | not timed | 595.82 ± 0.4% | 46.91 ± 0.2% | not timed | not timed | 2736.69 ± 4.2% | | 1.00 | 4.60 | 58.44 |
| imported/leipzig/bounded-strings-ending-z | 0 | 618.37 ± 0.3% | not timed | not timed | 592.31 ± 0.7% | 30.85 ± 0.8% | not timed | not timed | 615.58 ± 0.5% | | 1.00 | 1.04 | 20.05 |
| imported/lh3lh3-reb/uri | 17549 | 1200.83 ± 0.6% | not timed | not timed | 1192.57 ± 0.4% | 35.31 ± 2.2% | not timed | not timed | 1200.77 ± 0.3% | | 1.00 | 1.01 | 34.00 |
| imported/lh3lh3-reb/email | 15057 | 1598.04 ± 0.8% | not timed | not timed | 1250.89 ± 0.3% | 38.94 ± 2.6% | not timed | not timed | 1595.14 ± 0.7% | | 1.00 | 1.28 | 41.04 |
| imported/lh3lh3-reb/date | 668 | 1309.81 ± 0.6% | not timed | not timed | 1109.55 ± 0.2% | 59.67 ± 3.9% | not timed | not timed | 1316.25 ± 0.6% | | 1.00 | 1.18 | 21.95 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 762.45 ± 0.3% | not timed | not timed | 437.96 ± 0.2% | 19.86 ± 1.3% | not timed | not timed | 762.40 ± 0.3% | | 1.00 | 1.74 | 38.40 |
| imported/mariomka/email | 92 | 31732.88 ± 2.4% | not timed | not timed | 33323.79 ± 0.5% | 42.44 ± 0.2% | not timed | not timed | 32179.58 ± 2.0% | | 0.99 | 0.95 | 747.75 |
| imported/mariomka/uri | 5301 | 6183.83 ± 1.7% | not timed | not timed | 6415.03 ± 0.1% | 42.68 ± 0.2% | not timed | not timed | 6196.88 ± 1.8% | | 1.00 | 0.96 | 144.89 |
| imported/mariomka/ip | 5 | 2895.07 ± 3.5% | not timed | not timed | 3062.46 ± 0.2% | 27.56 ± 0.2% | not timed | not timed | 2886.82 ± 5.3% | | 1.00 | 0.95 | 105.05 |
| imported/rsc/no-exponential | 0 | 826.00 ± 0.1% | not timed | not timed | 375.06 ± 0.0% | 29.50 ± 0.4% | not timed | not timed | 829.10 ± 0.0% | | 1.00 | 2.20 | 28.00 |
| imported/rsc/literal | 1 | 3166.78 ± 2.7% | not timed | not timed | 1814.90 ± 0.1% | 256.98 ± 11.7% | not timed | not timed | 3177.43 ± 5.7% | | 1.00 | 1.74 | 12.32 |
| imported/rsc/not-literal | 2 | 1182.04 ± 1.4% | not timed | not timed | 970.44 ± 0.3% | 59.16 ± 10.1% | not timed | not timed | 1183.35 ± 0.6% | | 1.00 | 1.22 | 19.98 |
| imported/rsc/match-class | 1 | 2303.91 ± 1.0% | not timed | not timed | 2126.61 ± 0.1% | 75.91 ± 7.0% | not timed | not timed | 2299.61 ± 1.8% | | 1.00 | 1.08 | 30.35 |
| imported/rsc/match-class-in-range | 1 | 2283.21 ± 0.1% | not timed | not timed | 2811.30 ± 0.0% | 77.81 ± 7.1% | not timed | not timed | 2264.20 ± 1.2% | | 1.01 | 0.81 | 29.34 |
| imported/rsc/match-class-unicode | 1 | 594.00 ± 1.4% | not timed | not timed | 510.02 ± 0.1% | 86.54 ± 7.8% | not timed | not timed | 595.20 ± 0.2% | | 1.00 | 1.16 | 6.86 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1872.93 ± 0.2% | not timed | not timed | 992.55 ± 0.1% | 309.19 ± 0.2% | not timed | not timed | 1877.66 ± 0.1% | | 1.00 | 1.89 | 6.06 |
| imported/rsc/anchored-literal-long-non-match | 0 | 27979.61 ± 0.1% | not timed | not timed | 14624.11 ± 0.0% | 4637.52 ± 0.6% | not timed | not timed | 28213.06 ± 0.1% | | 0.99 | 1.91 | 6.03 |
| imported/rsc/anchored-literal-short-match | 4 | 940.17 ± 8.7% | not timed | not timed | 511.88 ± 0.1% | 106.21 ± 2.6% | not timed | not timed | 937.95 ± 10.1% | | 1.00 | 1.84 | 8.85 |
| imported/rsc/anchored-literal-long-match | 4 | 13284.27 ± 5.6% | not timed | not timed | 7674.70 ± 0.0% | 1611.31 ± 6.9% | not timed | not timed | 14125.63 ± 9.7% | | 0.94 | 1.73 | 8.24 |
| imported/rsc/one-pass-short | 17 | 533.39 ± 1.5% | not timed | not timed | 234.13 ± 0.1% | 40.46 ± 15.8% | not timed | not timed | 531.67 ± 6.9% | | 1.00 | 2.28 | 13.18 |
| imported/rsc/one-pass-short-not | 17 | 312.07 ± 8.7% | not timed | not timed | 252.86 ± 0.3% | 40.24 ± 16.5% | not timed | not timed | 312.33 ± 1.3% | | 1.00 | 1.23 | 7.76 |
| imported/rsc/one-pass-long-prefix | 26 | 479.91 ± 2.2% | not timed | not timed | 290.09 ± 0.1% | 124.10 ± 12.3% | not timed | not timed | 489.42 ± 1.3% | | 0.98 | 1.65 | 3.87 |
| imported/rsc/one-pass-long-prefix-not | 26 | 486.77 ± 8.5% | not timed | not timed | 290.21 ± 0.1% | 93.12 ± 11.6% | not timed | not timed | 489.84 ± 2.1% | | 0.99 | 1.68 | 5.23 |
| imported/rsc/long-needle1 | 31 | 24580.76 ± 0.2% | not timed | not timed | 20304.90 ± 0.1% | 5.10 ± 0.4% | not timed | not timed | 24579.39 ± 0.1% | | 1.00 | 1.21 | 4815.10 |
| imported/rsc/long-needle2 | 31 | 24586.35 ± 0.0% | not timed | not timed | 297.95 ± 0.2% | 5.12 ± 0.5% | not timed | not timed | 24589.86 ± 0.0% | | 1.00 | 82.52 | 4801.03 |
| imported/rsc/easy0-32 | 26 | 1854.72 ± 2.2% | not timed | not timed | 1799.60 ± 0.1% | 178.88 ± 11.1% | not timed | not timed | 1848.86 ± 1.2% | | 1.00 | 1.03 | 10.37 |
| imported/rsc/easy0-1k | 26 | 16122.94 ± 1.6% | not timed | not timed | 13792.67 ± 0.1% | 2708.09 ± 16.5% | not timed | not timed | 16119.43 ± 1.8% | | 1.00 | 1.17 | 5.95 |
| imported/rsc/easy0-32k | 26 | 24320.36 ± 1.8% | not timed | not timed | 20112.67 ± 0.0% | 22065.93 ± 13.2% | not timed | not timed | 24338.27 ± 0.1% | | 1.00 | 1.21 | 1.10 |
| imported/rsc/easy0-1mb | 26 | 24740.56 ± 0.4% | not timed | not timed | 20409.45 ± 0.0% | 39521.34 ± 0.1% | not timed | not timed | 24744.37 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 893.06 ± 1.3% | not timed | not timed | 694.99 ± 0.2% | 175.78 ± 13.0% | not timed | not timed | 897.30 ± 2.1% | | 1.00 | 1.29 | 5.08 |
| imported/rsc/easy1-1k | 19 | 18126.59 ± 1.8% | not timed | not timed | 14457.03 ± 0.3% | 2980.00 ± 9.9% | not timed | not timed | 18377.43 ± 1.6% | | 0.99 | 1.25 | 6.08 |
| imported/rsc/easy1-32k | 19 | 577730.72 ± 1.9% | not timed | not timed | 449964.81 ± 0.3% | 23396.93 ± 24.3% | not timed | not timed | 576646.37 ± 0.1% | | 1.00 | 1.28 | 24.69 |
| imported/rsc/easy1-1mb | 19 | 18480509.95 ± 0.1% | not timed | not timed | 14454741.36 ± 0.2% | 39623.01 ± 0.0% | not timed | not timed | 18495479.05 ± 0.1% | | 1.00 | 1.28 | 466.41 |
| imported/rsc/medium-32 | 27 | 832.46 ± 1.8% | not timed | not timed | 685.21 ± 0.2% | 91.55 ± 8.4% | not timed | not timed | 829.19 ± 5.0% | | 1.00 | 1.21 | 9.09 |
| imported/rsc/medium-1k | 27 | 14896.13 ± 0.2% | not timed | not timed | 11817.23 ± 0.1% | 91.88 ± 0.3% | not timed | not timed | 14845.57 ± 1.0% | | 1.00 | 1.26 | 162.12 |
| imported/rsc/medium-32k | 27 | 465542.66 ± 0.4% | not timed | not timed | 378929.51 ± 0.1% | 64.21 ± 0.2% | not timed | not timed | 462075.81 ± 0.3% | | 1.01 | 1.23 | 7250.31 |
| imported/rsc/medium-1mb | 27 | 14880398.25 ± 0.2% | not timed | not timed | 12070166.11 ± 0.8% | 64.21 ± 0.2% | not timed | not timed | 14865372.09 ± 0.7% | | 1.00 | 1.23 | 231754.30 |
| imported/rsc/hard-32 | 58 | 437.90 ± 3.1% | not timed | not timed | 409.68 ± 0.2% | 63.60 ± 8.2% | not timed | not timed | 439.03 ± 1.5% | | 1.00 | 1.07 | 6.89 |
| imported/rsc/hard-1k | 27 | 14149.93 ± 0.1% | not timed | not timed | 12081.83 ± 0.2% | 52.36 ± 0.2% | not timed | not timed | 14124.61 ± 0.1% | | 1.00 | 1.17 | 270.27 |
| imported/rsc/hard-32k | 27 | 443314.81 ± 0.2% | not timed | not timed | 378900.08 ± 0.1% | 39.13 ± 0.1% | not timed | not timed | 443145.74 ± 0.1% | | 1.00 | 1.17 | 11328.89 |
| imported/rsc/hard-1mb | 51 | 8687036.86 ± 0.1% | not timed | not timed | 8063338.31 ± 0.1% | 39.21 ± 0.1% | not timed | not timed | 8672312.06 ± 0.1% | | 1.00 | 1.08 | 221543.82 |
| imported/rsc/reallyhard0-32 | 58 | 297.70 ± 2.0% | not timed | not timed | 255.34 ± 0.2% | 63.32 ± 8.9% | not timed | not timed | 297.68 ± 0.1% | | 1.00 | 1.17 | 4.70 |
| imported/rsc/reallyhard0-1k | 27 | 614.62 ± 0.2% | not timed | not timed | 568.58 ± 0.1% | 52.34 ± 0.1% | not timed | not timed | 609.25 ± 0.6% | | 1.01 | 1.08 | 11.74 |
| imported/rsc/reallyhard0-32k | 27 | 626.12 ± 0.5% | not timed | not timed | 586.90 ± 0.2% | 39.19 ± 0.2% | not timed | not timed | 623.83 ± 0.4% | | 1.00 | 1.07 | 15.98 |
| imported/rsc/reallyhard0-1mb | 51 | 624.32 ± 0.1% | not timed | not timed | 598.27 ± 0.3% | 39.21 ± 0.1% | not timed | not timed | 616.27 ± 0.2% | | 1.01 | 1.04 | 15.92 |
| imported/rsc/reallyreallyhard0-32 | 47 | 335.42 ± 1.6% | not timed | not timed | 218.98 ± 0.1% | 80.50 ± 7.8% | not timed | not timed | 334.83 ± 4.1% | | 1.00 | 1.53 | 4.17 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8077.36 ± 0.4% | not timed | not timed | 6858.65 ± 1.5% | 44.45 ± 0.2% | not timed | not timed | 8074.80 ± 0.2% | | 1.00 | 1.18 | 181.72 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23239.31 ± 0.1% | not timed | not timed | 19230.37 ± 0.0% | 33.26 ± 0.2% | not timed | not timed | 23237.74 ± 0.1% | | 1.00 | 1.21 | 698.72 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24604.05 ± 0.1% | not timed | not timed | 20305.11 ± 0.1% | 33.33 ± 0.0% | not timed | not timed | 24609.74 ± 0.1% | | 1.00 | 1.21 | 738.12 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 327.04 ± 2.4% | not timed | not timed | 240.56 ± 2.4% | 79.05 ± 8.2% | not timed | not timed | 327.53 ± 6.1% | | 1.00 | 1.36 | 4.14 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6961.56 ± 0.1% | not timed | not timed | 7280.22 ± 0.1% | 44.41 ± 0.1% | not timed | not timed | 6926.38 ± 0.1% | | 1.01 | 0.96 | 156.76 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22811.71 ± 0.0% | not timed | not timed | 19171.74 ± 0.0% | 33.31 ± 0.3% | not timed | not timed | 22883.21 ± 0.0% | | 1.00 | 1.19 | 684.83 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24623.65 ± 0.0% | not timed | not timed | 20336.88 ± 0.0% | 33.31 ± 0.2% | not timed | not timed | 24626.41 ± 0.0% | | 1.00 | 1.21 | 739.31 |
| imported/sherlock/name-sherlock | 776 | 21993.26 ± 1.9% | not timed | not timed | 19104.36 ± 0.3% | 11582.11 ± 9.1% | not timed | not timed | 22368.92 ± 1.8% | | 0.98 | 1.15 | 1.90 |
| imported/sherlock/name-holmes | 2766 | 15870.73 ± 5.1% | not timed | not timed | 16631.15 ± 0.4% | 3996.83 ± 10.0% | not timed | not timed | 16495.72 ± 1.7% | | 0.96 | 0.95 | 3.97 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22508.97 ± 9.7% | not timed | not timed | 19190.79 ± 0.1% | 10209.15 ± 30.2% | not timed | not timed | 22521.50 ± 2.0% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15190.40 ± 0.1% | not timed | not timed | 3869.11 ± 0.0% | 41.61 ± 0.3% | not timed | not timed | 15194.79 ± 0.1% | | 1.00 | 3.93 | 365.04 |
| imported/sherlock/name-holmes-casei | 2802 | 10737.59 ± 0.1% | not timed | not timed | 3314.71 ± 0.3% | 52.95 ± 0.3% | not timed | not timed | 10738.47 ± 0.1% | | 1.00 | 3.24 | 202.80 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12939.24 ± 0.0% | not timed | not timed | 3834.85 ± 0.0% | 42.06 ± 0.1% | not timed | not timed | 12939.70 ± 0.0% | | 1.00 | 3.37 | 307.62 |
| imported/sherlock/name-whitespace | 1461 | 18063.46 ± 1.7% | not timed | not timed | 16001.06 ± 0.0% | 8237.52 ± 18.6% | not timed | not timed | 18068.01 ± 1.8% | | 1.00 | 1.13 | 2.19 |
| imported/sherlock/name-alt1 | 1142 | 11465.82 ± 0.5% | not timed | not timed | 19843.40 ± 0.1% | 5648.17 ± 31.5% | not timed | not timed | 11417.12 ± 2.4% | | 1.00 | 0.58 | 2.03 |
| imported/sherlock/name-alt2 | 3542 | 9723.50 ± 0.1% | not timed | not timed | 3694.72 ± 0.1% | 41.93 ± 0.1% | not timed | not timed | 9726.68 ± 0.1% | | 1.00 | 2.63 | 231.91 |
| imported/sherlock/name-alt3 | 4507 | 6511.47 ± 0.3% | not timed | not timed | 3597.75 ± 0.1% | 13.42 ± 0.2% | not timed | not timed | 6516.55 ± 0.1% | | 1.00 | 1.81 | 485.13 |
| imported/sherlock/name-alt3-casei | 4593 | 2113.58 ± 10.9% | not timed | not timed | 332.19 ± 0.7% | 8.61 ± 0.2% | not timed | not timed | 2070.12 ± 6.4% | | 1.02 | 6.36 | 245.45 |
| imported/sherlock/name-alt4 | 3686 | 7311.98 ± 0.2% | not timed | not timed | 3941.77 ± 0.1% | 42.93 ± 0.3% | not timed | not timed | 7305.54 ± 0.2% | | 1.00 | 1.86 | 170.31 |
| imported/sherlock/name-alt4-casei | 4254 | 4061.85 ± 2.9% | not timed | not timed | 2879.50 ± 0.4% | 25.20 ± 0.3% | not timed | not timed | 4064.55 ± 1.8% | | 1.00 | 1.41 | 161.18 |
| imported/sherlock/name-alt5 | 4028 | 6822.82 ± 0.1% | not timed | not timed | 3650.10 ± 0.1% | 29.69 ± 0.3% | not timed | not timed | 6827.11 ± 0.1% | | 1.00 | 1.87 | 229.83 |
| imported/sherlock/name-alt5-casei | 4104 | 5021.11 ± 1.9% | not timed | not timed | 2393.96 ± 0.3% | 18.34 ± 0.5% | not timed | not timed | 5031.02 ± 0.9% | | 1.00 | 2.10 | 273.76 |
| imported/sherlock/no-match-uncommon | 0 | 24736.05 ± 0.0% | not timed | not timed | 20399.35 ± 0.0% | 36130.92 ± 0.1% | not timed | not timed | 24734.41 ± 0.1% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23297.78 ± 0.1% | not timed | not timed | 20396.10 ± 0.0% | 1218.24 ± 1.9% | not timed | not timed | 23300.43 ± 0.0% | | 1.00 | 1.14 | 19.12 |
| imported/sherlock/no-match-really-common | 0 | 18795.49 ± 0.1% | not timed | not timed | 19859.72 ± 8.5% | 1226.94 ± 0.3% | not timed | not timed | 18798.79 ± 0.1% | | 1.00 | 0.95 | 15.32 |
| imported/sherlock/the-lower | 21654 | 2370.18 ± 6.1% | not timed | not timed | 2973.61 ± 3.7% | 273.14 ± 20.9% | not timed | not timed | 2392.16 ± 3.1% | | 0.99 | 0.80 | 8.68 |
| imported/sherlock/the-upper | 2223 | 13734.84 ± 1.2% | not timed | not timed | 15220.08 ± 0.8% | 3070.99 ± 14.7% | not timed | not timed | 13764.36 ± 1.3% | | 1.00 | 0.90 | 4.47 |
| imported/sherlock/the-casei | 23961 | 2051.60 ± 6.0% | not timed | not timed | 1367.95 ± 0.2% | 48.06 ± 36.6% | not timed | not timed | 2057.22 ± 4.1% | | 1.00 | 1.50 | 42.69 |
| imported/sherlock/everything-greedy | 581881 | 312.79 ± 7.7% | not timed | not timed | 192.87 ± 0.1% | 31.39 ± 33.3% | not timed | not timed | 313.24 ± 1.0% | | 1.00 | 1.62 | 9.97 |
| imported/sherlock/everything-greedy-nl | 594933 | 509.19 ± 0.1% | not timed | not timed | 245.85 ± 0.0% | 45.03 ± 0.4% | not timed | not timed | 507.72 ± 0.1% | | 1.00 | 2.07 | 11.31 |
| imported/sherlock/letters | 447175 | 66.80 ± 0.5% | not timed | not timed | 37.34 ± 0.1% | 8.35 ± 2.2% | not timed | not timed | 67.10 ± 2.0% | | 1.00 | 1.79 | 8.00 |
| imported/sherlock/letters-upper | 14180 | 475.25 ± 1.8% | not timed | not timed | 368.97 ± 0.3% | 36.27 ± 25.5% | not timed | not timed | 477.12 ± 1.3% | | 1.00 | 1.29 | 13.10 |
| imported/sherlock/letters-lower | 432995 | 67.80 ± 1.1% | not timed | not timed | 38.47 ± 0.3% | 8.29 ± 27.1% | not timed | not timed | 67.97 ± 1.1% | | 1.00 | 1.76 | 8.18 |
| imported/sherlock/words | 447639 | 110.35 ± 1.0% | not timed | not timed | 89.14 ± 0.2% | 17.99 ± 12.8% | not timed | not timed | 110.66 ± 1.0% | | 1.00 | 1.24 | 6.13 |
| imported/sherlock/before-holmes | 4073 | 12005.35 ± 0.1% | not timed | not timed | 10830.94 ± 0.1% | 31.27 ± 0.1% | not timed | not timed | 12009.54 ± 0.0% | | 1.00 | 1.11 | 383.96 |
| imported/sherlock/before-after-holmes | 2593 | 12049.83 ± 0.1% | not timed | not timed | 11881.01 ± 1.0% | 31.24 ± 0.4% | not timed | not timed | 12033.23 ± 0.1% | | 1.00 | 1.01 | 385.77 |
| imported/sherlock/holmes-cochar-watson | 150 | 5961.78 ± 1.0% | not timed | not timed | 3494.30 ± 0.1% | 41.41 ± 4.0% | not timed | not timed | 5959.12 ± 0.0% | | 1.00 | 1.71 | 143.98 |
| imported/sherlock/holmes-coword-watson | 14309 | 1153.08 ± 0.4% | not timed | not timed | 1111.54 ± 0.3% | 9.02 ± 0.4% | not timed | not timed | 1156.83 ± 0.2% | | 1.00 | 1.04 | 127.78 |
| imported/sherlock/quotes | 14437 | 1766.28 ± 4.3% | not timed | not timed | 1876.30 ± 0.4% | 45.36 ± 0.2% | not timed | not timed | 1790.99 ± 2.7% | | 0.99 | 0.94 | 38.94 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20069.59 ± 0.2% | not timed | not timed | 17341.19 ± 0.1% | 50.08 ± 0.2% | not timed | not timed | 20117.38 ± 0.0% | | 1.00 | 1.16 | 400.76 |
| imported/sherlock/word-ending-n | 35297 | 510.10 ± 2.4% | not timed | not timed | 407.69 ± 1.5% | 31.94 ± 30.2% | not timed | not timed | 513.00 ± 2.9% | | 0.99 | 1.25 | 15.97 |
| imported/sherlock/repeated-class-negation | 2130 | 15816.05 ± 0.4% | not timed | not timed | 14138.63 ± 0.5% | 14.39 ± 0.3% | not timed | not timed | 15821.74 ± 0.1% | | 1.00 | 1.12 | 1098.98 |
| imported/sherlock/ing-suffix | 20547 | 582.32 ± 0.9% | not timed | not timed | 507.60 ± 2.2% | 36.73 ± 0.3% | not timed | not timed | 582.78 ± 0.9% | | 1.00 | 1.15 | 15.85 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1884.92 ± 2.9% | not timed | not timed | 3178.47 ± 0.9% | 26.99 ± 31.6% | not timed | not timed | 1893.38 ± 3.7% | | 1.00 | 0.59 | 69.84 |
| opt/accelerate/whole-line | 239963 | 533.31 ± 24.4% | not timed | not timed | 403.13 ± 24.7% | 103.69 ± 16.9% | not timed | not timed | 535.12 ± 37.9% | | 1.00 | 1.32 | 5.14 |
| opt/accelerate/non-dna | 16745 | 422.76 ± 1.6% | not timed | not timed | 412.94 ± 0.0% | 40.04 ± 29.5% | not timed | not timed | 427.19 ± 0.3% | | 0.99 | 1.02 | 10.56 |
| opt/backtrack/words-english | 40536 | 188.05 ± 1.2% | not timed | not timed | 118.25 ± 0.1% | 26.79 ± 8.5% | not timed | not timed | 187.59 ± 2.8% | | 1.00 | 1.59 | 7.02 |
| opt/fixed-length/too-small-ascii | 0 | 1596.74 ± 0.2% | not timed | not timed | 679.06 ± 0.8% | 99.15 ± 0.3% | not timed | not timed | 1596.99 ± 0.0% | | 1.00 | 2.35 | 16.10 |
| opt/fixed-length/too-big-ascii | 0 | 13836.28 ± 0.1% | not timed | not timed | 5739.44 ± 0.7% | 167.13 ± 0.6% | not timed | not timed | 13785.73 ± 0.2% | | 1.00 | 2.41 | 82.79 |
| opt/fixed-length/go33484-1 | 0 | 2660844.56 ± 0.0% | not timed | not timed | 1108923.17 ± 0.5% | 83935.50 ± 0.4% | not timed | not timed | 2661675.17 ± 0.0% | | 1.00 | 2.40 | 31.70 |
| opt/fixed-length/go33484-2 | 0 | 2661050.88 ± 0.0% | not timed | not timed | 1118687.78 ± 0.7% | 39548.03 ± 0.7% | not timed | not timed | 2661927.16 ± 0.1% | | 1.00 | 2.38 | 67.29 |
| opt/fixed-length/go33484-3 | 0 | 265944.92 ± 0.6% | not timed | not timed | 111527.50 ± 0.4% | 979.81 ± 0.6% | not timed | not timed | 266048.92 ± 0.7% | | 1.00 | 2.38 | 271.43 |
| opt/literal-alt/one-pattern | 1 | 642.09 ± 2.0% | not timed | not timed | 564.44 ± 0.1% | 0.58 ± 0.1% | not timed | not timed | 644.77 ± 2.2% | | 1.00 | 1.14 | 1114.71 |
| opt/onepass/fn-predicate | 916 | 479.10 ± 1.2% | not timed | not timed | 376.73 ± 0.1% | 244.69 ± 14.5% | not timed | not timed | 479.33 ± 0.3% | | 1.00 | 1.27 | 1.96 |
| opt/onepass/first-three-words-english | 35128 | 255.12 ± 1.9% | not timed | not timed | 239.16 ± 0.3% | 100.56 ± 11.9% | not timed | not timed | 256.41 ± 1.5% | | 0.99 | 1.07 | 2.54 |
| opt/prefilter/literal-english | 1 | 23813.94 ± 0.3% | not timed | not timed | 20381.16 ± 0.1% | 17546.70 ± 0.1% | not timed | not timed | 23823.60 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13999.91 ± 0.1% | not timed | not timed | 4083.83 ± 0.0% | 42.39 ± 0.1% | not timed | not timed | 14001.59 ± 0.1% | | 1.00 | 3.43 | 330.29 |
| opt/prefilter/literal-russian | 1 | 24701.84 ± 0.1% | not timed | not timed | 20386.97 ± 0.0% | 3053.09 ± 0.2% | not timed | not timed | 24705.07 ± 0.2% | | 1.00 | 1.21 | 8.09 |
| opt/prefilter/literal-casei-russian | 1 | 8138.85 ± 0.1% | not timed | not timed | 3805.95 ± 0.2% | 42.65 ± 0.2% | not timed | not timed | 8138.72 ± 0.1% | | 1.00 | 2.14 | 190.85 |
| opt/prefilter/rust-functions | 948 | 6885.91 ± 1.0% | not timed | not timed | 10105.45 ± 0.3% | 2137.91 ± 0.8% | not timed | not timed | 6901.07 ± 1.1% | | 1.00 | 0.68 | 3.22 |
| opt/reverse-anchored/word-end | 1 | 39722756.11 ± 0.1% | not timed | not timed | 24624555.17 ± 0.1% | 67.26 ± 0.6% | not timed | not timed | 39891400.92 ± 0.2% | | 1.00 | 1.61 | 590627.23 |
| opt/reverse-inner/holmes | 2593 | 12045.85 ± 0.1% | not timed | not timed | 11852.60 ± 0.8% | 31.12 ± 0.3% | not timed | not timed | 12028.85 ± 0.2% | | 1.00 | 1.02 | 387.02 |
| opt/reverse-inner/email | 47 | 45325.69 ± 0.6% | not timed | not timed | 43935.47 ± 0.3% | 41.32 ± 0.1% | not timed | not timed | 45483.12 ± 0.7% | | 1.00 | 1.03 | 1096.95 |
| opt/reverse-inner/factored-prefix | 3542 | 616.54 ± 0.5% | not timed | not timed | 577.91 ± 0.1% | 16.56 ± 0.4% | not timed | not timed | 616.97 ± 0.3% | | 1.00 | 1.07 | 37.24 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31335.10 ± 0.7% | not timed | not timed | 592.09 ± 0.5% | 97.55 ± 0.1% | not timed | not timed | 31297.16 ± 0.7% | | 1.00 | 52.92 | 321.23 |
| opt/reverse-inner/no-quadratic-forward | 0 | 682.37 ± 4.7% | not timed | not timed | 273.85 ± 0.2% | 31.08 ± 0.1% | not timed | not timed | 712.36 ± 2.1% | | 0.96 | 2.49 | 21.96 |
| opt/reverse-suffix/holmes | 4073 | 12003.26 ± 0.1% | not timed | not timed | 10772.59 ± 0.1% | 31.21 ± 0.2% | not timed | not timed | 12008.02 ± 0.1% | | 1.00 | 1.11 | 384.61 |
| opt/reverse-suffix/no-quadratic | 0 | 31381.54 ± 0.2% | not timed | not timed | 593.94 ± 1.6% | 97.43 ± 0.2% | not timed | not timed | 31426.68 ± 0.2% | | 1.00 | 52.84 | 322.09 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 216.20 ± 2.1% | not timed | not timed | 198.86 ± 0.3% | 17.12 ± 16.8% | not timed | not timed | 216.11 ± 0.8% | | 1.00 | 1.09 | 12.62 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 217.15 ± 5.7% | not timed | not timed | 201.58 ± 0.3% | 17.29 ± 16.3% | not timed | not timed | 212.40 ± 1.8% | | 1.02 | 1.08 | 12.56 |
| reported/i1095-word-repetition/unicode-search | 512 | 258.86 ± 26.1% | not timed | not timed | 0.75 ± 0.9% | 142.80 ± 0.6% | not timed | not timed | 258.29 ± 25.6% | | 1.00 | 342.93 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 320.90 ± 0.2% | not timed | not timed | 292.35 ± 0.1% | 132.54 ± 0.3% | not timed | not timed | 319.94 ± 0.7% | | 1.00 | 1.10 | 2.42 |
| reported/i13-subset-regex/original-ascii | 4094 | 11426.14 ± 2.0% | not timed | not timed | 4642.61 ± 1.0% | 14.23 ± 0.1% | not timed | not timed | 11594.53 ± 1.6% | | 0.99 | 2.46 | 803.23 |
| reported/i13-subset-regex/original-unicode | 4094 | 11366.11 ± 0.9% | not timed | not timed | 324.47 ± 3.6% | 14.24 ± 2.0% | not timed | not timed | 11261.98 ± 3.0% | | 1.01 | 35.03 | 798.19 |
| reported/i13-subset-regex/big-ascii | 1955 | 10847.23 ± 0.9% | not timed | not timed | 89.49 ± 3.8% | 12.28 ± 0.2% | not timed | not timed | 10818.44 ± 3.4% | | 1.00 | 121.21 | 883.20 |
| reported/i13-subset-regex/big-unicode | 1955 | 10872.92 ± 1.3% | not timed | not timed | 16.22 ± 55.0% | 12.29 ± 0.1% | not timed | not timed | 10887.42 ± 2.7% | | 1.00 | 670.40 | 884.71 |
| reported/i13-subset-regex/huge-ascii | 55 | 10166.28 ± 1.2% | not timed | not timed | 15.34 ± 0.2% | 11.31 ± 0.0% | not timed | not timed | 10206.31 ± 2.3% | | 1.00 | 662.64 | 898.84 |
| reported/i13-subset-regex/huge-unicode | 55 | 9863.72 ± 2.9% | not timed | not timed | 15.36 ± 0.4% | 11.31 ± 0.1% | not timed | not timed | 10138.58 ± 4.4% | | 0.97 | 642.35 | 872.38 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.99 ± 0.1% | not timed | not timed | 15.13 ± 0.1% | 11.34 ± 0.2% | not timed | not timed | 7.96 ± 0.1% | | 1.00 | 0.53 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.96 ± 0.0% | not timed | not timed | 15.00 ± 0.3% | 11.33 ± 0.1% | not timed | not timed | 7.98 ± 0.0% | | 1.00 | 0.53 | 0.70 |
| reported/i787-keywords/ascii | 5674 | 580.16 ± 2.0% | not timed | not timed | 125.39 ± 0.3% | 9.00 ± 0.3% | not timed | not timed | 579.58 ± 1.9% | | 1.00 | 4.63 | 64.47 |
| reported/i787-keywords/opt-ascii | 5674 | 587.34 ± 2.3% | not timed | not timed | 308.36 ± 1.0% | 14.70 ± 25.3% | not timed | not timed | 582.96 ± 4.2% | | 1.01 | 1.90 | 39.96 |
| slow/quadratic-regex-1x | 100 | 8.32 ± 0.5% | not timed | not timed | 6.10 ± 0.1% | 0.06 ± 0.7% | not timed | not timed | 8.32 ± 0.3% | | 1.00 | 1.36 | 140.72 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.2% | not timed | not timed | 3.06 ± 0.1% | 0.02 ± 0.4% | not timed | not timed | 3.74 ± 0.0% | | 1.01 | 1.23 | 246.07 |
| slow/quadratic-haystack-1x | 100 | 33.22 ± 2.6% | not timed | not timed | 12.34 ± 0.0% | 1.22 ± 7.2% | not timed | not timed | 32.03 ± 2.1% | | 1.04 | 2.69 | 27.33 |
| slow/quadratic-haystack-2x | 200 | 30.22 ± 3.1% | not timed | not timed | 6.15 ± 0.0% | 0.66 ± 7.2% | not timed | not timed | 29.62 ± 2.0% | | 1.02 | 4.91 | 46.12 |
| unicode/codepoints/any-one | 1112064 | 405.29 ± 6.3% | not timed | not timed | 254.76 ± 0.1% | 23.70 ± 16.7% | not timed | not timed | 401.91 ± 0.3% | | 1.01 | 1.59 | 17.10 |
| unicode/codepoints/any-all | 4382592 | 276.60 ± 0.3% | not timed | not timed | 260.20 ± 0.4% | 162.76 ± 0.2% | not timed | not timed | 276.88 ± 0.2% | | 1.00 | 1.06 | 1.70 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.68 ± 3.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 622.95 ± 0.5% | not timed | not timed | 594.41 ± 0.4% | 180.10 ± 0.4% | not timed | not timed | 623.60 ± 0.2% | | 1.00 | 1.05 | 3.46 |
| unicode/overlapping-words/ascii | 6156 | 63.84 ± 0.5% | not timed | not timed | 49.11 ± 0.1% | 5.24 ± 0.8% | not timed | not timed | 63.83 ± 0.2% | | 1.00 | 1.30 | 12.18 |
| unicode/overlapping-words/english | 6156 | 20.52 ± 2.5% | not timed | not timed | 4.87 ± 0.1% | 3.17 ± 0.8% | not timed | not timed | 19.50 ± 2.5% | | 1.05 | 4.21 | 6.47 |
| unicode/overlapping-words/russian | 5710 | 9.22 ± 10.6% | not timed | not timed | 4.49 ± 0.1% | 8.13 ± 11.5% | not timed | not timed | 7.65 ± 0.3% | | 1.20 | 2.05 | 1.13 |
| unicode/word/boundary-any-english | 450561 | 142.18 ± 5.2% | not timed | not timed | 87.49 ± 0.4% | 15.69 ± 11.5% | not timed | not timed | 142.40 ± 1.1% | | 1.00 | 1.63 | 9.06 |
| unicode/word/boundary-long-english | 3466 | 627.72 ± 0.4% | not timed | not timed | 584.50 ± 0.3% | 41.94 ± 0.6% | not timed | not timed | 628.44 ± 0.7% | | 1.00 | 1.07 | 14.97 |
| unicode/word/around-holmes-english | 27 | 22449.70 ± 0.0% | not timed | not timed | 20182.85 ± 0.1% | 29.13 ± 0.3% | not timed | not timed | 22457.82 ± 0.1% | | 1.00 | 1.11 | 770.64 |
| wild/bibleref/long | 874 | 594.47 ± 0.3% | not timed | not timed | 567.48 ± 0.5% | 9.22 ± 0.2% | not timed | not timed | 594.79 ± 0.4% | | 1.00 | 1.05 | 64.48 |
| wild/bibleref/short | 30 | 35.65 ± 2.7% | not timed | not timed | 35.23 ± 0.3% | 19.48 ± 12.0% | not timed | not timed | 36.14 ± 5.0% | | 0.99 | 1.01 | 1.83 |
| wild/bibleref/line | 874 | 560.29 ± 0.3% | not timed | not timed | 252.10 ± 0.1% | 11.12 ± 0.4% | not timed | not timed | 557.54 ± 0.4% | | 1.00 | 2.22 | 50.40 |
| wild/caddy/caddy | 6 | 581.49 ± 7.5% | not timed | not timed | 293.12 ± 0.0% | 81.02 ± 8.1% | not timed | not timed | 578.02 ± 2.6% | | 1.01 | 1.98 | 7.18 |
| wild/dot-star-capture/rust-src-tools | 6 | 1560.07 ± 0.7% | not timed | not timed | 383.84 ± 0.1% | 17.79 ± 0.4% | not timed | not timed | 1556.56 ± 0.9% | | 1.00 | 4.06 | 87.69 |
| wild/ruff/noqa | 84 | 543.97 ± 0.4% | not timed | not timed | 485.98 ± 0.1% | 22.74 ± 2.1% | not timed | not timed | 544.71 ± 0.1% | | 1.00 | 1.12 | 23.92 |
| wild/ruff/unnecessary-coding-comment | 16 | 1101.80 ± 0.8% | not timed | not timed | 744.69 ± 0.2% | 170.95 ± 11.7% | not timed | not timed | 1100.92 ± 0.7% | | 1.00 | 1.48 | 6.44 |
| wild/ruff/string-quote-prefix | 2972 | 1667.76 ± 1.5% | not timed | not timed | 481.77 ± 0.2% | 431.02 ± 31.3% | not timed | not timed | 1678.25 ± 1.7% | | 0.99 | 3.46 | 3.87 |
| wild/ruff/space-around-operator | 1224378 | 285.89 ± 2.1% | not timed | not timed | 226.39 ± 0.1% | 22.83 ± 1.7% | not timed | not timed | 285.42 ± 2.1% | | 1.00 | 1.26 | 12.52 |
| wild/ruff/shebang | 282 | 1180.95 ± 0.8% | not timed | not timed | 377.86 ± 0.2% | 144.73 ± 13.1% | not timed | not timed | 1179.81 ± 0.5% | | 1.00 | 3.13 | 8.16 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15859.83 ± 0.5% | not timed | not timed | 14521.09 ± 0.2% | 8463.22 ± 1.0% | not timed | not timed | 15772.50 ± 0.2% | | 1.01 | 1.09 | 1.87 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15271.96 ± 0.1% | not timed | not timed | 14017.19 ± 0.2% | 8099.39 ± 1.2% | not timed | not timed | 15284.46 ± 0.2% | | 1.00 | 1.09 | 1.89 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15423.90 ± 0.6% | not timed | not timed | 14423.57 ± 0.4% | 8247.73 ± 1.1% | not timed | not timed | 15518.78 ± 0.4% | | 0.99 | 1.07 | 1.87 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9767.37 ± 5.7% | not timed | not timed | 14387.47 ± 2.4% | 8240.19 ± 19.7% | not timed | not timed | 9774.43 ± 10.0% | | 1.00 | 0.68 | 1.19 |
| wild/url/search | 234965 | 486.13 ± 0.5% | not timed | not timed | 77.02 ± 0.3% | 3.00 ± 1.0% | not timed | not timed | 486.72 ± 0.4% | | 1.00 | 6.31 | 161.88 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 15.0% | not timed | not timed | 0.01 ± 0.5% | 0.01 ± 26.7% | not timed | not timed | 0.03 ± 2.7% | | 0.98 | 3.17 | 3.51 |
| dictionary/compile/english-15 | 1 | 0.41 ± 14.6% | not timed | not timed | 0.08 ± 1.0% | 0.13 ± 24.9% | not timed | not timed | 0.41 ± 1.2% | | 1.00 | 5.28 | 3.14 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 5.5% | not timed | not timed | 0.02 ± 0.6% | 42.30 ± 8.1% | not timed | not timed | 0.29 ± 11.9% | | 0.98 | 13.09 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 61.48 ± 2.1% | not timed | not timed | 12.54 ± 0.2% | 69.21 ± 19.5% | not timed | not timed | 61.67 ± 12.1% | | 1.00 | 4.90 | 0.89 |
| reported/i787-keywords/compile | 1 | 40.24 ± 15.9% | not timed | not timed | 2.60 ± 0.8% | 20.35 ± 34.1% | not timed | not timed | 40.65 ± 4.5% | | 0.99 | 15.45 | 1.98 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 406.04 ± 8.0% | not timed | not timed | 146.12 ± 0.1% | 694.11 ± 24.5% | not timed | not timed | 404.52 ± 3.0% | | 1.00 | 2.78 | 0.58 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 51.26 ± 4.1% | not timed | not timed | 4.90 ± 0.9% | 54.23 ± 3.1% | not timed | not timed | 52.73 ± 4.5% | | 0.97 | 10.45 | 0.95 |
| unicode/compile/one-letter | 53 | 8.05 ± 10.6% | not timed | not timed | 5.49 ± 0.6% | 77.47 ± 71.8% | not timed | not timed | 8.17 ± 13.0% | | 0.99 | 1.47 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.30 ± 19.9% | not timed | not timed | 0.11 ± 0.5% | 77.81 ± 2.7% | not timed | not timed | 1.34 ± 18.4% | | 0.97 | 11.58 | 0.0167 |
| unicode/compile/fifty-letters-ascii | 1 | 232.34 ± 13.4% | not timed | not timed | 60.62 ± 0.1% | 238.75 ± 5.7% | not timed | not timed | 262.64 ± 14.6% | | 0.88 | 3.83 | 0.97 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 413.92 ± 7.9% | not timed | not timed | 44.61 ± 1.1% | 789.27 ± 11.0% | not timed | not timed | 410.37 ± 4.1% | | 1.01 | 9.28 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 748.81 ± 7.1% | not timed | not timed | 184.38 ± 0.1% | 781.45 ± 9.0% | not timed | not timed | 734.36 ± 3.2% | | 1.02 | 4.06 | 0.96 |
| unicode/compile/negated-class-matches-codepoint | 1 | 345.00 ± 10.6% | not timed | not timed | 47.50 ± 0.2% | 1457.39 ± 23.8% | not timed | not timed | 342.62 ± 7.8% | | 1.01 | 7.26 | 0.24 |
| wild/bibleref/compile | 3 | 7.21 ± 2.9% | not timed | not timed | 2.43 ± 0.7% | 39.87 ± 13.7% | not timed | not timed | 7.23 ± 4.4% | | 1.00 | 2.97 | 0.18 |
| wild/url/compile | 1 | 0.70 ± 18.5% | not timed | not timed | 0.16 ± 0.6% | 0.54 ± 23.0% | not timed | not timed | 0.71 ± 0.3% | | 0.99 | 4.51 | 1.29 |

