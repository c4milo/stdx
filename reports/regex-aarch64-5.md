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
| literal: a word | 217 | 19175.46 ± 3.1% | 10644.97 ± 1.1% | 34.00 ± 0.4% | 17855.43 ± 2.6% | 9092.79 ± 10.4% | 17.63 ± 0.2% | 85.96 ± 0.3% | 19147.37 ± 1.3% | 1.80 | 1.00 | 1.07 | 2.11 |
| literal: a word that is not there | 0 | 21502.06 ± 1.0% | 9760.07 ± 0.7% | 34.09 ± 0.4% | 19676.26 ± 2.2% | 28571.21 ± 0.7% | 17.39 ± 0.1% | 81.99 ± 0.3% | 21435.38 ± 2.0% | 2.20 | 1.00 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6443.10 ± 0.4% | 1775.49 ± 0.1% | 16.84 ± 0.3% | 3945.85 ± 0.2% | 21.91 ± 0.2% | 5.49 ± 0.1% | 6.79 ± 0.2% | 6457.61 ± 0.5% | 3.63 | 1.00 | 1.63 | 294.10 |
| literal: a word in any case | 217 | 14206.10 ± 0.7% | 1903.49 ± 0.2% | 24.30 ± 0.2% | 3971.30 ± 0.2% | 38.06 ± 1.0% | refused | differs | 14236.25 ± 0.6% | 7.46 | 1.00 | 3.58 | 373.29 |
| literal: an href attribute | 33 | 15593.89 ± 3.0% | 610.89 ± 0.9% | 31.18 ± 0.3% | 17013.37 ± 1.9% | 2257.78 ± 0.5% | 13.41 ± 0.1% | 75.42 ± 0.2% | 15590.56 ± 2.4% | 25.53 | 1.00 | 0.92 | 6.91 |
| literal: a word, second text | 123 | 19911.48 ± 2.0% | 4527.29 ± 0.4% | 33.38 ± 0.4% | 18498.97 ± 1.9% | 7851.53 ± 6.4% | 20.31 ± 0.6% | 69.54 ± 0.4% | 19820.06 ± 1.9% | 4.40 | 1.00 | 1.08 | 2.54 |
| class: two capitalized words | 1331 | 1150.92 ± 0.1% | 602.11 ± 0.2% | 31.35 ± 0.2% | 585.49 ± 0.2% | 40.73 ± 4.4% | 14.93 ± 0.4% | 68.48 ± 0.4% | 1150.61 ± 0.4% | 1.91 | 1.00 | 1.97 | 28.26 |
| class: a word that ends in ing | 3399 | 577.00 ± 0.5% | 574.98 ± 0.3% | 20.77 ± 0.1% | 548.00 ± 0.1% | 29.67 ± 10.6% | 8.28 ± 0.1% | 18.26 ± 0.3% | 576.96 ± 0.6% | 1.00 | 1.00 | 1.05 | 19.45 |
| class: a word in capitals | 2332 | 1531.34 ± 0.3% | 606.89 ± 0.4% | 33.39 ± 0.1% | 572.48 ± 0.1% | 43.53 ± 9.7% | 17.38 ± 0.5% | 83.06 ± 0.2% | 1528.98 ± 0.4% | 2.52 | 1.00 | 2.67 | 35.18 |
| class: a number | 8288 | 2585.62 ± 0.6% | 846.55 ± 0.1% | 32.96 ± 0.4% | 1725.94 ± 0.1% | 38.77 ± 15.0% | 0.56 ± 0.1% | 56.96 ± 0.0% | 2590.29 ± 1.2% | 3.05 | 1.00 | 1.50 | 66.69 |
| class: two capitalized words, second text | 5359 | 521.84 ± 0.5% | 527.67 ± 0.1% | 27.88 ± 0.1% | 484.58 ± 0.1% | 35.41 ± 15.2% | 17.33 ± 0.4% | 63.75 ± 0.1% | 520.88 ± 0.2% | 0.99 | 1.00 | 1.08 | 14.74 |
| other: a word between two words | 6104 | 786.48 ± 0.1% | 601.72 ± 0.3% | 28.19 ± 0.1% | 738.28 ± 0.2% | 111.06 ± 8.2% | 11.33 ± 0.2% | 69.44 ± 0.4% | 786.36 ± 0.1% | 1.31 | 1.00 | 1.07 | 7.08 |
| other: a number before a unit, second text | 1481 | 6160.79 ± 1.0% | 1133.18 ± 0.1% | 31.66 ± 0.3% | 5664.70 ± 0.5% | 40.80 ± 0.3% | 18.40 ± 0.1% | 66.97 ± 0.3% | 6136.55 ± 0.3% | 5.44 | 1.00 | 1.09 | 151.02 |
| other: a heading's start tag | 110 | 14038.24 ± 1.1% | 743.48 ± 0.1% | 32.79 ± 0.3% | 1709.15 ± 0.1% | 1587.02 ± 9.7% | 16.43 ± 0.3% | 88.36 ± 0.3% | 14158.38 ± 1.0% | 18.88 | 0.99 | 8.21 | 8.85 |
| other: a whole word | 217 | 15972.57 ± 1.1% | 603.46 ± 0.6% | 34.47 ± 0.2% | 14507.67 ± 1.7% | 49.43 ± 0.2% | 13.30 ± 0.1% | 55.78 ± 0.7% | 16050.56 ± 1.3% | 26.47 | 1.00 | 1.10 | 323.11 |
| other: a line's first word, second text | 3716 | 2604.33 ± 0.5% | 592.62 ± 0.2% | 36.52 ± 0.5% | 1711.44 ± 0.5% | 61.11 ± 6.6% | refused | refused | 2607.14 ± 0.8% | 4.39 | 1.00 | 1.52 | 42.62 |
| other: fourteen octets before an x | 87 | 21797.59 ± 2.5% | 243.98 ± 0.3% | 7.86 ± 0.2% | 4006.74 ± 1.0% | 10.65 ± 0.3% | differs | 17.73 ± 0.1% | 21423.23 ± 7.3% | 89.34 | 1.02 | 5.44 | 2047.11 |
| other: a Greek word | 21815 | 529.52 ± 0.4% | 422.98 ± 0.2% | 42.13 ± 0.1% | 289.92 ± 0.3% | 47.26 ± 4.6% | differs | refused | 529.36 ± 0.4% | 1.25 | 1.00 | 1.83 | 11.20 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.63 ± 0.1% | 29.64 ± 0.2% | 1.03 ± 0.1% | 19.86 ± 0.5% | 2.78 ± 0.3% | differs | 4.01 ± 0.2% | 29.64 ± 0.2% | 1.00 | 1.00 | 1.49 | 10.68 |
| a UUID | 32895 | 24.84 ± 0.1% | 24.64 ± 0.1% | 0.85 ± 0.2% | 15.15 ± 0.4% | 3.11 ± 0.1% | 0.75 ± 0.3% | 3.61 ± 0.3% | 24.58 ± 0.1% | 1.01 | 1.01 | 1.64 | 7.99 |
| an IPv4 address | 33176 | 39.06 ± 0.3% | 38.99 ± 0.2% | 2.36 ± 0.1% | 29.45 ± 0.3% | 6.64 ± 0.6% | differs | 4.16 ± 0.2% | 38.94 ± 0.5% | 1.00 | 1.00 | 1.33 | 5.88 |
| a date and time | 32954 | 34.06 ± 0.1% | 34.29 ± 0.2% | 1.66 ± 0.3% | 21.51 ± 0.2% | 7.03 ± 0.6% | 1.30 ± 0.3% | 7.13 ± 0.3% | 34.12 ± 0.3% | 0.99 | 1.00 | 1.58 | 4.84 |
| a field path | 32606 | 32.98 ± 0.1% | 33.01 ± 0.2% | 1.16 ± 0.2% | 23.25 ± 0.4% | 3.51 ± 0.8% | differs | 2.91 ± 0.2% | 33.00 ± 0.6% | 1.00 | 1.00 | 1.42 | 9.41 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.22 ± 0.7% | 11.26 ± 1.1% | 11.33 ± 0.9% | 12.06 ± 0.1% | 4.99 ± 2.2% | 0.98 ± 0.3% | none | 11.24 ± 0.8% | 1.00 | 1.00 | 0.93 | 2.25 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 270.97 ± 0.7% | 271.31 ± 0.2% | 323.46 ± 0.2% | 86.21 ± 0.5% | 222.09 ± 0.4% | 508.04 ± 0.7% | 3764.14 ± 3.2% | 271.72 ± 0.3% | 1.00 | 1.00 | 3.14 | 1.22 |
| a UUID | 62 | 190.02 ± 0.2% | 189.99 ± 0.1% | 214.85 ± 0.3% | 46.02 ± 0.9% | 99.46 ± 1.7% | 203.85 ± 3.5% | 4523.55 ± 0.2% | 190.04 ± 0.1% | 1.00 | 1.00 | 4.13 | 1.91 |
| an IPv4 address | 29 | 431.43 ± 0.4% | 432.09 ± 0.4% | 578.91 ± 0.6% | 77.44 ± 0.7% | 131.04 ± 1.5% | 312.17 ± 0.5% | 7688.91 ± 0.2% | 431.84 ± 0.5% | 1.00 | 1.00 | 5.57 | 3.29 |
| a date and time | 56 | 288.14 ± 0.2% | 288.22 ± 0.4% | 347.17 ± 0.3% | 72.07 ± 0.2% | 136.25 ± 1.1% | 351.04 ± 2.0% | 4973.13 ± 0.5% | 288.17 ± 0.3% | 1.00 | 1.00 | 4.00 | 2.11 |
| a field path | 39 | 294.62 ± 0.5% | 293.36 ± 1.0% | 356.40 ± 0.8% | 78.86 ± 1.2% | 205.88 ± 0.9% | 536.10 ± 4.6% | 4864.13 ± 0.3% | 294.34 ± 0.6% | 1.00 | 1.00 | 3.74 | 1.43 |
| literal: a word | 7 | 596.73 ± 0.6% | 642.93 ± 0.3% | 1040.87 ± 0.5% | 506.40 ± 0.1% | 627.32 ± 2.7% | 989.36 ± 0.8% | 30990.95 ± 0.1% | 598.86 ± 0.5% | 0.93 | 1.00 | 1.18 | 0.95 |
| literal: a word that is not there | 8 | 568.88 ± 0.7% | 614.10 ± 0.5% | 973.80 ± 0.1% | 464.03 ± 0.5% | 600.99 ± 1.8% | 935.44 ± 0.3% | 29323.66 ± 0.1% | 568.87 ± 0.2% | 0.93 | 1.00 | 1.23 | 0.95 |
| literal: one of four words | 26 | 241.33 ± 0.3% | 363.44 ± 0.2% | 463.55 ± 1.0% | 49.82 ± 0.9% | 242.29 ± 1.5% | 378.91 ± 0.4% | 15714.90 ± 0.2% | 241.45 ± 0.5% | 0.66 | 1.00 | 4.84 | 1.00 |
| literal: a word in any case | 11 | 452.36 ± 0.2% | 485.02 ± 0.2% | 678.82 ± 0.2% | 15.62 ± 0.4% | 648.60 ± 3.0% | refused | 23681.53 ± 0.2% | 452.06 ± 0.2% | 0.93 | 1.00 | 28.96 | 0.70 |
| literal: an href attribute | 12 | 310.16 ± 0.6% | 320.37 ± 0.4% | 395.70 ± 0.4% | 10.30 ± 26.7% | 500.56 ± 2.6% | 780.89 ± 0.4% | 22096.91 ± 0.4% | 309.99 ± 0.3% | 0.97 | 1.00 | 30.11 | 0.62 |
| literal: a word, second text | 10 | 517.47 ± 0.1% | 565.70 ± 0.2% | 859.87 ± 0.1% | 396.49 ± 0.3% | 537.81 ± 1.6% | 800.27 ± 0.3% | 27471.88 ± 0.3% | 517.60 ± 0.4% | 0.91 | 1.00 | 1.31 | 0.96 |
| class: two capitalized words | 23 | 451.34 ± 0.6% | 474.84 ± 1.0% | 660.70 ± 0.8% | 99.88 ± 0.2% | 501.21 ± 0.8% | 761.97 ± 0.5% | 6376.04 ± 0.1% | 451.62 ± 0.3% | 0.95 | 1.00 | 4.52 | 0.90 |
| class: a word that ends in ing | 9 | 576.57 ± 0.5% | 635.64 ± 0.2% | 1020.87 ± 0.4% | 133.35 ± 2.1% | 757.47 ± 1.2% | 1165.29 ± 0.7% | 15959.88 ± 0.1% | 576.46 ± 0.6% | 0.91 | 1.00 | 4.32 | 0.76 |
| class: a word in capitals | 16 | 551.23 ± 0.4% | 583.78 ± 0.3% | 889.19 ± 0.3% | 136.88 ± 1.5% | 747.81 ± 1.9% | 1084.14 ± 0.5% | 8383.86 ± 0.1% | 550.42 ± 0.2% | 0.94 | 1.00 | 4.03 | 0.74 |
| class: a number | 6 | 706.55 ± 0.4% | 762.83 ± 0.4% | 1362.95 ± 0.2% | 42.19 ± 0.7% | 1392.87 ± 1.3% | 1973.62 ± 2.2% | 22893.64 ± 0.1% | 706.06 ± 0.2% | 0.93 | 1.00 | 16.75 | 0.51 |
| class: two capitalized words, second text | 23 | 452.47 ± 0.4% | 475.06 ± 0.4% | 660.64 ± 0.4% | 100.30 ± 2.2% | 501.95 ± 2.6% | 808.34 ± 1.4% | 6375.50 ± 0.1% | 452.32 ± 0.5% | 0.95 | 1.00 | 4.51 | 0.90 |
| other: a word between two words | 13 | 509.31 ± 0.2% | 529.91 ± 0.3% | 771.73 ± 0.2% | 131.81 ± 2.0% | 508.49 ± 1.7% | 844.30 ± 1.4% | 14804.38 ± 0.1% | 509.37 ± 0.2% | 0.96 | 1.00 | 3.86 | 1.00 |
| other: a number before a unit, second text | 15 | 462.40 ± 0.4% | 506.70 ± 0.4% | 723.85 ± 0.2% | 39.60 ± 0.1% | 639.47 ± 1.5% | 948.48 ± 0.1% | 15446.94 ± 0.1% | 461.13 ± 0.4% | 0.91 | 1.00 | 11.68 | 0.72 |
| other: a heading's start tag | 13 | 330.08 ± 0.5% | 335.73 ± 0.2% | 419.79 ± 0.6% | 12.05 ± 27.1% | 626.39 ± 3.0% | 915.91 ± 0.8% | 18466.69 ± 0.1% | 330.22 ± 0.4% | 0.98 | 1.00 | 27.40 | 0.53 |
| other: a whole word | 11 | 535.45 ± 0.2% | 571.82 ± 0.3% | 863.98 ± 0.1% | 119.68 ± 0.7% | 560.17 ± 1.8% | 861.60 ± 0.9% | 26907.89 ± 0.1% | 535.35 ± 0.3% | 0.94 | 1.00 | 4.47 | 0.96 |
| other: a line's first word, second text | 17 | 535.26 ± 0.6% | 572.59 ± 0.2% | 868.11 ± 0.9% | 128.50 ± 0.3% | 710.86 ± 1.1% | refused | refused | 535.37 ± 0.8% | 0.93 | 1.00 | 4.17 | 0.75 |
| other: fourteen octets before an x | 16 | 105.32 ± 0.6% | 151.07 ± 0.9% | 167.56 ± 0.6% | 7.83 ± 19.1% | 452.21 ± 1.5% | 446.26 ± 1.2% | 12945.31 ± 0.2% | 105.21 ± 0.1% | 0.70 | 1.00 | 13.44 | 0.23 |
| other: a Greek word | 8 | 525.96 ± 0.1% | 665.01 ± 0.5% | 1100.28 ± 0.1% | 15.66 ± 18.0% | 1379.12 ± 0.9% | 1941.06 ± 0.6% | refused | 525.44 ± 0.3% | 0.79 | 1.00 | 33.58 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17210.71 ± 1.0% | not timed | not timed | 16065.14 ± 2.0% | 1932.95 ± 15.3% | not timed | not timed | 17193.05 ± 2.0% | | 1.00 | 1.07 | 8.90 |
| 01-literal/sherlock-casei-en | 522 | 11877.58 ± 3.2% | not timed | not timed | 3596.64 ± 0.2% | 32.49 ± 0.3% | not timed | not timed | 11874.69 ± 1.9% | | 1.00 | 3.30 | 365.58 |
| 01-literal/sherlock-ru | 724 | 17966.26 ± 0.5% | not timed | not timed | 17297.94 ± 0.5% | 1413.66 ± 10.9% | not timed | not timed | 17990.85 ± 0.6% | | 1.00 | 1.04 | 12.71 |
| 01-literal/sherlock-casei-ru | 746 | 6161.93 ± 0.1% | not timed | not timed | 3330.59 ± 0.1% | 31.78 ± 0.4% | not timed | not timed | 6173.11 ± 0.1% | | 1.00 | 1.85 | 193.88 |
| 01-literal/sherlock-zh | 30 | 18195.09 ± 1.2% | not timed | not timed | 18698.30 ± 0.9% | 2612.01 ± 13.2% | not timed | not timed | 18331.56 ± 1.4% | | 0.99 | 0.97 | 6.97 |
| 02-literal-alternate/sherlock-en | 714 | 6137.21 ± 0.2% | not timed | not timed | 3940.63 ± 0.1% | 16.63 ± 0.1% | not timed | not timed | 6144.46 ± 0.2% | | 1.00 | 1.56 | 369.02 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1978.59 ± 1.2% | not timed | not timed | 697.78 ± 0.2% | 11.06 ± 0.1% | not timed | not timed | 1987.52 ± 1.0% | | 1.00 | 2.84 | 178.95 |
| 02-literal-alternate/sherlock-ru | 899 | 5562.38 ± 0.1% | not timed | not timed | 3241.32 ± 0.1% | 22.69 ± 0.1% | not timed | not timed | 5570.24 ± 0.1% | | 1.00 | 1.72 | 245.11 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2054.58 ± 0.4% | not timed | not timed | 1226.81 ± 0.3% | 9.14 ± 0.4% | not timed | not timed | 2057.13 ± 0.4% | | 1.00 | 1.67 | 224.89 |
| 02-literal-alternate/sherlock-zh | 207 | 7339.04 ± 0.3% | not timed | not timed | 4157.99 ± 0.1% | 31.53 ± 0.2% | not timed | not timed | 7335.15 ± 0.8% | | 1.00 | 1.77 | 232.75 |
| 03-date/ascii | 111817 | 133.08 ± 0.7% | not timed | not timed | 95.61 ± 0.1% | 0.20 ± 1.2% | not timed | not timed | 133.20 ± 1.2% | | 1.00 | 1.39 | 653.57 |
| 04-ruff-noqa/real | 84 | 444.50 ± 0.2% | not timed | not timed | 477.26 ± 0.1% | 19.72 ± 1.2% | not timed | not timed | 445.19 ± 0.2% | | 1.00 | 0.93 | 22.54 |
| 04-ruff-noqa/tweaked | 44 | 841.93 ± 0.1% | not timed | not timed | 470.83 ± 0.1% | 365.80 ± 0.4% | not timed | not timed | 840.79 ± 0.1% | | 1.00 | 1.79 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.88 ± 3.2% | not timed | not timed | 5.42 ± 0.2% | 0.20 ± 3.8% | not timed | not timed | 5.89 ± 0.3% | | 1.00 | 1.09 | 28.88 |
| 06-cloud-flare-redos/original | 107 | 444.82 ± 0.3% | not timed | not timed | 215.74 ± 0.1% | 24.91 ± 0.2% | not timed | not timed | 446.10 ± 0.1% | | 1.00 | 2.06 | 17.86 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.46 ± 0.0% | not timed | not timed | 227.64 ± 0.3% | 26.78 ± 0.1% | not timed | not timed | 445.39 ± 0.1% | | 1.00 | 1.96 | 16.63 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.13 ± 0.1% | not timed | not timed | 257.25 ± 0.2% | 28.97 ± 0.1% | not timed | not timed | 627.90 ± 0.1% | | 1.00 | 2.44 | 21.68 |
| 07-unicode-character-data/parse-line | 558784 | 235.18 ± 3.1% | not timed | not timed | 181.93 ± 0.1% | 42.80 ± 4.9% | not timed | not timed | 243.29 ± 2.4% | | 0.97 | 1.29 | 5.49 |
| 08-words/all-english | 56691 | 125.19 ± 0.3% | not timed | not timed | 82.80 ± 0.3% | 11.82 ± 3.1% | not timed | not timed | 125.17 ± 0.9% | | 1.00 | 1.51 | 10.59 |
| 08-words/long-english | 839 | 617.83 ± 2.1% | not timed | not timed | 597.56 ± 0.1% | 32.44 ± 0.6% | not timed | not timed | 617.66 ± 1.7% | | 1.00 | 1.03 | 19.04 |
| 09-aws-keys/full | 0 | 1001.07 ± 0.1% | not timed | not timed | 503.18 ± 0.1% | 64.60 ± 3.5% | not timed | not timed | 1002.60 ± 0.2% | | 1.00 | 1.99 | 15.50 |
| 09-aws-keys/quick | 0 | 962.85 ± 0.2% | not timed | not timed | 1001.25 ± 0.2% | 418.41 ± 0.3% | not timed | not timed | 963.23 ± 0.2% | | 1.00 | 0.96 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 576.45 ± 1.8% | not timed | not timed | 515.77 ± 0.7% | 19.47 ± 0.4% | not timed | not timed | 579.03 ± 1.9% | | 1.00 | 1.12 | 29.60 |
| 10-bounded-repeat/letters-ru | 3475 | 507.17 ± 1.3% | not timed | not timed | 477.72 ± 0.2% | 22.37 ± 16.4% | not timed | not timed | 509.62 ± 0.7% | | 1.00 | 1.06 | 22.67 |
| 10-bounded-repeat/context | 53 | 107.28 ± 2.3% | not timed | not timed | 65.93 ± 0.3% | 19.79 ± 0.2% | not timed | not timed | 106.65 ± 1.9% | | 1.01 | 1.63 | 5.42 |
| 10-bounded-repeat/capitals | 11 | 634.67 ± 8.1% | not timed | not timed | 618.60 ± 0.1% | 36.38 ± 0.1% | not timed | not timed | 635.84 ± 8.1% | | 1.00 | 1.03 | 17.45 |
| 11-unstructured-to-json/extract | 600 | 90.48 ± 0.5% | not timed | not timed | 78.41 ± 0.1% | 48.97 ± 1.6% | not timed | not timed | 90.71 ± 0.5% | | 1.00 | 1.15 | 1.85 |
| 12-dictionary/single | 1 | 560.14 ± 1.6% | not timed | not timed | 561.02 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 561.80 ± 1.5% | | 1.00 | 1.00 | 1391.66 |
| 14-quadratic/1x | 100 | 22.60 ± 1.7% | not timed | not timed | 10.06 ± 0.1% | 0.96 ± 2.4% | not timed | not timed | 22.55 ± 1.7% | | 1.00 | 2.25 | 23.50 |
| 14-quadratic/2x | 200 | 20.15 ± 1.1% | not timed | not timed | 5.56 ± 0.1% | 0.53 ± 1.6% | not timed | not timed | 20.11 ± 0.2% | | 1.00 | 3.63 | 38.02 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.5% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 2.0% | not timed | not timed | 12.42 ± 0.7% | | 1.00 | 10.27 | 107.97 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 0.8% | not timed | not timed | 0.34 ± 0.6% | 0.54 ± 11.4% | not timed | not timed | 1.11 ± 0.3% | | 1.01 | 3.27 | 2.08 |
| 04-ruff-noqa/compile-real | 1 | 121.21 ± 0.4% | not timed | not timed | 13.91 ± 0.6% | 140.38 ± 3.2% | not timed | not timed | 121.00 ± 1.4% | | 1.00 | 8.71 | 0.86 |
| 05-lexer-veryl/compile-single | 1 | 15.04 ± 1.6% | not timed | not timed | 2.52 ± 0.4% | 6.42 ± 2.4% | not timed | not timed | 14.94 ± 1.4% | | 1.01 | 5.98 | 2.34 |
| 07-unicode-character-data/compile | 1 | 125.56 ± 0.8% | not timed | not timed | 26.12 ± 0.5% | 35.60 ± 3.4% | not timed | not timed | 125.02 ± 1.9% | | 1.00 | 4.81 | 3.53 |
| 09-aws-keys/compile-full | 1 | 56.60 ± 1.0% | not timed | not timed | 8.30 ± 0.6% | 23.29 ± 1.7% | not timed | not timed | 56.59 ± 0.7% | | 1.00 | 6.82 | 2.43 |
| 09-aws-keys/compile-quick | 1 | 200.36 ± 1.1% | not timed | not timed | 48.06 ± 0.2% | 134.90 ± 2.2% | not timed | not timed | 200.07 ± 1.3% | | 1.00 | 4.17 | 1.49 |
| 10-bounded-repeat/compile-context | 1 | 68.44 ± 1.8% | not timed | not timed | 11.14 ± 0.3% | 16.07 ± 2.5% | not timed | not timed | 68.76 ± 2.0% | | 1.00 | 6.14 | 4.26 |
| 10-bounded-repeat/compile-capitals | 1 | 81.02 ± 3.0% | not timed | not timed | 8.11 ± 0.3% | 23.58 ± 1.3% | not timed | not timed | 81.32 ± 0.6% | | 1.00 | 9.99 | 3.44 |
| 11-unstructured-to-json/compile | 1 | 195.31 ± 0.6% | not timed | not timed | 41.17 ± 0.4% | 67.47 ± 7.2% | not timed | not timed | 194.92 ± 0.7% | | 1.00 | 4.74 | 2.89 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.5% | not timed | not timed | 0.07 ± 0.7% | 0.10 ± 12.5% | not timed | not timed | 0.34 ± 0.9% | | 1.00 | 5.05 | 3.47 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.83 ± 0.4% | not timed | not timed | 6.68 ± 0.3% | 0.60 ± 17.9% | not timed | not timed | 7.84 ± 1.7% | | 1.00 | 1.17 | 13.15 |
| dictionary/search/english-10 | 690 | 375.87 ± 6.0% | not timed | not timed | 165.69 ± 0.5% | 0.00 ± 0.2% | not timed | not timed | 405.36 ± 9.0% | | 0.93 | 2.27 | 138061.29 |
| dictionary/search/english-15 | 15 | 559.75 ± 1.7% | not timed | not timed | 556.43 ± 0.1% | 0.37 ± 0.1% | not timed | not timed | 560.26 ± 1.1% | | 1.00 | 1.01 | 1522.73 |
| folly/awyer-inn-busted | 1 | 21104.71 ± 0.1% | not timed | not timed | 140.15 ± 0.2% | 43.86 ± 0.2% | not timed | not timed | 21180.05 ± 0.3% | | 1.00 | 150.58 | 481.20 |
| folly/literal-never-match-rare | 0 | 21137.91 ± 0.5% | not timed | not timed | 19925.15 ± 0.2% | 40940.59 ± 0.4% | not timed | not timed | 21141.71 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12720.86 ± 1.8% | not timed | not timed | 19872.34 ± 1.3% | 2185.13 ± 1.0% | not timed | not timed | 12720.29 ± 1.3% | | 1.00 | 0.64 | 5.82 |
| folly/literal-never-match-tricksy | 1 | 8975.44 ± 0.1% | not timed | not timed | 4413.97 ± 0.1% | 2976.54 ± 2.5% | not timed | not timed | 8986.94 ± 0.1% | | 1.00 | 2.03 | 3.02 |
| grep/every-line | 239963 | 1307.89 ± 0.5% | not timed | not timed | 959.71 ± 1.4% | 363.63 ± 15.7% | not timed | not timed | 1309.24 ± 0.5% | | 1.00 | 1.36 | 3.60 |
| grep/long-words-ascii | 5073 | 527.54 ± 0.4% | not timed | not timed | 470.60 ± 0.1% | 46.03 ± 6.1% | not timed | not timed | 526.17 ± 0.1% | | 1.00 | 1.12 | 11.46 |
| imported/leipzig/twain | 811 | 18989.36 ± 2.3% | not timed | not timed | 19597.92 ± 0.7% | 12003.20 ± 8.4% | not timed | not timed | 19028.33 ± 0.5% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9655.34 ± 1.9% | not timed | not timed | 4252.30 ± 0.2% | 37.75 ± 0.2% | not timed | not timed | 9793.49 ± 1.5% | | 0.99 | 2.27 | 255.74 |
| imported/leipzig/shing | 1540 | 14265.28 ± 3.6% | not timed | not timed | 13461.61 ± 0.8% | 34.06 ± 0.1% | not timed | not timed | 14736.46 ± 3.5% | | 0.97 | 1.06 | 418.89 |
| imported/leipzig/huck-saw | 262 | 8217.17 ± 3.3% | not timed | not timed | 5604.94 ± 0.1% | 31.79 ± 0.1% | not timed | not timed | 8458.48 ± 3.4% | | 0.97 | 1.47 | 258.46 |
| imported/leipzig/word-ending-nn | 262 | 603.17 ± 0.4% | not timed | not timed | 617.03 ± 0.3% | 24.61 ± 0.3% | not timed | not timed | 605.02 ± 0.2% | | 1.00 | 0.98 | 24.51 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10245.01 ± 0.9% | not timed | not timed | 4501.68 ± 0.7% | 11.51 ± 1.2% | not timed | not timed | 10301.39 ± 2.1% | | 0.99 | 2.28 | 889.91 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7815.76 ± 5.7% | not timed | not timed | 5490.26 ± 0.0% | 16.88 ± 0.0% | not timed | not timed | 7939.63 ± 2.4% | | 0.98 | 1.42 | 463.13 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4171.13 ± 1.2% | not timed | not timed | 418.60 ± 0.4% | 11.06 ± 0.1% | not timed | not timed | 4169.58 ± 1.3% | | 1.00 | 9.96 | 377.09 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7360.66 ± 3.0% | not timed | not timed | 615.35 ± 0.1% | 11.14 ± 0.0% | not timed | not timed | 7385.27 ± 2.3% | | 1.00 | 11.96 | 660.46 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7159.18 ± 3.8% | not timed | not timed | 615.91 ± 0.1% | 9.73 ± 0.0% | not timed | not timed | 7215.71 ± 3.2% | | 0.99 | 11.62 | 735.62 |
| imported/leipzig/tom-river | 2 | 6472.19 ± 2.1% | not timed | not timed | 5136.16 ± 0.7% | 31.02 ± 0.0% | not timed | not timed | 6586.17 ± 2.9% | | 0.98 | 1.26 | 208.67 |
| imported/leipzig/ing | 78424 | 602.47 ± 0.8% | not timed | not timed | 570.49 ± 0.0% | 27.55 ± 3.8% | not timed | not timed | 602.63 ± 1.0% | | 1.00 | 1.06 | 21.87 |
| imported/leipzig/ing-whitespace | 55248 | 1919.92 ± 0.9% | not timed | not timed | 2061.77 ± 0.2% | 20.55 ± 2.6% | not timed | not timed | 1923.55 ± 1.4% | | 1.00 | 0.93 | 93.40 |
| imported/leipzig/awyer-inn | 209 | 6330.99 ± 2.0% | not timed | not timed | 4276.18 ± 0.2% | 22.63 ± 0.1% | not timed | not timed | 6406.28 ± 1.9% | | 0.99 | 1.48 | 279.73 |
| imported/leipzig/quotes-bounded | 8886 | 2390.85 ± 0.7% | not timed | not timed | 3002.60 ± 0.5% | 38.22 ± 0.1% | not timed | not timed | 2383.74 ± 0.7% | | 1.00 | 0.80 | 62.55 |
| imported/leipzig/non-ascii-alternate | 2 | 12848.38 ± 1.8% | not timed | not timed | 5667.55 ± 0.1% | 50.77 ± 0.1% | not timed | not timed | 12986.40 ± 1.8% | | 0.99 | 2.27 | 253.07 |
| imported/leipzig/math-symbols | 69 | 1983.91 ± 0.6% | not timed | not timed | 613.38 ± 0.1% | 36.50 ± 0.1% | not timed | not timed | 1980.65 ± 0.5% | | 1.00 | 3.23 | 54.35 |
| imported/leipzig/bounded-strings-ending-z | 0 | 572.85 ± 0.6% | not timed | not timed | 616.29 ± 0.1% | 22.46 ± 0.1% | not timed | not timed | 576.04 ± 0.5% | | 0.99 | 0.93 | 25.50 |
| imported/lh3lh3-reb/uri | 17549 | 915.51 ± 0.2% | not timed | not timed | 1074.88 ± 0.2% | 28.05 ± 3.4% | not timed | not timed | 916.88 ± 0.2% | | 1.00 | 0.85 | 32.64 |
| imported/lh3lh3-reb/email | 15057 | 1324.04 ± 0.2% | not timed | not timed | 1174.55 ± 0.2% | 30.98 ± 2.3% | not timed | not timed | 1328.06 ± 0.1% | | 1.00 | 1.13 | 42.73 |
| imported/lh3lh3-reb/date | 668 | 1103.21 ± 0.3% | not timed | not timed | 1046.38 ± 0.3% | 51.48 ± 3.9% | not timed | not timed | 1105.82 ± 0.2% | | 1.00 | 1.05 | 21.43 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.27 ± 0.2% | not timed | not timed | 423.68 ± 0.1% | 15.75 ± 1.2% | not timed | not timed | 657.94 ± 0.5% | | 1.00 | 1.55 | 41.80 |
| imported/mariomka/email | 92 | 23584.48 ± 0.5% | not timed | not timed | 29512.22 ± 1.2% | 32.84 ± 0.1% | not timed | not timed | 23678.76 ± 1.1% | | 1.00 | 0.80 | 718.12 |
| imported/mariomka/uri | 5301 | 5527.99 ± 0.8% | not timed | not timed | 6077.67 ± 0.3% | 32.65 ± 0.5% | not timed | not timed | 5561.14 ± 1.0% | | 0.99 | 0.91 | 169.30 |
| imported/mariomka/ip | 5 | 2568.50 ± 3.1% | not timed | not timed | 2951.05 ± 0.3% | 21.05 ± 0.4% | not timed | not timed | 2565.42 ± 3.4% | | 1.00 | 0.87 | 122.02 |
| imported/rsc/no-exponential | 0 | 603.86 ± 0.4% | not timed | not timed | 322.62 ± 0.2% | 23.80 ± 0.1% | not timed | not timed | 607.77 ± 0.5% | | 0.99 | 1.87 | 25.37 |
| imported/rsc/literal | 1 | 2369.99 ± 1.8% | not timed | not timed | 1585.95 ± 5.6% | 191.31 ± 16.8% | not timed | not timed | 2373.45 ± 6.1% | | 1.00 | 1.49 | 12.39 |
| imported/rsc/not-literal | 2 | 876.09 ± 9.5% | not timed | not timed | 721.81 ± 0.4% | 46.47 ± 7.9% | not timed | not timed | 877.03 ± 2.7% | | 1.00 | 1.21 | 18.85 |
| imported/rsc/match-class | 1 | 1719.04 ± 2.9% | not timed | not timed | 1627.90 ± 0.2% | 58.78 ± 6.5% | not timed | not timed | 1724.57 ± 0.4% | | 1.00 | 1.06 | 29.24 |
| imported/rsc/match-class-in-range | 1 | 1723.32 ± 3.2% | not timed | not timed | 2348.89 ± 5.7% | 59.94 ± 7.0% | not timed | not timed | 1718.93 ± 0.2% | | 1.00 | 0.73 | 28.75 |
| imported/rsc/match-class-unicode | 1 | 552.47 ± 0.2% | not timed | not timed | 513.39 ± 0.1% | 72.36 ± 0.3% | not timed | not timed | 551.24 ± 0.5% | | 1.00 | 1.08 | 7.64 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1442.86 ± 0.1% | not timed | not timed | 951.20 ± 0.1% | 228.65 ± 0.6% | not timed | not timed | 1446.05 ± 0.1% | | 1.00 | 1.52 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21574.22 ± 0.2% | not timed | not timed | 14050.40 ± 0.1% | 3439.58 ± 0.6% | not timed | not timed | 21658.42 ± 0.1% | | 1.00 | 1.54 | 6.27 |
| imported/rsc/anchored-literal-short-match | 4 | 718.32 ± 0.6% | not timed | not timed | 491.42 ± 0.1% | 81.74 ± 7.6% | not timed | not timed | 719.20 ± 0.6% | | 1.00 | 1.46 | 8.79 |
| imported/rsc/anchored-literal-long-match | 4 | 10704.34 ± 0.7% | not timed | not timed | 7214.73 ± 0.2% | 1230.70 ± 0.8% | not timed | not timed | 10785.56 ± 0.8% | | 0.99 | 1.48 | 8.70 |
| imported/rsc/one-pass-short | 17 | 430.72 ± 7.7% | not timed | not timed | 215.75 ± 0.1% | 30.72 ± 11.3% | not timed | not timed | 428.47 ± 2.0% | | 1.01 | 2.00 | 14.02 |
| imported/rsc/one-pass-short-not | 17 | 280.14 ± 2.6% | not timed | not timed | 225.03 ± 0.1% | 30.02 ± 11.2% | not timed | not timed | 278.60 ± 1.7% | | 1.01 | 1.24 | 9.33 |
| imported/rsc/one-pass-long-prefix | 26 | 375.58 ± 3.1% | not timed | not timed | 280.97 ± 0.1% | 93.05 ± 17.4% | not timed | not timed | 389.02 ± 0.3% | | 0.97 | 1.34 | 4.04 |
| imported/rsc/one-pass-long-prefix-not | 26 | 385.57 ± 2.5% | not timed | not timed | 278.77 ± 0.0% | 64.91 ± 12.5% | not timed | not timed | 384.11 ± 1.7% | | 1.00 | 1.38 | 5.94 |
| imported/rsc/long-needle1 | 31 | 21874.95 ± 0.2% | not timed | not timed | 20105.54 ± 0.1% | 3.75 ± 0.4% | not timed | not timed | 21933.25 ± 0.2% | | 1.00 | 1.09 | 5830.16 |
| imported/rsc/long-needle2 | 31 | 22065.75 ± 0.3% | not timed | not timed | 216.35 ± 0.4% | 3.75 ± 0.1% | not timed | not timed | 22065.20 ± 0.2% | | 1.00 | 101.99 | 5877.79 |
| imported/rsc/easy0-32 | 26 | 1393.85 ± 1.7% | not timed | not timed | 1560.00 ± 5.4% | 147.96 ± 15.0% | not timed | not timed | 1408.29 ± 0.9% | | 0.99 | 0.89 | 9.42 |
| imported/rsc/easy0-1k | 26 | 12833.30 ± 1.7% | not timed | not timed | 12572.83 ± 0.7% | 2297.64 ± 11.8% | not timed | not timed | 12803.75 ± 0.4% | | 1.00 | 1.02 | 5.59 |
| imported/rsc/easy0-32k | 26 | 22683.71 ± 0.1% | not timed | not timed | 20337.62 ± 0.1% | 18830.67 ± 20.9% | not timed | not timed | 22693.90 ± 1.6% | | 1.00 | 1.12 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21243.60 ± 2.8% | not timed | not timed | 19524.16 ± 1.2% | 35883.42 ± 6.4% | not timed | not timed | 21036.66 ± 3.1% | | 1.01 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 802.92 ± 2.2% | not timed | not timed | 635.38 ± 0.2% | 131.74 ± 18.5% | not timed | not timed | 811.03 ± 2.4% | | 0.99 | 1.26 | 6.09 |
| imported/rsc/easy1-1k | 19 | 16508.49 ± 2.4% | not timed | not timed | 12909.92 ± 0.1% | 2485.19 ± 17.6% | not timed | not timed | 16619.63 ± 2.1% | | 0.99 | 1.28 | 6.64 |
| imported/rsc/easy1-32k | 19 | 516818.93 ± 2.5% | not timed | not timed | 407705.63 ± 0.2% | 20542.51 ± 33.6% | not timed | not timed | 521099.98 ± 0.3% | | 0.99 | 1.27 | 25.16 |
| imported/rsc/easy1-1mb | 19 | 16579693.70 ± 0.2% | not timed | not timed | 13047473.19 ± 0.2% | 38732.19 ± 2.5% | not timed | not timed | 16681457.59 ± 0.2% | | 0.99 | 1.27 | 428.06 |
| imported/rsc/medium-32 | 27 | 773.45 ± 1.9% | not timed | not timed | 634.66 ± 0.1% | 69.68 ± 10.7% | not timed | not timed | 759.29 ± 0.5% | | 1.02 | 1.22 | 11.10 |
| imported/rsc/medium-1k | 27 | 13824.68 ± 0.5% | not timed | not timed | 11243.48 ± 0.5% | 71.89 ± 0.1% | not timed | not timed | 13907.81 ± 0.2% | | 0.99 | 1.23 | 192.31 |
| imported/rsc/medium-32k | 27 | 433421.65 ± 0.4% | not timed | not timed | 348961.92 ± 0.4% | 48.86 ± 0.1% | not timed | not timed | 433626.83 ± 0.3% | | 1.00 | 1.24 | 8871.16 |
| imported/rsc/medium-1mb | 27 | 13836208.53 ± 0.5% | not timed | not timed | 11301145.70 ± 0.1% | 48.85 ± 0.1% | not timed | not timed | 13863923.56 ± 0.2% | | 1.00 | 1.22 | 283263.24 |
| imported/rsc/hard-32 | 58 | 422.56 ± 1.6% | not timed | not timed | 366.94 ± 0.1% | 43.50 ± 18.3% | not timed | not timed | 420.91 ± 0.1% | | 1.00 | 1.15 | 9.71 |
| imported/rsc/hard-1k | 27 | 13618.37 ± 0.5% | not timed | not timed | 11593.61 ± 0.2% | 36.68 ± 0.1% | not timed | not timed | 13613.33 ± 0.2% | | 1.00 | 1.17 | 371.23 |
| imported/rsc/hard-32k | 27 | 425241.37 ± 0.5% | not timed | not timed | 363952.61 ± 0.2% | 29.42 ± 0.1% | not timed | not timed | 425304.15 ± 1.0% | | 1.00 | 1.17 | 14452.93 |
| imported/rsc/hard-1mb | 51 | 8426785.73 ± 0.6% | not timed | not timed | 7284946.52 ± 0.2% | 29.49 ± 0.0% | not timed | not timed | 8291449.86 ± 0.5% | | 1.02 | 1.16 | 285732.13 |
| imported/rsc/reallyhard0-32 | 58 | 268.46 ± 2.6% | not timed | not timed | 222.73 ± 0.1% | 49.74 ± 7.5% | not timed | not timed | 268.42 ± 0.0% | | 1.00 | 1.21 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 586.27 ± 0.3% | not timed | not timed | 581.04 ± 0.1% | 40.60 ± 0.2% | not timed | not timed | 581.90 ± 0.4% | | 1.01 | 1.01 | 14.44 |
| imported/rsc/reallyhard0-32k | 27 | 603.55 ± 0.4% | not timed | not timed | 613.78 ± 0.1% | 29.38 ± 0.1% | not timed | not timed | 601.28 ± 0.9% | | 1.00 | 0.98 | 20.54 |
| imported/rsc/reallyhard0-1mb | 51 | 576.24 ± 0.4% | not timed | not timed | 616.37 ± 0.1% | 29.46 ± 0.1% | not timed | not timed | 570.41 ± 0.4% | | 1.01 | 0.93 | 19.56 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.80 ± 5.2% | not timed | not timed | 197.30 ± 0.0% | 61.21 ± 8.7% | not timed | not timed | 291.70 ± 2.1% | | 1.00 | 1.48 | 4.77 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6882.66 ± 0.1% | not timed | not timed | 5947.39 ± 0.1% | 34.34 ± 0.6% | not timed | not timed | 6908.55 ± 0.1% | | 1.00 | 1.16 | 200.43 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21735.50 ± 0.1% | not timed | not timed | 19242.50 ± 0.0% | 24.65 ± 1.7% | not timed | not timed | 21750.64 ± 0.1% | | 1.00 | 1.13 | 881.62 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21480.62 ± 2.4% | not timed | not timed | 19647.50 ± 0.8% | 24.94 ± 0.8% | not timed | not timed | 21427.41 ± 0.5% | | 1.00 | 1.09 | 861.33 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.76 ± 1.9% | not timed | not timed | 209.77 ± 0.3% | 60.14 ± 12.9% | not timed | not timed | 285.53 ± 1.8% | | 1.00 | 1.36 | 4.73 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5871.26 ± 0.1% | not timed | not timed | 6008.81 ± 0.1% | 34.05 ± 4.2% | not timed | not timed | 5875.27 ± 0.2% | | 1.00 | 0.98 | 172.42 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21201.00 ± 0.1% | not timed | not timed | 19297.53 ± 0.2% | 24.80 ± 2.2% | not timed | not timed | 21152.88 ± 0.1% | | 1.00 | 1.10 | 854.77 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21054.62 ± 0.7% | not timed | not timed | 19184.60 ± 1.6% | 25.21 ± 0.1% | not timed | not timed | 20976.11 ± 1.5% | | 1.00 | 1.10 | 835.00 |
| imported/sherlock/name-sherlock | 776 | 19693.43 ± 2.2% | not timed | not timed | 18741.19 ± 0.2% | 10152.64 ± 27.9% | not timed | not timed | 19733.08 ± 1.9% | | 1.00 | 1.05 | 1.94 |
| imported/sherlock/name-holmes | 2766 | 14431.54 ± 1.8% | not timed | not timed | 15608.61 ± 0.4% | 3063.35 ± 14.9% | not timed | not timed | 14623.93 ± 2.0% | | 0.99 | 0.92 | 4.71 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19641.39 ± 2.3% | not timed | not timed | 18655.28 ± 0.6% | 8082.73 ± 20.5% | not timed | not timed | 19677.15 ± 2.5% | | 1.00 | 1.05 | 2.43 |
| imported/sherlock/name-sherlock-casei | 816 | 15259.91 ± 0.2% | not timed | not timed | 4016.07 ± 0.2% | 32.44 ± 0.5% | not timed | not timed | 15266.84 ± 0.3% | | 1.00 | 3.80 | 470.45 |
| imported/sherlock/name-holmes-casei | 2802 | 9170.83 ± 2.9% | not timed | not timed | 3319.10 ± 0.1% | 37.26 ± 0.8% | not timed | not timed | 9201.65 ± 1.6% | | 1.00 | 2.76 | 246.11 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12145.06 ± 0.6% | not timed | not timed | 3953.77 ± 0.1% | 32.46 ± 0.2% | not timed | not timed | 12166.52 ± 0.2% | | 1.00 | 3.07 | 374.20 |
| imported/sherlock/name-whitespace | 1461 | 15369.03 ± 7.1% | not timed | not timed | 14611.36 ± 0.3% | 7118.99 ± 37.9% | not timed | not timed | 15396.49 ± 5.1% | | 1.00 | 1.05 | 2.16 |
| imported/sherlock/name-alt1 | 1142 | 11558.19 ± 0.4% | not timed | not timed | 16560.62 ± 1.3% | 4137.22 ± 21.6% | not timed | not timed | 11587.83 ± 2.8% | | 1.00 | 0.70 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8848.70 ± 0.3% | not timed | not timed | 3827.92 ± 0.1% | 31.21 ± 0.1% | not timed | not timed | 8848.14 ± 0.4% | | 1.00 | 2.31 | 283.52 |
| imported/sherlock/name-alt3 | 4507 | 5538.06 ± 0.4% | not timed | not timed | 3633.21 ± 0.2% | 9.96 ± 0.2% | not timed | not timed | 5551.13 ± 0.3% | | 1.00 | 1.52 | 556.26 |
| imported/sherlock/name-alt3-casei | 4593 | 1522.43 ± 1.6% | not timed | not timed | 285.67 ± 0.2% | 6.42 ± 0.2% | not timed | not timed | 1523.00 ± 1.3% | | 1.00 | 5.33 | 237.19 |
| imported/sherlock/name-alt4 | 3686 | 6383.53 ± 0.4% | not timed | not timed | 3780.40 ± 0.2% | 31.34 ± 0.3% | not timed | not timed | 6380.89 ± 0.1% | | 1.00 | 1.69 | 203.69 |
| imported/sherlock/name-alt4-casei | 4254 | 2788.97 ± 2.6% | not timed | not timed | 2588.46 ± 0.1% | 19.82 ± 0.1% | not timed | not timed | 2799.18 ± 1.3% | | 1.00 | 1.08 | 140.68 |
| imported/sherlock/name-alt5 | 4028 | 6333.70 ± 0.4% | not timed | not timed | 3746.99 ± 0.2% | 21.86 ± 0.2% | not timed | not timed | 6341.99 ± 0.2% | | 1.00 | 1.69 | 289.69 |
| imported/sherlock/name-alt5-casei | 4104 | 3494.05 ± 2.0% | not timed | not timed | 2209.72 ± 0.1% | 14.33 ± 0.1% | not timed | not timed | 3495.19 ± 1.0% | | 1.00 | 1.58 | 243.86 |
| imported/sherlock/no-match-uncommon | 0 | 21811.52 ± 0.3% | not timed | not timed | 19752.49 ± 0.2% | 37193.49 ± 0.5% | not timed | not timed | 21820.89 ± 0.2% | | 1.00 | 1.10 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19415.39 ± 0.4% | not timed | not timed | 19760.79 ± 0.2% | 1276.38 ± 1.3% | not timed | not timed | 19389.40 ± 0.6% | | 1.00 | 0.98 | 15.21 |
| imported/sherlock/no-match-really-common | 0 | 15174.78 ± 0.3% | not timed | not timed | 18951.61 ± 0.5% | 1277.12 ± 0.7% | not timed | not timed | 15203.16 ± 0.3% | | 1.00 | 0.80 | 11.88 |
| imported/sherlock/the-lower | 21654 | 2191.13 ± 1.0% | not timed | not timed | 2315.82 ± 0.4% | 240.37 ± 17.1% | not timed | not timed | 2198.23 ± 1.5% | | 1.00 | 0.95 | 9.12 |
| imported/sherlock/the-upper | 2223 | 11929.16 ± 2.0% | not timed | not timed | 13554.65 ± 0.7% | 2705.85 ± 2.0% | not timed | not timed | 12096.11 ± 1.9% | | 0.99 | 0.88 | 4.41 |
| imported/sherlock/the-casei | 23961 | 1905.98 ± 1.2% | not timed | not timed | 1321.18 ± 0.5% | 35.18 ± 36.7% | not timed | not timed | 1906.36 ± 0.5% | | 1.00 | 1.44 | 54.17 |
| imported/sherlock/everything-greedy | 581881 | 279.77 ± 0.4% | not timed | not timed | 165.72 ± 0.1% | 28.83 ± 35.4% | not timed | not timed | 279.41 ± 1.0% | | 1.00 | 1.69 | 9.70 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.75 ± 0.1% | not timed | not timed | 212.38 ± 0.3% | 32.94 ± 0.1% | not timed | not timed | 490.45 ± 0.1% | | 1.00 | 2.32 | 14.93 |
| imported/sherlock/letters | 447175 | 60.06 ± 0.7% | not timed | not timed | 33.27 ± 0.2% | 6.62 ± 21.3% | not timed | not timed | 59.82 ± 0.6% | | 1.00 | 1.81 | 9.08 |
| imported/sherlock/letters-upper | 14180 | 442.49 ± 1.3% | not timed | not timed | 370.65 ± 0.1% | 29.55 ± 22.0% | not timed | not timed | 445.08 ± 0.1% | | 0.99 | 1.19 | 14.97 |
| imported/sherlock/letters-lower | 432995 | 61.11 ± 1.0% | not timed | not timed | 33.85 ± 0.1% | 6.76 ± 47.4% | not timed | not timed | 61.14 ± 1.3% | | 1.00 | 1.80 | 9.04 |
| imported/sherlock/words | 447639 | 113.01 ± 1.4% | not timed | not timed | 82.88 ± 0.1% | 13.93 ± 25.0% | not timed | not timed | 113.42 ± 0.8% | | 1.00 | 1.36 | 8.11 |
| imported/sherlock/before-holmes | 4073 | 10299.24 ± 0.3% | not timed | not timed | 8446.46 ± 0.4% | 24.02 ± 1.0% | not timed | not timed | 10316.20 ± 0.4% | | 1.00 | 1.22 | 428.84 |
| imported/sherlock/before-after-holmes | 2593 | 9648.09 ± 0.8% | not timed | not timed | 9577.61 ± 0.2% | 23.62 ± 0.6% | not timed | not timed | 9745.43 ± 0.6% | | 0.99 | 1.01 | 408.54 |
| imported/sherlock/holmes-cochar-watson | 150 | 5225.71 ± 0.1% | not timed | not timed | 3429.34 ± 0.1% | 31.04 ± 0.1% | not timed | not timed | 5212.18 ± 0.2% | | 1.00 | 1.52 | 168.36 |
| imported/sherlock/holmes-coword-watson | 14309 | 1186.41 ± 6.0% | not timed | not timed | 1123.75 ± 0.1% | 6.76 ± 0.4% | not timed | not timed | 1189.94 ± 1.4% | | 1.00 | 1.06 | 175.58 |
| imported/sherlock/quotes | 14437 | 1450.53 ± 0.2% | not timed | not timed | 1759.99 ± 1.5% | 35.13 ± 0.1% | not timed | not timed | 1454.07 ± 0.2% | | 1.00 | 0.82 | 41.29 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17237.03 ± 0.6% | not timed | not timed | 16161.07 ± 0.3% | 36.76 ± 0.1% | not timed | not timed | 17267.90 ± 0.5% | | 1.00 | 1.07 | 468.92 |
| imported/sherlock/word-ending-n | 35297 | 472.08 ± 0.2% | not timed | not timed | 409.52 ± 0.1% | 23.47 ± 1.1% | not timed | not timed | 473.34 ± 0.3% | | 1.00 | 1.15 | 20.11 |
| imported/sherlock/repeated-class-negation | 2130 | 12584.25 ± 0.6% | not timed | not timed | 10743.20 ± 0.5% | 11.57 ± 0.1% | not timed | not timed | 12613.97 ± 1.0% | | 1.00 | 1.17 | 1087.67 |
| imported/sherlock/ing-suffix | 20547 | 561.46 ± 0.4% | not timed | not timed | 517.22 ± 0.1% | 28.72 ± 30.9% | not timed | not timed | 559.78 ± 1.4% | | 1.00 | 1.09 | 19.55 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1658.92 ± 0.5% | not timed | not timed | 2091.14 ± 0.4% | 20.56 ± 0.1% | not timed | not timed | 1659.55 ± 0.7% | | 1.00 | 0.79 | 80.68 |
| opt/accelerate/whole-line | 239963 | 458.25 ± 0.1% | not timed | not timed | 376.01 ± 0.3% | 92.30 ± 16.5% | not timed | not timed | 456.96 ± 0.3% | | 1.00 | 1.22 | 4.96 |
| opt/accelerate/non-dna | 16745 | 428.93 ± 0.9% | not timed | not timed | 402.29 ± 0.1% | 29.20 ± 16.1% | not timed | not timed | 431.41 ± 0.3% | | 0.99 | 1.07 | 14.69 |
| opt/backtrack/words-english | 40536 | 134.49 ± 1.2% | not timed | not timed | 97.81 ± 0.2% | 19.89 ± 6.8% | not timed | not timed | 134.57 ± 2.0% | | 1.00 | 1.38 | 6.76 |
| opt/fixed-length/too-small-ascii | 0 | 1335.44 ± 0.9% | not timed | not timed | 676.94 ± 2.3% | 80.14 ± 0.7% | not timed | not timed | 1346.10 ± 1.4% | | 0.99 | 1.97 | 16.66 |
| opt/fixed-length/too-big-ascii | 0 | 10396.12 ± 0.3% | not timed | not timed | 5809.20 ± 0.2% | 126.68 ± 0.7% | not timed | not timed | 10496.26 ± 0.4% | | 0.99 | 1.79 | 82.07 |
| opt/fixed-length/go33484-1 | 0 | 2004802.42 ± 0.5% | not timed | not timed | 1103555.02 ± 0.1% | 61601.04 ± 0.4% | not timed | not timed | 2000027.77 ± 0.6% | | 1.00 | 1.82 | 32.54 |
| opt/fixed-length/go33484-2 | 0 | 2012331.58 ± 0.6% | not timed | not timed | 1101839.89 ± 0.4% | 32515.42 ± 2.9% | not timed | not timed | 1998268.03 ± 0.8% | | 1.01 | 1.83 | 61.89 |
| opt/fixed-length/go33484-3 | 0 | 200918.37 ± 0.9% | not timed | not timed | 110215.81 ± 0.3% | 765.44 ± 0.3% | not timed | not timed | 199620.81 ± 1.1% | | 1.01 | 1.82 | 262.49 |
| opt/literal-alt/one-pattern | 1 | 560.53 ± 4.3% | not timed | not timed | 545.27 ± 0.2% | 0.39 ± 0.3% | not timed | not timed | 561.39 ± 1.7% | | 1.00 | 1.03 | 1437.91 |
| opt/onepass/fn-predicate | 916 | 380.89 ± 0.5% | not timed | not timed | 341.41 ± 0.1% | 199.35 ± 14.7% | not timed | not timed | 384.74 ± 0.7% | | 0.99 | 1.12 | 1.91 |
| opt/onepass/first-three-words-english | 35128 | 183.21 ± 10.3% | not timed | not timed | 203.31 ± 0.1% | 81.66 ± 10.5% | not timed | not timed | 185.63 ± 7.8% | | 0.99 | 0.90 | 2.24 |
| opt/prefilter/literal-english | 1 | 19765.34 ± 0.4% | not timed | not timed | 20147.13 ± 0.3% | 17695.68 ± 0.4% | not timed | not timed | 19749.54 ± 0.3% | | 1.00 | 0.98 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13618.75 ± 0.3% | not timed | not timed | 4318.77 ± 0.1% | 32.75 ± 0.1% | not timed | not timed | 13612.74 ± 0.1% | | 1.00 | 3.15 | 415.86 |
| opt/prefilter/literal-russian | 1 | 21455.84 ± 0.2% | not timed | not timed | 20020.87 ± 1.1% | 3325.71 ± 0.3% | not timed | not timed | 21487.21 ± 0.2% | | 1.00 | 1.07 | 6.45 |
| opt/prefilter/literal-casei-russian | 1 | 8590.43 ± 0.4% | not timed | not timed | 3893.29 ± 0.1% | 31.82 ± 0.4% | not timed | not timed | 8602.58 ± 0.1% | | 1.00 | 2.21 | 269.98 |
| opt/prefilter/rust-functions | 948 | 6801.46 ± 0.2% | not timed | not timed | 8984.13 ± 0.3% | 1878.50 ± 0.8% | not timed | not timed | 6810.38 ± 0.6% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29570461.49 ± 0.1% | not timed | not timed | 20836276.87 ± 0.1% | 50.21 ± 0.1% | not timed | not timed | 29518118.43 ± 0.1% | | 1.00 | 1.42 | 588898.22 |
| opt/reverse-inner/holmes | 2593 | 9635.70 ± 0.4% | not timed | not timed | 9535.06 ± 0.4% | 24.04 ± 1.4% | not timed | not timed | 9719.22 ± 0.4% | | 0.99 | 1.01 | 400.75 |
| opt/reverse-inner/email | 47 | 35863.39 ± 1.5% | not timed | not timed | 44895.70 ± 0.6% | 32.49 ± 0.0% | not timed | not timed | 36167.22 ± 1.8% | | 0.99 | 0.80 | 1103.89 |
| opt/reverse-inner/factored-prefix | 3542 | 593.46 ± 0.4% | not timed | not timed | 594.89 ± 0.1% | 12.55 ± 0.5% | not timed | not timed | 592.14 ± 0.9% | | 1.00 | 1.00 | 47.29 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20374.96 ± 0.2% | not timed | not timed | 616.45 ± 0.2% | 74.82 ± 0.1% | not timed | not timed | 20608.79 ± 0.0% | | 0.99 | 33.05 | 272.33 |
| opt/reverse-inner/no-quadratic-forward | 0 | 603.84 ± 6.5% | not timed | not timed | 288.94 ± 0.2% | 24.87 ± 0.1% | not timed | not timed | 668.14 ± 4.6% | | 0.90 | 2.09 | 24.28 |
| opt/reverse-suffix/holmes | 4073 | 10304.26 ± 0.3% | not timed | not timed | 8457.59 ± 0.1% | 23.84 ± 1.1% | not timed | not timed | 10317.56 ± 0.2% | | 1.00 | 1.22 | 432.29 |
| opt/reverse-suffix/no-quadratic | 0 | 20500.31 ± 0.5% | not timed | not timed | 616.64 ± 0.3% | 75.04 ± 0.1% | not timed | not timed | 20611.50 ± 0.2% | | 0.99 | 33.25 | 273.20 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.47 ± 10.0% | not timed | not timed | 134.67 ± 0.1% | 13.30 ± 15.2% | not timed | not timed | 159.00 ± 2.8% | | 1.01 | 1.19 | 12.07 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 156.76 ± 3.9% | not timed | not timed | 134.33 ± 0.2% | 13.18 ± 15.0% | not timed | not timed | 160.39 ± 0.2% | | 0.98 | 1.17 | 11.90 |
| reported/i1095-word-repetition/unicode-search | 512 | 203.53 ± 24.6% | not timed | not timed | 0.55 ± 0.1% | 112.35 ± 1.7% | not timed | not timed | 208.79 ± 23.2% | | 0.97 | 372.22 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.91 ± 0.3% | not timed | not timed | 295.12 ± 0.1% | 103.68 ± 7.9% | not timed | not timed | 322.06 ± 3.5% | | 1.00 | 1.09 | 3.10 |
| reported/i13-subset-regex/original-ascii | 4094 | 10219.60 ± 3.6% | not timed | not timed | 4470.58 ± 1.6% | 11.50 ± 0.2% | not timed | not timed | 10261.98 ± 1.3% | | 1.00 | 2.29 | 888.47 |
| reported/i13-subset-regex/original-unicode | 4094 | 10203.43 ± 1.3% | not timed | not timed | 251.37 ± 3.5% | 11.51 ± 0.1% | not timed | not timed | 10161.46 ± 1.3% | | 1.00 | 40.59 | 886.35 |
| reported/i13-subset-regex/big-ascii | 1955 | 9697.78 ± 2.4% | not timed | not timed | 67.90 ± 3.5% | 9.86 ± 0.1% | not timed | not timed | 9607.72 ± 3.3% | | 1.01 | 142.82 | 983.67 |
| reported/i13-subset-regex/big-unicode | 1955 | 9613.17 ± 3.0% | not timed | not timed | 12.22 ± 54.9% | 9.68 ± 0.1% | not timed | not timed | 9663.55 ± 3.1% | | 0.99 | 786.92 | 993.47 |
| reported/i13-subset-regex/huge-ascii | 55 | 9177.21 ± 3.2% | not timed | not timed | 11.02 ± 0.1% | 8.79 ± 0.0% | not timed | not timed | 9185.18 ± 3.6% | | 1.00 | 832.56 | 1044.53 |
| reported/i13-subset-regex/huge-unicode | 55 | 9147.60 ± 3.2% | not timed | not timed | 10.99 ± 0.3% | 8.78 ± 0.2% | not timed | not timed | 9192.47 ± 3.2% | | 1.00 | 832.36 | 1042.05 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.09 ± 0.1% | not timed | not timed | 11.10 ± 0.1% | 8.78 ± 1.1% | not timed | not timed | 6.05 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.08 ± 0.1% | not timed | not timed | 11.00 ± 0.3% | 8.76 ± 0.2% | not timed | not timed | 6.04 ± 0.1% | | 1.01 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 481.66 ± 0.2% | not timed | not timed | 104.45 ± 0.4% | 6.60 ± 0.3% | not timed | not timed | 479.88 ± 0.3% | | 1.00 | 4.61 | 72.94 |
| reported/i787-keywords/opt-ascii | 5674 | 481.38 ± 0.3% | not timed | not timed | 279.71 ± 0.2% | 10.34 ± 0.5% | not timed | not timed | 480.64 ± 0.2% | | 1.00 | 1.72 | 46.57 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.48 ± 0.1% | 0.05 ± 0.2% | not timed | not timed | 7.06 ± 0.1% | | 1.02 | 1.60 | 145.37 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.2% | 0.01 ± 0.2% | not timed | not timed | 3.42 ± 0.2% | | 1.01 | 1.25 | 269.57 |
| slow/quadratic-haystack-1x | 100 | 22.47 ± 7.0% | not timed | not timed | 10.05 ± 0.2% | 1.02 ± 12.4% | not timed | not timed | 22.59 ± 1.8% | | 1.00 | 2.24 | 22.12 |
| slow/quadratic-haystack-2x | 200 | 20.15 ± 1.9% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 13.2% | not timed | not timed | 20.23 ± 0.7% | | 1.00 | 3.63 | 36.94 |
| unicode/codepoints/any-one | 1112064 | 291.29 ± 0.4% | not timed | not timed | 177.78 ± 0.1% | 18.61 ± 29.8% | not timed | not timed | 291.99 ± 0.4% | | 1.00 | 1.64 | 15.66 |
| unicode/codepoints/any-all | 4382592 | 292.34 ± 0.6% | not timed | not timed | 247.34 ± 0.3% | 117.81 ± 0.1% | not timed | not timed | 291.72 ± 0.3% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.58 ± 0.3% | not timed | not timed | 616.86 ± 0.3% | 135.43 ± 0.4% | not timed | not timed | 603.06 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.33 ± 0.4% | not timed | not timed | 38.94 ± 0.2% | 3.94 ± 1.2% | not timed | not timed | 45.46 ± 0.3% | | 1.00 | 1.16 | 11.49 |
| unicode/overlapping-words/english | 6156 | 26.44 ± 3.4% | not timed | not timed | 6.18 ± 0.3% | 2.36 ± 0.6% | not timed | not timed | 26.25 ± 3.7% | | 1.01 | 4.28 | 11.22 |
| unicode/overlapping-words/russian | 5710 | 13.02 ± 6.8% | not timed | not timed | 5.35 ± 0.2% | 6.30 ± 8.8% | not timed | not timed | 12.80 ± 0.2% | | 1.02 | 2.43 | 2.07 |
| unicode/word/boundary-any-english | 450561 | 125.85 ± 7.6% | not timed | not timed | 82.89 ± 0.2% | 11.76 ± 22.1% | not timed | not timed | 125.81 ± 1.1% | | 1.00 | 1.52 | 10.70 |
| unicode/word/boundary-long-english | 3466 | 608.10 ± 0.3% | not timed | not timed | 607.17 ± 0.0% | 32.61 ± 0.9% | not timed | not timed | 607.36 ± 2.3% | | 1.00 | 1.00 | 18.65 |
| unicode/word/around-holmes-english | 27 | 18233.65 ± 0.9% | not timed | not timed | 19785.70 ± 0.2% | 22.16 ± 0.8% | not timed | not timed | 18260.38 ± 0.5% | | 1.00 | 0.92 | 822.70 |
| wild/bibleref/long | 874 | 568.21 ± 0.4% | not timed | not timed | 585.49 ± 0.1% | 6.82 ± 0.2% | not timed | not timed | 567.56 ± 0.1% | | 1.00 | 0.97 | 83.34 |
| wild/bibleref/short | 30 | 29.55 ± 2.0% | not timed | not timed | 31.88 ± 0.2% | 14.12 ± 11.4% | not timed | not timed | 29.70 ± 2.2% | | 0.99 | 0.93 | 2.09 |
| wild/bibleref/line | 874 | 397.05 ± 2.1% | not timed | not timed | 225.17 ± 0.1% | 9.13 ± 8.1% | not timed | not timed | 395.74 ± 0.2% | | 1.00 | 1.76 | 43.50 |
| wild/caddy/caddy | 6 | 415.21 ± 1.8% | not timed | not timed | 249.27 ± 1.5% | 68.21 ± 13.9% | not timed | not timed | 414.70 ± 1.4% | | 1.00 | 1.67 | 6.09 |
| wild/dot-star-capture/rust-src-tools | 6 | 1054.55 ± 0.7% | not timed | not timed | 345.53 ± 0.1% | 13.51 ± 0.2% | not timed | not timed | 1057.96 ± 0.6% | | 1.00 | 3.05 | 78.05 |
| wild/ruff/noqa | 84 | 444.27 ± 0.2% | not timed | not timed | 475.11 ± 0.2% | 19.65 ± 2.1% | not timed | not timed | 444.35 ± 0.1% | | 1.00 | 0.94 | 22.61 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.50 ± 0.5% | not timed | not timed | 705.24 ± 0.1% | 136.29 ± 11.2% | not timed | not timed | 979.97 ± 0.4% | | 1.00 | 1.39 | 7.18 |
| wild/ruff/string-quote-prefix | 2972 | 1412.26 ± 0.7% | not timed | not timed | 502.38 ± 0.3% | 315.31 ± 25.5% | not timed | not timed | 1410.70 ± 0.6% | | 1.00 | 2.81 | 4.48 |
| wild/ruff/space-around-operator | 1224378 | 226.23 ± 2.9% | not timed | not timed | 189.87 ± 0.0% | 18.20 ± 3.0% | not timed | not timed | 226.54 ± 2.0% | | 1.00 | 1.19 | 12.43 |
| wild/ruff/shebang | 282 | 1019.96 ± 0.4% | not timed | not timed | 329.42 ± 0.1% | 108.54 ± 11.5% | not timed | not timed | 1020.50 ± 0.4% | | 1.00 | 3.10 | 9.40 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13562.43 ± 0.1% | not timed | not timed | 13822.30 ± 0.4% | 6893.33 ± 1.0% | not timed | not timed | 13537.39 ± 0.2% | | 1.00 | 0.98 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12894.43 ± 0.3% | not timed | not timed | 13507.78 ± 0.4% | 6418.00 ± 0.3% | not timed | not timed | 12908.73 ± 0.2% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12685.85 ± 0.3% | not timed | not timed | 13699.87 ± 0.4% | 6618.59 ± 1.4% | not timed | not timed | 12712.06 ± 0.5% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9744.48 ± 0.2% | not timed | not timed | 13670.07 ± 0.4% | 6725.28 ± 0.5% | not timed | not timed | 9741.72 ± 0.3% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 461.33 ± 0.3% | not timed | not timed | 65.21 ± 0.2% | 2.21 ± 0.8% | not timed | not timed | 461.19 ± 0.5% | | 1.00 | 7.07 | 209.21 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 7.7% | not timed | not timed | 0.01 ± 0.7% | 0.01 ± 23.7% | not timed | not timed | 0.03 ± 1.7% | | 1.00 | 3.05 | 4.39 |
| dictionary/compile/english-15 | 1 | 0.34 ± 17.5% | not timed | not timed | 0.07 ± 0.7% | 0.11 ± 15.8% | not timed | not timed | 0.34 ± 2.9% | | 1.00 | 4.94 | 3.18 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 15.1% | not timed | not timed | 0.02 ± 1.0% | 34.85 ± 2.0% | not timed | not timed | 0.23 ± 0.7% | | 1.00 | 12.30 | 0.0067 |
| reported/i1095-word-repetition/ascii-compile | 1 | 48.05 ± 22.3% | not timed | not timed | 11.56 ± 0.9% | 59.44 ± 22.8% | not timed | not timed | 47.92 ± 21.7% | | 1.00 | 4.16 | 0.81 |
| reported/i787-keywords/compile | 1 | 36.36 ± 5.2% | not timed | not timed | 2.14 ± 1.2% | 16.49 ± 37.3% | not timed | not timed | 36.19 ± 2.7% | | 1.00 | 16.96 | 2.21 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 424.72 ± 2.8% | not timed | not timed | 126.24 ± 0.2% | 563.20 ± 24.9% | not timed | not timed | 431.69 ± 4.6% | | 0.98 | 3.36 | 0.75 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.43 ± 2.4% | not timed | not timed | 4.15 ± 0.3% | 43.34 ± 14.7% | not timed | not timed | 49.73 ± 2.8% | | 0.99 | 11.91 | 1.14 |
| unicode/compile/one-letter | 53 | 6.44 ± 14.0% | not timed | not timed | 4.55 ± 0.8% | 64.30 ± 7.3% | not timed | not timed | 6.61 ± 9.5% | | 0.97 | 1.41 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.04 ± 13.6% | not timed | not timed | 0.10 ± 0.5% | 65.36 ± 13.4% | not timed | not timed | 1.06 ± 20.1% | | 0.99 | 10.58 | 0.0160 |
| unicode/compile/fifty-letters-ascii | 1 | 243.74 ± 14.1% | not timed | not timed | 51.82 ± 0.8% | 200.50 ± 17.1% | not timed | not timed | 247.32 ± 4.0% | | 0.99 | 4.70 | 1.22 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 372.22 ± 18.9% | not timed | not timed | 47.16 ± 0.6% | 698.98 ± 17.7% | not timed | not timed | 376.86 ± 25.1% | | 0.99 | 7.89 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 682.24 ± 21.2% | not timed | not timed | 144.96 ± 0.2% | 650.20 ± 26.6% | not timed | not timed | 688.18 ± 8.0% | | 0.99 | 4.71 | 1.05 |
| unicode/compile/negated-class-matches-codepoint | 1 | 338.56 ± 9.5% | not timed | not timed | 50.69 ± 0.4% | 1218.78 ± 26.6% | not timed | not timed | 340.42 ± 1.4% | | 0.99 | 6.68 | 0.28 |
| wild/bibleref/compile | 3 | 5.75 ± 23.4% | not timed | not timed | 1.94 ± 0.4% | 32.14 ± 16.8% | not timed | not timed | 5.92 ± 22.3% | | 0.97 | 2.97 | 0.18 |
| wild/url/compile | 1 | 0.49 ± 14.9% | not timed | not timed | 0.14 ± 0.9% | 0.45 ± 8.7% | not timed | not timed | 0.55 ± 14.8% | | 0.88 | 3.39 | 1.09 |

