# bench-regex

| Field | Value |
|---|---|
| Commit | 1ef6abae |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52899762960 |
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
| literal: a word | 217 | 26670.28 ± 2.4% | 9437.44 ± 0.8% | 27.37 ± 0.6% | 24164.95 ± 1.1% | 9286.69 ± 6.2% | 12.06 ± 1.2% | 84.74 ± 1.4% | 26650.37 ± 3.4% | 2.83 | 1.00 | 1.10 | 2.87 |
| literal: a word that is not there | 0 | 30507.89 ± 4.3% | 8557.09 ± 0.8% | 27.04 ± 2.4% | 26564.32 ± 5.4% | 29367.65 ± 2.3% | 11.83 ± 2.1% | 79.77 ± 1.8% | 30467.93 ± 1.4% | 3.57 | 1.00 | 1.15 | 1.04 |
| literal: one of four words | 661 | 10524.90 ± 6.4% | 1428.99 ± 1.0% | 15.22 ± 2.2% | 7630.75 ± 2.4% | 23.13 ± 3.1% | 3.55 ± 2.5% | 6.06 ± 1.9% | 10554.60 ± 3.4% | 7.37 | 1.00 | 1.38 | 455.00 |
| literal: a word in any case | 217 | 23008.45 ± 1.7% | 1532.94 ± 1.8% | 19.96 ± 3.9% | 7839.85 ± 1.2% | 43.81 ± 1.9% | refused | differs | 23144.93 ± 1.1% | 15.01 | 0.99 | 2.93 | 525.18 |
| literal: an href attribute | 33 | 23404.59 ± 1.3% | 516.57 ± 0.2% | 24.54 ± 3.4% | 21935.11 ± 7.0% | 2056.58 ± 2.6% | 8.63 ± 1.5% | 69.82 ± 1.1% | 23399.29 ± 3.2% | 45.31 | 1.00 | 1.07 | 11.38 |
| literal: a word, second text | 123 | 28313.66 ± 2.1% | 3943.67 ± 0.3% | 26.54 ± 2.9% | 24534.32 ± 6.1% | 6972.78 ± 4.2% | 16.23 ± 2.5% | 73.31 ± 2.8% | 28283.84 ± 0.7% | 7.18 | 1.00 | 1.15 | 4.06 |
| class: two capitalized words | 1331 | 881.89 ± 2.8% | 513.40 ± 1.6% | 25.25 ± 2.4% | 488.31 ± 0.3% | 38.86 ± 6.2% | 10.33 ± 4.7% | 62.38 ± 13.3% | 882.09 ± 0.5% | 1.72 | 1.00 | 1.81 | 22.69 |
| class: a word that ends in ing | 3399 | 489.08 ± 1.7% | 487.64 ± 1.1% | 16.79 ± 2.8% | 459.02 ± 0.6% | 27.84 ± 4.4% | 5.83 ± 0.7% | 17.09 ± 3.0% | 489.05 ± 0.5% | 1.00 | 1.00 | 1.07 | 17.57 |
| class: a word in capitals | 2332 | 1250.64 ± 2.1% | 518.69 ± 1.0% | 26.74 ± 1.5% | 481.81 ± 0.4% | 41.90 ± 14.9% | 12.49 ± 3.3% | 80.00 ± 15.9% | 1247.38 ± 1.3% | 2.41 | 1.00 | 2.60 | 29.85 |
| class: a number | 8288 | 2361.82 ± 3.0% | 708.95 ± 0.6% | 26.48 ± 5.2% | 1682.33 ± 1.0% | 42.35 ± 16.1% | 0.34 ± 0.3% | 57.69 ± 6.4% | 2380.57 ± 8.4% | 3.33 | 0.99 | 1.40 | 55.77 |
| class: two capitalized words, second text | 5359 | 433.63 ± 0.5% | 438.83 ± 0.9% | 22.77 ± 2.6% | 406.07 ± 0.4% | 33.34 ± 12.1% | 13.81 ± 1.4% | 56.95 ± 0.5% | 433.62 ± 0.7% | 0.99 | 1.00 | 1.07 | 13.01 |
| other: a word between two words | 6104 | 726.04 ± 0.8% | 502.44 ± 1.0% | 22.56 ± 5.2% | 686.84 ± 9.0% | 106.15 ± 12.0% | 7.89 ± 0.5% | 62.81 ± 3.8% | 724.91 ± 0.6% | 1.45 | 1.00 | 1.06 | 6.84 |
| other: a number before a unit, second text | 1481 | 7476.72 ± 3.8% | 954.47 ± 0.7% | 25.46 ± 2.0% | 7298.89 ± 0.6% | 39.24 ± 1.0% | 14.37 ± 0.4% | 60.88 ± 1.4% | 7572.76 ± 1.1% | 7.83 | 0.99 | 1.02 | 190.56 |
| other: a heading's start tag | 110 | 16461.00 ± 3.5% | 627.09 ± 2.7% | 26.20 ± 1.8% | 2104.49 ± 1.8% | 1520.91 ± 3.9% | 10.80 ± 5.6% | 88.71 ± 1.8% | 16535.00 ± 1.3% | 26.25 | 1.00 | 7.82 | 10.82 |
| other: a whole word | 217 | 20289.00 ± 0.7% | 510.16 ± 0.6% | 26.30 ± 1.7% | 19674.01 ± 3.5% | 45.79 ± 1.0% | 10.30 ± 0.2% | 50.22 ± 0.9% | 20321.41 ± 0.1% | 39.77 | 1.00 | 1.03 | 443.12 |
| other: a line's first word, second text | 3716 | 2092.68 ± 2.7% | 501.23 ± 1.0% | 26.63 ± 3.6% | 1955.07 ± 1.6% | 63.60 ± 7.0% | refused | refused | 2102.44 ± 3.3% | 4.18 | 1.00 | 1.07 | 32.90 |
| other: fourteen octets before an x | 87 | 24336.30 ± 3.2% | 247.87 ± 0.2% | 7.15 ± 0.3% | 3366.36 ± 16.1% | 9.14 ± 1.5% | differs | 15.71 ± 0.4% | 24543.89 ± 2.9% | 98.18 | 0.99 | 7.23 | 2662.10 |
| other: a Greek word | 21815 | 486.81 ± 1.7% | 372.70 ± 2.4% | 35.06 ± 2.5% | 250.29 ± 1.6% | 44.47 ± 8.0% | differs | refused | 487.89 ± 1.3% | 1.31 | 1.00 | 1.94 | 10.95 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 24.63 ± 0.6% | 24.57 ± 1.1% | 0.87 ± 2.0% | 16.98 ± 1.4% | 2.47 ± 1.1% | differs | 3.74 ± 1.1% | 24.61 ± 2.0% | 1.00 | 1.00 | 1.45 | 9.96 |
| a UUID | 32895 | 23.31 ± 1.4% | 23.37 ± 1.4% | 0.68 ± 1.3% | 13.09 ± 1.0% | 2.54 ± 2.1% | 0.58 ± 1.6% | 3.18 ± 0.9% | 23.46 ± 0.3% | 1.00 | 0.99 | 1.78 | 9.19 |
| an IPv4 address | 33176 | 30.81 ± 3.5% | 30.92 ± 3.5% | 1.88 ± 2.8% | 24.89 ± 1.4% | 6.02 ± 2.0% | differs | 3.53 ± 2.2% | 30.93 ± 3.9% | 1.00 | 1.00 | 1.24 | 5.12 |
| a date and time | 32954 | 30.65 ± 1.7% | 30.48 ± 1.9% | 1.37 ± 1.3% | 19.00 ± 1.4% | 7.85 ± 0.9% | 1.07 ± 0.2% | 6.81 ± 3.4% | 30.57 ± 3.0% | 1.01 | 1.00 | 1.61 | 3.91 |
| a field path | 32606 | 26.38 ± 3.9% | 26.40 ± 1.9% | 0.98 ± 0.4% | 19.56 ± 0.2% | 2.82 ± 3.4% | differs | 2.40 ± 3.1% | 26.40 ± 0.6% | 1.00 | 1.00 | 1.35 | 9.36 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.48 ± 1.8% | 9.52 ± 0.9% | 9.48 ± 0.7% | 11.98 ± 0.7% | 5.16 ± 1.2% | 0.86 ± 0.4% | none | 9.50 ± 1.4% | 1.00 | 1.00 | 0.79 | 1.83 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 258.64 ± 0.2% | 258.62 ± 1.3% | 300.23 ± 0.3% | 88.09 ± 1.7% | 201.18 ± 32.5% | 563.97 ± 0.9% | 3292.66 ± 1.0% | 256.22 ± 5.4% | 1.00 | 1.01 | 2.94 | 1.29 |
| a UUID | 62 | 170.28 ± 1.1% | 170.06 ± 1.2% | 188.91 ± 2.5% | 47.12 ± 1.3% | 91.28 ± 19.2% | 205.73 ± 1.1% | 4029.97 ± 3.1% | 170.04 ± 0.7% | 1.00 | 1.00 | 3.61 | 1.87 |
| an IPv4 address | 29 | 465.88 ± 2.1% | 466.03 ± 1.8% | 616.52 ± 0.8% | 75.48 ± 2.5% | 121.99 ± 14.0% | 353.98 ± 1.5% | 6466.99 ± 1.2% | 465.51 ± 1.2% | 1.00 | 1.00 | 6.17 | 3.82 |
| a date and time | 56 | 333.96 ± 0.9% | 334.62 ± 1.0% | 405.56 ± 0.5% | 74.41 ± 2.2% | 127.09 ± 10.7% | 373.51 ± 0.4% | 4228.89 ± 1.9% | 333.89 ± 3.1% | 1.00 | 1.00 | 4.49 | 2.63 |
| a field path | 39 | 268.15 ± 0.6% | 268.51 ± 0.3% | 313.14 ± 0.4% | 81.65 ± 2.1% | 188.52 ± 10.3% | 590.65 ± 2.1% | 4113.14 ± 1.0% | 267.85 ± 1.8% | 1.00 | 1.00 | 3.28 | 1.42 |
| literal: a word | 7 | 732.54 ± 0.8% | 791.13 ± 0.6% | 1317.64 ± 5.1% | 532.34 ± 1.0% | 617.31 ± 4.9% | 1213.68 ± 0.7% | 25642.83 ± 1.9% | 733.48 ± 1.0% | 0.93 | 1.00 | 1.38 | 1.19 |
| literal: a word that is not there | 8 | 696.22 ± 2.4% | 757.14 ± 1.6% | 1238.82 ± 16.5% | 483.75 ± 6.5% | 581.04 ± 3.4% | 1142.78 ± 2.0% | 24456.74 ± 2.7% | 695.73 ± 2.7% | 0.92 | 1.00 | 1.44 | 1.20 |
| literal: one of four words | 26 | 271.20 ± 1.5% | 438.26 ± 3.3% | 558.83 ± 1.9% | 38.85 ± 0.5% | 232.37 ± 16.9% | 413.19 ± 3.6% | 12491.88 ± 2.3% | 269.88 ± 2.0% | 0.62 | 1.00 | 6.98 | 1.17 |
| literal: a word in any case | 11 | 498.62 ± 1.1% | 536.28 ± 1.2% | 738.19 ± 2.3% | 13.30 ± 3.1% | 637.51 ± 1.8% | refused | 19351.10 ± 1.9% | 498.75 ± 1.3% | 0.93 | 1.00 | 37.50 | 0.78 |
| literal: an href attribute | 12 | 373.38 ± 1.9% | 390.07 ± 5.2% | 492.49 ± 5.9% | 38.93 ± 5.7% | 466.47 ± 8.4% | 925.06 ± 9.8% | 18007.40 ± 16.6% | 373.89 ± 2.6% | 0.96 | 1.00 | 9.59 | 0.80 |
| literal: a word, second text | 10 | 634.33 ± 1.2% | 699.15 ± 1.0% | 1104.07 ± 1.6% | 437.62 ± 7.9% | 517.12 ± 2.4% | 976.93 ± 0.9% | 22490.72 ± 2.2% | 634.15 ± 0.8% | 0.91 | 1.00 | 1.45 | 1.23 |
| class: two capitalized words | 23 | 517.28 ± 2.6% | 545.09 ± 3.1% | 754.83 ± 5.3% | 104.34 ± 2.1% | 483.59 ± 4.0% | 912.21 ± 1.1% | 5722.68 ± 2.1% | 516.06 ± 5.4% | 0.95 | 1.00 | 4.96 | 1.07 |
| class: a word that ends in ing | 9 | 653.59 ± 0.7% | 744.15 ± 0.8% | 1199.65 ± 0.4% | 135.64 ± 2.7% | 699.80 ± 17.7% | 1421.78 ± 10.5% | 14163.27 ± 1.2% | 651.88 ± 0.9% | 0.88 | 1.00 | 4.82 | 0.93 |
| class: a word in capitals | 16 | 595.52 ± 0.5% | 632.52 ± 2.9% | 931.03 ± 6.6% | 140.68 ± 2.6% | 714.25 ± 16.3% | 1315.53 ± 1.5% | 7636.59 ± 1.8% | 595.73 ± 1.9% | 0.94 | 1.00 | 4.23 | 0.83 |
| class: a number | 6 | 759.25 ± 1.6% | 833.71 ± 1.9% | 1452.28 ± 0.8% | 34.63 ± 0.9% | 1288.59 ± 11.0% | 2474.21 ± 4.4% | 20861.64 ± 4.7% | 760.62 ± 1.6% | 0.91 | 1.00 | 21.92 | 0.59 |
| class: two capitalized words, second text | 23 | 517.07 ± 0.5% | 545.58 ± 0.2% | 762.68 ± 1.8% | 103.94 ± 1.7% | 481.64 ± 1.2% | 931.75 ± 0.8% | 5725.85 ± 2.1% | 515.75 ± 4.5% | 0.95 | 1.00 | 4.97 | 1.07 |
| other: a word between two words | 13 | 613.93 ± 6.5% | 636.15 ± 2.1% | 957.05 ± 0.7% | 140.52 ± 1.6% | 476.63 ± 16.5% | 1005.85 ± 1.5% | 12448.40 ± 2.6% | 614.03 ± 2.3% | 0.97 | 1.00 | 4.37 | 1.29 |
| other: a number before a unit, second text | 15 | 477.88 ± 1.1% | 537.36 ± 2.0% | 745.53 ± 1.5% | 32.96 ± 1.1% | 588.71 ± 10.6% | 1108.05 ± 7.7% | 12938.70 ± 2.0% | 480.10 ± 1.2% | 0.89 | 1.00 | 14.50 | 0.81 |
| other: a heading's start tag | 13 | 386.22 ± 2.8% | 395.23 ± 4.3% | 499.61 ± 6.3% | 37.57 ± 2.7% | 575.81 ± 3.2% | 1078.22 ± 2.9% | 15184.80 ± 2.5% | 381.62 ± 5.2% | 0.98 | 1.01 | 10.28 | 0.67 |
| other: a whole word | 11 | 649.49 ± 2.8% | 696.98 ± 1.5% | 1096.04 ± 1.1% | 121.30 ± 11.3% | 547.10 ± 2.1% | 1014.22 ± 2.1% | 21333.57 ± 1.0% | 650.93 ± 13.8% | 0.93 | 1.00 | 5.35 | 1.19 |
| other: a line's first word, second text | 17 | 604.79 ± 3.0% | 654.66 ± 0.9% | 981.58 ± 1.0% | 133.97 ± 0.5% | 653.52 ± 5.4% | refused | refused | 609.76 ± 0.9% | 0.92 | 0.99 | 4.51 | 0.93 |
| other: fourteen octets before an x | 16 | 91.40 ± 0.9% | 139.80 ± 0.9% | 157.20 ± 0.7% | 14.63 ± 2.0% | 420.00 ± 3.7% | 484.84 ± 1.5% | 11404.06 ± 1.5% | 91.61 ± 3.5% | 0.65 | 1.00 | 6.25 | 0.22 |
| other: a Greek word | 8 | 535.22 ± 1.1% | 713.35 ± 1.4% | 1158.82 ± 1.2% | 48.52 ± 0.4% | 1294.47 ± 5.6% | 2416.71 ± 3.6% | refused | 534.61 ± 2.4% | 0.75 | 1.00 | 11.03 | 0.41 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 28366.96 ± 1.6% | not timed | not timed | 21655.53 ± 0.5% | 1964.22 ± 10.6% | not timed | not timed | 28399.23 ± 0.3% | | 1.00 | 1.31 | 14.44 |
| 01-literal/sherlock-casei-en | 522 | 23386.12 ± 4.7% | not timed | not timed | 6733.00 ± 1.0% | 30.21 ± 1.7% | not timed | not timed | 23318.88 ± 2.5% | | 1.00 | 3.47 | 774.21 |
| 01-literal/sherlock-ru | 724 | 26997.94 ± 0.6% | not timed | not timed | 21336.86 ± 1.6% | 1132.63 ± 2.7% | not timed | not timed | 26932.69 ± 1.4% | | 1.00 | 1.27 | 23.84 |
| 01-literal/sherlock-casei-ru | 746 | 9246.38 ± 0.5% | not timed | not timed | 5309.00 ± 1.4% | 32.67 ± 1.1% | not timed | not timed | 9275.57 ± 0.3% | | 1.00 | 1.74 | 282.99 |
| 01-literal/sherlock-zh | 30 | 29474.21 ± 4.5% | not timed | not timed | 26038.46 ± 0.5% | 1266.69 ± 1.1% | not timed | not timed | 29542.22 ± 1.6% | | 1.00 | 1.13 | 23.27 |
| 02-literal-alternate/sherlock-en | 714 | 10053.14 ± 2.1% | not timed | not timed | 7460.90 ± 3.1% | 17.84 ± 0.7% | not timed | not timed | 10036.10 ± 1.1% | | 1.00 | 1.35 | 563.48 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1823.37 ± 1.2% | not timed | not timed | 1917.75 ± 1.7% | 10.49 ± 3.1% | not timed | not timed | 1831.75 ± 2.1% | | 1.00 | 0.95 | 173.80 |
| 02-literal-alternate/sherlock-ru | 899 | 7931.99 ± 2.1% | not timed | not timed | 4082.30 ± 0.7% | 22.93 ± 1.0% | not timed | not timed | 7954.91 ± 1.1% | | 1.00 | 1.94 | 345.91 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1881.23 ± 1.7% | not timed | not timed | 987.21 ± 0.4% | 8.74 ± 1.4% | not timed | not timed | 1889.88 ± 1.5% | | 1.00 | 1.91 | 215.21 |
| 02-literal-alternate/sherlock-zh | 207 | 13565.33 ± 1.5% | not timed | not timed | 8544.84 ± 1.3% | 33.12 ± 0.8% | not timed | not timed | 13310.70 ± 3.4% | | 1.02 | 1.59 | 409.53 |
| 03-date/ascii | 111817 | 112.90 ± 2.1% | not timed | not timed | 87.93 ± 2.7% | 0.20 ± 3.5% | not timed | not timed | 113.31 ± 2.1% | | 1.00 | 1.28 | 568.57 |
| 04-ruff-noqa/real | 84 | 452.31 ± 6.5% | not timed | not timed | 456.38 ± 2.3% | 19.70 ± 1.9% | not timed | not timed | 452.78 ± 0.4% | | 1.00 | 0.99 | 22.96 |
| 04-ruff-noqa/tweaked | 44 | 778.78 ± 0.8% | not timed | not timed | 448.99 ± 0.5% | 316.60 ± 2.0% | not timed | not timed | 780.67 ± 1.4% | | 1.00 | 1.73 | 2.46 |
| 05-lexer-veryl/single | 124800 | 4.43 ± 1.8% | not timed | not timed | 4.83 ± 10.2% | 0.21 ± 3.8% | not timed | not timed | 4.58 ± 27.5% | | 0.97 | 0.92 | 21.28 |
| 06-cloud-flare-redos/original | 107 | 407.60 ± 1.0% | not timed | not timed | 197.37 ± 1.0% | 24.85 ± 0.8% | not timed | not timed | 408.06 ± 0.2% | | 1.00 | 2.07 | 16.40 |
| 06-cloud-flare-redos/simplified-short | 102 | 399.47 ± 1.6% | not timed | not timed | 179.68 ± 1.3% | 26.32 ± 2.4% | not timed | not timed | 398.91 ± 0.4% | | 1.00 | 2.22 | 15.18 |
| 06-cloud-flare-redos/simplified-long | 10000 | 479.79 ± 0.7% | not timed | not timed | 213.92 ± 3.1% | 28.53 ± 1.7% | not timed | not timed | 480.84 ± 0.2% | | 1.00 | 2.24 | 16.82 |
| 07-unicode-character-data/parse-line | 558784 | 225.20 ± 0.8% | not timed | not timed | 174.02 ± 1.1% | 40.02 ± 2.7% | not timed | not timed | 224.66 ± 1.5% | | 1.00 | 1.29 | 5.63 |
| 08-words/all-english | 56691 | 106.69 ± 0.9% | not timed | not timed | 74.54 ± 0.4% | 11.78 ± 11.5% | not timed | not timed | 106.98 ± 1.3% | | 1.00 | 1.43 | 9.05 |
| 08-words/long-english | 839 | 520.15 ± 4.5% | not timed | not timed | 496.55 ± 0.2% | 29.55 ± 11.9% | not timed | not timed | 521.16 ± 1.1% | | 1.00 | 1.05 | 17.60 |
| 09-aws-keys/full | 0 | 944.11 ± 1.1% | not timed | not timed | 468.55 ± 3.1% | 54.55 ± 5.7% | not timed | not timed | 944.15 ± 1.0% | | 1.00 | 2.01 | 17.31 |
| 09-aws-keys/quick | 0 | 1019.39 ± 1.8% | not timed | not timed | 742.57 ± 2.9% | 356.39 ± 1.4% | not timed | not timed | 1017.42 ± 2.0% | | 1.00 | 1.37 | 2.86 |
| 10-bounded-repeat/letters-en | 1833 | 531.17 ± 4.1% | not timed | not timed | 452.35 ± 1.0% | 19.19 ± 1.4% | not timed | not timed | 533.11 ± 6.0% | | 1.00 | 1.17 | 27.68 |
| 10-bounded-repeat/letters-ru | 3475 | 437.13 ± 1.7% | not timed | not timed | 403.41 ± 1.5% | 21.05 ± 5.1% | not timed | not timed | 438.21 ± 1.7% | | 1.00 | 1.08 | 20.76 |
| 10-bounded-repeat/context | 53 | 96.83 ± 1.8% | not timed | not timed | 59.96 ± 1.5% | 19.09 ± 0.6% | not timed | not timed | 96.22 ± 3.6% | | 1.01 | 1.61 | 5.07 |
| 10-bounded-repeat/capitals | 11 | 534.32 ± 9.7% | not timed | not timed | 508.70 ± 0.6% | 35.45 ± 0.3% | not timed | not timed | 536.25 ± 8.7% | | 1.00 | 1.05 | 15.07 |
| 11-unstructured-to-json/extract | 600 | 62.32 ± 1.5% | not timed | not timed | 63.65 ± 0.5% | 49.96 ± 2.5% | not timed | not timed | 62.25 ± 2.1% | | 1.00 | 0.98 | 1.25 |
| 12-dictionary/single | 1 | 455.21 ± 1.4% | not timed | not timed | 436.57 ± 3.7% | 0.37 ± 4.5% | not timed | not timed | 455.00 ± 5.0% | | 1.00 | 1.04 | 1235.53 |
| 14-quadratic/1x | 100 | 24.01 ± 2.3% | not timed | not timed | 10.89 ± 3.0% | 0.96 ± 12.3% | not timed | not timed | 24.15 ± 2.0% | | 0.99 | 2.21 | 24.90 |
| 14-quadratic/2x | 200 | 21.70 ± 8.0% | not timed | not timed | 5.32 ± 3.3% | 0.54 ± 2.0% | not timed | not timed | 21.84 ± 1.3% | | 0.99 | 4.08 | 39.91 |
| 14-quadratic/10x | 1000 | 11.54 ± 6.6% | not timed | not timed | 1.03 ± 0.1% | 0.12 ± 1.3% | not timed | not timed | 11.58 ± 0.6% | | 1.00 | 11.21 | 97.23 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 4.9% | not timed | not timed | 0.34 ± 1.3% | 0.53 ± 3.0% | not timed | not timed | 1.10 ± 5.1% | | 0.99 | 3.17 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 130.51 ± 1.5% | not timed | not timed | 11.93 ± 2.5% | 135.00 ± 1.2% | not timed | not timed | 130.73 ± 3.2% | | 1.00 | 10.94 | 0.97 |
| 05-lexer-veryl/compile-single | 1 | 13.01 ± 1.3% | not timed | not timed | 2.28 ± 1.1% | 6.14 ± 3.1% | not timed | not timed | 13.12 ± 1.5% | | 0.99 | 5.70 | 2.12 |
| 07-unicode-character-data/compile | 1 | 126.17 ± 1.2% | not timed | not timed | 24.71 ± 1.8% | 34.38 ± 2.7% | not timed | not timed | 125.66 ± 1.8% | | 1.00 | 5.11 | 3.67 |
| 09-aws-keys/compile-full | 1 | 46.76 ± 9.2% | not timed | not timed | 6.91 ± 3.2% | 21.89 ± 5.2% | not timed | not timed | 46.54 ± 2.7% | | 1.00 | 6.77 | 2.14 |
| 09-aws-keys/compile-quick | 1 | 180.69 ± 12.2% | not timed | not timed | 45.70 ± 1.6% | 126.24 ± 2.3% | not timed | not timed | 181.53 ± 2.6% | | 1.00 | 3.95 | 1.43 |
| 10-bounded-repeat/compile-context | 1 | 50.43 ± 2.2% | not timed | not timed | 10.93 ± 1.7% | 16.12 ± 2.6% | not timed | not timed | 51.68 ± 2.5% | | 0.98 | 4.62 | 3.13 |
| 10-bounded-repeat/compile-capitals | 1 | 68.98 ± 2.1% | not timed | not timed | 8.28 ± 0.2% | 23.51 ± 1.9% | not timed | not timed | 70.38 ± 0.8% | | 0.98 | 8.33 | 2.93 |
| 11-unstructured-to-json/compile | 1 | 190.63 ± 2.0% | not timed | not timed | 38.68 ± 3.9% | 64.48 ± 3.1% | not timed | not timed | 191.25 ± 1.2% | | 1.00 | 4.93 | 2.96 |
| 12-dictionary/compile-single | 1 | 0.29 ± 2.2% | not timed | not timed | 0.06 ± 1.2% | 0.09 ± 16.1% | not timed | not timed | 0.29 ± 9.2% | | 1.01 | 4.71 | 3.07 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.22 ± 5.5% | not timed | not timed | 6.22 ± 10.6% | 0.60 ± 15.8% | not timed | not timed | 6.22 ± 2.7% | | 1.00 | 1.00 | 10.39 |
| dictionary/search/english-10 | 690 | 335.95 ± 17.7% | not timed | not timed | 96.67 ± 4.2% | 0.01 ± 1.8% | not timed | not timed | 337.28 ± 18.0% | | 1.00 | 3.48 | 55070.52 |
| dictionary/search/english-15 | 15 | 449.12 ± 3.2% | not timed | not timed | 434.17 ± 0.9% | 0.35 ± 1.0% | not timed | not timed | 453.53 ± 2.0% | | 0.99 | 1.03 | 1272.08 |
| folly/awyer-inn-busted | 1 | 17870.48 ± 2.7% | not timed | not timed | 107.69 ± 1.9% | 41.26 ± 8.1% | not timed | not timed | 18230.85 ± 0.9% | | 0.98 | 165.94 | 433.08 |
| folly/literal-never-match-rare | 0 | 24760.76 ± 0.6% | not timed | not timed | 22701.61 ± 4.1% | 28736.58 ± 1.3% | not timed | not timed | 24787.89 ± 1.7% | | 1.00 | 1.09 | 0.86 |
| folly/literal-never-match-frequent | 0 | 15887.65 ± 0.7% | not timed | not timed | 22727.99 ± 1.2% | 2090.43 ± 1.7% | not timed | not timed | 15876.94 ± 1.4% | | 1.00 | 0.70 | 7.60 |
| folly/literal-never-match-tricksy | 1 | 17556.28 ± 7.2% | not timed | not timed | 3173.31 ± 18.3% | 1297.36 ± 2.3% | not timed | not timed | 17686.50 ± 0.2% | | 0.99 | 5.53 | 13.53 |
| grep/every-line | 239963 | 1187.73 ± 1.0% | not timed | not timed | 745.16 ± 3.6% | 322.92 ± 29.5% | not timed | not timed | 1188.13 ± 3.0% | | 1.00 | 1.59 | 3.68 |
| grep/long-words-ascii | 5073 | 494.24 ± 0.6% | not timed | not timed | 414.18 ± 0.7% | 40.94 ± 7.5% | not timed | not timed | 494.35 ± 3.5% | | 1.00 | 1.19 | 12.07 |
| imported/leipzig/twain | 811 | 23850.26 ± 0.9% | not timed | not timed | 22241.04 ± 2.8% | 9811.64 ± 18.2% | not timed | not timed | 23622.88 ± 1.9% | | 1.01 | 1.07 | 2.43 |
| imported/leipzig/twain-insensitive | 965 | 11039.92 ± 2.9% | not timed | not timed | 9008.80 ± 2.0% | 39.74 ± 1.4% | not timed | not timed | 11223.48 ± 1.6% | | 0.98 | 1.23 | 277.79 |
| imported/leipzig/shing | 1540 | 16494.98 ± 6.6% | not timed | not timed | 14022.21 ± 1.4% | 32.39 ± 2.3% | not timed | not timed | 16636.98 ± 2.9% | | 0.99 | 1.18 | 509.25 |
| imported/leipzig/huck-saw | 262 | 15047.52 ± 4.1% | not timed | not timed | 13863.54 ± 0.5% | 32.93 ± 2.6% | not timed | not timed | 15451.85 ± 3.9% | | 0.97 | 1.09 | 456.90 |
| imported/leipzig/word-ending-nn | 262 | 510.79 ± 0.4% | not timed | not timed | 509.32 ± 0.3% | 22.70 ± 2.6% | not timed | not timed | 510.95 ± 0.6% | | 1.00 | 1.00 | 22.50 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 8088.67 ± 3.7% | not timed | not timed | 3519.62 ± 1.0% | 9.81 ± 0.5% | not timed | not timed | 8074.97 ± 2.4% | | 1.00 | 2.30 | 824.84 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 13324.75 ± 2.8% | not timed | not timed | 12647.34 ± 0.6% | 18.04 ± 3.5% | not timed | not timed | 13461.91 ± 5.3% | | 0.99 | 1.05 | 738.58 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4572.68 ± 2.2% | not timed | not timed | 797.98 ± 4.4% | 10.14 ± 1.1% | not timed | not timed | 4630.15 ± 2.2% | | 0.99 | 5.73 | 450.92 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 11903.57 ± 3.2% | not timed | not timed | 508.41 ± 1.0% | 11.34 ± 1.9% | not timed | not timed | 12125.56 ± 3.8% | | 0.98 | 23.41 | 1049.99 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 11415.15 ± 3.1% | not timed | not timed | 508.50 ± 0.4% | 9.45 ± 0.8% | not timed | not timed | 11453.72 ± 5.1% | | 1.00 | 22.45 | 1208.01 |
| imported/leipzig/tom-river | 2 | 9261.07 ± 3.5% | not timed | not timed | 10347.85 ± 2.7% | 32.39 ± 1.9% | not timed | not timed | 9315.27 ± 4.1% | | 0.99 | 0.89 | 285.88 |
| imported/leipzig/ing | 78424 | 499.77 ± 1.3% | not timed | not timed | 468.42 ± 1.5% | 26.18 ± 4.3% | not timed | not timed | 499.69 ± 1.5% | | 1.00 | 1.07 | 19.09 |
| imported/leipzig/ing-whitespace | 55248 | 1591.25 ± 1.3% | not timed | not timed | 1814.58 ± 1.9% | 19.23 ± 2.7% | not timed | not timed | 1595.14 ± 4.0% | | 1.00 | 0.88 | 82.74 |
| imported/leipzig/awyer-inn | 209 | 7286.07 ± 1.0% | not timed | not timed | 9164.08 ± 0.4% | 21.68 ± 0.6% | not timed | not timed | 7386.72 ± 4.3% | | 0.99 | 0.80 | 336.01 |
| imported/leipzig/quotes-bounded | 8886 | 1992.83 ± 1.7% | not timed | not timed | 2728.87 ± 2.5% | 35.55 ± 0.5% | not timed | not timed | 2013.46 ± 1.9% | | 0.99 | 0.73 | 56.06 |
| imported/leipzig/non-ascii-alternate | 2 | 18342.81 ± 4.9% | not timed | not timed | 14233.13 ± 1.3% | 46.07 ± 2.4% | not timed | not timed | 18957.46 ± 3.7% | | 0.97 | 1.29 | 398.15 |
| imported/leipzig/math-symbols | 69 | 2015.58 ± 1.6% | not timed | not timed | 510.67 ± 0.4% | 34.46 ± 1.5% | not timed | not timed | 2038.59 ± 0.8% | | 0.99 | 3.95 | 58.50 |
| imported/leipzig/bounded-strings-ending-z | 0 | 511.12 ± 0.5% | not timed | not timed | 509.01 ± 1.6% | 23.58 ± 2.9% | not timed | not timed | 511.18 ± 1.2% | | 1.00 | 1.00 | 21.68 |
| imported/lh3lh3-reb/uri | 17549 | 830.13 ± 1.7% | not timed | not timed | 849.00 ± 1.5% | 25.28 ± 2.7% | not timed | not timed | 833.90 ± 4.7% | | 1.00 | 0.98 | 32.84 |
| imported/lh3lh3-reb/email | 15057 | 1286.78 ± 0.5% | not timed | not timed | 853.82 ± 1.7% | 28.77 ± 2.4% | not timed | not timed | 1287.18 ± 2.2% | | 1.00 | 1.51 | 44.72 |
| imported/lh3lh3-reb/date | 668 | 990.38 ± 1.8% | not timed | not timed | 761.90 ± 0.3% | 45.37 ± 3.9% | not timed | not timed | 993.97 ± 0.7% | | 1.00 | 1.30 | 21.83 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 647.19 ± 3.0% | not timed | not timed | 378.52 ± 0.5% | 14.23 ± 1.7% | not timed | not timed | 642.83 ± 7.9% | | 1.01 | 1.71 | 45.48 |
| imported/mariomka/email | 92 | 20089.23 ± 1.2% | not timed | not timed | 24650.30 ± 10.4% | 30.50 ± 1.6% | not timed | not timed | 20092.27 ± 1.5% | | 1.00 | 0.81 | 658.76 |
| imported/mariomka/uri | 5301 | 5119.89 ± 4.0% | not timed | not timed | 5888.28 ± 0.5% | 31.09 ± 1.3% | not timed | not timed | 5133.76 ± 2.1% | | 1.00 | 0.87 | 164.67 |
| imported/mariomka/ip | 5 | 1955.01 ± 4.7% | not timed | not timed | 1947.38 ± 0.4% | 20.85 ± 1.2% | not timed | not timed | 1957.27 ± 5.1% | | 1.00 | 1.00 | 93.76 |
| imported/rsc/no-exponential | 0 | 802.83 ± 2.8% | not timed | not timed | 516.56 ± 0.3% | 22.69 ± 6.0% | not timed | not timed | 816.64 ± 2.4% | | 0.98 | 1.55 | 35.38 |
| imported/rsc/literal | 1 | 2071.17 ± 12.3% | not timed | not timed | 2196.19 ± 0.2% | 215.06 ± 16.5% | not timed | not timed | 2314.29 ± 14.1% | | 0.89 | 0.94 | 9.63 |
| imported/rsc/not-literal | 2 | 840.30 ± 1.7% | not timed | not timed | 1091.73 ± 1.4% | 45.59 ± 4.2% | not timed | not timed | 842.56 ± 11.7% | | 1.00 | 0.77 | 18.43 |
| imported/rsc/match-class | 1 | 1674.40 ± 1.4% | not timed | not timed | 2276.74 ± 0.6% | 52.84 ± 2.8% | not timed | not timed | 1683.14 ± 2.9% | | 0.99 | 0.74 | 31.69 |
| imported/rsc/match-class-in-range | 1 | 1676.11 ± 2.5% | not timed | not timed | 3473.74 ± 1.8% | 57.24 ± 15.9% | not timed | not timed | 1676.50 ± 3.7% | | 1.00 | 0.48 | 29.28 |
| imported/rsc/match-class-unicode | 1 | 510.32 ± 2.0% | not timed | not timed | 472.95 ± 0.6% | 64.29 ± 8.5% | not timed | not timed | 509.34 ± 3.1% | | 1.00 | 1.08 | 7.94 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1181.81 ± 3.0% | not timed | not timed | 1099.73 ± 4.0% | 287.32 ± 20.9% | not timed | not timed | 1185.90 ± 1.9% | | 1.00 | 1.07 | 4.11 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17767.78 ± 11.3% | not timed | not timed | 16649.64 ± 3.2% | 4318.82 ± 2.4% | not timed | not timed | 17807.06 ± 3.6% | | 1.00 | 1.07 | 4.11 |
| imported/rsc/anchored-literal-short-match | 4 | 607.43 ± 4.9% | not timed | not timed | 794.42 ± 5.3% | 85.63 ± 12.4% | not timed | not timed | 599.78 ± 3.0% | | 1.01 | 0.76 | 7.09 |
| imported/rsc/anchored-literal-long-match | 4 | 9033.49 ± 5.6% | not timed | not timed | 11911.63 ± 1.2% | 1260.05 ± 4.3% | not timed | not timed | 9104.22 ± 4.9% | | 0.99 | 0.76 | 7.17 |
| imported/rsc/one-pass-short | 17 | 548.52 ± 2.2% | not timed | not timed | 372.30 ± 0.5% | 31.49 ± 11.2% | not timed | not timed | 523.63 ± 9.6% | | 1.05 | 1.47 | 17.42 |
| imported/rsc/one-pass-short-not | 17 | 348.88 ± 11.3% | not timed | not timed | 357.87 ± 8.1% | 28.47 ± 13.0% | not timed | not timed | 362.62 ± 6.2% | | 0.96 | 0.97 | 12.26 |
| imported/rsc/one-pass-long-prefix | 26 | 516.01 ± 13.0% | not timed | not timed | 417.21 ± 3.5% | 99.25 ± 18.5% | not timed | not timed | 517.62 ± 5.1% | | 1.00 | 1.24 | 5.20 |
| imported/rsc/one-pass-long-prefix-not | 26 | 532.09 ± 11.6% | not timed | not timed | 436.34 ± 1.0% | 74.21 ± 18.6% | not timed | not timed | 531.60 ± 3.8% | | 1.00 | 1.22 | 7.17 |
| imported/rsc/long-needle1 | 31 | 30779.14 ± 1.4% | not timed | not timed | 27452.96 ± 6.2% | 3.88 ± 2.8% | not timed | not timed | 30759.89 ± 3.3% | | 1.00 | 1.12 | 7928.61 |
| imported/rsc/long-needle2 | 31 | 30506.04 ± 1.1% | not timed | not timed | 172.17 ± 4.4% | 3.90 ± 2.0% | not timed | not timed | 30439.27 ± 3.6% | | 1.00 | 177.18 | 7825.51 |
| imported/rsc/easy0-32 | 26 | 1722.39 ± 3.5% | not timed | not timed | 1929.42 ± 4.7% | 147.55 ± 24.8% | not timed | not timed | 1744.60 ± 9.6% | | 0.99 | 0.89 | 11.67 |
| imported/rsc/easy0-1k | 26 | 18314.85 ± 0.6% | not timed | not timed | 18129.33 ± 1.0% | 2582.37 ± 22.5% | not timed | not timed | 18412.21 ± 1.8% | | 0.99 | 1.01 | 7.09 |
| imported/rsc/easy0-32k | 26 | 38915.47 ± 2.0% | not timed | not timed | 30851.21 ± 2.7% | 20630.04 ± 30.5% | not timed | not timed | 38853.91 ± 3.1% | | 1.00 | 1.26 | 1.89 |
| imported/rsc/easy0-1mb | 26 | 35464.63 ± 2.1% | not timed | not timed | 27086.19 ± 1.3% | 41371.90 ± 0.7% | not timed | not timed | 35485.47 ± 1.0% | | 1.00 | 1.31 | 0.86 |
| imported/rsc/easy1-32 | 19 | 1050.67 ± 4.7% | not timed | not timed | 1066.48 ± 1.6% | 134.62 ± 16.7% | not timed | not timed | 1032.97 ± 3.2% | | 1.02 | 0.99 | 7.80 |
| imported/rsc/easy1-1k | 19 | 21562.74 ± 0.8% | not timed | not timed | 21746.00 ± 2.6% | 2552.30 ± 23.6% | not timed | not timed | 21199.65 ± 3.6% | | 1.02 | 0.99 | 8.45 |
| imported/rsc/easy1-32k | 19 | 677597.92 ± 3.2% | not timed | not timed | 679712.16 ± 0.4% | 22595.89 ± 39.3% | not timed | not timed | 677699.81 ± 0.3% | | 1.00 | 1.00 | 29.99 |
| imported/rsc/easy1-1mb | 19 | 21530420.98 ± 0.4% | not timed | not timed | 21881795.38 ± 0.3% | 43767.32 ± 3.7% | not timed | not timed | 21356304.31 ± 3.4% | | 1.01 | 0.98 | 491.93 |
| imported/rsc/medium-32 | 27 | 958.80 ± 3.1% | not timed | not timed | 975.25 ± 1.8% | 67.98 ± 11.8% | not timed | not timed | 965.88 ± 1.0% | | 0.99 | 0.98 | 14.10 |
| imported/rsc/medium-1k | 27 | 17238.39 ± 2.1% | not timed | not timed | 17597.57 ± 1.3% | 71.69 ± 1.4% | not timed | not timed | 17251.01 ± 0.9% | | 1.00 | 0.98 | 240.47 |
| imported/rsc/medium-32k | 27 | 529539.47 ± 3.9% | not timed | not timed | 549966.00 ± 3.4% | 51.79 ± 0.9% | not timed | not timed | 534195.27 ± 5.9% | | 0.99 | 0.96 | 10225.44 |
| imported/rsc/medium-1mb | 27 | 17205511.73 ± 2.4% | not timed | not timed | 17606832.23 ± 2.6% | 52.62 ± 1.2% | not timed | not timed | 17210141.05 ± 3.1% | | 1.00 | 0.98 | 326991.07 |
| imported/rsc/hard-32 | 58 | 461.21 ± 2.2% | not timed | not timed | 396.44 ± 0.7% | 49.85 ± 10.9% | not timed | not timed | 462.16 ± 0.3% | | 1.00 | 1.16 | 9.25 |
| imported/rsc/hard-1k | 27 | 16722.65 ± 0.6% | not timed | not timed | 15586.07 ± 0.4% | 41.04 ± 1.1% | not timed | not timed | 16776.08 ± 1.9% | | 1.00 | 1.07 | 407.52 |
| imported/rsc/hard-32k | 27 | 521677.28 ± 13.2% | not timed | not timed | 487628.37 ± 1.2% | 28.84 ± 0.9% | not timed | not timed | 521212.34 ± 13.6% | | 1.00 | 1.07 | 18091.61 |
| imported/rsc/hard-1mb | 51 | 9244602.70 ± 14.7% | not timed | not timed | 8113204.10 ± 0.2% | 29.32 ± 2.1% | not timed | not timed | 9254403.30 ± 10.8% | | 1.00 | 1.14 | 315250.99 |
| imported/rsc/reallyhard0-32 | 58 | 281.63 ± 7.3% | not timed | not timed | 239.27 ± 0.2% | 51.31 ± 13.3% | not timed | not timed | 281.86 ± 0.4% | | 1.00 | 1.18 | 5.49 |
| imported/rsc/reallyhard0-1k | 27 | 502.92 ± 0.7% | not timed | not timed | 499.01 ± 0.4% | 41.07 ± 2.2% | not timed | not timed | 502.90 ± 0.6% | | 1.00 | 1.01 | 12.24 |
| imported/rsc/reallyhard0-32k | 27 | 510.32 ± 0.3% | not timed | not timed | 510.31 ± 3.4% | 28.85 ± 2.7% | not timed | not timed | 510.96 ± 0.3% | | 1.00 | 1.00 | 17.69 |
| imported/rsc/reallyhard0-1mb | 51 | 511.45 ± 1.8% | not timed | not timed | 511.60 ± 1.7% | 29.00 ± 3.2% | not timed | not timed | 511.45 ± 1.5% | | 1.00 | 1.00 | 17.64 |
| imported/rsc/reallyreallyhard0-32 | 47 | 305.36 ± 3.1% | not timed | not timed | 217.72 ± 2.4% | 59.44 ± 15.8% | not timed | not timed | 307.86 ± 1.5% | | 0.99 | 1.40 | 5.14 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7319.40 ± 1.0% | not timed | not timed | 8402.24 ± 12.8% | 32.64 ± 1.6% | not timed | not timed | 7314.91 ± 0.3% | | 1.00 | 0.87 | 224.26 |
| imported/rsc/reallyreallyhard0-32k | 16 | 35603.60 ± 0.7% | not timed | not timed | 29574.28 ± 0.8% | 24.31 ± 0.8% | not timed | not timed | 35613.81 ± 1.7% | | 1.00 | 1.20 | 1464.32 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 30789.05 ± 2.0% | not timed | not timed | 26899.91 ± 3.8% | 24.39 ± 0.4% | not timed | not timed | 30830.20 ± 2.2% | | 1.00 | 1.14 | 1262.40 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 299.06 ± 2.3% | not timed | not timed | 220.61 ± 9.8% | 59.10 ± 11.1% | not timed | not timed | 300.00 ± 1.6% | | 1.00 | 1.36 | 5.06 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5858.26 ± 12.8% | not timed | not timed | 7997.64 ± 1.0% | 32.68 ± 0.2% | not timed | not timed | 5892.55 ± 1.3% | | 0.99 | 0.73 | 179.25 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 34262.88 ± 0.5% | not timed | not timed | 29565.15 ± 0.1% | 24.31 ± 1.7% | not timed | not timed | 34160.31 ± 0.3% | | 1.00 | 1.16 | 1409.62 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 30768.87 ± 0.1% | not timed | not timed | 27051.34 ± 0.7% | 24.35 ± 5.4% | not timed | not timed | 30763.87 ± 0.2% | | 1.00 | 1.14 | 1263.37 |
| imported/sherlock/name-sherlock | 776 | 26913.92 ± 4.4% | not timed | not timed | 24999.22 ± 2.1% | 10057.44 ± 16.9% | not timed | not timed | 26852.24 ± 2.7% | | 1.00 | 1.08 | 2.68 |
| imported/sherlock/name-holmes | 2766 | 18893.64 ± 1.5% | not timed | not timed | 19572.90 ± 3.3% | 3217.15 ± 12.4% | not timed | not timed | 19051.06 ± 2.1% | | 0.99 | 0.97 | 5.87 |
| imported/sherlock/name-sherlock-holmes | 1365 | 27158.60 ± 1.5% | not timed | not timed | 24538.82 ± 1.1% | 8079.40 ± 50.3% | not timed | not timed | 27087.68 ± 1.4% | | 1.00 | 1.11 | 3.36 |
| imported/sherlock/name-sherlock-casei | 816 | 24298.15 ± 0.2% | not timed | not timed | 8152.50 ± 0.8% | 30.15 ± 1.3% | not timed | not timed | 24340.26 ± 1.6% | | 1.00 | 2.98 | 805.96 |
| imported/sherlock/name-holmes-casei | 2802 | 15339.22 ± 1.8% | not timed | not timed | 5706.23 ± 8.6% | 40.96 ± 0.8% | not timed | not timed | 15361.11 ± 0.7% | | 1.00 | 2.69 | 374.46 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 21442.15 ± 3.5% | not timed | not timed | 7969.47 ± 1.0% | 30.37 ± 1.6% | not timed | not timed | 21460.30 ± 7.6% | | 1.00 | 2.69 | 705.99 |
| imported/sherlock/name-whitespace | 1461 | 18741.57 ± 3.7% | not timed | not timed | 19752.06 ± 4.3% | 6507.74 ± 26.0% | not timed | not timed | 19017.66 ± 2.0% | | 0.99 | 0.95 | 2.88 |
| imported/sherlock/name-alt1 | 1142 | 17517.00 ± 3.3% | not timed | not timed | 27844.05 ± 2.1% | 3981.84 ± 25.8% | not timed | not timed | 17644.96 ± 2.9% | | 0.99 | 0.63 | 4.40 |
| imported/sherlock/name-alt2 | 3542 | 11521.16 ± 1.8% | not timed | not timed | 7133.77 ± 0.7% | 32.78 ± 0.4% | not timed | not timed | 11512.87 ± 0.8% | | 1.00 | 1.62 | 351.48 |
| imported/sherlock/name-alt3 | 4507 | 8654.14 ± 1.9% | not timed | not timed | 6442.43 ± 2.2% | 10.41 ± 2.6% | not timed | not timed | 8533.87 ± 2.5% | | 1.01 | 1.34 | 831.08 |
| imported/sherlock/name-alt3-casei | 4593 | 1422.59 ± 1.5% | not timed | not timed | 1141.73 ± 0.6% | 6.32 ± 1.8% | not timed | not timed | 1424.90 ± 2.9% | | 1.00 | 1.25 | 225.07 |
| imported/sherlock/name-alt4 | 3686 | 7946.40 ± 1.5% | not timed | not timed | 6641.53 ± 1.8% | 32.80 ± 3.2% | not timed | not timed | 7954.18 ± 3.9% | | 1.00 | 1.20 | 242.25 |
| imported/sherlock/name-alt4-casei | 4254 | 3214.01 ± 3.6% | not timed | not timed | 3381.75 ± 0.9% | 17.96 ± 2.1% | not timed | not timed | 3224.54 ± 5.5% | | 1.00 | 0.95 | 178.93 |
| imported/sherlock/name-alt5 | 4028 | 10308.92 ± 3.2% | not timed | not timed | 6841.73 ± 1.1% | 23.11 ± 10.0% | not timed | not timed | 10292.79 ± 1.0% | | 1.00 | 1.51 | 446.11 |
| imported/sherlock/name-alt5-casei | 4104 | 5015.38 ± 4.0% | not timed | not timed | 2354.05 ± 1.9% | 13.10 ± 2.8% | not timed | not timed | 5044.88 ± 4.3% | | 0.99 | 2.13 | 382.94 |
| imported/sherlock/no-match-uncommon | 0 | 30861.78 ± 4.1% | not timed | not timed | 26311.42 ± 1.5% | 39038.94 ± 5.5% | not timed | not timed | 30942.12 ± 1.1% | | 1.00 | 1.17 | 0.79 |
| imported/sherlock/no-match-common | 0 | 30608.09 ± 3.1% | not timed | not timed | 26339.15 ± 3.0% | 1610.72 ± 0.9% | not timed | not timed | 30667.58 ± 0.7% | | 1.00 | 1.16 | 19.00 |
| imported/sherlock/no-match-really-common | 0 | 26473.64 ± 1.3% | not timed | not timed | 25797.21 ± 8.2% | 1595.81 ± 1.7% | not timed | not timed | 26533.58 ± 2.6% | | 1.00 | 1.03 | 16.59 |
| imported/sherlock/the-lower | 21654 | 2237.29 ± 2.1% | not timed | not timed | 1947.58 ± 1.9% | 227.51 ± 15.8% | not timed | not timed | 2255.50 ± 2.1% | | 0.99 | 1.15 | 9.83 |
| imported/sherlock/the-upper | 2223 | 14902.75 ± 1.0% | not timed | not timed | 16389.45 ± 2.7% | 2572.18 ± 1.4% | not timed | not timed | 15049.19 ± 1.6% | | 0.99 | 0.91 | 5.79 |
| imported/sherlock/the-casei | 23961 | 2073.02 ± 3.6% | not timed | not timed | 1158.91 ± 2.0% | 37.07 ± 18.2% | not timed | not timed | 2097.53 ± 3.3% | | 0.99 | 1.79 | 55.93 |
| imported/sherlock/everything-greedy | 581881 | 264.08 ± 1.3% | not timed | not timed | 150.67 ± 0.4% | 25.37 ± 28.9% | not timed | not timed | 263.27 ± 0.5% | | 1.00 | 1.75 | 10.41 |
| imported/sherlock/everything-greedy-nl | 594933 | 426.62 ± 0.6% | not timed | not timed | 191.72 ± 2.4% | 27.25 ± 3.1% | not timed | not timed | 428.89 ± 3.5% | | 0.99 | 2.23 | 15.65 |
| imported/sherlock/letters | 447175 | 53.65 ± 8.5% | not timed | not timed | 33.92 ± 1.6% | 5.39 ± 16.7% | not timed | not timed | 53.64 ± 1.5% | | 1.00 | 1.58 | 9.95 |
| imported/sherlock/letters-upper | 14180 | 377.55 ± 3.1% | not timed | not timed | 322.69 ± 0.4% | 25.93 ± 17.5% | not timed | not timed | 376.02 ± 1.3% | | 1.00 | 1.17 | 14.56 |
| imported/sherlock/letters-lower | 432995 | 54.16 ± 1.6% | not timed | not timed | 34.69 ± 2.9% | 6.10 ± 41.5% | not timed | not timed | 54.20 ± 3.5% | | 1.00 | 1.56 | 8.88 |
| imported/sherlock/words | 447639 | 103.44 ± 0.9% | not timed | not timed | 74.94 ± 0.4% | 12.91 ± 26.7% | not timed | not timed | 102.68 ± 1.3% | | 1.01 | 1.38 | 8.01 |
| imported/sherlock/before-holmes | 4073 | 10381.60 ± 2.3% | not timed | not timed | 11829.62 ± 2.8% | 22.47 ± 0.3% | not timed | not timed | 10345.80 ± 1.4% | | 1.00 | 0.88 | 461.92 |
| imported/sherlock/before-after-holmes | 2593 | 9751.30 ± 1.6% | not timed | not timed | 12574.15 ± 2.4% | 22.46 ± 0.8% | not timed | not timed | 9796.26 ± 2.8% | | 1.00 | 0.78 | 434.16 |
| imported/sherlock/holmes-cochar-watson | 150 | 7594.96 ± 2.2% | not timed | not timed | 5799.35 ± 4.9% | 32.88 ± 2.8% | not timed | not timed | 7657.66 ± 2.7% | | 0.99 | 1.31 | 231.02 |
| imported/sherlock/holmes-coword-watson | 14309 | 1052.90 ± 2.0% | not timed | not timed | 1043.62 ± 0.3% | 6.54 ± 0.9% | not timed | not timed | 1050.73 ± 0.4% | | 1.00 | 1.01 | 160.98 |
| imported/sherlock/quotes | 14437 | 1259.84 ± 2.0% | not timed | not timed | 1664.22 ± 6.5% | 32.53 ± 0.6% | not timed | not timed | 1261.59 ± 1.4% | | 1.00 | 0.76 | 38.73 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 22027.02 ± 4.7% | not timed | not timed | 21283.51 ± 1.3% | 38.45 ± 0.5% | not timed | not timed | 22019.52 ± 7.8% | | 1.00 | 1.03 | 572.92 |
| imported/sherlock/word-ending-n | 35297 | 387.74 ± 1.4% | not timed | not timed | 345.29 ± 2.1% | 21.38 ± 23.0% | not timed | not timed | 388.43 ± 1.4% | | 1.00 | 1.12 | 18.14 |
| imported/sherlock/repeated-class-negation | 2130 | 11614.10 ± 5.3% | not timed | not timed | 14368.83 ± 3.6% | 9.87 ± 1.3% | not timed | not timed | 11515.51 ± 4.5% | | 1.01 | 0.81 | 1176.67 |
| imported/sherlock/ing-suffix | 20547 | 476.77 ± 1.7% | not timed | not timed | 434.87 ± 0.4% | 26.75 ± 0.9% | not timed | not timed | 473.34 ± 1.5% | | 1.01 | 1.10 | 17.82 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1380.97 ± 3.0% | not timed | not timed | 2145.47 ± 3.0% | 19.29 ± 0.6% | not timed | not timed | 1387.51 ± 3.3% | | 1.00 | 0.64 | 71.61 |
| opt/accelerate/whole-line | 239963 | 441.81 ± 0.4% | not timed | not timed | 352.08 ± 0.2% | 89.48 ± 16.3% | not timed | not timed | 440.38 ± 0.7% | | 1.00 | 1.25 | 4.94 |
| opt/accelerate/non-dna | 16745 | 425.21 ± 2.5% | not timed | not timed | 401.62 ± 0.8% | 29.61 ± 64.5% | not timed | not timed | 426.26 ± 0.3% | | 1.00 | 1.06 | 14.36 |
| opt/backtrack/words-english | 40536 | 112.10 ± 6.5% | not timed | not timed | 99.88 ± 21.2% | 18.20 ± 7.1% | not timed | not timed | 113.31 ± 1.1% | | 0.99 | 1.12 | 6.16 |
| opt/fixed-length/too-small-ascii | 0 | 1089.02 ± 3.3% | not timed | not timed | 782.79 ± 1.1% | 107.03 ± 3.2% | not timed | not timed | 1087.93 ± 0.7% | | 1.00 | 1.39 | 10.17 |
| opt/fixed-length/too-big-ascii | 0 | 9408.68 ± 0.3% | not timed | not timed | 6369.83 ± 3.1% | 131.77 ± 1.2% | not timed | not timed | 9413.95 ± 0.9% | | 1.00 | 1.48 | 71.40 |
| opt/fixed-length/go33484-1 | 0 | 1804591.31 ± 2.0% | not timed | not timed | 1243534.65 ± 1.8% | 69560.20 ± 1.0% | not timed | not timed | 1794052.85 ± 10.0% | | 1.01 | 1.45 | 25.94 |
| opt/fixed-length/go33484-2 | 0 | 1808221.21 ± 4.1% | not timed | not timed | 1224833.76 ± 12.5% | 37221.17 ± 3.5% | not timed | not timed | 1804320.23 ± 3.7% | | 1.00 | 1.48 | 48.58 |
| opt/fixed-length/go33484-3 | 0 | 181048.24 ± 5.0% | not timed | not timed | 124414.02 ± 4.9% | 876.60 ± 1.6% | not timed | not timed | 179915.12 ± 0.9% | | 1.01 | 1.46 | 206.53 |
| opt/literal-alt/one-pattern | 1 | 527.44 ± 2.8% | not timed | not timed | 521.90 ± 0.3% | 0.37 ± 0.7% | not timed | not timed | 529.44 ± 1.8% | | 1.00 | 1.01 | 1435.62 |
| opt/onepass/fn-predicate | 916 | 370.78 ± 3.4% | not timed | not timed | 349.99 ± 2.0% | 182.77 ± 15.8% | not timed | not timed | 372.93 ± 2.3% | | 0.99 | 1.06 | 2.03 |
| opt/onepass/first-three-words-english | 35128 | 144.60 ± 3.1% | not timed | not timed | 194.54 ± 0.4% | 56.95 ± 20.2% | not timed | not timed | 144.18 ± 9.4% | | 1.00 | 0.74 | 2.54 |
| opt/prefilter/literal-english | 1 | 30164.62 ± 2.2% | not timed | not timed | 27074.89 ± 0.4% | 19107.69 ± 1.3% | not timed | not timed | 30365.68 ± 3.1% | | 0.99 | 1.11 | 1.58 |
| opt/prefilter/literal-casei-english | 1 | 24152.36 ± 0.3% | not timed | not timed | 9447.36 ± 0.2% | 30.56 ± 8.7% | not timed | not timed | 24145.77 ± 0.6% | | 1.00 | 2.56 | 790.41 |
| opt/prefilter/literal-russian | 1 | 31332.83 ± 0.6% | not timed | not timed | 27111.12 ± 8.9% | 1528.05 ± 2.5% | not timed | not timed | 31292.77 ± 7.3% | | 1.00 | 1.16 | 20.51 |
| opt/prefilter/literal-casei-russian | 1 | 17933.72 ± 2.8% | not timed | not timed | 7491.97 ± 1.1% | 33.11 ± 1.2% | not timed | not timed | 17942.90 ± 0.4% | | 1.00 | 2.39 | 541.62 |
| opt/prefilter/rust-functions | 948 | 10455.28 ± 4.0% | not timed | not timed | 9047.76 ± 1.8% | 1640.51 ± 3.1% | not timed | not timed | 10421.34 ± 1.0% | | 1.00 | 1.16 | 6.37 |
| opt/reverse-anchored/word-end | 1 | 30761385.63 ± 2.2% | not timed | not timed | 30308014.14 ± 1.3% | 52.64 ± 1.9% | not timed | not timed | 31179322.04 ± 1.4% | | 0.99 | 1.01 | 584418.56 |
| opt/reverse-inner/holmes | 2593 | 9797.97 ± 2.5% | not timed | not timed | 12611.28 ± 2.8% | 21.72 ± 1.0% | not timed | not timed | 9719.18 ± 2.1% | | 1.01 | 0.78 | 451.02 |
| opt/reverse-inner/email | 47 | 29533.97 ± 1.4% | not timed | not timed | 29201.58 ± 1.5% | 30.49 ± 0.7% | not timed | not timed | 29647.36 ± 3.9% | | 1.00 | 1.01 | 968.75 |
| opt/reverse-inner/factored-prefix | 3542 | 500.90 ± 2.7% | not timed | not timed | 498.46 ± 2.2% | 11.54 ± 1.7% | not timed | not timed | 503.12 ± 1.0% | | 1.00 | 1.00 | 43.41 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17629.82 ± 2.8% | not timed | not timed | 511.59 ± 0.1% | 68.48 ± 2.3% | not timed | not timed | 17640.69 ± 1.1% | | 1.00 | 34.46 | 257.43 |
| opt/reverse-inner/no-quadratic-forward | 0 | 594.98 ± 4.6% | not timed | not timed | 236.01 ± 0.1% | 26.12 ± 0.8% | not timed | not timed | 596.37 ± 4.7% | | 1.00 | 2.52 | 22.78 |
| opt/reverse-suffix/holmes | 4073 | 10352.91 ± 1.5% | not timed | not timed | 11925.76 ± 2.8% | 22.08 ± 0.2% | not timed | not timed | 10313.66 ± 3.3% | | 1.00 | 0.87 | 468.84 |
| opt/reverse-suffix/no-quadratic | 0 | 17675.68 ± 0.6% | not timed | not timed | 510.62 ± 1.2% | 67.68 ± 3.3% | not timed | not timed | 17535.33 ± 3.4% | | 1.01 | 34.62 | 261.15 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 156.75 ± 13.4% | not timed | not timed | 164.84 ± 3.3% | 13.33 ± 15.7% | not timed | not timed | 159.63 ± 3.1% | | 0.98 | 0.95 | 11.76 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 155.20 ± 4.9% | not timed | not timed | 161.93 ± 4.2% | 13.80 ± 15.0% | not timed | not timed | 154.83 ± 11.4% | | 1.00 | 0.96 | 11.24 |
| reported/i1095-word-repetition/unicode-search | 512 | 122.86 ± 64.7% | not timed | not timed | 0.49 ± 1.5% | 104.54 ± 1.4% | not timed | not timed | 123.12 ± 65.0% | | 1.00 | 251.54 | 1.18 |
| reported/i1095-word-repetition/ascii-search | 256 | 271.81 ± 0.9% | not timed | not timed | 256.34 ± 0.4% | 93.17 ± 14.5% | not timed | not timed | 270.08 ± 3.8% | | 1.01 | 1.06 | 2.92 |
| reported/i13-subset-regex/original-ascii | 4094 | 8105.80 ± 1.3% | not timed | not timed | 3537.85 ± 0.3% | 9.82 ± 0.4% | not timed | not timed | 8160.44 ± 1.8% | | 0.99 | 2.29 | 825.03 |
| reported/i13-subset-regex/original-unicode | 4094 | 8038.32 ± 3.9% | not timed | not timed | 198.33 ± 1.6% | 9.78 ± 0.7% | not timed | not timed | 8051.23 ± 10.1% | | 1.00 | 40.53 | 822.09 |
| reported/i13-subset-regex/big-ascii | 1955 | 7634.56 ± 1.5% | not timed | not timed | 52.72 ± 2.8% | 8.61 ± 1.3% | not timed | not timed | 7606.02 ± 1.8% | | 1.00 | 144.82 | 886.84 |
| reported/i13-subset-regex/big-unicode | 1955 | 7591.54 ± 3.8% | not timed | not timed | 9.40 ± 54.9% | 8.61 ± 0.4% | not timed | not timed | 7594.68 ± 2.1% | | 1.00 | 807.94 | 881.46 |
| reported/i13-subset-regex/huge-ascii | 55 | 7149.08 ± 1.5% | not timed | not timed | 8.78 ± 0.3% | 8.16 ± 0.4% | not timed | not timed | 7140.06 ± 3.1% | | 1.00 | 813.79 | 876.57 |
| reported/i13-subset-regex/huge-unicode | 55 | 7090.59 ± 2.0% | not timed | not timed | 8.81 ± 1.5% | 8.09 ± 0.8% | not timed | not timed | 7095.01 ± 1.4% | | 1.00 | 804.90 | 876.97 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.81 ± 0.9% | not timed | not timed | 8.88 ± 0.4% | 8.13 ± 0.4% | not timed | not timed | 5.74 ± 0.6% | | 1.01 | 0.65 | 0.71 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.83 ± 1.6% | not timed | not timed | 8.75 ± 1.9% | 8.11 ± 2.4% | not timed | not timed | 5.83 ± 2.9% | | 1.00 | 0.67 | 0.72 |
| reported/i787-keywords/ascii | 5674 | 459.68 ± 5.0% | not timed | not timed | 116.03 ± 15.8% | 6.53 ± 10.4% | not timed | not timed | 458.08 ± 6.4% | | 1.00 | 3.96 | 70.37 |
| reported/i787-keywords/opt-ascii | 5674 | 461.38 ± 2.3% | not timed | not timed | 240.33 ± 1.7% | 10.40 ± 5.0% | not timed | not timed | 456.49 ± 2.4% | | 1.01 | 1.92 | 44.36 |
| slow/quadratic-regex-1x | 100 | 7.27 ± 3.0% | not timed | not timed | 5.48 ± 1.3% | 0.05 ± 8.2% | not timed | not timed | 7.27 ± 0.4% | | 1.00 | 1.33 | 144.39 |
| slow/quadratic-regex-2x | 199 | 3.19 ± 1.4% | not timed | not timed | 2.68 ± 1.8% | 0.01 ± 2.2% | not timed | not timed | 3.18 ± 0.8% | | 1.00 | 1.19 | 243.44 |
| slow/quadratic-haystack-1x | 100 | 23.93 ± 1.4% | not timed | not timed | 10.86 ± 1.7% | 1.00 ± 21.6% | not timed | not timed | 23.82 ± 11.7% | | 1.00 | 2.20 | 24.00 |
| slow/quadratic-haystack-2x | 200 | 21.82 ± 9.5% | not timed | not timed | 5.27 ± 2.8% | 0.55 ± 5.2% | not timed | not timed | 21.86 ± 0.8% | | 1.00 | 4.14 | 39.47 |
| unicode/codepoints/any-one | 1112064 | 305.30 ± 1.8% | not timed | not timed | 242.89 ± 0.2% | 14.61 ± 16.8% | not timed | not timed | 306.21 ± 5.4% | | 1.00 | 1.26 | 20.90 |
| unicode/codepoints/any-all | 4382592 | 231.15 ± 1.3% | not timed | not timed | 232.26 ± 2.2% | 100.47 ± 1.8% | not timed | not timed | 232.65 ± 0.9% | | 0.99 | 1.00 | 2.30 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.58 ± 2.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 499.47 ± 2.0% | not timed | not timed | 505.34 ± 3.5% | 137.28 ± 2.7% | not timed | not timed | 509.20 ± 1.5% | | 0.98 | 0.99 | 3.64 |
| unicode/overlapping-words/ascii | 6156 | 33.89 ± 2.9% | not timed | not timed | 40.26 ± 5.7% | 3.92 ± 4.0% | not timed | not timed | 34.29 ± 7.0% | | 0.99 | 0.84 | 8.65 |
| unicode/overlapping-words/english | 6156 | 19.35 ± 2.0% | not timed | not timed | 3.01 ± 1.5% | 2.25 ± 8.4% | not timed | not timed | 16.64 ± 2.6% | | 1.16 | 6.43 | 8.59 |
| unicode/overlapping-words/russian | 5710 | 6.73 ± 0.3% | not timed | not timed | 2.85 ± 4.1% | 5.76 ± 0.4% | not timed | not timed | 4.62 ± 1.6% | | 1.46 | 2.36 | 1.17 |
| unicode/word/boundary-any-english | 450561 | 106.77 ± 4.5% | not timed | not timed | 74.26 ± 1.6% | 10.32 ± 22.0% | not timed | not timed | 106.73 ± 1.5% | | 1.00 | 1.44 | 10.35 |
| unicode/word/boundary-long-english | 3466 | 514.28 ± 0.9% | not timed | not timed | 502.63 ± 0.6% | 29.26 ± 2.1% | not timed | not timed | 514.77 ± 0.3% | | 1.00 | 1.02 | 17.57 |
| unicode/word/around-holmes-english | 27 | 29148.87 ± 4.7% | not timed | not timed | 26753.04 ± 8.8% | 20.00 ± 0.6% | not timed | not timed | 29059.04 ± 1.4% | | 1.00 | 1.09 | 1457.22 |
| wild/bibleref/long | 874 | 480.88 ± 1.7% | not timed | not timed | 483.59 ± 0.9% | 7.43 ± 1.2% | not timed | not timed | 481.87 ± 1.8% | | 1.00 | 0.99 | 64.68 |
| wild/bibleref/short | 30 | 23.82 ± 12.5% | not timed | not timed | 30.89 ± 1.5% | 10.80 ± 10.0% | not timed | not timed | 23.25 ± 4.8% | | 1.02 | 0.77 | 2.21 |
| wild/bibleref/line | 874 | 423.44 ± 0.6% | not timed | not timed | 232.80 ± 3.5% | 7.79 ± 0.9% | not timed | not timed | 423.61 ± 0.5% | | 1.00 | 1.82 | 54.33 |
| wild/caddy/caddy | 6 | 379.57 ± 3.3% | not timed | not timed | 237.37 ± 1.7% | 67.49 ± 17.0% | not timed | not timed | 383.55 ± 3.7% | | 0.99 | 1.60 | 5.62 |
| wild/dot-star-capture/rust-src-tools | 6 | 1018.90 ± 9.0% | not timed | not timed | 292.33 ± 2.2% | 13.00 ± 1.4% | not timed | not timed | 1020.88 ± 7.0% | | 1.00 | 3.49 | 78.39 |
| wild/ruff/noqa | 84 | 451.82 ± 0.8% | not timed | not timed | 453.00 ± 1.4% | 19.74 ± 3.8% | not timed | not timed | 450.43 ± 10.1% | | 1.00 | 1.00 | 22.89 |
| wild/ruff/unnecessary-coding-comment | 16 | 900.27 ± 2.2% | not timed | not timed | 585.00 ± 2.3% | 127.22 ± 11.8% | not timed | not timed | 899.35 ± 1.3% | | 1.00 | 1.54 | 7.08 |
| wild/ruff/string-quote-prefix | 2972 | 1320.97 ± 4.0% | not timed | not timed | 474.34 ± 0.6% | 335.15 ± 30.6% | not timed | not timed | 1324.00 ± 1.1% | | 1.00 | 2.78 | 3.94 |
| wild/ruff/space-around-operator | 1224378 | 198.70 ± 2.2% | not timed | not timed | 194.96 ± 0.8% | 16.80 ± 2.3% | not timed | not timed | 201.23 ± 1.4% | | 0.99 | 1.02 | 11.83 |
| wild/ruff/shebang | 282 | 899.39 ± 2.4% | not timed | not timed | 346.19 ± 2.5% | 111.10 ± 9.7% | not timed | not timed | 900.89 ± 1.8% | | 1.00 | 2.60 | 8.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13482.90 ± 2.9% | not timed | not timed | 14869.04 ± 6.2% | 6296.76 ± 0.4% | not timed | not timed | 13467.69 ± 0.3% | | 1.00 | 0.91 | 2.14 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12912.10 ± 1.1% | not timed | not timed | 14437.15 ± 3.2% | 5915.27 ± 6.5% | not timed | not timed | 12728.61 ± 3.0% | | 1.01 | 0.89 | 2.18 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 13177.58 ± 1.4% | not timed | not timed | 14633.75 ± 1.9% | 6041.21 ± 1.9% | not timed | not timed | 13113.66 ± 2.6% | | 1.00 | 0.90 | 2.18 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 11336.30 ± 16.8% | not timed | not timed | 14776.58 ± 1.6% | 6128.04 ± 31.3% | not timed | not timed | 11615.36 ± 1.9% | | 0.98 | 0.77 | 1.85 |
| wild/url/search | 234965 | 383.25 ± 2.2% | not timed | not timed | 58.59 ± 1.6% | 2.09 ± 2.1% | not timed | not timed | 384.70 ± 5.5% | | 1.00 | 6.54 | 183.33 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 53.7% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 25.9% | not timed | not timed | 0.02 ± 1.9% | | 1.00 | 3.30 | 3.76 |
| dictionary/compile/english-15 | 1 | 0.29 ± 19.8% | not timed | not timed | 0.07 ± 3.7% | 0.10 ± 9.2% | not timed | not timed | 0.29 ± 9.7% | | 1.00 | 4.37 | 2.88 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.19 ± 3.9% | not timed | not timed | 0.02 ± 2.5% | 30.07 ± 7.9% | not timed | not timed | 0.19 ± 12.4% | | 1.02 | 10.23 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 35.70 ± 11.6% | not timed | not timed | 12.25 ± 1.8% | 51.04 ± 15.0% | not timed | not timed | 36.28 ± 17.9% | | 0.98 | 2.91 | 0.70 |
| reported/i787-keywords/compile | 1 | 29.62 ± 3.0% | not timed | not timed | 1.78 ± 14.1% | 16.53 ± 36.3% | not timed | not timed | 30.08 ± 14.2% | | 0.98 | 16.66 | 1.79 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 432.89 ± 1.2% | not timed | not timed | 130.01 ± 0.3% | 526.62 ± 6.1% | not timed | not timed | 429.69 ± 8.1% | | 1.01 | 3.33 | 0.82 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.78 ± 4.4% | not timed | not timed | 3.72 ± 5.3% | 40.10 ± 31.7% | not timed | not timed | 51.20 ± 9.2% | | 0.97 | 13.36 | 1.24 |
| unicode/compile/one-letter | 53 | 6.08 ± 33.1% | not timed | not timed | 4.79 ± 0.7% | 53.19 ± 6.7% | not timed | not timed | 6.27 ± 3.1% | | 0.97 | 1.27 | 0.11 |
| unicode/compile/fifty-letters | 1 | 0.89 ± 3.3% | not timed | not timed | 0.10 ± 0.3% | 55.49 ± 19.4% | not timed | not timed | 0.90 ± 4.0% | | 0.98 | 8.53 | 0.0160 |
| unicode/compile/fifty-letters-ascii | 1 | 194.39 ± 2.7% | not timed | not timed | 53.60 ± 0.3% | 175.72 ± 20.8% | not timed | not timed | 194.72 ± 4.9% | | 1.00 | 3.63 | 1.11 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 444.38 ± 6.9% | not timed | not timed | 39.85 ± 1.5% | 667.36 ± 27.7% | not timed | not timed | 444.53 ± 4.7% | | 1.00 | 11.15 | 0.67 |
| unicode/compile/match-every-line-ascii | 4 | 772.22 ± 4.9% | not timed | not timed | 151.48 ± 0.3% | 531.82 ± 22.6% | not timed | not timed | 781.64 ± 4.7% | | 0.99 | 5.10 | 1.45 |
| unicode/compile/negated-class-matches-codepoint | 1 | 382.97 ± 2.8% | not timed | not timed | 43.43 ± 1.5% | 1146.73 ± 11.9% | not timed | not timed | 382.84 ± 3.6% | | 1.00 | 8.82 | 0.33 |
| wild/bibleref/compile | 3 | 5.36 ± 7.3% | not timed | not timed | 1.81 ± 1.9% | 27.71 ± 7.0% | not timed | not timed | 5.39 ± 27.9% | | 0.99 | 2.95 | 0.19 |
| wild/url/compile | 1 | 0.56 ± 12.0% | not timed | not timed | 0.14 ± 2.3% | 0.38 ± 19.7% | not timed | not timed | 0.56 ± 23.5% | | 0.99 | 3.97 | 1.45 |

