# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1021-aws |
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
| literal: a word | 217 | 36419.18 ± 1.3% | 11940.53 ± 1.0% | 37.47 ± 1.1% | 32653.02 ± 1.0% | 12787.33 ± 5.0% | 14.86 ± 0.6% | 113.08 ± 0.5% | 36253.33 ± 0.8% | 3.05 | 1.00 | 1.12 | 2.85 |
| literal: a word that is not there | 0 | 42476.37 ± 1.5% | 10564.93 ± 0.6% | 37.32 ± 1.5% | 36101.00 ± 0.4% | 40148.27 ± 1.5% | 14.44 ± 0.3% | 109.08 ± 2.7% | 42409.04 ± 0.7% | 4.02 | 1.00 | 1.18 | 1.06 |
| literal: one of four words | 661 | 13682.77 ± 0.4% | 1808.91 ± 0.6% | 20.34 ± 1.1% | 9655.04 ± 1.7% | 29.12 ± 0.7% | 4.36 ± 0.3% | 8.59 ± 1.0% | 13747.40 ± 1.0% | 7.56 | 1.00 | 1.42 | 469.83 |
| literal: a word in any case | 217 | 30875.09 ± 0.3% | 1945.52 ± 0.2% | 27.21 ± 0.7% | 10033.89 ± 0.3% | 58.46 ± 0.8% | refused | differs | 30865.53 ± 0.5% | 15.87 | 1.00 | 3.08 | 528.10 |
| literal: an href attribute | 33 | 28786.71 ± 0.6% | 648.18 ± 0.2% | 34.39 ± 0.9% | 29297.82 ± 0.3% | 2581.81 ± 1.2% | 10.72 ± 0.3% | 95.05 ± 1.8% | 28819.85 ± 0.4% | 44.41 | 1.00 | 0.98 | 11.15 |
| literal: a word, second text | 123 | 37159.58 ± 0.8% | 4941.33 ± 0.7% | 36.98 ± 1.1% | 32705.18 ± 0.4% | 8965.14 ± 1.8% | 19.57 ± 0.6% | 91.70 ± 0.2% | 37267.24 ± 0.4% | 7.52 | 1.00 | 1.14 | 4.14 |
| class: two capitalized words | 1331 | 1100.23 ± 0.6% | 640.44 ± 0.3% | 35.13 ± 0.5% | 610.98 ± 0.3% | 48.74 ± 1.1% | 12.42 ± 0.3% | 82.60 ± 0.2% | 1101.26 ± 0.4% | 1.72 | 1.00 | 1.80 | 22.57 |
| class: a word that ends in ing | 3399 | 611.33 ± 0.4% | 610.93 ± 0.2% | 23.65 ± 1.0% | 574.04 ± 0.3% | 35.39 ± 13.6% | 7.23 ± 0.1% | 22.96 ± 0.4% | 610.53 ± 0.4% | 1.00 | 1.00 | 1.06 | 17.27 |
| class: a word in capitals | 2332 | 1588.30 ± 0.6% | 647.44 ± 0.3% | 36.49 ± 0.7% | 601.61 ± 0.5% | 52.29 ± 2.7% | 15.25 ± 0.5% | 101.05 ± 0.2% | 1589.89 ± 0.6% | 2.45 | 1.00 | 2.64 | 30.38 |
| class: a number | 8288 | 3070.55 ± 1.0% | 886.96 ± 0.4% | 36.24 ± 1.3% | 2106.92 ± 1.1% | 53.45 ± 15.1% | 0.42 ± 0.4% | 74.36 ± 0.5% | 3059.93 ± 1.7% | 3.46 | 1.00 | 1.46 | 57.45 |
| class: two capitalized words, second text | 5359 | 545.27 ± 1.6% | 554.37 ± 0.5% | 31.97 ± 1.3% | 506.60 ± 0.5% | 42.27 ± 13.9% | 16.73 ± 0.9% | 75.63 ± 0.9% | 546.87 ± 0.7% | 0.98 | 1.00 | 1.08 | 12.90 |
| other: a word between two words | 6104 | 889.71 ± 0.6% | 633.03 ± 0.7% | 31.39 ± 0.8% | 871.38 ± 1.9% | 137.14 ± 12.0% | 9.69 ± 0.8% | 85.48 ± 0.7% | 889.55 ± 0.5% | 1.41 | 1.00 | 1.02 | 6.49 |
| other: a number before a unit, second text | 1481 | 9581.63 ± 0.9% | 1220.81 ± 0.6% | 35.63 ± 3.2% | 9489.50 ± 0.7% | 48.75 ± 0.8% | 17.38 ± 0.7% | 80.23 ± 0.7% | 9583.94 ± 1.0% | 7.85 | 1.00 | 1.01 | 196.55 |
| other: a heading's start tag | 110 | 20763.97 ± 0.4% | 786.32 ± 0.3% | 36.89 ± 0.8% | 2680.32 ± 1.0% | 1895.41 ± 8.5% | 13.28 ± 0.4% | 118.77 ± 0.8% | 20755.55 ± 0.6% | 26.41 | 1.00 | 7.75 | 10.95 |
| other: a whole word | 217 | 27594.30 ± 0.3% | 638.85 ± 0.5% | 35.71 ± 1.0% | 26176.00 ± 4.0% | 60.22 ± 0.4% | 12.67 ± 1.4% | 64.89 ± 0.9% | 27613.73 ± 1.2% | 43.19 | 1.00 | 1.05 | 458.25 |
| other: a line's first word, second text | 3716 | 2692.50 ± 1.5% | 628.61 ± 0.5% | 37.32 ± 2.0% | 2260.84 ± 0.7% | 81.06 ± 2.8% | refused | refused | 2692.53 ± 1.5% | 4.28 | 1.00 | 1.19 | 33.21 |
| other: fourteen octets before an x | 87 | 32909.78 ± 0.5% | 313.30 ± 0.3% | 9.61 ± 0.6% | 4146.95 ± 0.3% | 11.54 ± 0.6% | differs | 19.31 ± 0.6% | 32781.55 ± 0.5% | 105.04 | 1.00 | 7.94 | 2851.05 |
| other: a Greek word | 21815 | 626.74 ± 0.3% | 478.13 ± 0.7% | 50.29 ± 1.0% | 312.60 ± 0.4% | 63.60 ± 13.1% | differs | refused | 629.24 ± 1.1% | 1.31 | 1.00 | 2.00 | 9.85 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.05 ± 1.0% | 31.97 ± 2.9% | 1.21 ± 1.1% | 21.41 ± 0.1% | 3.22 ± 0.6% | differs | 4.80 ± 3.5% | 32.04 ± 0.5% | 1.00 | 1.00 | 1.50 | 9.96 |
| a UUID | 32895 | 29.80 ± 1.3% | 29.66 ± 2.5% | 0.93 ± 1.0% | 16.42 ± 1.0% | 3.22 ± 1.0% | 0.71 ± 1.0% | 3.81 ± 3.6% | 29.73 ± 1.1% | 1.00 | 1.00 | 1.81 | 9.24 |
| an IPv4 address | 33176 | 38.74 ± 1.0% | 38.84 ± 0.5% | 2.54 ± 0.6% | 31.25 ± 0.5% | 8.08 ± 0.8% | differs | 4.68 ± 0.6% | 38.78 ± 0.7% | 1.00 | 1.00 | 1.24 | 4.79 |
| a date and time | 32954 | 40.23 ± 0.7% | 40.03 ± 1.4% | 1.89 ± 0.5% | 23.73 ± 1.0% | 10.09 ± 1.0% | 1.32 ± 0.4% | 8.40 ± 0.9% | 40.07 ± 0.7% | 1.01 | 1.00 | 1.70 | 3.99 |
| a field path | 32606 | 33.55 ± 1.0% | 33.33 ± 1.9% | 1.34 ± 3.4% | 24.60 ± 0.5% | 3.72 ± 0.9% | differs | 3.11 ± 1.8% | 33.44 ± 1.5% | 1.01 | 1.00 | 1.36 | 9.02 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.77 ± 0.7% | 12.85 ± 6.9% | 12.81 ± 1.2% | 14.32 ± 0.6% | 6.73 ± 1.6% | 1.07 ± 4.6% | none | 12.92 ± 0.5% | 0.99 | 0.99 | 0.89 | 1.90 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 341.45 ± 4.4% | 341.50 ± 1.0% | 400.89 ± 0.5% | 115.18 ± 1.0% | 255.25 ± 12.1% | 732.77 ± 0.8% | 3625.51 ± 2.1% | 340.00 ± 1.1% | 1.00 | 1.00 | 2.96 | 1.34 |
| a UUID | 62 | 218.53 ± 0.9% | 218.94 ± 0.5% | 243.57 ± 0.5% | 60.31 ± 1.2% | 117.89 ± 1.5% | 261.22 ± 3.1% | 4503.69 ± 1.0% | 218.98 ± 0.4% | 1.00 | 1.00 | 3.62 | 1.85 |
| an IPv4 address | 29 | 561.53 ± 2.9% | 563.21 ± 4.3% | 735.01 ± 1.0% | 100.14 ± 0.3% | 154.93 ± 2.3% | 453.17 ± 1.3% | 8551.34 ± 1.1% | 561.68 ± 0.4% | 1.00 | 1.00 | 5.61 | 3.62 |
| a date and time | 56 | 422.33 ± 0.6% | 422.55 ± 0.6% | 512.42 ± 7.0% | 95.98 ± 4.0% | 167.07 ± 0.8% | 464.90 ± 0.7% | 4766.63 ± 0.7% | 422.57 ± 0.9% | 1.00 | 1.00 | 4.40 | 2.53 |
| a field path | 39 | 360.88 ± 0.9% | 361.91 ± 4.8% | 430.95 ± 5.4% | 105.32 ± 5.5% | 247.09 ± 2.2% | 745.79 ± 2.1% | 4676.71 ± 2.1% | 362.03 ± 1.0% | 1.00 | 1.00 | 3.43 | 1.46 |
| literal: a word | 7 | 864.71 ± 2.5% | 956.16 ± 0.5% | 1529.24 ± 4.4% | 722.95 ± 1.5% | 810.79 ± 1.8% | 1515.69 ± 0.9% | 33722.72 ± 5.7% | 863.60 ± 3.7% | 0.90 | 1.00 | 1.20 | 1.07 |
| literal: a word that is not there | 8 | 830.50 ± 2.6% | 922.77 ± 3.2% | 1442.07 ± 4.1% | 665.81 ± 0.6% | 769.75 ± 4.5% | 1404.85 ± 2.7% | 31431.35 ± 4.2% | 832.30 ± 0.1% | 0.90 | 1.00 | 1.25 | 1.08 |
| literal: one of four words | 26 | 333.66 ± 1.2% | 532.56 ± 0.2% | 673.13 ± 7.7% | 51.34 ± 3.0% | 303.46 ± 2.4% | 521.06 ± 0.8% | 15109.40 ± 1.4% | 333.44 ± 0.6% | 0.63 | 1.00 | 6.50 | 1.10 |
| literal: a word in any case | 11 | 592.31 ± 6.4% | 639.88 ± 1.4% | 866.77 ± 0.8% | 17.58 ± 0.6% | 843.79 ± 12.4% | refused | 25664.59 ± 1.3% | 590.81 ± 1.2% | 0.93 | 1.00 | 33.69 | 0.70 |
| literal: an href attribute | 12 | 448.34 ± 0.6% | 468.14 ± 0.4% | 588.16 ± 0.9% | 49.62 ± 4.9% | 618.70 ± 1.6% | 1208.05 ± 1.4% | 23912.77 ± 2.7% | 448.28 ± 5.3% | 0.96 | 1.00 | 9.04 | 0.72 |
| literal: a word, second text | 10 | 761.23 ± 0.6% | 858.87 ± 0.7% | 1301.66 ± 0.2% | 599.89 ± 1.3% | 680.71 ± 1.6% | 1213.84 ± 6.3% | 28057.00 ± 0.9% | 762.97 ± 2.2% | 0.89 | 1.00 | 1.27 | 1.12 |
| class: two capitalized words | 23 | 647.18 ± 6.3% | 696.72 ± 0.3% | 970.26 ± 0.7% | 134.40 ± 0.5% | 629.70 ± 15.2% | 1174.43 ± 1.8% | 7123.27 ± 1.6% | 648.98 ± 3.0% | 0.93 | 1.00 | 4.82 | 1.03 |
| class: a word that ends in ing | 9 | 798.34 ± 0.4% | 919.08 ± 0.6% | 1469.75 ± 0.8% | 173.41 ± 0.4% | 942.71 ± 17.0% | 1756.32 ± 0.6% | 19214.44 ± 6.1% | 798.94 ± 0.3% | 0.87 | 1.00 | 4.60 | 0.85 |
| class: a word in capitals | 16 | 758.88 ± 0.2% | 829.74 ± 0.2% | 1243.29 ± 0.2% | 181.88 ± 2.9% | 944.54 ± 0.9% | 1594.79 ± 4.7% | 9153.84 ± 1.8% | 759.20 ± 0.5% | 0.91 | 1.00 | 4.17 | 0.80 |
| class: a number | 6 | 938.45 ± 0.2% | 1042.86 ± 0.7% | 1797.70 ± 0.2% | 44.14 ± 0.9% | 1730.48 ± 7.4% | 3142.17 ± 6.6% | 28171.26 ± 6.2% | 938.98 ± 0.2% | 0.90 | 1.00 | 21.26 | 0.54 |
| class: two capitalized words, second text | 23 | 649.59 ± 0.3% | 698.82 ± 0.9% | 974.16 ± 0.4% | 135.99 ± 1.4% | 638.06 ± 1.0% | 1157.48 ± 0.4% | 7164.77 ± 1.0% | 650.09 ± 0.5% | 0.93 | 1.00 | 4.78 | 1.02 |
| other: a word between two words | 13 | 747.66 ± 0.8% | 788.50 ± 1.0% | 1161.02 ± 7.3% | 182.87 ± 1.0% | 622.46 ± 15.5% | 1257.67 ± 2.2% | 16266.17 ± 0.4% | 746.18 ± 0.7% | 0.95 | 1.00 | 4.09 | 1.20 |
| other: a number before a unit, second text | 15 | 606.65 ± 0.4% | 684.46 ± 0.6% | 963.31 ± 0.6% | 41.22 ± 0.8% | 789.44 ± 10.6% | 1442.20 ± 0.4% | 16113.64 ± 2.9% | 605.17 ± 1.0% | 0.89 | 1.00 | 14.72 | 0.77 |
| other: a heading's start tag | 13 | 467.49 ± 1.2% | 479.31 ± 0.6% | 611.48 ± 0.7% | 47.99 ± 0.7% | 774.83 ± 0.6% | 1376.61 ± 1.0% | 20379.35 ± 3.5% | 468.05 ± 0.8% | 0.98 | 1.00 | 9.74 | 0.60 |
| other: a whole word | 11 | 781.62 ± 0.6% | 853.10 ± 0.6% | 1293.75 ± 0.6% | 157.85 ± 0.7% | 724.13 ± 4.9% | 1258.94 ± 5.6% | 27904.15 ± 2.3% | 783.21 ± 1.0% | 0.92 | 1.00 | 4.95 | 1.08 |
| other: a line's first word, second text | 17 | 746.92 ± 1.0% | 807.18 ± 5.0% | 1210.66 ± 0.6% | 170.08 ± 0.6% | 834.01 ± 10.4% | refused | refused | 751.13 ± 0.3% | 0.93 | 0.99 | 4.39 | 0.90 |
| other: fourteen octets before an x | 16 | 114.08 ± 0.4% | 172.70 ± 3.7% | 192.52 ± 4.8% | 18.65 ± 0.5% | 549.80 ± 14.7% | 629.92 ± 1.9% | 15251.36 ± 0.8% | 114.18 ± 4.9% | 0.66 | 1.00 | 6.12 | 0.21 |
| other: a Greek word | 8 | 660.52 ± 0.5% | 890.44 ± 0.9% | 1443.95 ± 0.3% | 61.37 ± 0.6% | 1725.89 ± 5.0% | 3005.01 ± 0.6% | refused | 661.62 ± 0.5% | 0.74 | 1.00 | 10.76 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 39202.02 ± 0.6% | not timed | not timed | 28774.24 ± 0.4% | 2792.57 ± 14.7% | not timed | not timed | 39205.48 ± 0.2% | | 1.00 | 1.36 | 14.04 |
| 01-literal/sherlock-casei-en | 522 | 30720.58 ± 6.2% | not timed | not timed | 8442.29 ± 1.3% | 40.19 ± 1.4% | not timed | not timed | 30744.40 ± 1.2% | | 1.00 | 3.64 | 764.40 |
| 01-literal/sherlock-ru | 724 | 37014.22 ± 1.2% | not timed | not timed | 28830.88 ± 0.4% | 1605.07 ± 8.0% | not timed | not timed | 37236.35 ± 5.6% | | 0.99 | 1.28 | 23.06 |
| 01-literal/sherlock-casei-ru | 746 | 11027.79 ± 6.2% | not timed | not timed | 6413.91 ± 6.0% | 42.63 ± 0.5% | not timed | not timed | 11115.68 ± 0.3% | | 0.99 | 1.72 | 258.70 |
| 01-literal/sherlock-zh | 30 | 40633.44 ± 3.9% | not timed | not timed | 35160.77 ± 0.3% | 1604.13 ± 0.6% | not timed | not timed | 40884.88 ± 0.4% | | 0.99 | 1.16 | 25.33 |
| 02-literal-alternate/sherlock-en | 714 | 12537.00 ± 0.4% | not timed | not timed | 9433.62 ± 0.4% | 22.31 ± 4.0% | not timed | not timed | 12592.88 ± 0.8% | | 1.00 | 1.33 | 562.02 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2237.64 ± 0.8% | not timed | not timed | 2298.97 ± 2.0% | 13.56 ± 3.8% | not timed | not timed | 2243.95 ± 1.1% | | 1.00 | 0.97 | 165.08 |
| 02-literal-alternate/sherlock-ru | 899 | 9465.23 ± 0.7% | not timed | not timed | 5100.78 ± 0.2% | 28.92 ± 0.8% | not timed | not timed | 9480.16 ± 5.2% | | 1.00 | 1.86 | 327.28 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2341.19 ± 0.6% | not timed | not timed | 1250.46 ± 0.4% | 11.74 ± 1.9% | not timed | not timed | 2335.32 ± 0.9% | | 1.00 | 1.87 | 199.49 |
| 02-literal-alternate/sherlock-zh | 207 | 17069.55 ± 0.3% | not timed | not timed | 10751.15 ± 0.1% | 41.53 ± 0.8% | not timed | not timed | 17088.55 ± 0.7% | | 1.00 | 1.59 | 411.00 |
| 03-date/ascii | 111817 | 147.66 ± 0.5% | not timed | not timed | 110.42 ± 0.2% | 0.26 ± 2.2% | not timed | not timed | 147.90 ± 0.4% | | 1.00 | 1.34 | 571.46 |
| 04-ruff-noqa/real | 84 | 571.29 ± 0.4% | not timed | not timed | 576.05 ± 0.4% | 25.40 ± 1.9% | not timed | not timed | 570.97 ± 6.6% | | 1.00 | 0.99 | 22.49 |
| 04-ruff-noqa/tweaked | 44 | 921.15 ± 5.1% | not timed | not timed | 573.27 ± 0.5% | 375.33 ± 7.6% | not timed | not timed | 915.35 ± 6.6% | | 1.01 | 1.61 | 2.45 |
| 05-lexer-veryl/single | 124800 | 5.49 ± 5.1% | not timed | not timed | 5.88 ± 0.8% | 0.27 ± 4.3% | not timed | not timed | 5.51 ± 0.4% | | 1.00 | 0.93 | 20.63 |
| 06-cloud-flare-redos/original | 107 | 523.81 ± 0.5% | not timed | not timed | 261.24 ± 0.4% | 32.07 ± 1.9% | not timed | not timed | 525.38 ± 0.4% | | 1.00 | 2.01 | 16.33 |
| 06-cloud-flare-redos/simplified-short | 102 | 454.20 ± 3.6% | not timed | not timed | 266.55 ± 2.6% | 35.13 ± 8.2% | not timed | not timed | 454.50 ± 3.7% | | 1.00 | 1.70 | 12.93 |
| 06-cloud-flare-redos/simplified-long | 10000 | 612.17 ± 2.5% | not timed | not timed | 279.10 ± 0.3% | 37.83 ± 5.1% | not timed | not timed | 611.83 ± 0.5% | | 1.00 | 2.19 | 16.18 |
| 07-unicode-character-data/parse-line | 558784 | 248.03 ± 6.8% | not timed | not timed | 212.05 ± 0.4% | 53.48 ± 3.0% | not timed | not timed | 248.76 ± 1.8% | | 1.00 | 1.17 | 4.64 |
| 08-words/all-english | 56691 | 136.68 ± 0.7% | not timed | not timed | 93.41 ± 0.7% | 15.65 ± 6.2% | not timed | not timed | 136.72 ± 2.3% | | 1.00 | 1.46 | 8.73 |
| 08-words/long-english | 839 | 651.69 ± 0.5% | not timed | not timed | 623.31 ± 0.6% | 37.91 ± 11.3% | not timed | not timed | 652.32 ± 0.6% | | 1.00 | 1.05 | 17.19 |
| 09-aws-keys/full | 0 | 1113.60 ± 1.0% | not timed | not timed | 583.17 ± 0.4% | 58.29 ± 1.1% | not timed | not timed | 1128.72 ± 1.2% | | 0.99 | 1.91 | 19.10 |
| 09-aws-keys/quick | 0 | 1135.06 ± 6.2% | not timed | not timed | 903.94 ± 0.6% | 429.22 ± 6.8% | not timed | not timed | 1143.23 ± 6.8% | | 0.99 | 1.26 | 2.64 |
| 10-bounded-repeat/letters-en | 1833 | 598.51 ± 0.9% | not timed | not timed | 550.17 ± 0.6% | 24.04 ± 4.3% | not timed | not timed | 600.22 ± 3.3% | | 1.00 | 1.09 | 24.90 |
| 10-bounded-repeat/letters-ru | 3475 | 527.41 ± 0.7% | not timed | not timed | 493.68 ± 0.5% | 25.29 ± 10.0% | not timed | not timed | 530.52 ± 0.9% | | 0.99 | 1.07 | 20.86 |
| 10-bounded-repeat/context | 53 | 121.26 ± 8.7% | not timed | not timed | 73.62 ± 4.3% | 24.25 ± 0.1% | not timed | not timed | 119.63 ± 7.0% | | 1.01 | 1.65 | 5.00 |
| 10-bounded-repeat/capitals | 11 | 669.04 ± 8.1% | not timed | not timed | 640.78 ± 0.4% | 44.42 ± 2.3% | not timed | not timed | 668.23 ± 8.4% | | 1.00 | 1.04 | 15.06 |
| 11-unstructured-to-json/extract | 600 | 86.63 ± 1.0% | not timed | not timed | 80.91 ± 0.5% | 62.12 ± 0.5% | not timed | not timed | 86.66 ± 0.6% | | 1.00 | 1.07 | 1.39 |
| 12-dictionary/single | 1 | 566.21 ± 1.4% | not timed | not timed | 546.88 ± 0.9% | 0.52 ± 0.5% | not timed | not timed | 567.33 ± 1.4% | | 1.00 | 1.04 | 1079.90 |
| 14-quadratic/1x | 100 | 31.10 ± 0.5% | not timed | not timed | 13.48 ± 0.6% | 1.24 ± 6.9% | not timed | not timed | 31.06 ± 0.7% | | 1.00 | 2.31 | 25.13 |
| 14-quadratic/2x | 200 | 28.21 ± 1.3% | not timed | not timed | 6.59 ± 0.9% | 0.69 ± 1.0% | not timed | not timed | 28.24 ± 0.8% | | 1.00 | 4.28 | 41.08 |
| 14-quadratic/10x | 1000 | 14.42 ± 0.4% | not timed | not timed | 1.29 ± 0.3% | 0.15 ± 1.2% | not timed | not timed | 14.46 ± 0.2% | | 1.00 | 11.16 | 95.06 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 1.1% | not timed | not timed | 0.45 ± 4.3% | 0.66 ± 3.9% | not timed | not timed | 1.38 ± 1.3% | | 1.00 | 3.07 | 2.10 |
| 04-ruff-noqa/compile-real | 1 | 161.67 ± 2.8% | not timed | not timed | 15.61 ± 1.0% | 175.28 ± 1.2% | not timed | not timed | 162.04 ± 7.8% | | 1.00 | 10.36 | 0.92 |
| 05-lexer-veryl/compile-single | 1 | 17.93 ± 6.8% | not timed | not timed | 3.03 ± 0.5% | 7.71 ± 2.2% | not timed | not timed | 18.11 ± 0.7% | | 0.99 | 5.91 | 2.33 |
| 07-unicode-character-data/compile | 1 | 159.40 ± 0.9% | not timed | not timed | 32.09 ± 0.4% | 43.67 ± 11.2% | not timed | not timed | 160.21 ± 0.9% | | 0.99 | 4.97 | 3.65 |
| 09-aws-keys/compile-full | 1 | 59.89 ± 0.7% | not timed | not timed | 8.91 ± 5.0% | 27.85 ± 1.4% | not timed | not timed | 59.64 ± 9.3% | | 1.00 | 6.72 | 2.15 |
| 09-aws-keys/compile-quick | 1 | 237.59 ± 1.1% | not timed | not timed | 59.19 ± 0.4% | 160.58 ± 4.2% | not timed | not timed | 237.37 ± 0.9% | | 1.00 | 4.01 | 1.48 |
| 10-bounded-repeat/compile-context | 1 | 66.91 ± 0.8% | not timed | not timed | 14.47 ± 0.1% | 20.70 ± 3.5% | not timed | not timed | 66.83 ± 1.3% | | 1.00 | 4.62 | 3.23 |
| 10-bounded-repeat/compile-capitals | 1 | 89.91 ± 0.7% | not timed | not timed | 10.85 ± 0.4% | 29.09 ± 2.0% | not timed | not timed | 89.04 ± 0.6% | | 1.01 | 8.29 | 3.09 |
| 11-unstructured-to-json/compile | 1 | 245.30 ± 3.1% | not timed | not timed | 49.74 ± 3.3% | 83.48 ± 3.5% | not timed | not timed | 245.93 ± 1.2% | | 1.00 | 4.93 | 2.94 |
| 12-dictionary/compile-single | 1 | 0.37 ± 6.2% | not timed | not timed | 0.08 ± 0.8% | 0.11 ± 17.2% | not timed | not timed | 0.37 ± 1.1% | | 1.00 | 4.57 | 3.32 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.26 ± 4.8% | not timed | not timed | 7.79 ± 1.9% | 0.79 ± 26.6% | not timed | not timed | 7.29 ± 1.4% | | 1.00 | 0.93 | 9.13 |
| dictionary/search/english-10 | 690 | 425.84 ± 7.6% | not timed | not timed | 130.42 ± 1.7% | 0.01 ± 0.6% | not timed | not timed | 424.19 ± 6.8% | | 1.00 | 3.27 | 66123.55 |
| dictionary/search/english-15 | 15 | 572.07 ± 1.4% | not timed | not timed | 547.71 ± 0.2% | 0.50 ± 5.7% | not timed | not timed | 571.93 ± 1.5% | | 1.00 | 1.04 | 1147.88 |
| folly/awyer-inn-busted | 1 | 23509.98 ± 0.2% | not timed | not timed | 135.29 ± 0.7% | 55.63 ± 0.4% | not timed | not timed | 23538.37 ± 0.1% | | 1.00 | 173.77 | 422.60 |
| folly/literal-never-match-rare | 0 | 29633.33 ± 0.4% | not timed | not timed | 29013.65 ± 0.9% | 29139.05 ± 0.3% | not timed | not timed | 29652.30 ± 0.3% | | 1.00 | 1.02 | 1.02 |
| folly/literal-never-match-frequent | 0 | 19208.53 ± 1.2% | not timed | not timed | 28791.67 ± 4.9% | 2579.66 ± 0.8% | not timed | not timed | 19155.97 ± 3.7% | | 1.00 | 0.67 | 7.45 |
| folly/literal-never-match-tricksy | 1 | 24565.72 ± 0.1% | not timed | not timed | 5668.59 ± 3.0% | 1626.86 ± 4.3% | not timed | not timed | 24566.01 ± 0.3% | | 1.00 | 4.33 | 15.10 |
| grep/every-line | 239963 | 1481.81 ± 4.0% | not timed | not timed | 940.56 ± 0.9% | 397.52 ± 22.1% | not timed | not timed | 1489.47 ± 2.6% | | 0.99 | 1.58 | 3.73 |
| grep/long-words-ascii | 5073 | 629.52 ± 0.4% | not timed | not timed | 517.20 ± 3.8% | 53.22 ± 7.2% | not timed | not timed | 630.11 ± 0.3% | | 1.00 | 1.22 | 11.83 |
| imported/leipzig/twain | 811 | 28902.61 ± 2.1% | not timed | not timed | 28037.26 ± 0.4% | 12494.12 ± 10.3% | not timed | not timed | 29033.59 ± 1.2% | | 1.00 | 1.03 | 2.31 |
| imported/leipzig/twain-insensitive | 965 | 13954.00 ± 2.9% | not timed | not timed | 7213.77 ± 0.8% | 53.41 ± 0.3% | not timed | not timed | 14233.38 ± 2.3% | | 0.98 | 1.93 | 261.25 |
| imported/leipzig/shing | 1540 | 21254.86 ± 2.0% | not timed | not timed | 17983.93 ± 0.3% | 41.48 ± 0.5% | not timed | not timed | 21296.70 ± 2.1% | | 1.00 | 1.18 | 512.37 |
| imported/leipzig/huck-saw | 262 | 18399.66 ± 6.3% | not timed | not timed | 15798.05 ± 0.4% | 41.08 ± 0.6% | not timed | not timed | 19051.68 ± 4.0% | | 0.97 | 1.16 | 447.88 |
| imported/leipzig/word-ending-nn | 262 | 635.07 ± 0.8% | not timed | not timed | 633.44 ± 1.6% | 29.38 ± 1.0% | not timed | not timed | 635.72 ± 0.7% | | 1.00 | 1.00 | 21.61 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10275.51 ± 1.6% | not timed | not timed | 4186.98 ± 0.5% | 12.34 ± 0.6% | not timed | not timed | 10313.07 ± 0.8% | | 1.00 | 2.45 | 832.79 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16397.97 ± 2.9% | not timed | not timed | 14614.62 ± 0.3% | 22.70 ± 0.5% | not timed | not timed | 16807.39 ± 3.6% | | 0.98 | 1.12 | 722.27 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5692.98 ± 2.3% | not timed | not timed | 960.47 ± 7.7% | 13.58 ± 2.2% | not timed | not timed | 5796.64 ± 1.7% | | 0.98 | 5.93 | 419.28 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14609.34 ± 3.3% | not timed | not timed | 636.82 ± 0.4% | 14.41 ± 3.0% | not timed | not timed | 14634.91 ± 4.2% | | 1.00 | 22.94 | 1013.76 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 14052.69 ± 2.8% | not timed | not timed | 638.08 ± 0.7% | 12.35 ± 1.1% | not timed | not timed | 14178.28 ± 2.9% | | 0.99 | 22.02 | 1138.00 |
| imported/leipzig/tom-river | 2 | 11071.54 ± 2.5% | not timed | not timed | 12004.08 ± 0.3% | 40.82 ± 1.4% | not timed | not timed | 11298.51 ± 6.7% | | 0.98 | 0.92 | 271.25 |
| imported/leipzig/ing | 78424 | 624.01 ± 0.4% | not timed | not timed | 588.25 ± 1.3% | 32.96 ± 4.4% | not timed | not timed | 622.93 ± 0.7% | | 1.00 | 1.06 | 18.93 |
| imported/leipzig/ing-whitespace | 55248 | 1856.02 ± 1.5% | not timed | not timed | 2316.35 ± 6.3% | 24.29 ± 3.1% | not timed | not timed | 1874.85 ± 1.4% | | 0.99 | 0.80 | 76.41 |
| imported/leipzig/awyer-inn | 209 | 9095.38 ± 3.1% | not timed | not timed | 7256.04 ± 0.8% | 27.57 ± 0.9% | not timed | not timed | 9282.63 ± 2.3% | | 0.98 | 1.25 | 329.96 |
| imported/leipzig/quotes-bounded | 8886 | 2179.29 ± 4.0% | not timed | not timed | 3421.65 ± 0.6% | 44.12 ± 0.4% | not timed | not timed | 2247.32 ± 4.8% | | 0.97 | 0.64 | 49.40 |
| imported/leipzig/non-ascii-alternate | 2 | 24408.97 ± 1.9% | not timed | not timed | 16371.90 ± 0.6% | 62.99 ± 2.0% | not timed | not timed | 24666.16 ± 2.1% | | 0.99 | 1.49 | 387.52 |
| imported/leipzig/math-symbols | 69 | 2219.90 ± 12.9% | not timed | not timed | 639.19 ± 1.5% | 44.48 ± 1.2% | not timed | not timed | 2328.86 ± 15.8% | | 0.95 | 3.47 | 49.91 |
| imported/leipzig/bounded-strings-ending-z | 0 | 639.97 ± 0.7% | not timed | not timed | 635.32 ± 0.3% | 30.29 ± 1.0% | not timed | not timed | 640.62 ± 0.8% | | 1.00 | 1.01 | 21.13 |
| imported/lh3lh3-reb/uri | 17549 | 1061.08 ± 0.9% | not timed | not timed | 1052.25 ± 0.8% | 34.11 ± 1.9% | not timed | not timed | 1067.28 ± 1.3% | | 0.99 | 1.01 | 31.11 |
| imported/lh3lh3-reb/email | 15057 | 1329.60 ± 2.4% | not timed | not timed | 1068.65 ± 3.0% | 37.53 ± 1.1% | not timed | not timed | 1312.73 ± 2.4% | | 1.01 | 1.24 | 35.43 |
| imported/lh3lh3-reb/date | 668 | 1081.39 ± 2.0% | not timed | not timed | 963.65 ± 1.2% | 60.35 ± 4.1% | not timed | not timed | 1076.11 ± 2.1% | | 1.00 | 1.12 | 17.92 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 819.35 ± 2.4% | not timed | not timed | 475.54 ± 0.8% | 18.91 ± 1.6% | not timed | not timed | 819.62 ± 4.5% | | 1.00 | 1.72 | 43.33 |
| imported/mariomka/email | 92 | 22406.79 ± 2.6% | not timed | not timed | 26431.13 ± 0.4% | 38.77 ± 2.6% | not timed | not timed | 22536.98 ± 0.9% | | 0.99 | 0.85 | 577.94 |
| imported/mariomka/uri | 5301 | 6367.08 ± 1.3% | not timed | not timed | 7263.72 ± 1.1% | 38.96 ± 0.6% | not timed | not timed | 6391.61 ± 0.9% | | 1.00 | 0.88 | 163.43 |
| imported/mariomka/ip | 5 | 2463.61 ± 4.9% | not timed | not timed | 2441.89 ± 0.4% | 26.21 ± 0.7% | not timed | not timed | 2473.28 ± 2.5% | | 1.00 | 1.01 | 94.01 |
| imported/rsc/no-exponential | 0 | 963.13 ± 5.4% | not timed | not timed | 643.15 ± 10.0% | 30.92 ± 13.1% | not timed | not timed | 965.24 ± 1.8% | | 1.00 | 1.50 | 31.15 |
| imported/rsc/literal | 1 | 2968.08 ± 1.3% | not timed | not timed | 2752.96 ± 0.2% | 254.54 ± 19.7% | not timed | not timed | 2986.20 ± 10.0% | | 0.99 | 1.08 | 11.66 |
| imported/rsc/not-literal | 2 | 1225.50 ± 1.4% | not timed | not timed | 1434.95 ± 0.5% | 63.91 ± 11.0% | not timed | not timed | 1228.48 ± 0.6% | | 1.00 | 0.85 | 19.18 |
| imported/rsc/match-class | 1 | 2418.02 ± 8.9% | not timed | not timed | 2754.96 ± 0.6% | 74.98 ± 10.1% | not timed | not timed | 2429.46 ± 2.3% | | 1.00 | 0.88 | 32.25 |
| imported/rsc/match-class-in-range | 1 | 2417.23 ± 2.9% | not timed | not timed | 4350.83 ± 0.8% | 77.67 ± 8.9% | not timed | not timed | 2423.42 ± 1.6% | | 1.00 | 0.56 | 31.12 |
| imported/rsc/match-class-unicode | 1 | 634.29 ± 0.2% | not timed | not timed | 591.52 ± 0.3% | 82.83 ± 0.7% | not timed | not timed | 633.88 ± 0.6% | | 1.00 | 1.07 | 7.66 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1631.14 ± 1.2% | not timed | not timed | 1491.00 ± 0.8% | 416.75 ± 1.0% | not timed | not timed | 1624.36 ± 1.8% | | 1.00 | 1.09 | 3.91 |
| imported/rsc/anchored-literal-long-non-match | 0 | 24484.39 ± 1.6% | not timed | not timed | 22451.71 ± 2.0% | 6251.30 ± 2.1% | not timed | not timed | 24442.80 ± 1.3% | | 1.00 | 1.09 | 3.92 |
| imported/rsc/anchored-literal-short-match | 4 | 871.28 ± 7.7% | not timed | not timed | 1006.03 ± 18.8% | 110.20 ± 7.4% | not timed | not timed | 881.75 ± 1.8% | | 0.99 | 0.87 | 7.91 |
| imported/rsc/anchored-literal-long-match | 4 | 13277.26 ± 3.2% | not timed | not timed | 15069.68 ± 18.4% | 1667.57 ± 7.8% | not timed | not timed | 13202.53 ± 3.8% | | 1.01 | 0.88 | 7.96 |
| imported/rsc/one-pass-short | 17 | 663.13 ± 9.7% | not timed | not timed | 480.94 ± 0.9% | 41.98 ± 12.5% | not timed | not timed | 683.28 ± 12.0% | | 0.97 | 1.38 | 15.80 |
| imported/rsc/one-pass-short-not | 17 | 462.26 ± 1.8% | not timed | not timed | 298.04 ± 2.5% | 36.03 ± 16.4% | not timed | not timed | 463.69 ± 11.9% | | 1.00 | 1.55 | 12.83 |
| imported/rsc/one-pass-long-prefix | 26 | 664.07 ± 4.4% | not timed | not timed | 549.07 ± 0.4% | 129.27 ± 10.4% | not timed | not timed | 661.72 ± 10.8% | | 1.00 | 1.21 | 5.14 |
| imported/rsc/one-pass-long-prefix-not | 26 | 667.21 ± 1.6% | not timed | not timed | 547.61 ± 0.7% | 95.43 ± 10.2% | not timed | not timed | 669.85 ± 1.6% | | 1.00 | 1.22 | 6.99 |
| imported/rsc/long-needle1 | 31 | 41759.97 ± 1.5% | not timed | not timed | 37168.45 ± 0.9% | 4.73 ± 1.7% | not timed | not timed | 41877.33 ± 1.4% | | 1.00 | 1.12 | 8826.19 |
| imported/rsc/long-needle2 | 31 | 41722.79 ± 0.8% | not timed | not timed | 257.09 ± 0.8% | 4.69 ± 1.7% | not timed | not timed | 41582.81 ± 0.4% | | 1.00 | 162.29 | 8889.78 |
| imported/rsc/easy0-32 | 26 | 2322.71 ± 5.0% | not timed | not timed | 2637.41 ± 0.7% | 201.58 ± 38.2% | not timed | not timed | 2336.75 ± 11.2% | | 0.99 | 0.88 | 11.52 |
| imported/rsc/easy0-1k | 26 | 23758.82 ± 3.0% | not timed | not timed | 18840.84 ± 11.2% | 3051.16 ± 12.2% | not timed | not timed | 23844.22 ± 3.7% | | 1.00 | 1.26 | 7.79 |
| imported/rsc/easy0-32k | 26 | 54130.01 ± 7.8% | not timed | not timed | 39335.90 ± 0.5% | 27655.14 ± 19.9% | not timed | not timed | 54200.64 ± 0.7% | | 1.00 | 1.38 | 1.96 |
| imported/rsc/easy0-1mb | 26 | 49208.77 ± 0.9% | not timed | not timed | 36183.55 ± 0.5% | 57729.33 ± 0.4% | not timed | not timed | 49294.90 ± 6.2% | | 1.00 | 1.36 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1327.84 ± 11.9% | not timed | not timed | 1369.38 ± 1.4% | 190.36 ± 16.2% | not timed | not timed | 1325.72 ± 6.5% | | 1.00 | 0.97 | 6.98 |
| imported/rsc/easy1-1k | 19 | 27012.48 ± 5.1% | not timed | not timed | 27996.45 ± 0.2% | 3205.51 ± 8.9% | not timed | not timed | 27112.76 ± 1.6% | | 1.00 | 0.96 | 8.43 |
| imported/rsc/easy1-32k | 19 | 851807.74 ± 1.9% | not timed | not timed | 880922.62 ± 0.2% | 29936.19 ± 14.0% | not timed | not timed | 851770.66 ± 0.4% | | 1.00 | 0.97 | 28.45 |
| imported/rsc/easy1-1mb | 19 | 27288018.11 ± 5.4% | not timed | not timed | 28052597.49 ± 7.7% | 59936.68 ± 6.0% | not timed | not timed | 27300678.37 ± 0.4% | | 1.00 | 0.97 | 455.28 |
| imported/rsc/medium-32 | 27 | 1213.10 ± 3.4% | not timed | not timed | 1250.52 ± 0.4% | 93.61 ± 9.0% | not timed | not timed | 1217.04 ± 1.6% | | 1.00 | 0.97 | 12.96 |
| imported/rsc/medium-1k | 27 | 21799.02 ± 0.7% | not timed | not timed | 22303.59 ± 0.3% | 96.90 ± 1.0% | not timed | not timed | 21819.50 ± 1.5% | | 1.00 | 0.98 | 224.96 |
| imported/rsc/medium-32k | 27 | 681446.04 ± 1.4% | not timed | not timed | 692303.71 ± 0.7% | 64.46 ± 1.2% | not timed | not timed | 677133.02 ± 16.5% | | 1.01 | 0.98 | 10570.92 |
| imported/rsc/medium-1mb | 27 | 21731346.39 ± 1.8% | not timed | not timed | 22285402.21 ± 5.4% | 65.80 ± 5.8% | not timed | not timed | 21770968.54 ± 0.9% | | 1.00 | 0.98 | 330260.89 |
| imported/rsc/hard-32 | 58 | 567.13 ± 2.9% | not timed | not timed | 477.55 ± 0.6% | 64.46 ± 10.7% | not timed | not timed | 569.30 ± 0.6% | | 1.00 | 1.19 | 8.80 |
| imported/rsc/hard-1k | 27 | 20250.86 ± 2.7% | not timed | not timed | 19522.61 ± 0.3% | 53.24 ± 0.7% | not timed | not timed | 20094.45 ± 2.0% | | 1.01 | 1.04 | 380.40 |
| imported/rsc/hard-32k | 27 | 625650.66 ± 3.7% | not timed | not timed | 610407.59 ± 1.1% | 38.69 ± 0.6% | not timed | not timed | 630076.62 ± 2.9% | | 0.99 | 1.02 | 16172.05 |
| imported/rsc/hard-1mb | 51 | 10266099.35 ± 3.6% | not timed | not timed | 8645439.72 ± 0.3% | 38.88 ± 0.6% | not timed | not timed | 10327450.21 ± 4.5% | | 0.99 | 1.19 | 264029.42 |
| imported/rsc/reallyhard0-32 | 58 | 333.88 ± 2.0% | not timed | not timed | 290.86 ± 0.5% | 65.43 ± 18.0% | not timed | not timed | 334.25 ± 0.5% | | 1.00 | 1.15 | 5.10 |
| imported/rsc/reallyhard0-1k | 27 | 631.14 ± 0.4% | not timed | not timed | 625.02 ± 1.8% | 53.39 ± 0.3% | not timed | not timed | 630.94 ± 0.4% | | 1.00 | 1.01 | 11.82 |
| imported/rsc/reallyhard0-32k | 27 | 639.34 ± 0.5% | not timed | not timed | 641.27 ± 0.2% | 38.72 ± 1.0% | not timed | not timed | 639.98 ± 0.6% | | 1.00 | 1.00 | 16.51 |
| imported/rsc/reallyhard0-1mb | 51 | 640.77 ± 0.5% | not timed | not timed | 641.14 ± 0.2% | 39.00 ± 8.0% | not timed | not timed | 640.70 ± 0.1% | | 1.00 | 1.00 | 16.43 |
| imported/rsc/reallyreallyhard0-32 | 47 | 390.11 ± 1.9% | not timed | not timed | 263.99 ± 0.2% | 76.47 ± 8.8% | not timed | not timed | 392.46 ± 1.6% | | 0.99 | 1.48 | 5.10 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9379.01 ± 0.6% | not timed | not timed | 9618.16 ± 0.5% | 41.30 ± 8.5% | not timed | not timed | 9399.34 ± 2.9% | | 1.00 | 0.98 | 227.09 |
| imported/rsc/reallyreallyhard0-32k | 16 | 49323.35 ± 0.5% | not timed | not timed | 37137.11 ± 0.3% | 30.64 ± 0.4% | not timed | not timed | 49364.01 ± 0.4% | | 1.00 | 1.33 | 1609.68 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 42274.10 ± 0.5% | not timed | not timed | 36101.47 ± 0.2% | 30.66 ± 0.3% | not timed | not timed | 42247.28 ± 0.8% | | 1.00 | 1.17 | 1378.71 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 375.17 ± 6.3% | not timed | not timed | 247.64 ± 0.3% | 76.09 ± 6.1% | not timed | not timed | 380.34 ± 1.5% | | 0.99 | 1.52 | 4.93 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7396.53 ± 0.3% | not timed | not timed | 9004.56 ± 1.4% | 41.29 ± 0.4% | not timed | not timed | 7420.34 ± 1.0% | | 1.00 | 0.82 | 179.14 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 47281.81 ± 0.3% | not timed | not timed | 36864.99 ± 2.6% | 30.54 ± 7.9% | not timed | not timed | 47288.29 ± 5.0% | | 1.00 | 1.28 | 1548.02 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 41900.75 ± 0.2% | not timed | not timed | 35825.83 ± 0.8% | 30.66 ± 0.3% | not timed | not timed | 41822.57 ± 0.7% | | 1.00 | 1.17 | 1366.49 |
| imported/sherlock/name-sherlock | 776 | 36178.77 ± 8.6% | not timed | not timed | 33284.86 ± 0.3% | 12084.59 ± 19.8% | not timed | not timed | 36194.32 ± 2.6% | | 1.00 | 1.09 | 2.99 |
| imported/sherlock/name-holmes | 2766 | 24087.55 ± 2.5% | not timed | not timed | 25166.25 ± 0.4% | 4029.45 ± 3.2% | not timed | not timed | 24575.63 ± 2.5% | | 0.98 | 0.96 | 5.98 |
| imported/sherlock/name-sherlock-holmes | 1365 | 36162.19 ± 1.7% | not timed | not timed | 32582.02 ± 0.4% | 10647.36 ± 19.6% | not timed | not timed | 36266.40 ± 1.6% | | 1.00 | 1.11 | 3.40 |
| imported/sherlock/name-sherlock-casei | 816 | 31671.17 ± 0.2% | not timed | not timed | 10156.44 ± 1.7% | 39.84 ± 3.6% | not timed | not timed | 31645.57 ± 1.0% | | 1.00 | 3.12 | 794.91 |
| imported/sherlock/name-holmes-casei | 2802 | 19679.02 ± 7.0% | not timed | not timed | 7053.72 ± 0.5% | 54.38 ± 0.5% | not timed | not timed | 19663.07 ± 2.5% | | 1.00 | 2.79 | 361.89 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 28473.31 ± 4.0% | not timed | not timed | 9912.75 ± 1.7% | 40.12 ± 0.3% | not timed | not timed | 28531.46 ± 0.6% | | 1.00 | 2.87 | 709.78 |
| imported/sherlock/name-whitespace | 1461 | 24586.49 ± 10.4% | not timed | not timed | 26250.55 ± 0.3% | 8619.22 ± 52.4% | not timed | not timed | 24564.79 ± 2.9% | | 1.00 | 0.94 | 2.85 |
| imported/sherlock/name-alt1 | 1142 | 23163.57 ± 0.5% | not timed | not timed | 35013.48 ± 1.8% | 5214.18 ± 27.6% | not timed | not timed | 23153.88 ± 2.4% | | 1.00 | 0.66 | 4.44 |
| imported/sherlock/name-alt2 | 3542 | 15092.85 ± 1.1% | not timed | not timed | 8795.84 ± 0.5% | 41.55 ± 0.4% | not timed | not timed | 15106.86 ± 1.6% | | 1.00 | 1.72 | 363.24 |
| imported/sherlock/name-alt3 | 4507 | 10616.06 ± 2.1% | not timed | not timed | 7875.76 ± 0.6% | 13.20 ± 0.5% | not timed | not timed | 10644.40 ± 8.9% | | 1.00 | 1.35 | 804.53 |
| imported/sherlock/name-alt3-casei | 4593 | 1754.10 ± 1.2% | not timed | not timed | 1370.62 ± 9.6% | 8.27 ± 7.6% | not timed | not timed | 1756.34 ± 1.1% | | 1.00 | 1.28 | 212.00 |
| imported/sherlock/name-alt4 | 3686 | 10123.36 ± 1.3% | not timed | not timed | 8219.57 ± 0.2% | 41.53 ± 0.7% | not timed | not timed | 10096.55 ± 0.8% | | 1.00 | 1.23 | 243.78 |
| imported/sherlock/name-alt4-casei | 4254 | 4000.00 ± 4.6% | not timed | not timed | 4111.77 ± 10.7% | 23.55 ± 0.6% | not timed | not timed | 3981.29 ± 3.7% | | 1.00 | 0.97 | 169.84 |
| imported/sherlock/name-alt5 | 4028 | 12560.62 ± 0.6% | not timed | not timed | 8366.71 ± 0.5% | 28.63 ± 2.0% | not timed | not timed | 12578.47 ± 0.9% | | 1.00 | 1.50 | 438.68 |
| imported/sherlock/name-alt5-casei | 4104 | 5803.84 ± 13.9% | not timed | not timed | 3018.56 ± 0.4% | 17.47 ± 0.4% | not timed | not timed | 5769.74 ± 9.1% | | 1.01 | 1.92 | 332.31 |
| imported/sherlock/no-match-uncommon | 0 | 42304.16 ± 0.9% | not timed | not timed | 36852.50 ± 0.7% | 53863.40 ± 0.4% | not timed | not timed | 42253.39 ± 0.6% | | 1.00 | 1.15 | 0.79 |
| imported/sherlock/no-match-common | 0 | 41961.71 ± 0.6% | not timed | not timed | 36915.17 ± 0.6% | 1983.76 ± 0.7% | not timed | not timed | 41926.30 ± 0.9% | | 1.00 | 1.14 | 21.15 |
| imported/sherlock/no-match-really-common | 0 | 31199.18 ± 2.4% | not timed | not timed | 31754.50 ± 0.9% | 1987.43 ± 0.4% | not timed | not timed | 31121.26 ± 1.4% | | 1.00 | 0.98 | 15.70 |
| imported/sherlock/the-lower | 21654 | 2678.32 ± 3.1% | not timed | not timed | 2434.54 ± 0.5% | 278.56 ± 17.7% | not timed | not timed | 2687.32 ± 3.3% | | 1.00 | 1.10 | 9.61 |
| imported/sherlock/the-upper | 2223 | 18719.17 ± 2.1% | not timed | not timed | 20954.32 ± 0.3% | 3048.70 ± 14.4% | not timed | not timed | 18921.90 ± 2.6% | | 0.99 | 0.89 | 6.14 |
| imported/sherlock/the-casei | 23961 | 2486.94 ± 0.8% | not timed | not timed | 1458.69 ± 0.8% | 47.61 ± 46.0% | not timed | not timed | 2480.94 ± 2.1% | | 1.00 | 1.70 | 52.24 |
| imported/sherlock/everything-greedy | 581881 | 327.50 ± 0.6% | not timed | not timed | 199.31 ± 0.7% | 33.88 ± 38.4% | not timed | not timed | 328.80 ± 8.9% | | 1.00 | 1.64 | 9.67 |
| imported/sherlock/everything-greedy-nl | 594933 | 535.02 ± 0.6% | not timed | not timed | 253.93 ± 1.4% | 38.88 ± 2.5% | not timed | not timed | 533.89 ± 1.1% | | 1.00 | 2.11 | 13.76 |
| imported/sherlock/letters | 447175 | 71.11 ± 9.6% | not timed | not timed | 41.62 ± 1.0% | 5.54 ± 34.9% | not timed | not timed | 71.58 ± 0.7% | | 0.99 | 1.71 | 12.84 |
| imported/sherlock/letters-upper | 14180 | 474.12 ± 1.4% | not timed | not timed | 401.40 ± 0.6% | 33.93 ± 19.5% | not timed | not timed | 474.56 ± 0.5% | | 1.00 | 1.18 | 13.97 |
| imported/sherlock/letters-lower | 432995 | 72.39 ± 8.2% | not timed | not timed | 42.50 ± 4.3% | 6.27 ± 1.0% | not timed | not timed | 72.72 ± 1.4% | | 1.00 | 1.70 | 11.54 |
| imported/sherlock/words | 447639 | 130.15 ± 8.0% | not timed | not timed | 92.49 ± 3.7% | 15.00 ± 15.0% | not timed | not timed | 130.72 ± 5.4% | | 1.00 | 1.41 | 8.68 |
| imported/sherlock/before-holmes | 4073 | 13169.17 ± 1.0% | not timed | not timed | 14728.89 ± 1.2% | 28.04 ± 3.6% | not timed | not timed | 13200.92 ± 3.7% | | 1.00 | 0.89 | 469.59 |
| imported/sherlock/before-after-holmes | 2593 | 12845.67 ± 10.7% | not timed | not timed | 15999.88 ± 0.9% | 28.04 ± 0.5% | not timed | not timed | 12838.08 ± 1.1% | | 1.00 | 0.80 | 458.11 |
| imported/sherlock/holmes-cochar-watson | 150 | 8402.09 ± 0.9% | not timed | not timed | 7082.06 ± 4.2% | 41.41 ± 1.2% | not timed | not timed | 8405.39 ± 0.2% | | 1.00 | 1.19 | 202.89 |
| imported/sherlock/holmes-coword-watson | 14309 | 1318.65 ± 0.6% | not timed | not timed | 1289.38 ± 2.1% | 8.33 ± 2.0% | not timed | not timed | 1314.61 ± 0.7% | | 1.00 | 1.02 | 158.29 |
| imported/sherlock/quotes | 14437 | 1468.78 ± 0.4% | not timed | not timed | 2048.74 ± 0.8% | 40.47 ± 4.1% | not timed | not timed | 1469.43 ± 1.0% | | 1.00 | 0.72 | 36.29 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 29240.61 ± 0.8% | not timed | not timed | 28094.17 ± 1.1% | 47.92 ± 0.5% | not timed | not timed | 29065.59 ± 1.1% | | 1.01 | 1.04 | 610.20 |
| imported/sherlock/word-ending-n | 35297 | 493.22 ± 0.9% | not timed | not timed | 431.20 ± 1.2% | 28.09 ± 8.2% | not timed | not timed | 494.25 ± 1.9% | | 1.00 | 1.14 | 17.56 |
| imported/sherlock/repeated-class-negation | 2130 | 15589.98 ± 2.0% | not timed | not timed | 15271.36 ± 1.0% | 12.52 ± 0.8% | not timed | not timed | 15611.88 ± 1.9% | | 1.00 | 1.02 | 1244.75 |
| imported/sherlock/ing-suffix | 20547 | 587.51 ± 0.9% | not timed | not timed | 538.97 ± 0.7% | 33.43 ± 25.9% | not timed | not timed | 587.07 ± 1.5% | | 1.00 | 1.09 | 17.58 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1682.70 ± 1.1% | not timed | not timed | 2712.02 ± 0.8% | 24.26 ± 0.4% | not timed | not timed | 1682.80 ± 1.1% | | 1.00 | 0.62 | 69.36 |
| opt/accelerate/whole-line | 239963 | 557.59 ± 0.7% | not timed | not timed | 438.67 ± 2.2% | 110.74 ± 17.3% | not timed | not timed | 555.76 ± 3.8% | | 1.00 | 1.27 | 5.03 |
| opt/accelerate/non-dna | 16745 | 528.88 ± 6.2% | not timed | not timed | 503.67 ± 0.5% | 37.79 ± 22.9% | not timed | not timed | 532.66 ± 3.0% | | 0.99 | 1.05 | 14.00 |
| opt/backtrack/words-english | 40536 | 141.17 ± 1.0% | not timed | not timed | 124.38 ± 1.1% | 23.76 ± 8.2% | not timed | not timed | 141.86 ± 2.9% | | 1.00 | 1.13 | 5.94 |
| opt/fixed-length/too-small-ascii | 0 | 1416.26 ± 2.1% | not timed | not timed | 1018.13 ± 3.1% | 140.27 ± 2.3% | not timed | not timed | 1418.24 ± 3.7% | | 1.00 | 1.39 | 10.10 |
| opt/fixed-length/too-big-ascii | 0 | 12841.54 ± 2.6% | not timed | not timed | 8115.16 ± 2.6% | 171.44 ± 0.7% | not timed | not timed | 13001.52 ± 1.6% | | 0.99 | 1.58 | 74.90 |
| opt/fixed-length/go33484-1 | 0 | 2509615.16 ± 5.6% | not timed | not timed | 1564699.11 ± 7.6% | 105691.39 ± 8.0% | not timed | not timed | 2499669.09 ± 11.7% | | 1.00 | 1.60 | 23.74 |
| opt/fixed-length/go33484-2 | 0 | 2466907.61 ± 3.1% | not timed | not timed | 1550039.73 ± 6.2% | 46953.15 ± 12.7% | not timed | not timed | 2449737.68 ± 2.9% | | 1.01 | 1.59 | 52.54 |
| opt/fixed-length/go33484-3 | 0 | 245838.66 ± 2.5% | not timed | not timed | 162547.71 ± 9.6% | 1084.71 ± 7.4% | not timed | not timed | 246007.51 ± 4.0% | | 1.00 | 1.51 | 226.64 |
| opt/literal-alt/one-pattern | 1 | 657.24 ± 8.1% | not timed | not timed | 649.14 ± 1.1% | 0.52 ± 1.2% | not timed | not timed | 656.78 ± 2.7% | | 1.00 | 1.01 | 1275.65 |
| opt/onepass/fn-predicate | 916 | 461.22 ± 0.4% | not timed | not timed | 427.79 ± 0.3% | 231.54 ± 13.1% | not timed | not timed | 461.96 ± 0.8% | | 1.00 | 1.08 | 1.99 |
| opt/onepass/first-three-words-english | 35128 | 190.36 ± 4.6% | not timed | not timed | 239.59 ± 10.9% | 94.13 ± 15.1% | not timed | not timed | 191.93 ± 14.3% | | 0.99 | 0.79 | 2.02 |
| opt/prefilter/literal-english | 1 | 41746.45 ± 0.2% | not timed | not timed | 36227.06 ± 1.3% | 24560.40 ± 1.3% | not timed | not timed | 41581.05 ± 0.7% | | 1.00 | 1.15 | 1.70 |
| opt/prefilter/literal-casei-english | 1 | 32080.92 ± 2.7% | not timed | not timed | 11832.36 ± 0.5% | 40.44 ± 1.0% | not timed | not timed | 32021.69 ± 0.5% | | 1.00 | 2.71 | 793.23 |
| opt/prefilter/literal-russian | 1 | 42917.39 ± 0.4% | not timed | not timed | 36398.66 ± 0.4% | 2237.62 ± 2.5% | not timed | not timed | 42825.85 ± 0.2% | | 1.00 | 1.18 | 19.18 |
| opt/prefilter/literal-casei-russian | 1 | 23660.41 ± 1.7% | not timed | not timed | 9017.36 ± 6.8% | 42.57 ± 3.5% | not timed | not timed | 23704.91 ± 0.9% | | 1.00 | 2.62 | 555.77 |
| opt/prefilter/rust-functions | 948 | 12820.48 ± 9.1% | not timed | not timed | 11487.83 ± 3.4% | 2110.89 ± 5.1% | not timed | not timed | 12612.55 ± 10.5% | | 1.02 | 1.12 | 6.07 |
| opt/reverse-anchored/word-end | 1 | 40187022.48 ± 0.7% | not timed | not timed | 37650888.51 ± 1.3% | 63.65 ± 0.9% | not timed | not timed | 40291725.71 ± 1.0% | | 1.00 | 1.07 | 631332.27 |
| opt/reverse-inner/holmes | 2593 | 12941.29 ± 1.0% | not timed | not timed | 16026.16 ± 1.2% | 28.18 ± 0.6% | not timed | not timed | 12883.01 ± 12.4% | | 1.00 | 0.81 | 459.20 |
| opt/reverse-inner/email | 47 | 29135.79 ± 0.5% | not timed | not timed | 29587.38 ± 0.3% | 38.69 ± 0.6% | not timed | not timed | 29171.31 ± 0.4% | | 1.00 | 0.98 | 753.06 |
| opt/reverse-inner/factored-prefix | 3542 | 628.25 ± 0.2% | not timed | not timed | 623.79 ± 0.6% | 14.95 ± 0.9% | not timed | not timed | 628.75 ± 0.2% | | 1.00 | 1.01 | 42.03 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23034.17 ± 0.3% | not timed | not timed | 641.12 ± 0.4% | 102.96 ± 0.6% | not timed | not timed | 23046.96 ± 2.9% | | 1.00 | 35.93 | 223.72 |
| opt/reverse-inner/no-quadratic-forward | 0 | 745.96 ± 10.5% | not timed | not timed | 294.59 ± 1.1% | 34.66 ± 0.6% | not timed | not timed | 747.44 ± 1.8% | | 1.00 | 2.53 | 21.52 |
| opt/reverse-suffix/holmes | 4073 | 13237.25 ± 1.0% | not timed | not timed | 14691.03 ± 1.1% | 28.05 ± 1.1% | not timed | not timed | 13214.89 ± 1.5% | | 1.00 | 0.90 | 471.99 |
| opt/reverse-suffix/no-quadratic | 0 | 23035.29 ± 0.4% | not timed | not timed | 641.31 ± 0.2% | 102.86 ± 0.5% | not timed | not timed | 22997.26 ± 0.4% | | 1.00 | 35.92 | 223.96 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 205.88 ± 3.1% | not timed | not timed | 229.09 ± 1.2% | 17.89 ± 10.3% | not timed | not timed | 208.18 ± 2.7% | | 0.99 | 0.90 | 11.51 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 209.50 ± 2.8% | not timed | not timed | 229.14 ± 1.6% | 18.71 ± 21.8% | not timed | not timed | 207.59 ± 8.0% | | 1.01 | 0.91 | 11.19 |
| reported/i1095-word-repetition/unicode-search | 512 | 153.59 ± 33.8% | not timed | not timed | 0.61 ± 0.3% | 125.31 ± 8.4% | not timed | not timed | 153.53 ± 35.7% | | 1.00 | 251.46 | 1.23 |
| reported/i1095-word-repetition/ascii-search | 256 | 343.46 ± 0.4% | not timed | not timed | 318.54 ± 0.5% | 119.07 ± 0.6% | not timed | not timed | 343.63 ± 0.2% | | 1.00 | 1.08 | 2.88 |
| reported/i13-subset-regex/original-ascii | 4094 | 10241.51 ± 0.9% | not timed | not timed | 4183.38 ± 0.8% | 12.40 ± 0.4% | not timed | not timed | 10278.80 ± 1.2% | | 1.00 | 2.45 | 826.19 |
| reported/i13-subset-regex/original-unicode | 4094 | 10216.85 ± 1.1% | not timed | not timed | 251.52 ± 2.2% | 12.47 ± 1.2% | not timed | not timed | 10257.52 ± 1.5% | | 1.00 | 40.62 | 819.58 |
| reported/i13-subset-regex/big-ascii | 1955 | 9571.45 ± 2.8% | not timed | not timed | 67.74 ± 2.5% | 10.85 ± 0.5% | not timed | not timed | 9549.54 ± 2.2% | | 1.00 | 141.29 | 882.16 |
| reported/i13-subset-regex/big-unicode | 1955 | 9501.10 ± 1.9% | not timed | not timed | 11.95 ± 55.1% | 10.88 ± 0.6% | not timed | not timed | 9518.15 ± 1.7% | | 1.00 | 795.21 | 872.95 |
| reported/i13-subset-regex/huge-ascii | 55 | 8953.61 ± 1.6% | not timed | not timed | 11.40 ± 0.4% | 10.13 ± 0.4% | not timed | not timed | 8967.21 ± 1.8% | | 1.00 | 785.35 | 883.81 |
| reported/i13-subset-regex/huge-unicode | 55 | 8868.01 ± 1.8% | not timed | not timed | 11.21 ± 0.5% | 10.16 ± 0.6% | not timed | not timed | 8908.56 ± 1.7% | | 1.00 | 790.89 | 873.15 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.88 ± 0.5% | not timed | not timed | 11.40 ± 0.8% | 10.15 ± 0.6% | not timed | not timed | 7.87 ± 0.6% | | 1.00 | 0.69 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.89 ± 0.9% | not timed | not timed | 10.50 ± 0.7% | 10.16 ± 0.8% | not timed | not timed | 7.52 ± 1.0% | | 1.05 | 0.75 | 0.78 |
| reported/i787-keywords/ascii | 5674 | 551.69 ± 5.9% | not timed | not timed | 152.09 ± 0.6% | 8.05 ± 0.7% | not timed | not timed | 551.86 ± 1.4% | | 1.00 | 3.63 | 68.50 |
| reported/i787-keywords/opt-ascii | 5674 | 552.56 ± 0.5% | not timed | not timed | 291.42 ± 1.1% | 12.63 ± 32.7% | not timed | not timed | 552.42 ± 2.3% | | 1.00 | 1.90 | 43.75 |
| slow/quadratic-regex-1x | 100 | 8.63 ± 0.6% | not timed | not timed | 6.71 ± 7.5% | 0.06 ± 0.8% | not timed | not timed | 8.62 ± 1.0% | | 1.00 | 1.29 | 135.00 |
| slow/quadratic-regex-2x | 199 | 3.88 ± 0.9% | not timed | not timed | 3.32 ± 0.2% | 0.02 ± 0.7% | not timed | not timed | 3.87 ± 0.5% | | 1.00 | 1.17 | 232.91 |
| slow/quadratic-haystack-1x | 100 | 31.04 ± 1.3% | not timed | not timed | 13.50 ± 0.3% | 1.22 ± 8.6% | not timed | not timed | 31.16 ± 2.2% | | 1.00 | 2.30 | 25.44 |
| slow/quadratic-haystack-2x | 200 | 28.29 ± 2.7% | not timed | not timed | 6.61 ± 0.2% | 0.68 ± 6.1% | not timed | not timed | 28.19 ± 0.3% | | 1.00 | 4.28 | 41.37 |
| unicode/codepoints/any-one | 1112064 | 380.85 ± 1.0% | not timed | not timed | 311.75 ± 0.6% | 17.84 ± 22.6% | not timed | not timed | 381.58 ± 0.6% | | 1.00 | 1.22 | 21.35 |
| unicode/codepoints/any-all | 4382592 | 290.38 ± 0.5% | not timed | not timed | 290.99 ± 0.7% | 145.76 ± 1.4% | not timed | not timed | 290.08 ± 0.5% | | 1.00 | 1.00 | 1.99 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.14 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 638.85 ± 0.2% | not timed | not timed | 641.56 ± 0.6% | 181.33 ± 1.5% | not timed | not timed | 639.06 ± 0.8% | | 1.00 | 1.00 | 3.52 |
| unicode/overlapping-words/ascii | 6156 | 40.97 ± 3.4% | not timed | not timed | 52.32 ± 0.3% | 4.86 ± 7.2% | not timed | not timed | 40.66 ± 2.3% | | 1.01 | 0.78 | 8.42 |
| unicode/overlapping-words/english | 6156 | 25.71 ± 3.4% | not timed | not timed | 4.58 ± 0.1% | 2.96 ± 8.4% | not timed | not timed | 22.82 ± 2.7% | | 1.13 | 5.61 | 8.70 |
| unicode/overlapping-words/russian | 5710 | 9.98 ± 4.0% | not timed | not timed | 4.09 ± 0.5% | 7.44 ± 9.3% | not timed | not timed | 9.18 ± 3.7% | | 1.09 | 2.44 | 1.34 |
| unicode/word/boundary-any-english | 450561 | 136.90 ± 1.5% | not timed | not timed | 93.74 ± 0.5% | 13.95 ± 20.4% | not timed | not timed | 136.83 ± 0.9% | | 1.00 | 1.46 | 9.81 |
| unicode/word/boundary-long-english | 3466 | 646.24 ± 0.2% | not timed | not timed | 632.37 ± 0.3% | 37.94 ± 0.3% | not timed | not timed | 645.38 ± 0.2% | | 1.00 | 1.02 | 17.03 |
| unicode/word/around-holmes-english | 27 | 37431.31 ± 0.4% | not timed | not timed | 36081.63 ± 0.1% | 26.11 ± 0.8% | not timed | not timed | 37420.73 ± 0.3% | | 1.00 | 1.04 | 1433.49 |
| wild/bibleref/long | 874 | 606.60 ± 0.3% | not timed | not timed | 613.68 ± 0.3% | 9.51 ± 0.1% | not timed | not timed | 606.46 ± 0.3% | | 1.00 | 0.99 | 63.80 |
| wild/bibleref/short | 30 | 30.42 ± 11.8% | not timed | not timed | 36.40 ± 0.4% | 18.49 ± 15.6% | not timed | not timed | 30.31 ± 8.9% | | 1.00 | 0.84 | 1.65 |
| wild/bibleref/line | 874 | 534.08 ± 0.4% | not timed | not timed | 294.74 ± 0.2% | 10.92 ± 0.3% | not timed | not timed | 533.41 ± 0.4% | | 1.00 | 1.81 | 48.91 |
| wild/caddy/caddy | 6 | 471.28 ± 7.6% | not timed | not timed | 283.10 ± 3.4% | 88.84 ± 16.0% | not timed | not timed | 472.17 ± 2.0% | | 1.00 | 1.66 | 5.30 |
| wild/dot-star-capture/rust-src-tools | 6 | 1529.78 ± 0.3% | not timed | not timed | 351.97 ± 0.5% | 17.72 ± 4.9% | not timed | not timed | 1531.97 ± 1.4% | | 1.00 | 4.35 | 86.32 |
| wild/ruff/noqa | 84 | 571.34 ± 4.2% | not timed | not timed | 577.25 ± 5.4% | 25.50 ± 2.6% | not timed | not timed | 569.90 ± 2.0% | | 1.00 | 0.99 | 22.41 |
| wild/ruff/unnecessary-coding-comment | 16 | 1141.75 ± 1.5% | not timed | not timed | 746.55 ± 3.8% | 155.24 ± 11.1% | not timed | not timed | 1146.18 ± 5.9% | | 1.00 | 1.53 | 7.35 |
| wild/ruff/string-quote-prefix | 2972 | 1617.12 ± 18.1% | not timed | not timed | 589.61 ± 0.6% | 427.21 ± 13.4% | not timed | not timed | 1596.16 ± 10.3% | | 1.01 | 2.74 | 3.79 |
| wild/ruff/space-around-operator | 1224378 | 262.70 ± 2.1% | not timed | not timed | 248.71 ± 0.5% | 21.95 ± 2.2% | not timed | not timed | 263.28 ± 1.9% | | 1.00 | 1.06 | 11.97 |
| wild/ruff/shebang | 282 | 1065.20 ± 8.8% | not timed | not timed | 438.99 ± 0.6% | 144.46 ± 4.7% | not timed | not timed | 1087.05 ± 11.5% | | 0.98 | 2.43 | 7.37 |
| wild/rustsec-cargo-audit/original-unix | 471 | 16439.10 ± 0.4% | not timed | not timed | 18489.94 ± 0.4% | 7890.20 ± 1.4% | not timed | not timed | 16439.76 ± 0.9% | | 1.00 | 0.89 | 2.08 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15750.82 ± 0.3% | not timed | not timed | 17407.71 ± 0.2% | 7303.54 ± 0.5% | not timed | not timed | 15775.09 ± 0.8% | | 1.00 | 0.90 | 2.16 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16263.68 ± 5.2% | not timed | not timed | 18374.99 ± 0.6% | 7490.34 ± 2.2% | not timed | not timed | 16303.27 ± 0.3% | | 1.00 | 0.89 | 2.17 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14823.37 ± 3.9% | not timed | not timed | 17208.36 ± 5.7% | 7696.37 ± 16.2% | not timed | not timed | 14788.24 ± 0.9% | | 1.00 | 0.86 | 1.93 |
| wild/url/search | 234965 | 485.49 ± 0.8% | not timed | not timed | 75.44 ± 0.7% | 2.73 ± 0.7% | not timed | not timed | 486.39 ± 0.2% | | 1.00 | 6.44 | 178.08 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 4.6% | not timed | not timed | 0.01 ± 6.5% | 0.01 ± 28.5% | not timed | not timed | 0.03 ± 16.2% | | 0.99 | 3.45 | 3.65 |
| dictionary/compile/english-15 | 1 | 0.37 ± 0.7% | not timed | not timed | 0.09 ± 1.1% | 0.12 ± 13.9% | not timed | not timed | 0.37 ± 30.6% | | 1.00 | 4.31 | 3.20 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 12.9% | not timed | not timed | 0.02 ± 1.7% | 39.02 ± 13.3% | not timed | not timed | 0.24 ± 3.3% | | 0.99 | 9.86 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.50 ± 1.2% | not timed | not timed | 16.47 ± 0.7% | 65.70 ± 17.5% | not timed | not timed | 45.40 ± 17.7% | | 1.00 | 2.76 | 0.69 |
| reported/i787-keywords/compile | 1 | 41.73 ± 3.6% | not timed | not timed | 2.33 ± 0.9% | 20.73 ± 28.7% | not timed | not timed | 41.85 ± 4.6% | | 1.00 | 17.89 | 2.01 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 531.31 ± 3.2% | not timed | not timed | 159.51 ± 0.2% | 722.75 ± 20.3% | not timed | not timed | 536.72 ± 11.0% | | 0.99 | 3.33 | 0.74 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 62.00 ± 11.1% | not timed | not timed | 5.00 ± 0.5% | 51.43 ± 9.0% | not timed | not timed | 63.85 ± 4.1% | | 0.97 | 12.41 | 1.21 |
| unicode/compile/one-letter | 53 | 7.78 ± 17.8% | not timed | not timed | 6.08 ± 0.2% | 73.03 ± 11.0% | not timed | not timed | 7.81 ± 4.1% | | 1.00 | 1.28 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.09 ± 5.0% | not timed | not timed | 0.13 ± 1.5% | 74.32 ± 20.9% | not timed | not timed | 1.12 ± 2.4% | | 0.97 | 8.28 | 0.0146 |
| unicode/compile/fifty-letters-ascii | 1 | 241.94 ± 13.6% | not timed | not timed | 71.41 ± 0.2% | 257.23 ± 18.6% | not timed | not timed | 244.80 ± 13.7% | | 0.99 | 3.39 | 0.94 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 523.69 ± 8.8% | not timed | not timed | 50.80 ± 0.5% | 830.34 ± 5.9% | not timed | not timed | 534.01 ± 4.2% | | 0.98 | 10.31 | 0.63 |
| unicode/compile/match-every-line-ascii | 4 | 903.96 ± 13.7% | not timed | not timed | 195.45 ± 0.4% | 846.79 ± 5.1% | not timed | not timed | 935.26 ± 12.0% | | 0.97 | 4.63 | 1.07 |
| unicode/compile/negated-class-matches-codepoint | 1 | 450.14 ± 9.7% | not timed | not timed | 54.94 ± 0.6% | 1549.61 ± 6.2% | not timed | not timed | 461.94 ± 3.4% | | 0.97 | 8.19 | 0.29 |
| wild/bibleref/compile | 3 | 6.66 ± 14.2% | not timed | not timed | 2.39 ± 0.4% | 35.09 ± 19.7% | not timed | not timed | 6.87 ± 6.4% | | 0.97 | 2.78 | 0.19 |
| wild/url/compile | 1 | 0.72 ± 20.8% | not timed | not timed | 0.19 ± 0.6% | 0.52 ± 22.7% | not timed | not timed | 0.71 ± 22.1% | | 1.01 | 3.85 | 1.38 |

