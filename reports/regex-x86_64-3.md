# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1018-aws |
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
| literal: a word | 217 | 35578.86 ± 0.4% | 11831.84 ± 1.3% | 38.82 ± 2.6% | 32055.85 ± 0.5% | 12428.22 ± 3.6% | 14.65 ± 1.3% | 112.79 ± 0.5% | 35628.29 ± 0.4% | 3.01 | 1.00 | 1.11 | 2.86 |
| literal: a word that is not there | 0 | 41536.89 ± 0.3% | 10541.47 ± 1.0% | 39.11 ± 2.6% | 35428.25 ± 0.4% | 39454.91 ± 0.5% | 14.32 ± 1.0% | 109.32 ± 1.2% | 41501.51 ± 1.0% | 3.94 | 1.00 | 1.17 | 1.05 |
| literal: one of four words | 661 | 13536.30 ± 0.7% | 1788.67 ± 0.8% | 21.66 ± 0.6% | 9660.03 ± 1.1% | 29.05 ± 2.0% | 4.28 ± 1.1% | 8.57 ± 2.2% | 13612.33 ± 1.5% | 7.57 | 0.99 | 1.40 | 466.01 |
| literal: a word in any case | 217 | 30209.46 ± 1.0% | 1903.51 ± 0.7% | 27.80 ± 0.6% | 9953.89 ± 0.7% | 58.20 ± 0.9% | refused | differs | 30202.26 ± 1.0% | 15.87 | 1.00 | 3.03 | 519.07 |
| literal: an href attribute | 33 | 28274.51 ± 0.4% | 642.19 ± 0.6% | 34.13 ± 1.4% | 28698.93 ± 0.5% | 2560.49 ± 6.8% | 10.46 ± 2.2% | 100.71 ± 1.1% | 28199.91 ± 6.2% | 44.03 | 1.00 | 0.99 | 11.04 |
| literal: a word, second text | 123 | 36417.67 ± 1.8% | 4755.82 ± 0.7% | 38.21 ± 2.2% | 31980.05 ± 1.6% | 9101.52 ± 5.8% | 18.99 ± 0.7% | 97.97 ± 0.8% | 36536.57 ± 1.2% | 7.66 | 1.00 | 1.14 | 4.00 |
| class: two capitalized words | 1331 | 1088.05 ± 0.8% | 637.59 ± 0.3% | 35.99 ± 1.1% | 607.44 ± 0.4% | 48.51 ± 0.6% | 12.44 ± 0.0% | 81.93 ± 2.2% | 1087.11 ± 0.1% | 1.71 | 1.00 | 1.79 | 22.43 |
| class: a word that ends in ing | 3399 | 607.88 ± 0.9% | 609.03 ± 0.8% | 24.01 ± 0.5% | 569.22 ± 0.8% | 35.06 ± 7.0% | 7.01 ± 0.3% | 22.57 ± 0.4% | 608.74 ± 0.4% | 1.00 | 1.00 | 1.07 | 17.34 |
| class: a word in capitals | 2332 | 1581.26 ± 1.2% | 649.52 ± 1.2% | 38.23 ± 0.6% | 604.06 ± 0.3% | 52.65 ± 13.2% | 15.01 ± 0.4% | 101.79 ± 4.0% | 1583.30 ± 0.5% | 2.43 | 1.00 | 2.62 | 30.04 |
| class: a number | 8288 | 3146.83 ± 1.1% | 897.30 ± 0.6% | 36.21 ± 1.5% | 2128.93 ± 0.5% | 52.84 ± 8.4% | 0.42 ± 0.6% | 74.51 ± 0.7% | 3132.26 ± 1.6% | 3.51 | 1.00 | 1.48 | 59.56 |
| class: two capitalized words, second text | 5359 | 546.11 ± 0.4% | 552.10 ± 0.8% | 32.77 ± 0.1% | 506.44 ± 0.4% | 39.64 ± 14.3% | 16.33 ± 0.3% | 75.48 ± 0.5% | 546.26 ± 0.5% | 0.99 | 1.00 | 1.08 | 13.78 |
| other: a word between two words | 6104 | 877.03 ± 1.4% | 637.92 ± 0.8% | 32.26 ± 1.4% | 878.51 ± 0.5% | 134.11 ± 14.4% | 9.59 ± 0.7% | 87.77 ± 0.6% | 877.45 ± 0.4% | 1.37 | 1.00 | 1.00 | 6.54 |
| other: a number before a unit, second text | 1481 | 9467.08 ± 0.6% | 1215.00 ± 2.3% | 36.65 ± 1.1% | 9309.35 ± 0.8% | 49.00 ± 18.5% | 17.05 ± 0.3% | 80.32 ± 1.0% | 9481.66 ± 1.8% | 7.79 | 1.00 | 1.02 | 193.19 |
| other: a heading's start tag | 110 | 20385.87 ± 0.1% | 787.61 ± 0.1% | 37.85 ± 1.8% | 2665.27 ± 1.3% | 1911.08 ± 1.4% | 13.17 ± 0.4% | 118.60 ± 0.9% | 20441.04 ± 0.1% | 25.88 | 1.00 | 7.65 | 10.67 |
| other: a whole word | 217 | 26890.74 ± 0.1% | 640.97 ± 0.2% | 36.49 ± 1.6% | 25639.54 ± 0.3% | 60.28 ± 0.4% | 12.49 ± 0.2% | 67.41 ± 0.5% | 26902.36 ± 0.2% | 41.95 | 1.00 | 1.05 | 446.13 |
| other: a line's first word, second text | 3716 | 2673.89 ± 1.5% | 631.21 ± 0.0% | 38.82 ± 0.2% | 2458.70 ± 0.5% | 81.65 ± 2.9% | refused | refused | 2679.96 ± 1.2% | 4.24 | 1.00 | 1.09 | 32.75 |
| other: fourteen octets before an x | 87 | 32212.95 ± 0.4% | 297.23 ± 5.6% | 9.59 ± 0.8% | 4168.06 ± 2.6% | 11.65 ± 0.9% | differs | 19.19 ± 0.5% | 32159.60 ± 0.4% | 108.38 | 1.00 | 7.73 | 2764.05 |
| other: a Greek word | 21815 | 627.94 ± 0.7% | 482.36 ± 0.3% | 48.62 ± 0.9% | 312.47 ± 0.3% | 61.49 ± 17.8% | differs | refused | 629.27 ± 0.5% | 1.30 | 1.00 | 2.01 | 10.21 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 32.15 ± 0.4% | 32.11 ± 0.5% | 1.24 ± 1.0% | 21.52 ± 0.2% | 3.22 ± 0.4% | differs | 4.78 ± 0.9% | 32.18 ± 0.4% | 1.00 | 1.00 | 1.49 | 10.00 |
| a UUID | 32895 | 30.33 ± 0.4% | 30.39 ± 0.3% | 0.96 ± 0.2% | 16.50 ± 0.1% | 3.23 ± 0.8% | 0.71 ± 0.1% | 3.84 ± 0.5% | 30.38 ± 0.2% | 1.00 | 1.00 | 1.84 | 9.38 |
| an IPv4 address | 33176 | 40.14 ± 0.5% | 40.04 ± 0.3% | 2.64 ± 0.5% | 31.61 ± 0.3% | 8.12 ± 0.5% | differs | 4.73 ± 1.2% | 40.01 ± 0.4% | 1.00 | 1.00 | 1.27 | 4.94 |
| a date and time | 32954 | 40.30 ± 1.5% | 40.58 ± 2.0% | 1.97 ± 2.9% | 23.97 ± 0.2% | 10.22 ± 1.0% | 1.31 ± 0.3% | 8.47 ± 0.2% | 40.40 ± 1.9% | 0.99 | 1.00 | 1.68 | 3.94 |
| a field path | 32606 | 34.57 ± 0.3% | 34.56 ± 0.4% | 1.41 ± 0.5% | 24.84 ± 0.3% | 3.71 ± 0.1% | differs | 3.12 ± 0.3% | 34.54 ± 0.3% | 1.00 | 1.00 | 1.39 | 9.32 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.74 ± 1.3% | 12.75 ± 1.6% | 12.72 ± 1.2% | 14.47 ± 1.6% | 6.67 ± 3.6% | 1.04 ± 0.5% | none | 12.70 ± 1.4% | 1.00 | 1.00 | 0.88 | 1.91 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 283.37 ± 2.0% | 284.70 ± 1.3% | 332.13 ± 0.3% | 116.01 ± 0.8% | 262.07 ± 1.4% | 692.80 ± 1.5% | 3596.99 ± 3.0% | 282.33 ± 6.1% | 1.00 | 1.00 | 2.44 | 1.08 |
| a UUID | 62 | 181.44 ± 0.7% | 181.08 ± 0.8% | 201.09 ± 1.2% | 60.39 ± 1.8% | 116.98 ± 11.3% | 253.05 ± 2.7% | 4487.60 ± 0.6% | 181.44 ± 1.1% | 1.00 | 1.00 | 3.00 | 1.55 |
| an IPv4 address | 29 | 534.67 ± 0.4% | 536.12 ± 0.3% | 730.92 ± 0.7% | 100.76 ± 0.9% | 155.87 ± 1.5% | 433.96 ± 0.7% | 8653.31 ± 1.8% | 535.61 ± 0.8% | 1.00 | 1.00 | 5.31 | 3.43 |
| a date and time | 56 | 378.86 ± 3.9% | 378.82 ± 4.0% | 467.18 ± 0.3% | 97.10 ± 0.5% | 165.89 ± 3.0% | 454.60 ± 1.7% | 4821.37 ± 1.0% | 379.21 ± 0.5% | 1.00 | 1.00 | 3.90 | 2.28 |
| a field path | 39 | 285.84 ± 0.3% | 286.29 ± 0.3% | 333.91 ± 0.4% | 105.36 ± 1.7% | 246.16 ± 1.7% | 716.07 ± 2.9% | 4627.67 ± 2.8% | 286.14 ± 0.1% | 1.00 | 1.00 | 2.71 | 1.16 |
| literal: a word | 7 | 797.53 ± 4.7% | 859.69 ± 0.4% | 1434.99 ± 0.3% | 724.61 ± 5.2% | 813.66 ± 10.5% | 1464.40 ± 0.7% | 32653.25 ± 2.4% | 798.60 ± 0.3% | 0.93 | 1.00 | 1.10 | 0.98 |
| literal: a word that is not there | 8 | 758.33 ± 0.2% | 821.26 ± 0.2% | 1333.23 ± 2.4% | 669.82 ± 0.4% | 769.89 ± 4.4% | 1364.68 ± 1.0% | 31524.43 ± 2.4% | 758.48 ± 4.4% | 0.92 | 1.00 | 1.13 | 0.98 |
| literal: one of four words | 26 | 296.28 ± 2.0% | 459.17 ± 2.6% | 586.35 ± 0.2% | 51.71 ± 3.0% | 302.72 ± 0.9% | 507.85 ± 3.7% | 15047.03 ± 0.6% | 296.71 ± 0.4% | 0.65 | 1.00 | 5.73 | 0.98 |
| literal: a word in any case | 11 | 553.81 ± 0.5% | 591.64 ± 0.3% | 830.42 ± 0.4% | 17.79 ± 1.1% | 853.80 ± 10.3% | refused | 24901.99 ± 2.4% | 555.14 ± 0.8% | 0.94 | 1.00 | 31.14 | 0.65 |
| literal: an href attribute | 12 | 423.45 ± 0.5% | 437.13 ± 0.3% | 563.54 ± 0.8% | 50.41 ± 0.2% | 618.44 ± 1.3% | 1179.22 ± 0.2% | 23949.09 ± 2.4% | 423.06 ± 0.5% | 0.97 | 1.00 | 8.40 | 0.68 |
| literal: a word, second text | 10 | 688.63 ± 3.4% | 757.14 ± 0.2% | 1171.50 ± 0.6% | 606.65 ± 0.4% | 676.90 ± 19.8% | 1192.42 ± 1.0% | 28369.41 ± 1.1% | 691.35 ± 0.3% | 0.91 | 1.00 | 1.14 | 1.02 |
| class: two capitalized words | 23 | 590.65 ± 0.7% | 638.15 ± 0.3% | 918.52 ± 0.4% | 134.98 ± 0.5% | 627.97 ± 8.7% | 1132.45 ± 1.1% | 7174.65 ± 1.6% | 591.77 ± 0.4% | 0.93 | 1.00 | 4.38 | 0.94 |
| class: a word that ends in ing | 9 | 725.90 ± 0.4% | 823.38 ± 3.7% | 1403.83 ± 0.3% | 173.19 ± 0.7% | 932.94 ± 1.5% | 1707.37 ± 0.7% | 19361.31 ± 1.4% | 727.13 ± 0.5% | 0.88 | 1.00 | 4.19 | 0.78 |
| class: a word in capitals | 16 | 667.99 ± 3.8% | 722.29 ± 4.2% | 1156.38 ± 0.7% | 181.90 ± 2.2% | 937.71 ± 13.2% | 1592.35 ± 4.4% | 9193.78 ± 0.8% | 667.81 ± 4.6% | 0.92 | 1.00 | 3.67 | 0.71 |
| class: a number | 6 | 825.52 ± 2.0% | 913.50 ± 0.2% | 1725.37 ± 0.4% | 44.18 ± 1.2% | 1736.97 ± 9.7% | 2998.80 ± 2.2% | 28135.75 ± 0.7% | 826.20 ± 0.2% | 0.90 | 1.00 | 18.69 | 0.48 |
| class: two capitalized words, second text | 23 | 590.89 ± 1.0% | 638.08 ± 0.7% | 917.48 ± 0.4% | 136.29 ± 1.7% | 631.29 ± 1.8% | 1098.83 ± 1.1% | 7128.47 ± 2.2% | 591.32 ± 0.2% | 0.93 | 1.00 | 4.34 | 0.94 |
| other: a word between two words | 13 | 676.02 ± 0.4% | 703.10 ± 0.3% | 1063.05 ± 1.6% | 184.87 ± 1.5% | 627.17 ± 3.3% | 1224.25 ± 0.8% | 16515.56 ± 6.7% | 675.53 ± 0.3% | 0.96 | 1.00 | 3.66 | 1.08 |
| other: a number before a unit, second text | 15 | 511.93 ± 0.7% | 568.75 ± 0.3% | 807.14 ± 0.5% | 41.64 ± 0.7% | 790.05 ± 0.6% | 1380.89 ± 1.1% | 16855.97 ± 1.2% | 512.94 ± 0.6% | 0.90 | 1.00 | 12.30 | 0.65 |
| other: a heading's start tag | 13 | 445.67 ± 0.5% | 452.95 ± 1.0% | 593.37 ± 0.7% | 48.40 ± 0.4% | 770.91 ± 9.1% | 1328.39 ± 0.9% | 20464.34 ± 2.1% | 445.65 ± 0.5% | 0.98 | 1.00 | 9.21 | 0.58 |
| other: a whole word | 11 | 709.20 ± 0.4% | 750.29 ± 1.0% | 1173.00 ± 1.5% | 158.86 ± 1.0% | 729.84 ± 1.1% | 1239.83 ± 1.0% | 28352.87 ± 2.1% | 707.35 ± 1.1% | 0.95 | 1.00 | 4.46 | 0.97 |
| other: a line's first word, second text | 17 | 683.55 ± 0.6% | 729.93 ± 1.2% | 1157.06 ± 0.8% | 171.41 ± 0.3% | 881.39 ± 0.9% | refused | refused | 683.65 ± 0.3% | 0.94 | 1.00 | 3.99 | 0.78 |
| other: fourteen octets before an x | 16 | 110.33 ± 1.5% | 165.13 ± 1.7% | 186.88 ± 1.1% | 18.70 ± 1.2% | 551.27 ± 1.5% | 591.67 ± 2.0% | 15293.56 ± 1.2% | 110.76 ± 0.6% | 0.67 | 1.00 | 5.90 | 0.20 |
| other: a Greek word | 8 | 580.68 ± 0.9% | 794.27 ± 4.7% | 1418.27 ± 1.2% | 61.39 ± 1.5% | 1718.93 ± 3.6% | 2843.08 ± 1.0% | refused | 579.53 ± 1.3% | 0.73 | 1.00 | 9.46 | 0.34 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 38053.76 ± 1.0% | not timed | not timed | 28012.02 ± 0.6% | 2748.83 ± 10.7% | not timed | not timed | 38079.61 ± 0.9% | | 1.00 | 1.36 | 13.84 |
| 01-literal/sherlock-casei-en | 522 | 30101.89 ± 1.2% | not timed | not timed | 8466.79 ± 0.8% | 40.11 ± 8.2% | not timed | not timed | 30066.40 ± 1.8% | | 1.00 | 3.56 | 750.56 |
| 01-literal/sherlock-ru | 724 | 35619.85 ± 0.6% | not timed | not timed | 27869.39 ± 0.7% | 1595.08 ± 3.7% | not timed | not timed | 35033.72 ± 1.0% | | 1.02 | 1.28 | 22.33 |
| 01-literal/sherlock-casei-ru | 746 | 11345.97 ± 1.4% | not timed | not timed | 6469.39 ± 1.5% | 42.74 ± 1.5% | not timed | not timed | 11347.18 ± 1.9% | | 1.00 | 1.75 | 265.45 |
| 01-literal/sherlock-zh | 30 | 39966.36 ± 0.7% | not timed | not timed | 34403.08 ± 0.6% | 1600.30 ± 2.0% | not timed | not timed | 39895.69 ± 0.3% | | 1.00 | 1.16 | 24.97 |
| 02-literal-alternate/sherlock-en | 714 | 12450.46 ± 0.9% | not timed | not timed | 9419.45 ± 0.4% | 22.45 ± 0.6% | not timed | not timed | 12468.19 ± 0.9% | | 1.00 | 1.32 | 554.68 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2262.73 ± 1.0% | not timed | not timed | 2310.71 ± 0.6% | 13.72 ± 6.2% | not timed | not timed | 2264.41 ± 1.4% | | 1.00 | 0.98 | 164.91 |
| 02-literal-alternate/sherlock-ru | 899 | 9641.48 ± 3.1% | not timed | not timed | 5090.08 ± 0.2% | 28.94 ± 0.5% | not timed | not timed | 9634.51 ± 3.2% | | 1.00 | 1.89 | 333.17 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2356.14 ± 1.0% | not timed | not timed | 1255.96 ± 0.1% | 11.85 ± 0.3% | not timed | not timed | 2358.18 ± 0.9% | | 1.00 | 1.88 | 198.87 |
| 02-literal-alternate/sherlock-zh | 207 | 16934.33 ± 0.2% | not timed | not timed | 10780.08 ± 0.2% | 41.71 ± 1.1% | not timed | not timed | 16933.74 ± 0.2% | | 1.00 | 1.57 | 405.99 |
| 03-date/ascii | 111817 | 149.56 ± 0.4% | not timed | not timed | 110.75 ± 0.9% | 0.27 ± 3.2% | not timed | not timed | 150.40 ± 1.9% | | 0.99 | 1.35 | 563.77 |
| 04-ruff-noqa/real | 84 | 572.46 ± 0.2% | not timed | not timed | 571.72 ± 0.3% | 25.72 ± 0.7% | not timed | not timed | 571.94 ± 0.5% | | 1.00 | 1.00 | 22.26 |
| 04-ruff-noqa/tweaked | 44 | 909.65 ± 3.7% | not timed | not timed | 567.53 ± 0.5% | 368.92 ± 6.0% | not timed | not timed | 900.51 ± 4.9% | | 1.01 | 1.60 | 2.47 |
| 05-lexer-veryl/single | 124800 | 5.00 ± 0.9% | not timed | not timed | 5.68 ± 0.5% | 0.27 ± 5.1% | not timed | not timed | 5.07 ± 4.2% | | 0.99 | 0.88 | 18.51 |
| 06-cloud-flare-redos/original | 107 | 523.30 ± 0.9% | not timed | not timed | 261.98 ± 1.2% | 32.12 ± 0.6% | not timed | not timed | 523.29 ± 0.8% | | 1.00 | 2.00 | 16.29 |
| 06-cloud-flare-redos/simplified-short | 102 | 454.82 ± 0.8% | not timed | not timed | 266.36 ± 0.8% | 34.94 ± 3.4% | not timed | not timed | 452.11 ± 6.1% | | 1.01 | 1.71 | 13.02 |
| 06-cloud-flare-redos/simplified-long | 10000 | 613.94 ± 1.8% | not timed | not timed | 279.75 ± 0.2% | 38.10 ± 11.6% | not timed | not timed | 611.66 ± 2.5% | | 1.00 | 2.19 | 16.11 |
| 07-unicode-character-data/parse-line | 558784 | 234.20 ± 7.8% | not timed | not timed | 205.78 ± 0.8% | 53.34 ± 1.2% | not timed | not timed | 266.56 ± 1.2% | | 0.88 | 1.14 | 4.39 |
| 08-words/all-english | 56691 | 136.74 ± 1.3% | not timed | not timed | 93.88 ± 0.5% | 13.97 ± 5.1% | not timed | not timed | 136.69 ± 0.9% | | 1.00 | 1.46 | 9.78 |
| 08-words/long-english | 839 | 654.63 ± 0.7% | not timed | not timed | 625.14 ± 1.2% | 37.82 ± 2.0% | not timed | not timed | 655.67 ± 0.8% | | 1.00 | 1.05 | 17.31 |
| 09-aws-keys/full | 0 | 1169.97 ± 1.0% | not timed | not timed | 572.35 ± 1.1% | 80.48 ± 4.5% | not timed | not timed | 1169.91 ± 1.3% | | 1.00 | 2.04 | 14.54 |
| 09-aws-keys/quick | 0 | 1117.29 ± 4.1% | not timed | not timed | 897.10 ± 1.8% | 403.23 ± 5.5% | not timed | not timed | 1112.60 ± 3.4% | | 1.00 | 1.25 | 2.77 |
| 10-bounded-repeat/letters-en | 1833 | 633.79 ± 1.5% | not timed | not timed | 547.43 ± 3.0% | 23.83 ± 0.3% | not timed | not timed | 630.11 ± 1.1% | | 1.01 | 1.16 | 26.59 |
| 10-bounded-repeat/letters-ru | 3475 | 530.88 ± 3.1% | not timed | not timed | 491.09 ± 1.2% | 26.93 ± 12.8% | not timed | not timed | 533.86 ± 3.7% | | 0.99 | 1.08 | 19.71 |
| 10-bounded-repeat/context | 53 | 119.76 ± 2.9% | not timed | not timed | 73.35 ± 4.4% | 24.10 ± 1.8% | not timed | not timed | 121.31 ± 2.8% | | 0.99 | 1.63 | 4.97 |
| 10-bounded-repeat/capitals | 11 | 670.41 ± 7.8% | not timed | not timed | 636.85 ± 1.3% | 44.34 ± 1.0% | not timed | not timed | 670.54 ± 7.8% | | 1.00 | 1.05 | 15.12 |
| 11-unstructured-to-json/extract | 600 | 85.36 ± 1.0% | not timed | not timed | 80.79 ± 0.5% | 63.72 ± 1.1% | not timed | not timed | 85.89 ± 1.0% | | 0.99 | 1.06 | 1.34 |
| 12-dictionary/single | 1 | 569.70 ± 2.0% | not timed | not timed | 547.98 ± 0.6% | 0.51 ± 0.4% | not timed | not timed | 572.84 ± 1.4% | | 0.99 | 1.04 | 1123.36 |
| 14-quadratic/1x | 100 | 30.41 ± 0.5% | not timed | not timed | 13.51 ± 0.4% | 1.17 ± 1.4% | not timed | not timed | 30.47 ± 10.6% | | 1.00 | 2.25 | 25.97 |
| 14-quadratic/2x | 200 | 27.67 ± 1.4% | not timed | not timed | 6.55 ± 0.6% | 0.65 ± 4.1% | not timed | not timed | 27.70 ± 0.8% | | 1.00 | 4.22 | 42.57 |
| 14-quadratic/10x | 1000 | 14.43 ± 1.1% | not timed | not timed | 1.28 ± 0.2% | 0.15 ± 1.6% | not timed | not timed | 14.43 ± 0.7% | | 1.00 | 11.23 | 95.93 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.39 ± 1.2% | not timed | not timed | 0.45 ± 0.7% | 0.65 ± 2.8% | not timed | not timed | 1.39 ± 0.8% | | 1.00 | 3.12 | 2.14 |
| 04-ruff-noqa/compile-real | 1 | 142.41 ± 7.6% | not timed | not timed | 15.80 ± 1.0% | 174.70 ± 1.0% | not timed | not timed | 142.78 ± 0.8% | | 1.00 | 9.02 | 0.82 |
| 05-lexer-veryl/compile-single | 1 | 18.23 ± 2.0% | not timed | not timed | 3.04 ± 3.7% | 7.66 ± 2.8% | not timed | not timed | 18.37 ± 1.9% | | 0.99 | 6.00 | 2.38 |
| 07-unicode-character-data/compile | 1 | 151.93 ± 7.0% | not timed | not timed | 32.17 ± 0.8% | 43.61 ± 1.7% | not timed | not timed | 152.10 ± 2.5% | | 1.00 | 4.72 | 3.48 |
| 09-aws-keys/compile-full | 1 | 59.63 ± 2.0% | not timed | not timed | 9.00 ± 5.9% | 27.63 ± 3.8% | not timed | not timed | 59.49 ± 4.4% | | 1.00 | 6.63 | 2.16 |
| 09-aws-keys/compile-quick | 1 | 223.11 ± 1.1% | not timed | not timed | 60.24 ± 0.9% | 161.72 ± 3.0% | not timed | not timed | 225.53 ± 0.7% | | 0.99 | 3.70 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 61.65 ± 1.4% | not timed | not timed | 14.36 ± 0.8% | 20.14 ± 2.9% | not timed | not timed | 61.95 ± 0.5% | | 1.00 | 4.29 | 3.06 |
| 10-bounded-repeat/compile-capitals | 1 | 87.62 ± 0.8% | not timed | not timed | 10.87 ± 0.6% | 29.06 ± 2.2% | not timed | not timed | 88.60 ± 0.7% | | 0.99 | 8.06 | 3.02 |
| 11-unstructured-to-json/compile | 1 | 229.12 ± 1.2% | not timed | not timed | 49.70 ± 1.1% | 80.41 ± 3.7% | not timed | not timed | 230.68 ± 0.6% | | 0.99 | 4.61 | 2.85 |
| 12-dictionary/compile-single | 1 | 0.37 ± 2.5% | not timed | not timed | 0.08 ± 0.9% | 0.11 ± 15.3% | not timed | not timed | 0.37 ± 4.4% | | 0.99 | 4.57 | 3.18 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.59 ± 4.0% | not timed | not timed | 7.58 ± 0.9% | 0.74 ± 20.2% | not timed | not timed | 6.71 ± 2.3% | | 0.98 | 0.87 | 8.90 |
| dictionary/search/english-10 | 690 | 425.45 ± 7.2% | not timed | not timed | 130.95 ± 1.4% | 0.01 ± 0.8% | not timed | not timed | 422.76 ± 6.2% | | 1.01 | 3.25 | 67744.20 |
| dictionary/search/english-15 | 15 | 567.90 ± 3.4% | not timed | not timed | 544.92 ± 0.3% | 0.50 ± 0.8% | not timed | not timed | 571.79 ± 1.5% | | 0.99 | 1.04 | 1136.28 |
| folly/awyer-inn-busted | 1 | 23081.37 ± 0.7% | not timed | not timed | 134.59 ± 0.6% | 55.60 ± 0.9% | not timed | not timed | 23100.17 ± 0.4% | | 1.00 | 171.50 | 415.15 |
| folly/literal-never-match-rare | 0 | 28114.11 ± 0.5% | not timed | not timed | 26271.12 ± 0.6% | 28242.63 ± 1.0% | not timed | not timed | 28061.32 ± 0.4% | | 1.00 | 1.07 | 1.00 |
| folly/literal-never-match-frequent | 0 | 18305.74 ± 0.3% | not timed | not timed | 26198.22 ± 6.3% | 2563.93 ± 0.3% | not timed | not timed | 18311.12 ± 0.4% | | 1.00 | 0.70 | 7.14 |
| folly/literal-never-match-tricksy | 1 | 24322.47 ± 0.7% | not timed | not timed | 5679.81 ± 5.4% | 1612.46 ± 0.2% | not timed | not timed | 24218.05 ± 5.8% | | 1.00 | 4.28 | 15.08 |
| grep/every-line | 239963 | 1391.10 ± 2.8% | not timed | not timed | 935.17 ± 1.5% | 392.84 ± 23.8% | not timed | not timed | 1408.28 ± 2.4% | | 0.99 | 1.49 | 3.54 |
| grep/long-words-ascii | 5073 | 611.63 ± 0.4% | not timed | not timed | 514.32 ± 0.5% | 52.79 ± 6.9% | not timed | not timed | 611.68 ± 1.2% | | 1.00 | 1.19 | 11.59 |
| imported/leipzig/twain | 811 | 26905.06 ± 1.8% | not timed | not timed | 25501.18 ± 0.7% | 11999.15 ± 9.4% | not timed | not timed | 26894.40 ± 0.9% | | 1.00 | 1.06 | 2.24 |
| imported/leipzig/twain-insensitive | 965 | 13595.64 ± 2.3% | not timed | not timed | 7055.86 ± 0.6% | 53.16 ± 0.7% | not timed | not timed | 13838.35 ± 2.8% | | 0.98 | 1.93 | 255.74 |
| imported/leipzig/shing | 1540 | 19635.29 ± 2.9% | not timed | not timed | 17296.10 ± 0.8% | 41.31 ± 0.4% | not timed | not timed | 20037.39 ± 3.4% | | 0.98 | 1.14 | 475.30 |
| imported/leipzig/huck-saw | 262 | 17520.19 ± 7.1% | not timed | not timed | 15213.00 ± 0.7% | 42.06 ± 0.2% | not timed | not timed | 18384.46 ± 6.8% | | 0.95 | 1.15 | 416.52 |
| imported/leipzig/word-ending-nn | 262 | 636.55 ± 0.5% | not timed | not timed | 628.81 ± 2.7% | 30.17 ± 0.9% | not timed | not timed | 637.94 ± 0.6% | | 1.00 | 1.01 | 21.10 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9881.37 ± 2.5% | not timed | not timed | 4199.47 ± 5.1% | 12.50 ± 0.6% | not timed | not timed | 9978.15 ± 3.5% | | 0.99 | 2.35 | 790.21 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 15738.71 ± 7.7% | not timed | not timed | 14253.32 ± 0.4% | 22.83 ± 1.0% | not timed | not timed | 16409.07 ± 6.6% | | 0.96 | 1.10 | 689.49 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5652.94 ± 3.3% | not timed | not timed | 924.21 ± 7.6% | 13.66 ± 0.7% | not timed | not timed | 5662.56 ± 3.3% | | 1.00 | 6.12 | 413.70 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14063.26 ± 5.9% | not timed | not timed | 629.92 ± 0.6% | 14.40 ± 2.9% | not timed | not timed | 14329.08 ± 8.8% | | 0.98 | 22.33 | 976.59 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13396.65 ± 5.8% | not timed | not timed | 629.12 ± 0.3% | 12.29 ± 0.9% | not timed | not timed | 13613.83 ± 6.9% | | 0.98 | 21.29 | 1090.22 |
| imported/leipzig/tom-river | 2 | 10709.67 ± 4.8% | not timed | not timed | 11735.61 ± 0.7% | 40.45 ± 1.4% | not timed | not timed | 10991.15 ± 4.2% | | 0.97 | 0.91 | 264.77 |
| imported/leipzig/ing | 78424 | 622.76 ± 0.7% | not timed | not timed | 580.77 ± 0.6% | 32.87 ± 4.7% | not timed | not timed | 621.83 ± 1.0% | | 1.00 | 1.07 | 18.95 |
| imported/leipzig/ing-whitespace | 55248 | 1869.25 ± 2.2% | not timed | not timed | 2281.21 ± 3.0% | 24.30 ± 2.9% | not timed | not timed | 1888.87 ± 1.6% | | 0.99 | 0.82 | 76.92 |
| imported/leipzig/awyer-inn | 209 | 8903.31 ± 5.7% | not timed | not timed | 7066.39 ± 0.4% | 27.34 ± 0.7% | not timed | not timed | 9110.92 ± 3.4% | | 0.98 | 1.26 | 325.63 |
| imported/leipzig/quotes-bounded | 8886 | 2094.75 ± 6.7% | not timed | not timed | 3380.85 ± 0.5% | 43.81 ± 0.4% | not timed | not timed | 2119.87 ± 5.6% | | 0.99 | 0.62 | 47.82 |
| imported/leipzig/non-ascii-alternate | 2 | 22945.22 ± 2.3% | not timed | not timed | 15923.22 ± 0.4% | 63.00 ± 0.9% | not timed | not timed | 23175.08 ± 3.4% | | 0.99 | 1.44 | 364.19 |
| imported/leipzig/math-symbols | 69 | 1781.23 ± 20.5% | not timed | not timed | 635.79 ± 0.9% | 44.78 ± 0.4% | not timed | not timed | 1774.18 ± 25.0% | | 1.00 | 2.80 | 39.78 |
| imported/leipzig/bounded-strings-ending-z | 0 | 635.76 ± 1.3% | not timed | not timed | 627.80 ± 0.8% | 30.04 ± 1.4% | not timed | not timed | 639.10 ± 1.1% | | 0.99 | 1.01 | 21.16 |
| imported/lh3lh3-reb/uri | 17549 | 991.62 ± 3.5% | not timed | not timed | 1031.73 ± 0.9% | 33.88 ± 2.4% | not timed | not timed | 990.02 ± 2.4% | | 1.00 | 0.96 | 29.27 |
| imported/lh3lh3-reb/email | 15057 | 1287.64 ± 1.3% | not timed | not timed | 1067.66 ± 0.3% | 37.37 ± 2.3% | not timed | not timed | 1284.50 ± 1.8% | | 1.00 | 1.21 | 34.45 |
| imported/lh3lh3-reb/date | 668 | 1049.01 ± 1.2% | not timed | not timed | 964.17 ± 0.4% | 60.18 ± 4.4% | not timed | not timed | 1045.55 ± 0.8% | | 1.00 | 1.09 | 17.43 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 803.61 ± 3.4% | not timed | not timed | 474.15 ± 0.4% | 18.91 ± 1.8% | not timed | not timed | 811.20 ± 9.7% | | 0.99 | 1.69 | 42.50 |
| imported/mariomka/email | 92 | 21623.87 ± 1.1% | not timed | not timed | 25884.68 ± 0.5% | 38.84 ± 0.7% | not timed | not timed | 21784.22 ± 1.0% | | 0.99 | 0.84 | 556.69 |
| imported/mariomka/uri | 5301 | 6187.36 ± 1.2% | not timed | not timed | 7136.98 ± 0.6% | 38.80 ± 2.3% | not timed | not timed | 6192.39 ± 1.3% | | 1.00 | 0.87 | 159.47 |
| imported/mariomka/ip | 5 | 2435.51 ± 3.2% | not timed | not timed | 2422.83 ± 0.7% | 26.26 ± 0.9% | not timed | not timed | 2438.69 ± 2.5% | | 1.00 | 1.01 | 92.74 |
| imported/rsc/no-exponential | 0 | 994.89 ± 1.2% | not timed | not timed | 642.59 ± 0.7% | 30.71 ± 1.0% | not timed | not timed | 995.96 ± 13.2% | | 1.00 | 1.55 | 32.39 |
| imported/rsc/literal | 1 | 2954.23 ± 2.1% | not timed | not timed | 2760.56 ± 0.5% | 249.98 ± 13.9% | not timed | not timed | 2956.49 ± 5.3% | | 1.00 | 1.07 | 11.82 |
| imported/rsc/not-literal | 2 | 1199.56 ± 1.9% | not timed | not timed | 1429.88 ± 0.3% | 63.82 ± 14.2% | not timed | not timed | 1214.34 ± 1.2% | | 0.99 | 0.84 | 18.80 |
| imported/rsc/match-class | 1 | 2217.60 ± 0.8% | not timed | not timed | 2737.12 ± 0.5% | 75.03 ± 11.3% | not timed | not timed | 2225.20 ± 1.0% | | 1.00 | 0.81 | 29.55 |
| imported/rsc/match-class-in-range | 1 | 2227.46 ± 3.1% | not timed | not timed | 4384.38 ± 1.1% | 77.92 ± 8.5% | not timed | not timed | 2236.05 ± 2.2% | | 1.00 | 0.51 | 28.59 |
| imported/rsc/match-class-unicode | 1 | 635.97 ± 6.4% | not timed | not timed | 591.55 ± 3.1% | 83.51 ± 2.8% | not timed | not timed | 635.17 ± 3.0% | | 1.00 | 1.08 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1630.98 ± 2.2% | not timed | not timed | 1557.07 ± 0.6% | 416.64 ± 12.7% | not timed | not timed | 1619.61 ± 2.2% | | 1.01 | 1.05 | 3.91 |
| imported/rsc/anchored-literal-long-non-match | 0 | 24702.77 ± 2.1% | not timed | not timed | 23380.86 ± 0.5% | 6261.80 ± 1.8% | not timed | not timed | 24136.21 ± 5.8% | | 1.02 | 1.06 | 3.94 |
| imported/rsc/anchored-literal-short-match | 4 | 844.17 ± 3.2% | not timed | not timed | 1020.02 ± 1.8% | 108.93 ± 7.8% | not timed | not timed | 849.59 ± 1.3% | | 0.99 | 0.83 | 7.75 |
| imported/rsc/anchored-literal-long-match | 4 | 12713.49 ± 1.5% | not timed | not timed | 15372.25 ± 0.3% | 1625.25 ± 5.4% | not timed | not timed | 12744.21 ± 2.0% | | 1.00 | 0.83 | 7.82 |
| imported/rsc/one-pass-short | 17 | 687.30 ± 3.9% | not timed | not timed | 482.96 ± 0.4% | 42.99 ± 11.5% | not timed | not timed | 704.96 ± 5.8% | | 0.97 | 1.42 | 15.99 |
| imported/rsc/one-pass-short-not | 17 | 471.08 ± 1.3% | not timed | not timed | 437.97 ± 0.3% | 41.45 ± 19.0% | not timed | not timed | 472.24 ± 2.3% | | 1.00 | 1.08 | 11.37 |
| imported/rsc/one-pass-long-prefix | 26 | 676.40 ± 2.3% | not timed | not timed | 553.78 ± 0.1% | 126.89 ± 11.8% | not timed | not timed | 673.85 ± 1.3% | | 1.00 | 1.22 | 5.33 |
| imported/rsc/one-pass-long-prefix-not | 26 | 669.74 ± 10.0% | not timed | not timed | 552.44 ± 0.4% | 95.97 ± 11.1% | not timed | not timed | 679.41 ± 2.5% | | 0.99 | 1.21 | 6.98 |
| imported/rsc/long-needle1 | 31 | 42458.83 ± 0.2% | not timed | not timed | 37571.06 ± 0.9% | 4.79 ± 2.6% | not timed | not timed | 42434.49 ± 0.3% | | 1.00 | 1.13 | 8859.65 |
| imported/rsc/long-needle2 | 31 | 42181.26 ± 0.3% | not timed | not timed | 259.54 ± 15.7% | 4.82 ± 0.8% | not timed | not timed | 42159.43 ± 0.7% | | 1.00 | 162.52 | 8756.68 |
| imported/rsc/easy0-32 | 26 | 2302.01 ± 4.3% | not timed | not timed | 2655.94 ± 20.1% | 153.31 ± 18.9% | not timed | not timed | 2289.71 ± 3.2% | | 1.01 | 0.87 | 15.02 |
| imported/rsc/easy0-1k | 26 | 23616.38 ± 13.8% | not timed | not timed | 19028.45 ± 0.9% | 3124.40 ± 22.9% | not timed | not timed | 23958.12 ± 0.7% | | 0.99 | 1.24 | 7.56 |
| imported/rsc/easy0-32k | 26 | 54563.43 ± 2.0% | not timed | not timed | 39652.48 ± 0.2% | 27815.57 ± 16.4% | not timed | not timed | 54637.07 ± 0.2% | | 1.00 | 1.38 | 1.96 |
| imported/rsc/easy0-1mb | 26 | 49560.65 ± 0.3% | not timed | not timed | 36427.68 ± 0.9% | 58241.87 ± 0.1% | not timed | not timed | 49617.90 ± 0.2% | | 1.00 | 1.36 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1329.01 ± 2.5% | not timed | not timed | 1366.56 ± 0.7% | 161.09 ± 26.2% | not timed | not timed | 1338.33 ± 6.7% | | 0.99 | 0.97 | 8.25 |
| imported/rsc/easy1-1k | 19 | 27210.44 ± 2.4% | not timed | not timed | 27880.88 ± 0.5% | 3114.24 ± 13.8% | not timed | not timed | 27398.03 ± 0.3% | | 0.99 | 0.98 | 8.74 |
| imported/rsc/easy1-32k | 19 | 851239.40 ± 1.7% | not timed | not timed | 875172.93 ± 0.3% | 30414.03 ± 14.3% | not timed | not timed | 860694.86 ± 0.4% | | 0.99 | 0.97 | 27.99 |
| imported/rsc/easy1-1mb | 19 | 27492300.88 ± 0.7% | not timed | not timed | 28057721.86 ± 0.2% | 60473.39 ± 0.2% | not timed | not timed | 27472343.08 ± 0.6% | | 1.00 | 0.98 | 454.62 |
| imported/rsc/medium-32 | 27 | 1218.68 ± 2.3% | not timed | not timed | 1259.89 ± 9.3% | 84.77 ± 13.6% | not timed | not timed | 1208.83 ± 4.3% | | 1.01 | 0.97 | 14.38 |
| imported/rsc/medium-1k | 27 | 21683.84 ± 0.9% | not timed | not timed | 22369.19 ± 0.7% | 98.13 ± 0.9% | not timed | not timed | 21764.66 ± 1.6% | | 1.00 | 0.97 | 220.97 |
| imported/rsc/medium-32k | 27 | 674661.04 ± 1.6% | not timed | not timed | 696910.99 ± 0.4% | 64.72 ± 0.7% | not timed | not timed | 673086.31 ± 0.7% | | 1.00 | 0.97 | 10423.83 |
| imported/rsc/medium-1mb | 27 | 21589393.00 ± 2.6% | not timed | not timed | 22244958.53 ± 0.5% | 65.82 ± 5.0% | not timed | not timed | 21406060.98 ± 2.7% | | 1.01 | 0.97 | 328009.65 |
| imported/rsc/hard-32 | 58 | 569.17 ± 2.1% | not timed | not timed | 480.39 ± 0.5% | 58.20 ± 8.4% | not timed | not timed | 569.60 ± 10.5% | | 1.00 | 1.18 | 9.78 |
| imported/rsc/hard-1k | 27 | 19658.06 ± 0.6% | not timed | not timed | 19544.96 ± 0.4% | 52.62 ± 6.0% | not timed | not timed | 19495.11 ± 4.0% | | 1.01 | 1.01 | 373.56 |
| imported/rsc/hard-32k | 27 | 609728.08 ± 2.8% | not timed | not timed | 600149.00 ± 0.9% | 39.43 ± 0.3% | not timed | not timed | 604581.56 ± 4.7% | | 1.01 | 1.02 | 15465.29 |
| imported/rsc/hard-1mb | 51 | 8766982.89 ± 0.8% | not timed | not timed | 8620232.78 ± 0.9% | 39.70 ± 1.2% | not timed | not timed | 8784109.03 ± 1.0% | | 1.00 | 1.02 | 220805.48 |
| imported/rsc/reallyhard0-32 | 58 | 349.58 ± 0.9% | not timed | not timed | 291.22 ± 0.6% | 58.67 ± 11.5% | not timed | not timed | 349.82 ± 2.8% | | 1.00 | 1.20 | 5.96 |
| imported/rsc/reallyhard0-1k | 27 | 632.58 ± 0.2% | not timed | not timed | 627.58 ± 0.1% | 53.51 ± 0.6% | not timed | not timed | 632.66 ± 0.2% | | 1.00 | 1.01 | 11.82 |
| imported/rsc/reallyhard0-32k | 27 | 641.74 ± 0.2% | not timed | not timed | 643.14 ± 0.4% | 39.69 ± 0.8% | not timed | not timed | 641.59 ± 0.9% | | 1.00 | 1.00 | 16.17 |
| imported/rsc/reallyhard0-1mb | 51 | 641.95 ± 0.3% | not timed | not timed | 643.29 ± 1.0% | 39.89 ± 0.6% | not timed | not timed | 642.21 ± 0.2% | | 1.00 | 1.00 | 16.09 |
| imported/rsc/reallyreallyhard0-32 | 47 | 391.91 ± 8.3% | not timed | not timed | 264.61 ± 0.5% | 75.21 ± 8.2% | not timed | not timed | 393.57 ± 3.8% | | 1.00 | 1.48 | 5.21 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9445.94 ± 0.2% | not timed | not timed | 9458.94 ± 1.6% | 41.36 ± 0.8% | not timed | not timed | 9464.68 ± 0.2% | | 1.00 | 1.00 | 228.37 |
| imported/rsc/reallyreallyhard0-32k | 16 | 48143.96 ± 0.3% | not timed | not timed | 37090.34 ± 2.3% | 30.63 ± 0.4% | not timed | not timed | 48173.35 ± 0.2% | | 1.00 | 1.30 | 1572.03 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 41384.19 ± 1.6% | not timed | not timed | 35634.16 ± 1.6% | 30.53 ± 0.8% | not timed | not timed | 41791.80 ± 1.8% | | 0.99 | 1.16 | 1355.57 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 378.27 ± 1.7% | not timed | not timed | 245.10 ± 0.8% | 72.67 ± 15.3% | not timed | not timed | 377.30 ± 3.0% | | 1.00 | 1.54 | 5.21 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7363.67 ± 0.9% | not timed | not timed | 8956.17 ± 1.4% | 41.08 ± 1.8% | not timed | not timed | 7416.16 ± 1.1% | | 0.99 | 0.82 | 179.25 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 47077.01 ± 0.7% | not timed | not timed | 36541.53 ± 0.5% | 30.40 ± 0.9% | not timed | not timed | 46924.45 ± 1.5% | | 1.00 | 1.29 | 1548.62 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 41756.09 ± 0.5% | not timed | not timed | 35858.88 ± 0.7% | 30.49 ± 0.5% | not timed | not timed | 41876.87 ± 1.1% | | 1.00 | 1.16 | 1369.30 |
| imported/sherlock/name-sherlock | 776 | 35283.73 ± 2.4% | not timed | not timed | 32721.40 ± 0.9% | 11905.64 ± 8.9% | not timed | not timed | 35461.59 ± 2.0% | | 0.99 | 1.08 | 2.96 |
| imported/sherlock/name-holmes | 2766 | 22771.61 ± 8.4% | not timed | not timed | 25066.30 ± 1.1% | 4047.84 ± 2.6% | not timed | not timed | 24215.80 ± 8.1% | | 0.94 | 0.91 | 5.63 |
| imported/sherlock/name-sherlock-holmes | 1365 | 35857.28 ± 7.5% | not timed | not timed | 32235.56 ± 0.9% | 10641.66 ± 28.5% | not timed | not timed | 35865.07 ± 2.7% | | 1.00 | 1.11 | 3.37 |
| imported/sherlock/name-sherlock-casei | 816 | 31474.13 ± 1.8% | not timed | not timed | 10174.63 ± 1.1% | 40.14 ± 0.9% | not timed | not timed | 31299.21 ± 0.8% | | 1.01 | 3.09 | 784.12 |
| imported/sherlock/name-holmes-casei | 2802 | 19606.24 ± 3.5% | not timed | not timed | 7041.49 ± 1.0% | 54.43 ± 1.0% | not timed | not timed | 19595.58 ± 2.9% | | 1.00 | 2.78 | 360.18 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 28181.16 ± 2.1% | not timed | not timed | 9921.99 ± 0.6% | 39.95 ± 4.2% | not timed | not timed | 28210.85 ± 1.0% | | 1.00 | 2.84 | 705.36 |
| imported/sherlock/name-whitespace | 1461 | 24462.60 ± 2.3% | not timed | not timed | 25924.03 ± 0.7% | 8101.09 ± 20.0% | not timed | not timed | 24485.15 ± 2.5% | | 1.00 | 0.94 | 3.02 |
| imported/sherlock/name-alt1 | 1142 | 22534.10 ± 1.0% | not timed | not timed | 35090.15 ± 1.5% | 5198.79 ± 26.1% | not timed | not timed | 22507.31 ± 2.3% | | 1.00 | 0.64 | 4.33 |
| imported/sherlock/name-alt2 | 3542 | 14903.53 ± 4.9% | not timed | not timed | 8766.26 ± 0.8% | 41.39 ± 1.5% | not timed | not timed | 14972.50 ± 1.3% | | 1.00 | 1.70 | 360.06 |
| imported/sherlock/name-alt3 | 4507 | 10615.17 ± 1.7% | not timed | not timed | 7869.21 ± 1.7% | 13.12 ± 0.4% | not timed | not timed | 10630.71 ± 0.8% | | 1.00 | 1.35 | 809.07 |
| imported/sherlock/name-alt3-casei | 4593 | 1771.80 ± 1.4% | not timed | not timed | 1384.27 ± 1.0% | 8.29 ± 1.8% | not timed | not timed | 1781.15 ± 2.2% | | 0.99 | 1.28 | 213.65 |
| imported/sherlock/name-alt4 | 3686 | 10268.61 ± 0.9% | not timed | not timed | 8176.56 ± 1.1% | 41.34 ± 5.3% | not timed | not timed | 10250.59 ± 0.9% | | 1.00 | 1.26 | 248.39 |
| imported/sherlock/name-alt4-casei | 4254 | 4004.33 ± 4.0% | not timed | not timed | 3978.28 ± 1.4% | 23.80 ± 0.6% | not timed | not timed | 3985.73 ± 5.7% | | 1.00 | 1.01 | 168.25 |
| imported/sherlock/name-alt5 | 4028 | 12591.43 ± 6.9% | not timed | not timed | 8338.89 ± 3.8% | 28.90 ± 1.1% | not timed | not timed | 12619.16 ± 0.9% | | 1.00 | 1.51 | 435.65 |
| imported/sherlock/name-alt5-casei | 4104 | 5752.36 ± 14.4% | not timed | not timed | 3008.84 ± 0.5% | 17.45 ± 0.9% | not timed | not timed | 5861.46 ± 10.4% | | 0.98 | 1.91 | 329.74 |
| imported/sherlock/no-match-uncommon | 0 | 41894.68 ± 1.7% | not timed | not timed | 36750.03 ± 1.8% | 53145.72 ± 6.0% | not timed | not timed | 41817.25 ± 2.1% | | 1.00 | 1.14 | 0.79 |
| imported/sherlock/no-match-common | 0 | 42027.53 ± 6.4% | not timed | not timed | 36769.92 ± 1.1% | 1989.28 ± 0.4% | not timed | not timed | 41708.60 ± 1.7% | | 1.01 | 1.14 | 21.13 |
| imported/sherlock/no-match-really-common | 0 | 30989.24 ± 1.3% | not timed | not timed | 31898.81 ± 9.0% | 1984.88 ± 1.8% | not timed | not timed | 31279.34 ± 1.5% | | 0.99 | 0.97 | 15.61 |
| imported/sherlock/the-lower | 21654 | 2660.02 ± 4.8% | not timed | not timed | 2447.03 ± 2.3% | 270.92 ± 23.2% | not timed | not timed | 2690.29 ± 1.6% | | 0.99 | 1.09 | 9.82 |
| imported/sherlock/the-upper | 2223 | 18753.00 ± 6.7% | not timed | not timed | 21201.62 ± 1.0% | 3087.47 ± 14.0% | not timed | not timed | 18960.47 ± 2.4% | | 0.99 | 0.88 | 6.07 |
| imported/sherlock/the-casei | 23961 | 2499.64 ± 1.4% | not timed | not timed | 1465.37 ± 3.2% | 46.35 ± 45.9% | not timed | not timed | 2505.94 ± 1.8% | | 1.00 | 1.71 | 53.93 |
| imported/sherlock/everything-greedy | 581881 | 328.25 ± 0.3% | not timed | not timed | 199.32 ± 0.2% | 34.02 ± 34.3% | not timed | not timed | 329.29 ± 1.6% | | 1.00 | 1.65 | 9.65 |
| imported/sherlock/everything-greedy-nl | 594933 | 534.50 ± 0.6% | not timed | not timed | 253.14 ± 1.3% | 39.37 ± 1.4% | not timed | not timed | 534.80 ± 0.8% | | 1.00 | 2.11 | 13.57 |
| imported/sherlock/letters | 447175 | 73.06 ± 1.3% | not timed | not timed | 41.84 ± 4.0% | 6.38 ± 22.0% | not timed | not timed | 73.28 ± 1.2% | | 1.00 | 1.75 | 11.45 |
| imported/sherlock/letters-upper | 14180 | 474.52 ± 1.3% | not timed | not timed | 401.87 ± 1.7% | 33.92 ± 26.3% | not timed | not timed | 475.52 ± 0.7% | | 1.00 | 1.18 | 13.99 |
| imported/sherlock/letters-lower | 432995 | 73.04 ± 5.7% | not timed | not timed | 42.62 ± 0.5% | 6.78 ± 46.4% | not timed | not timed | 73.98 ± 2.4% | | 0.99 | 1.71 | 10.77 |
| imported/sherlock/words | 447639 | 132.91 ± 7.5% | not timed | not timed | 92.27 ± 3.4% | 14.77 ± 11.4% | not timed | not timed | 133.21 ± 1.1% | | 1.00 | 1.44 | 9.00 |
| imported/sherlock/before-holmes | 4073 | 12911.53 ± 1.0% | not timed | not timed | 14485.22 ± 8.0% | 27.95 ± 0.5% | not timed | not timed | 12927.71 ± 0.9% | | 1.00 | 0.89 | 461.91 |
| imported/sherlock/before-after-holmes | 2593 | 12951.65 ± 9.1% | not timed | not timed | 15772.05 ± 1.4% | 27.96 ± 0.6% | not timed | not timed | 13004.23 ± 1.6% | | 1.00 | 0.82 | 463.27 |
| imported/sherlock/holmes-cochar-watson | 150 | 8274.94 ± 0.9% | not timed | not timed | 7109.65 ± 3.0% | 41.79 ± 0.6% | not timed | not timed | 8283.55 ± 1.0% | | 1.00 | 1.16 | 197.99 |
| imported/sherlock/holmes-coword-watson | 14309 | 1328.65 ± 0.2% | not timed | not timed | 1298.39 ± 0.3% | 8.52 ± 0.8% | not timed | not timed | 1326.06 ± 0.3% | | 1.00 | 1.02 | 155.85 |
| imported/sherlock/quotes | 14437 | 1471.58 ± 3.6% | not timed | not timed | 2056.64 ± 1.6% | 40.98 ± 0.4% | not timed | not timed | 1476.65 ± 0.5% | | 1.00 | 0.72 | 35.91 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 28667.63 ± 0.7% | not timed | not timed | 27734.11 ± 0.1% | 48.14 ± 6.2% | not timed | not timed | 28408.25 ± 0.2% | | 1.01 | 1.03 | 595.48 |
| imported/sherlock/word-ending-n | 35297 | 491.85 ± 1.0% | not timed | not timed | 436.06 ± 0.2% | 28.15 ± 0.7% | not timed | not timed | 492.32 ± 0.4% | | 1.00 | 1.13 | 17.48 |
| imported/sherlock/repeated-class-negation | 2130 | 15479.76 ± 3.5% | not timed | not timed | 17657.14 ± 1.9% | 12.61 ± 1.0% | not timed | not timed | 15620.30 ± 1.5% | | 0.99 | 0.88 | 1227.21 |
| imported/sherlock/ing-suffix | 20547 | 591.05 ± 1.6% | not timed | not timed | 541.34 ± 1.2% | 33.81 ± 32.9% | not timed | not timed | 593.93 ± 1.4% | | 1.00 | 1.09 | 17.48 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1701.59 ± 0.5% | not timed | not timed | 2682.32 ± 1.0% | 24.31 ± 1.4% | not timed | not timed | 1698.87 ± 1.3% | | 1.00 | 0.63 | 70.00 |
| opt/accelerate/whole-line | 239963 | 542.07 ± 0.6% | not timed | not timed | 438.77 ± 0.6% | 92.05 ± 12.9% | not timed | not timed | 541.59 ± 0.9% | | 1.00 | 1.24 | 5.89 |
| opt/accelerate/non-dna | 16745 | 531.35 ± 1.1% | not timed | not timed | 505.65 ± 0.8% | 38.21 ± 25.3% | not timed | not timed | 532.47 ± 1.3% | | 1.00 | 1.05 | 13.91 |
| opt/backtrack/words-english | 40536 | 140.30 ± 3.1% | not timed | not timed | 119.71 ± 0.9% | 24.33 ± 11.6% | not timed | not timed | 140.25 ± 1.1% | | 1.00 | 1.17 | 5.77 |
| opt/fixed-length/too-small-ascii | 0 | 1398.76 ± 1.4% | not timed | not timed | 998.31 ± 1.7% | 142.58 ± 1.4% | not timed | not timed | 1411.17 ± 0.3% | | 0.99 | 1.40 | 9.81 |
| opt/fixed-length/too-big-ascii | 0 | 12684.00 ± 6.9% | not timed | not timed | 8160.70 ± 1.9% | 173.41 ± 0.5% | not timed | not timed | 12743.28 ± 0.9% | | 1.00 | 1.55 | 73.15 |
| opt/fixed-length/go33484-1 | 0 | 2449699.57 ± 7.0% | not timed | not timed | 1575203.12 ± 0.4% | 107087.23 ± 1.6% | not timed | not timed | 2448492.46 ± 0.7% | | 1.00 | 1.56 | 22.88 |
| opt/fixed-length/go33484-2 | 0 | 2450026.50 ± 1.5% | not timed | not timed | 1571992.81 ± 1.5% | 48612.57 ± 0.5% | not timed | not timed | 2438689.77 ± 7.8% | | 1.00 | 1.56 | 50.40 |
| opt/fixed-length/go33484-3 | 0 | 244505.11 ± 2.5% | not timed | not timed | 161737.40 ± 1.2% | 1109.52 ± 1.7% | not timed | not timed | 245392.11 ± 8.1% | | 1.00 | 1.51 | 220.37 |
| opt/literal-alt/one-pattern | 1 | 666.18 ± 2.6% | not timed | not timed | 655.55 ± 0.6% | 0.52 ± 0.3% | not timed | not timed | 667.02 ± 1.0% | | 1.00 | 1.02 | 1284.44 |
| opt/onepass/fn-predicate | 916 | 466.64 ± 0.9% | not timed | not timed | 443.07 ± 3.9% | 233.53 ± 14.0% | not timed | not timed | 467.61 ± 3.9% | | 1.00 | 1.05 | 2.00 |
| opt/onepass/first-three-words-english | 35128 | 179.94 ± 12.2% | not timed | not timed | 245.51 ± 0.4% | 71.91 ± 15.7% | not timed | not timed | 182.53 ± 1.7% | | 0.99 | 0.73 | 2.50 |
| opt/prefilter/literal-english | 1 | 40780.93 ± 6.3% | not timed | not timed | 35461.28 ± 6.1% | 24587.76 ± 0.7% | not timed | not timed | 40808.93 ± 0.1% | | 1.00 | 1.15 | 1.66 |
| opt/prefilter/literal-casei-english | 1 | 31452.29 ± 4.9% | not timed | not timed | 11832.84 ± 0.7% | 40.66 ± 0.9% | not timed | not timed | 31538.98 ± 0.4% | | 1.00 | 2.66 | 773.45 |
| opt/prefilter/literal-russian | 1 | 41948.15 ± 0.7% | not timed | not timed | 35722.14 ± 0.4% | 2261.95 ± 5.0% | not timed | not timed | 41960.94 ± 5.5% | | 1.00 | 1.17 | 18.55 |
| opt/prefilter/literal-casei-russian | 1 | 23741.78 ± 0.5% | not timed | not timed | 9005.38 ± 0.8% | 42.75 ± 1.0% | not timed | not timed | 23756.53 ± 0.1% | | 1.00 | 2.64 | 555.43 |
| opt/prefilter/rust-functions | 948 | 12583.91 ± 1.0% | not timed | not timed | 11247.79 ± 0.7% | 2112.64 ± 1.5% | not timed | not timed | 12607.37 ± 0.5% | | 1.00 | 1.12 | 5.96 |
| opt/reverse-anchored/word-end | 1 | 43089329.81 ± 0.5% | not timed | not timed | 37787227.23 ± 0.8% | 64.35 ± 1.3% | not timed | not timed | 43026956.07 ± 0.6% | | 1.00 | 1.14 | 669610.28 |
| opt/reverse-inner/holmes | 2593 | 12995.60 ± 1.1% | not timed | not timed | 15778.35 ± 0.7% | 28.23 ± 0.6% | not timed | not timed | 12973.70 ± 1.2% | | 1.00 | 0.82 | 460.38 |
| opt/reverse-inner/email | 47 | 28312.30 ± 0.9% | not timed | not timed | 29041.96 ± 0.9% | 38.48 ± 2.4% | not timed | not timed | 28393.74 ± 1.1% | | 1.00 | 0.97 | 735.78 |
| opt/reverse-inner/factored-prefix | 3542 | 630.02 ± 0.8% | not timed | not timed | 625.84 ± 0.6% | 15.04 ± 0.7% | not timed | not timed | 630.75 ± 0.9% | | 1.00 | 1.01 | 41.88 |
| opt/reverse-inner/no-quadratic-backward | 0 | 22209.55 ± 0.9% | not timed | not timed | 642.14 ± 1.2% | 102.65 ± 6.1% | not timed | not timed | 22315.68 ± 0.9% | | 1.00 | 34.59 | 216.36 |
| opt/reverse-inner/no-quadratic-forward | 0 | 746.49 ± 2.4% | not timed | not timed | 295.66 ± 0.8% | 34.83 ± 0.7% | not timed | not timed | 747.38 ± 2.1% | | 1.00 | 2.52 | 21.43 |
| opt/reverse-suffix/holmes | 4073 | 12943.31 ± 5.1% | not timed | not timed | 14501.60 ± 4.0% | 28.17 ± 0.2% | not timed | not timed | 12959.29 ± 0.7% | | 1.00 | 0.89 | 459.52 |
| opt/reverse-suffix/no-quadratic | 0 | 22426.08 ± 0.5% | not timed | not timed | 644.16 ± 0.2% | 101.84 ± 1.4% | not timed | not timed | 22436.86 ± 0.2% | | 1.00 | 34.81 | 220.20 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 200.61 ± 3.7% | not timed | not timed | 221.30 ± 2.8% | 17.16 ± 21.7% | not timed | not timed | 202.21 ± 2.2% | | 0.99 | 0.91 | 11.69 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 200.66 ± 3.8% | not timed | not timed | 221.63 ± 10.6% | 19.26 ± 21.5% | not timed | not timed | 201.31 ± 10.9% | | 1.00 | 0.91 | 10.42 |
| reported/i1095-word-repetition/unicode-search | 512 | 151.40 ± 33.2% | not timed | not timed | 0.61 ± 0.3% | 125.67 ± 1.3% | not timed | not timed | 154.09 ± 35.2% | | 0.98 | 249.51 | 1.20 |
| reported/i1095-word-repetition/ascii-search | 256 | 345.41 ± 0.2% | not timed | not timed | 320.89 ± 0.5% | 119.73 ± 1.2% | not timed | not timed | 344.73 ± 3.0% | | 1.00 | 1.08 | 2.88 |
| reported/i13-subset-regex/original-ascii | 4094 | 9870.66 ± 2.3% | not timed | not timed | 4248.24 ± 0.7% | 12.49 ± 0.6% | not timed | not timed | 9990.48 ± 2.2% | | 0.99 | 2.32 | 790.18 |
| reported/i13-subset-regex/original-unicode | 4094 | 9856.15 ± 1.7% | not timed | not timed | 252.04 ± 1.3% | 12.54 ± 2.3% | not timed | not timed | 9856.34 ± 5.4% | | 1.00 | 39.11 | 786.17 |
| reported/i13-subset-regex/big-ascii | 1955 | 9339.82 ± 2.0% | not timed | not timed | 65.32 ± 2.1% | 10.78 ± 0.6% | not timed | not timed | 9303.21 ± 2.9% | | 1.00 | 142.98 | 866.76 |
| reported/i13-subset-regex/big-unicode | 1955 | 9259.31 ± 5.0% | not timed | not timed | 11.90 ± 55.2% | 10.82 ± 0.6% | not timed | not timed | 9294.55 ± 1.9% | | 1.00 | 778.36 | 855.94 |
| reported/i13-subset-regex/huge-ascii | 55 | 8690.45 ± 4.7% | not timed | not timed | 11.30 ± 0.8% | 10.10 ± 0.6% | not timed | not timed | 8723.26 ± 5.2% | | 1.00 | 769.38 | 860.38 |
| reported/i13-subset-regex/huge-unicode | 55 | 8643.74 ± 4.1% | not timed | not timed | 10.95 ± 1.0% | 10.06 ± 0.9% | not timed | not timed | 8668.98 ± 1.8% | | 1.00 | 789.65 | 858.80 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.80 ± 0.7% | not timed | not timed | 11.16 ± 0.7% | 10.17 ± 2.1% | not timed | not timed | 7.78 ± 0.8% | | 1.00 | 0.70 | 0.77 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.77 ± 0.6% | not timed | not timed | 11.21 ± 1.1% | 10.10 ± 0.3% | not timed | not timed | 7.74 ± 1.0% | | 1.00 | 0.69 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 558.87 ± 0.8% | not timed | not timed | 152.83 ± 0.9% | 8.05 ± 13.2% | not timed | not timed | 557.41 ± 2.1% | | 1.00 | 3.66 | 69.45 |
| reported/i787-keywords/opt-ascii | 5674 | 562.24 ± 2.6% | not timed | not timed | 292.71 ± 4.8% | 12.62 ± 22.5% | not timed | not timed | 560.86 ± 2.1% | | 1.00 | 1.92 | 44.54 |
| slow/quadratic-regex-1x | 100 | 8.91 ± 1.3% | not timed | not timed | 6.75 ± 1.4% | 0.06 ± 0.9% | not timed | not timed | 8.89 ± 0.7% | | 1.00 | 1.32 | 138.65 |
| slow/quadratic-regex-2x | 199 | 3.98 ± 0.7% | not timed | not timed | 3.29 ± 0.7% | 0.02 ± 0.4% | not timed | not timed | 3.98 ± 0.8% | | 1.00 | 1.21 | 239.79 |
| slow/quadratic-haystack-1x | 100 | 30.22 ± 1.8% | not timed | not timed | 13.41 ± 0.4% | 1.25 ± 10.8% | not timed | not timed | 30.25 ± 1.9% | | 1.00 | 2.25 | 24.19 |
| slow/quadratic-haystack-2x | 200 | 27.65 ± 8.1% | not timed | not timed | 6.55 ± 0.5% | 0.70 ± 4.3% | not timed | not timed | 27.64 ± 0.8% | | 1.00 | 4.22 | 39.33 |
| unicode/codepoints/any-one | 1112064 | 374.06 ± 1.3% | not timed | not timed | 311.84 ± 1.1% | 17.53 ± 11.3% | not timed | not timed | 375.58 ± 0.6% | | 1.00 | 1.20 | 21.34 |
| unicode/codepoints/any-all | 4382592 | 288.89 ± 0.1% | not timed | not timed | 287.80 ± 0.2% | 146.33 ± 0.7% | not timed | not timed | 288.02 ± 0.2% | | 1.00 | 1.00 | 1.97 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.05 ± 1.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 637.45 ± 0.4% | not timed | not timed | 635.25 ± 0.3% | 180.16 ± 2.6% | not timed | not timed | 637.79 ± 0.3% | | 1.00 | 1.00 | 3.54 |
| unicode/overlapping-words/ascii | 6156 | 40.93 ± 1.4% | not timed | not timed | 52.26 ± 1.2% | 4.98 ± 3.7% | not timed | not timed | 40.92 ± 0.7% | | 1.00 | 0.78 | 8.21 |
| unicode/overlapping-words/english | 6156 | 20.23 ± 1.9% | not timed | not timed | 3.21 ± 1.0% | 2.92 ± 1.6% | not timed | not timed | 18.57 ± 4.8% | | 1.09 | 6.29 | 6.94 |
| unicode/overlapping-words/russian | 5710 | 8.30 ± 0.9% | not timed | not timed | 3.04 ± 0.4% | 7.05 ± 0.6% | not timed | not timed | 7.66 ± 0.7% | | 1.08 | 2.73 | 1.18 |
| unicode/word/boundary-any-english | 450561 | 135.66 ± 4.2% | not timed | not timed | 93.00 ± 0.9% | 11.53 ± 16.3% | not timed | not timed | 136.05 ± 2.7% | | 1.00 | 1.46 | 11.77 |
| unicode/word/boundary-long-english | 3466 | 639.54 ± 0.4% | not timed | not timed | 626.57 ± 0.3% | 37.94 ± 0.9% | not timed | not timed | 640.81 ± 0.2% | | 1.00 | 1.02 | 16.86 |
| unicode/word/around-holmes-english | 27 | 36943.81 ± 2.1% | not timed | not timed | 35673.13 ± 0.8% | 26.11 ± 7.2% | not timed | not timed | 37048.11 ± 0.4% | | 1.00 | 1.04 | 1414.96 |
| wild/bibleref/long | 874 | 599.03 ± 0.3% | not timed | not timed | 606.40 ± 0.6% | 9.37 ± 5.3% | not timed | not timed | 599.00 ± 0.2% | | 1.00 | 0.99 | 63.90 |
| wild/bibleref/short | 30 | 27.19 ± 8.0% | not timed | not timed | 38.05 ± 0.2% | 17.95 ± 6.8% | not timed | not timed | 25.33 ± 11.6% | | 1.07 | 0.71 | 1.51 |
| wild/bibleref/line | 874 | 532.77 ± 5.5% | not timed | not timed | 278.20 ± 1.3% | 10.82 ± 0.8% | not timed | not timed | 533.25 ± 0.3% | | 1.00 | 1.92 | 49.25 |
| wild/caddy/caddy | 6 | 458.22 ± 2.1% | not timed | not timed | 277.76 ± 0.7% | 87.24 ± 14.9% | not timed | not timed | 465.69 ± 1.5% | | 0.98 | 1.65 | 5.25 |
| wild/dot-star-capture/rust-src-tools | 6 | 1520.60 ± 0.8% | not timed | not timed | 351.29 ± 0.6% | 17.70 ± 1.7% | not timed | not timed | 1517.86 ± 7.0% | | 1.00 | 4.33 | 85.89 |
| wild/ruff/noqa | 84 | 567.96 ± 0.9% | not timed | not timed | 539.94 ± 7.6% | 25.43 ± 2.3% | not timed | not timed | 566.09 ± 0.4% | | 1.00 | 1.05 | 22.34 |
| wild/ruff/unnecessary-coding-comment | 16 | 1096.70 ± 0.4% | not timed | not timed | 740.59 ± 2.1% | 159.63 ± 14.7% | not timed | not timed | 1101.35 ± 1.2% | | 1.00 | 1.48 | 6.87 |
| wild/ruff/string-quote-prefix | 2972 | 1371.83 ± 1.2% | not timed | not timed | 529.24 ± 0.9% | 407.09 ± 10.2% | not timed | not timed | 1367.16 ± 1.3% | | 1.00 | 2.59 | 3.37 |
| wild/ruff/space-around-operator | 1224378 | 254.25 ± 2.0% | not timed | not timed | 250.36 ± 0.3% | 22.24 ± 2.0% | not timed | not timed | 253.55 ± 2.0% | | 1.00 | 1.02 | 11.43 |
| wild/ruff/shebang | 282 | 1003.51 ± 1.1% | not timed | not timed | 417.40 ± 1.5% | 141.67 ± 13.0% | not timed | not timed | 1010.42 ± 1.0% | | 0.99 | 2.40 | 7.08 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15591.15 ± 0.4% | not timed | not timed | 17162.40 ± 0.1% | 7526.47 ± 1.2% | not timed | not timed | 15609.18 ± 0.3% | | 1.00 | 0.91 | 2.07 |
| wild/rustsec-cargo-audit/original-windows | 462 | 14706.55 ± 1.0% | not timed | not timed | 16472.22 ± 0.6% | 6985.77 ± 1.2% | not timed | not timed | 14676.04 ± 1.0% | | 1.00 | 0.89 | 2.11 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15156.62 ± 0.9% | not timed | not timed | 16972.71 ± 0.6% | 7186.32 ± 9.3% | not timed | not timed | 15169.96 ± 1.8% | | 1.00 | 0.89 | 2.11 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 13814.57 ± 9.4% | not timed | not timed | 16850.09 ± 0.6% | 7518.38 ± 0.5% | not timed | not timed | 13893.37 ± 0.6% | | 0.99 | 0.82 | 1.84 |
| wild/url/search | 234965 | 479.76 ± 0.8% | not timed | not timed | 74.67 ± 7.1% | 2.71 ± 1.1% | not timed | not timed | 480.04 ± 1.3% | | 1.00 | 6.43 | 177.15 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.1% | not timed | not timed | 0.01 ± 2.5% | 0.01 ± 17.8% | not timed | not timed | 0.03 ± 58.6% | | 0.99 | 3.55 | 4.09 |
| dictionary/compile/english-15 | 1 | 0.37 ± 25.0% | not timed | not timed | 0.08 ± 1.9% | 0.12 ± 12.8% | not timed | not timed | 0.37 ± 2.1% | | 0.99 | 4.38 | 3.06 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 7.0% | not timed | not timed | 0.02 ± 4.4% | 37.62 ± 13.5% | not timed | not timed | 0.23 ± 3.1% | | 1.01 | 10.07 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 45.60 ± 15.7% | not timed | not timed | 16.15 ± 6.8% | 66.72 ± 19.1% | not timed | not timed | 45.96 ± 6.6% | | 0.99 | 2.82 | 0.68 |
| reported/i787-keywords/compile | 1 | 42.80 ± 2.0% | not timed | not timed | 2.31 ± 0.8% | 19.38 ± 18.9% | not timed | not timed | 42.84 ± 1.2% | | 1.00 | 18.56 | 2.21 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 452.66 ± 4.6% | not timed | not timed | 158.62 ± 0.4% | 701.29 ± 11.7% | not timed | not timed | 458.17 ± 3.6% | | 0.99 | 2.85 | 0.65 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 56.75 ± 4.4% | not timed | not timed | 5.00 ± 1.1% | 51.01 ± 2.4% | not timed | not timed | 58.85 ± 4.8% | | 0.96 | 11.36 | 1.11 |
| unicode/compile/one-letter | 53 | 7.20 ± 5.9% | not timed | not timed | 6.05 ± 1.4% | 72.33 ± 9.5% | not timed | not timed | 7.24 ± 15.9% | | 0.99 | 1.19 | 0.0996 |
| unicode/compile/fifty-letters | 1 | 1.10 ± 4.2% | not timed | not timed | 0.13 ± 8.8% | 75.37 ± 22.1% | not timed | not timed | 1.11 ± 4.4% | | 0.99 | 8.47 | 0.0146 |
| unicode/compile/fifty-letters-ascii | 1 | 227.64 ± 3.4% | not timed | not timed | 70.98 ± 1.1% | 221.06 ± 20.2% | not timed | not timed | 229.88 ± 3.0% | | 0.99 | 3.21 | 1.03 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 487.94 ± 6.1% | not timed | not timed | 50.20 ± 1.2% | 828.92 ± 6.2% | not timed | not timed | 493.60 ± 6.5% | | 0.99 | 9.72 | 0.59 |
| unicode/compile/match-every-line-ascii | 4 | 815.06 ± 4.5% | not timed | not timed | 195.69 ± 0.5% | 807.71 ± 7.8% | not timed | not timed | 831.95 ± 9.6% | | 0.98 | 4.17 | 1.01 |
| unicode/compile/negated-class-matches-codepoint | 1 | 409.08 ± 4.5% | not timed | not timed | 54.31 ± 0.6% | 1544.21 ± 1.7% | not timed | not timed | 407.55 ± 7.7% | | 1.00 | 7.53 | 0.26 |
| wild/bibleref/compile | 3 | 6.19 ± 8.6% | not timed | not timed | 2.40 ± 0.9% | 35.66 ± 11.8% | not timed | not timed | 6.42 ± 11.3% | | 0.96 | 2.58 | 0.17 |
| wild/url/compile | 1 | 0.72 ± 21.3% | not timed | not timed | 0.18 ± 0.6% | 0.51 ± 20.9% | not timed | not timed | 0.72 ± 23.5% | | 1.00 | 3.92 | 1.40 |

