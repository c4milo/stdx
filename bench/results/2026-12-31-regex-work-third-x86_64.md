# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04 |
| Image version | 20261220.41.1 |
| CPU model | INTEL(R) XEON(R) PLATINUM 8573C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969251503 |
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
| literal: a word | 217 | 25185.47 ± 0.9% | 9274.23 ± 0.6% | 27.63 ± 2.9% | 22985.48 ± 2.7% | 8558.41 ± 2.9% | 11.81 ± 1.3% | 81.97 ± 2.4% | 25237.88 ± 1.8% | 2.72 | 1.00 | 1.10 | 2.94 |
| literal: a word that is not there | 0 | 28936.95 ± 0.5% | 8381.85 ± 1.0% | 27.73 ± 1.8% | 25392.53 ± 0.7% | 28450.38 ± 1.1% | 11.50 ± 0.2% | 77.80 ± 1.3% | 28868.55 ± 0.6% | 3.45 | 1.00 | 1.14 | 1.02 |
| literal: one of four words | 661 | 10132.38 ± 1.1% | 1380.96 ± 0.7% | 16.07 ± 1.0% | 7552.10 ± 2.1% | 22.29 ± 0.6% | 3.45 ± 0.9% | 5.87 ± 6.7% | 10143.11 ± 2.5% | 7.34 | 1.00 | 1.34 | 454.54 |
| literal: a word in any case | 217 | 21970.33 ± 0.9% | 1481.43 ± 0.6% | 20.54 ± 1.5% | 7730.08 ± 1.5% | 42.77 ± 3.3% | refused | differs | 22006.53 ± 0.9% | 14.83 | 1.00 | 2.84 | 513.68 |
| literal: an href attribute | 33 | 21880.15 ± 0.3% | 499.36 ± 0.4% | 25.06 ± 2.5% | 20722.64 ± 1.7% | 1989.92 ± 1.5% | 8.44 ± 2.0% | 67.56 ± 0.7% | 21884.00 ± 0.2% | 43.82 | 1.00 | 1.06 | 11.00 |
| literal: a word, second text | 123 | 26485.76 ± 1.1% | 3821.53 ± 0.5% | 27.11 ± 2.5% | 22922.49 ± 0.4% | 6764.35 ± 5.4% | 15.62 ± 0.5% | 71.01 ± 0.4% | 26399.90 ± 1.0% | 6.93 | 1.00 | 1.16 | 3.92 |
| class: two capitalized words | 1331 | 854.19 ± 0.4% | 496.32 ± 0.2% | 25.51 ± 1.9% | 472.39 ± 0.3% | 37.09 ± 4.2% | 10.03 ± 0.7% | 60.42 ± 2.9% | 854.83 ± 0.7% | 1.72 | 1.00 | 1.81 | 23.03 |
| class: a word that ends in ing | 3399 | 471.97 ± 0.8% | 472.76 ± 0.3% | 17.47 ± 4.2% | 443.85 ± 0.3% | 26.42 ± 6.7% | 5.65 ± 0.3% | 16.53 ± 0.4% | 473.09 ± 0.6% | 1.00 | 1.00 | 1.06 | 17.86 |
| class: a word in capitals | 2332 | 1212.13 ± 0.6% | 501.77 ± 0.3% | 27.41 ± 1.8% | 465.51 ± 0.2% | 39.84 ± 7.9% | 12.05 ± 1.2% | 77.27 ± 0.7% | 1209.50 ± 4.0% | 2.42 | 1.00 | 2.60 | 30.43 |
| class: a number | 8288 | 2294.04 ± 1.0% | 686.18 ± 0.3% | 26.46 ± 2.7% | 1617.20 ± 1.3% | 41.75 ± 9.0% | 0.33 ± 0.6% | 56.06 ± 0.6% | 2282.92 ± 2.2% | 3.34 | 1.00 | 1.42 | 54.95 |
| class: two capitalized words, second text | 5359 | 418.23 ± 0.5% | 424.96 ± 0.2% | 23.67 ± 3.0% | 392.24 ± 0.3% | 31.56 ± 6.9% | 13.28 ± 0.2% | 55.07 ± 0.5% | 419.45 ± 0.6% | 0.98 | 1.00 | 1.07 | 13.25 |
| other: a word between two words | 6104 | 703.28 ± 0.8% | 486.66 ± 0.8% | 22.88 ± 1.3% | 667.09 ± 0.4% | 96.06 ± 6.9% | 7.66 ± 0.3% | 60.77 ± 4.4% | 703.90 ± 0.4% | 1.45 | 1.00 | 1.05 | 7.32 |
| other: a number before a unit, second text | 1481 | 7241.17 ± 2.6% | 922.08 ± 3.2% | 26.27 ± 2.0% | 6981.68 ± 1.1% | 37.75 ± 0.3% | 13.83 ± 0.4% | 58.85 ± 1.2% | 7288.81 ± 2.5% | 7.85 | 0.99 | 1.04 | 191.81 |
| other: a heading's start tag | 110 | 15459.42 ± 0.4% | 605.76 ± 0.3% | 26.80 ± 2.9% | 2046.71 ± 0.5% | 1479.28 ± 7.5% | 10.49 ± 0.4% | 85.56 ± 0.9% | 15456.74 ± 1.8% | 25.52 | 1.00 | 7.55 | 10.45 |
| other: a whole word | 217 | 19146.18 ± 0.5% | 493.64 ± 0.9% | 26.39 ± 2.4% | 18449.32 ± 0.4% | 43.96 ± 1.9% | 9.96 ± 0.3% | 48.40 ± 1.5% | 19185.41 ± 4.9% | 38.79 | 1.00 | 1.04 | 435.49 |
| other: a line's first word, second text | 3716 | 2024.70 ± 3.1% | 485.80 ± 0.5% | 27.45 ± 1.8% | 1888.57 ± 0.9% | 62.32 ± 3.2% | refused | refused | 2025.00 ± 0.8% | 4.17 | 1.00 | 1.07 | 32.49 |
| other: fourteen octets before an x | 87 | 23818.00 ± 2.0% | 240.08 ± 1.8% | 7.36 ± 0.3% | 3247.07 ± 0.6% | 8.62 ± 0.7% | differs | 15.17 ± 1.4% | 24020.58 ± 2.3% | 99.21 | 0.99 | 7.34 | 2761.77 |
| other: a Greek word | 21815 | 472.12 ± 0.8% | 360.55 ± 0.5% | 34.99 ± 0.3% | 241.32 ± 0.4% | 46.67 ± 11.0% | differs | refused | 473.31 ± 2.1% | 1.31 | 1.00 | 1.96 | 10.12 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 23.79 ± 0.2% | 23.79 ± 1.0% | 0.92 ± 0.4% | 16.32 ± 0.9% | 2.44 ± 0.7% | differs | 3.61 ± 0.6% | 23.82 ± 0.4% | 1.00 | 1.00 | 1.46 | 9.77 |
| a UUID | 32895 | 22.66 ± 0.5% | 22.70 ± 3.0% | 0.70 ± 5.0% | 12.60 ± 0.7% | 2.46 ± 1.8% | 0.56 ± 0.4% | 3.07 ± 0.4% | 22.63 ± 0.7% | 1.00 | 1.00 | 1.80 | 9.20 |
| an IPv4 address | 33176 | 30.07 ± 1.9% | 30.11 ± 0.9% | 1.97 ± 0.5% | 24.05 ± 0.5% | 5.83 ± 0.6% | differs | 3.40 ± 0.8% | 30.05 ± 2.8% | 1.00 | 1.00 | 1.25 | 5.15 |
| a date and time | 32954 | 29.73 ± 0.6% | 29.71 ± 0.7% | 1.43 ± 0.9% | 18.32 ± 0.8% | 7.56 ± 1.3% | 1.04 ± 0.4% | 6.57 ± 1.6% | 29.68 ± 0.9% | 1.00 | 1.00 | 1.62 | 3.93 |
| a field path | 32606 | 25.54 ± 0.4% | 25.49 ± 0.9% | 1.04 ± 1.5% | 18.83 ± 0.1% | 2.73 ± 0.6% | differs | 2.32 ± 0.4% | 25.52 ± 0.7% | 1.00 | 1.00 | 1.36 | 9.35 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.19 ± 0.7% | 9.18 ± 1.5% | 9.21 ± 0.6% | 11.54 ± 4.3% | 4.98 ± 0.8% | 0.83 ± 0.7% | none | 9.22 ± 4.7% | 1.00 | 1.00 | 0.80 | 1.85 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 245.32 ± 0.6% | 244.05 ± 3.3% | 284.47 ± 5.3% | 85.25 ± 1.5% | 193.48 ± 9.6% | 533.63 ± 6.3% | 3175.06 ± 2.1% | 243.47 ± 5.6% | 1.01 | 1.01 | 2.88 | 1.27 |
| a UUID | 62 | 163.88 ± 0.9% | 163.93 ± 0.6% | 181.41 ± 3.9% | 45.36 ± 1.0% | 89.51 ± 0.6% | 200.01 ± 6.6% | 3923.69 ± 1.7% | 163.43 ± 3.9% | 1.00 | 1.00 | 3.61 | 1.83 |
| an IPv4 address | 29 | 440.82 ± 10.3% | 441.98 ± 1.0% | 578.68 ± 0.8% | 73.83 ± 1.0% | 118.03 ± 12.4% | 344.77 ± 0.7% | 6266.13 ± 1.3% | 440.80 ± 6.5% | 1.00 | 1.00 | 5.97 | 3.73 |
| a date and time | 56 | 311.45 ± 4.4% | 311.89 ± 0.4% | 377.02 ± 0.7% | 71.55 ± 1.7% | 125.82 ± 3.1% | 361.28 ± 1.2% | 4095.65 ± 1.9% | 312.14 ± 0.8% | 1.00 | 1.00 | 4.35 | 2.48 |
| a field path | 39 | 258.55 ± 0.9% | 257.81 ± 1.3% | 301.51 ± 0.3% | 77.85 ± 9.6% | 185.67 ± 1.4% | 567.81 ± 0.8% | 3990.14 ± 1.3% | 259.07 ± 0.2% | 1.00 | 1.00 | 3.32 | 1.39 |
| literal: a word | 7 | 705.48 ± 0.2% | 762.57 ± 1.0% | 1278.96 ± 1.3% | 514.14 ± 2.7% | 594.41 ± 19.3% | 1175.34 ± 0.6% | 25779.52 ± 2.4% | 705.54 ± 0.6% | 0.93 | 1.00 | 1.37 | 1.19 |
| literal: a word that is not there | 8 | 674.54 ± 0.7% | 733.78 ± 0.6% | 1197.19 ± 1.9% | 478.08 ± 1.0% | 577.19 ± 3.3% | 1100.81 ± 1.0% | 24003.10 ± 1.7% | 674.24 ± 0.5% | 0.92 | 1.00 | 1.41 | 1.17 |
| literal: one of four words | 26 | 265.73 ± 0.3% | 421.32 ± 2.6% | 536.45 ± 5.1% | 37.82 ± 2.5% | 230.37 ± 1.5% | 409.30 ± 1.6% | 12261.01 ± 0.5% | 265.42 ± 0.4% | 0.63 | 1.00 | 7.03 | 1.15 |
| literal: a word in any case | 11 | 481.38 ± 4.1% | 518.62 ± 0.7% | 716.54 ± 0.5% | 12.78 ± 1.4% | 620.39 ± 17.7% | refused | 18680.30 ± 2.8% | 481.33 ± 0.3% | 0.93 | 1.00 | 37.67 | 0.78 |
| literal: an href attribute | 12 | 358.19 ± 0.9% | 373.24 ± 0.5% | 474.08 ± 0.4% | 37.79 ± 0.4% | 457.59 ± 2.5% | 929.84 ± 0.8% | 17432.08 ± 1.5% | 357.02 ± 2.2% | 0.96 | 1.00 | 9.48 | 0.78 |
| literal: a word, second text | 10 | 605.38 ± 0.6% | 669.73 ± 2.6% | 1039.99 ± 1.6% | 429.14 ± 0.6% | 504.25 ± 1.9% | 956.75 ± 0.8% | 21829.58 ± 2.7% | 606.84 ± 1.1% | 0.90 | 1.00 | 1.41 | 1.20 |
| class: two capitalized words | 23 | 491.27 ± 0.2% | 518.66 ± 1.0% | 720.26 ± 0.3% | 99.45 ± 1.6% | 468.83 ± 8.8% | 881.07 ± 2.6% | 5540.12 ± 0.8% | 491.54 ± 0.8% | 0.95 | 1.00 | 4.94 | 1.05 |
| class: a word that ends in ing | 9 | 622.99 ± 0.6% | 710.53 ± 0.4% | 1135.01 ± 1.5% | 130.88 ± 1.3% | 693.55 ± 1.5% | 1369.17 ± 0.8% | 13560.57 ± 1.5% | 623.67 ± 0.8% | 0.88 | 1.00 | 4.76 | 0.90 |
| class: a word in capitals | 16 | 564.84 ± 1.4% | 603.10 ± 0.3% | 897.77 ± 0.4% | 134.39 ± 1.8% | 696.98 ± 1.0% | 1261.56 ± 1.6% | 7411.69 ± 5.9% | 566.76 ± 0.5% | 0.94 | 1.00 | 4.20 | 0.81 |
| class: a number | 6 | 723.80 ± 0.2% | 789.25 ± 0.2% | 1346.53 ± 0.6% | 33.87 ± 0.4% | 1270.44 ± 13.6% | 2377.08 ± 2.5% | 20255.87 ± 0.8% | 723.91 ± 0.2% | 0.92 | 1.00 | 21.37 | 0.57 |
| class: two capitalized words, second text | 23 | 491.19 ± 2.8% | 518.59 ± 0.4% | 719.48 ± 0.9% | 99.34 ± 2.2% | 472.26 ± 1.9% | 872.29 ± 8.5% | 5542.62 ± 1.5% | 491.64 ± 0.4% | 0.95 | 1.00 | 4.94 | 1.04 |
| other: a word between two words | 13 | 585.31 ± 5.7% | 609.30 ± 3.8% | 907.85 ± 7.1% | 136.85 ± 0.7% | 467.86 ± 1.5% | 969.96 ± 1.0% | 12138.28 ± 3.3% | 586.80 ± 0.6% | 0.96 | 1.00 | 4.28 | 1.25 |
| other: a number before a unit, second text | 15 | 457.93 ± 1.6% | 511.23 ± 0.5% | 708.11 ± 0.5% | 32.25 ± 0.4% | 575.98 ± 14.3% | 1089.31 ± 9.5% | 12535.07 ± 0.7% | 457.76 ± 1.3% | 0.90 | 1.00 | 14.20 | 0.80 |
| other: a heading's start tag | 13 | 369.25 ± 2.3% | 379.09 ± 0.6% | 481.31 ± 0.4% | 36.88 ± 0.8% | 563.83 ± 1.6% | 1032.88 ± 1.1% | 14908.50 ± 1.9% | 370.56 ± 0.9% | 0.97 | 1.00 | 10.01 | 0.65 |
| other: a whole word | 11 | 621.92 ± 0.8% | 663.57 ± 0.8% | 1038.10 ± 1.2% | 118.88 ± 1.1% | 531.56 ± 1.5% | 985.61 ± 0.8% | 20799.57 ± 1.8% | 622.10 ± 0.6% | 0.94 | 1.00 | 5.23 | 1.17 |
| other: a line's first word, second text | 17 | 576.51 ± 0.6% | 619.73 ± 3.1% | 921.91 ± 0.8% | 130.95 ± 1.4% | 636.85 ± 1.9% | refused | refused | 576.63 ± 0.8% | 0.93 | 1.00 | 4.40 | 0.91 |
| other: fourteen octets before an x | 16 | 95.25 ± 0.2% | 136.25 ± 0.7% | 153.11 ± 0.6% | 14.16 ± 0.6% | 412.73 ± 1.7% | 468.08 ± 7.1% | 11029.40 ± 0.6% | 95.42 ± 1.0% | 0.70 | 1.00 | 6.73 | 0.23 |
| other: a Greek word | 8 | 511.21 ± 7.5% | 680.61 ± 6.1% | 1088.58 ± 5.8% | 46.54 ± 5.1% | 1250.17 ± 3.9% | 2317.72 ± 2.2% | refused | 514.50 ± 8.7% | 0.75 | 0.99 | 10.98 | 0.41 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 26556.87 ± 1.4% | not timed | not timed | 20230.16 ± 0.4% | 1893.69 ± 11.4% | not timed | not timed | 26614.23 ± 0.7% | | 1.00 | 1.31 | 14.02 |
| 01-literal/sherlock-casei-en | 522 | 21955.67 ± 0.4% | not timed | not timed | 6508.63 ± 0.5% | 29.18 ± 3.8% | not timed | not timed | 21940.78 ± 0.7% | | 1.00 | 3.37 | 752.29 |
| 01-literal/sherlock-ru | 724 | 25114.35 ± 2.1% | not timed | not timed | 20109.96 ± 1.3% | 1091.40 ± 3.5% | not timed | not timed | 25329.43 ± 1.8% | | 0.99 | 1.25 | 23.01 |
| 01-literal/sherlock-casei-ru | 746 | 8442.07 ± 2.5% | not timed | not timed | 5134.72 ± 2.3% | 31.78 ± 1.6% | not timed | not timed | 8424.43 ± 0.7% | | 1.00 | 1.64 | 265.62 |
| 01-literal/sherlock-zh | 30 | 27639.91 ± 1.4% | not timed | not timed | 24330.38 ± 0.6% | 1228.30 ± 0.4% | not timed | not timed | 27751.05 ± 0.9% | | 1.00 | 1.14 | 22.50 |
| 02-literal-alternate/sherlock-en | 714 | 9419.37 ± 0.8% | not timed | not timed | 7208.81 ± 0.8% | 17.19 ± 0.5% | not timed | not timed | 9387.32 ± 1.3% | | 1.00 | 1.31 | 547.93 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1757.46 ± 2.1% | not timed | not timed | 1855.26 ± 0.4% | 10.12 ± 0.9% | not timed | not timed | 1763.75 ± 1.7% | | 1.00 | 0.95 | 173.68 |
| 02-literal-alternate/sherlock-ru | 899 | 7358.86 ± 0.6% | not timed | not timed | 3985.55 ± 4.2% | 22.04 ± 1.4% | not timed | not timed | 7532.06 ± 1.1% | | 0.98 | 1.85 | 333.82 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1826.21 ± 2.0% | not timed | not timed | 956.62 ± 1.3% | 8.47 ± 0.7% | not timed | not timed | 1833.38 ± 2.4% | | 1.00 | 1.91 | 215.58 |
| 02-literal-alternate/sherlock-zh | 207 | 12678.02 ± 0.2% | not timed | not timed | 8252.18 ± 0.3% | 31.94 ± 0.8% | not timed | not timed | 12724.24 ± 0.4% | | 1.00 | 1.54 | 396.96 |
| 03-date/ascii | 111817 | 109.42 ± 0.9% | not timed | not timed | 85.38 ± 0.3% | 0.19 ± 3.0% | not timed | not timed | 109.44 ± 4.7% | | 1.00 | 1.28 | 577.46 |
| 04-ruff-noqa/real | 84 | 437.22 ± 0.6% | not timed | not timed | 434.25 ± 0.6% | 19.07 ± 0.9% | not timed | not timed | 436.32 ± 4.5% | | 1.00 | 1.01 | 22.93 |
| 04-ruff-noqa/tweaked | 44 | 747.26 ± 4.5% | not timed | not timed | 437.81 ± 0.6% | 306.94 ± 11.0% | not timed | not timed | 751.60 ± 5.9% | | 0.99 | 1.71 | 2.43 |
| 05-lexer-veryl/single | 124800 | 4.42 ± 4.6% | not timed | not timed | 4.74 ± 0.7% | 0.20 ± 2.3% | not timed | not timed | 4.44 ± 1.8% | | 1.00 | 0.93 | 21.86 |
| 06-cloud-flare-redos/original | 107 | 393.16 ± 4.9% | not timed | not timed | 189.26 ± 1.5% | 23.67 ± 5.5% | not timed | not timed | 394.65 ± 1.1% | | 1.00 | 2.08 | 16.61 |
| 06-cloud-flare-redos/simplified-short | 102 | 384.34 ± 1.1% | not timed | not timed | 172.62 ± 2.2% | 25.38 ± 3.8% | not timed | not timed | 386.41 ± 6.0% | | 0.99 | 2.23 | 15.14 |
| 06-cloud-flare-redos/simplified-long | 10000 | 465.74 ± 0.8% | not timed | not timed | 206.67 ± 1.0% | 27.82 ± 0.9% | not timed | not timed | 465.07 ± 0.5% | | 1.00 | 2.25 | 16.74 |
| 07-unicode-character-data/parse-line | 558784 | 217.61 ± 0.7% | not timed | not timed | 168.24 ± 0.3% | 38.22 ± 2.0% | not timed | not timed | 217.20 ± 0.8% | | 1.00 | 1.29 | 5.69 |
| 08-words/all-english | 56691 | 103.46 ± 0.9% | not timed | not timed | 71.40 ± 0.5% | 10.35 ± 3.6% | not timed | not timed | 103.12 ± 1.4% | | 1.00 | 1.45 | 9.99 |
| 08-words/long-english | 839 | 501.65 ± 2.4% | not timed | not timed | 479.78 ± 0.9% | 28.44 ± 6.1% | not timed | not timed | 503.12 ± 2.6% | | 1.00 | 1.05 | 17.64 |
| 09-aws-keys/full | 0 | 915.05 ± 0.5% | not timed | not timed | 456.01 ± 1.7% | 59.39 ± 0.5% | not timed | not timed | 914.22 ± 0.6% | | 1.00 | 2.01 | 15.41 |
| 09-aws-keys/quick | 0 | 986.92 ± 1.7% | not timed | not timed | 721.59 ± 0.2% | 346.12 ± 1.2% | not timed | not timed | 987.52 ± 0.9% | | 1.00 | 1.37 | 2.85 |
| 10-bounded-repeat/letters-en | 1833 | 513.54 ± 3.0% | not timed | not timed | 437.70 ± 2.4% | 18.56 ± 1.7% | not timed | not timed | 514.34 ± 2.2% | | 1.00 | 1.17 | 27.67 |
| 10-bounded-repeat/letters-ru | 3475 | 421.73 ± 1.3% | not timed | not timed | 389.74 ± 1.4% | 20.27 ± 14.3% | not timed | not timed | 424.83 ± 2.6% | | 0.99 | 1.08 | 20.81 |
| 10-bounded-repeat/context | 53 | 92.09 ± 4.0% | not timed | not timed | 58.05 ± 0.8% | 18.48 ± 0.2% | not timed | not timed | 92.32 ± 11.3% | | 1.00 | 1.59 | 4.98 |
| 10-bounded-repeat/capitals | 11 | 517.62 ± 8.7% | not timed | not timed | 490.32 ± 0.9% | 34.19 ± 0.4% | not timed | not timed | 516.30 ± 8.1% | | 1.00 | 1.06 | 15.14 |
| 11-unstructured-to-json/extract | 600 | 59.74 ± 1.5% | not timed | not timed | 62.50 ± 0.1% | 46.68 ± 1.6% | not timed | not timed | 60.46 ± 0.2% | | 0.99 | 0.96 | 1.28 |
| 12-dictionary/single | 1 | 439.40 ± 3.2% | not timed | not timed | 420.52 ± 0.9% | 0.37 ± 5.3% | not timed | not timed | 440.36 ± 1.4% | | 1.00 | 1.04 | 1201.96 |
| 14-quadratic/1x | 100 | 23.25 ± 1.2% | not timed | not timed | 10.54 ± 0.3% | 0.93 ± 3.3% | not timed | not timed | 23.17 ± 4.2% | | 1.00 | 2.21 | 24.94 |
| 14-quadratic/2x | 200 | 21.10 ± 1.6% | not timed | not timed | 5.15 ± 0.4% | 0.52 ± 1.4% | not timed | not timed | 21.17 ± 1.1% | | 1.00 | 4.10 | 40.23 |
| 14-quadratic/10x | 1000 | 11.17 ± 1.0% | not timed | not timed | 1.00 ± 1.2% | 0.11 ± 1.5% | not timed | not timed | 11.18 ± 1.2% | | 1.00 | 11.22 | 97.67 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.06 ± 2.9% | not timed | not timed | 0.33 ± 0.4% | 0.50 ± 5.2% | not timed | not timed | 1.07 ± 2.2% | | 0.99 | 3.21 | 2.12 |
| 04-ruff-noqa/compile-real | 1 | 125.18 ± 0.9% | not timed | not timed | 11.63 ± 0.5% | 128.91 ± 1.5% | not timed | not timed | 125.44 ± 1.4% | | 1.00 | 10.76 | 0.97 |
| 05-lexer-veryl/compile-single | 1 | 13.81 ± 0.9% | not timed | not timed | 2.21 ± 1.1% | 5.95 ± 2.8% | not timed | not timed | 13.89 ± 2.4% | | 0.99 | 6.24 | 2.32 |
| 07-unicode-character-data/compile | 1 | 122.09 ± 2.1% | not timed | not timed | 24.06 ± 0.7% | 33.12 ± 1.8% | not timed | not timed | 122.39 ± 0.4% | | 1.00 | 5.07 | 3.69 |
| 09-aws-keys/compile-full | 1 | 46.13 ± 1.1% | not timed | not timed | 6.75 ± 0.6% | 21.41 ± 5.7% | not timed | not timed | 45.91 ± 1.8% | | 1.00 | 6.83 | 2.15 |
| 09-aws-keys/compile-quick | 1 | 182.83 ± 1.7% | not timed | not timed | 45.15 ± 0.7% | 123.87 ± 2.9% | not timed | not timed | 184.02 ± 0.6% | | 0.99 | 4.05 | 1.48 |
| 10-bounded-repeat/compile-context | 1 | 50.37 ± 0.7% | not timed | not timed | 10.65 ± 0.7% | 15.77 ± 1.6% | not timed | not timed | 50.37 ± 4.3% | | 1.00 | 4.73 | 3.19 |
| 10-bounded-repeat/compile-capitals | 1 | 67.65 ± 0.7% | not timed | not timed | 7.97 ± 1.0% | 22.96 ± 2.7% | not timed | not timed | 67.90 ± 2.7% | | 1.00 | 8.49 | 2.95 |
| 11-unstructured-to-json/compile | 1 | 183.79 ± 0.7% | not timed | not timed | 36.85 ± 2.2% | 62.65 ± 1.8% | not timed | not timed | 183.39 ± 1.0% | | 1.00 | 4.99 | 2.93 |
| 12-dictionary/compile-single | 1 | 0.27 ± 9.6% | not timed | not timed | 0.06 ± 4.1% | 0.09 ± 8.5% | not timed | not timed | 0.28 ± 1.5% | | 0.97 | 4.63 | 3.19 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.04 ± 2.4% | not timed | not timed | 6.08 ± 3.8% | 0.50 ± 12.1% | not timed | not timed | 6.05 ± 3.5% | | 1.00 | 0.99 | 12.01 |
| dictionary/search/english-10 | 690 | 327.32 ± 13.9% | not timed | not timed | 95.11 ± 0.5% | 0.01 ± 0.3% | not timed | not timed | 329.64 ± 14.0% | | 0.99 | 3.44 | 59058.41 |
| dictionary/search/english-15 | 15 | 439.32 ± 1.5% | not timed | not timed | 422.36 ± 0.3% | 0.35 ± 0.3% | not timed | not timed | 438.83 ± 1.8% | | 1.00 | 1.04 | 1269.34 |
| folly/awyer-inn-busted | 1 | 17548.78 ± 1.3% | not timed | not timed | 103.83 ± 1.1% | 40.43 ± 0.7% | not timed | not timed | 17565.44 ± 0.6% | | 1.00 | 169.01 | 434.06 |
| folly/literal-never-match-rare | 0 | 23037.74 ± 0.7% | not timed | not timed | 21058.95 ± 1.5% | 26576.91 ± 0.6% | not timed | not timed | 23039.18 ± 0.6% | | 1.00 | 1.09 | 0.87 |
| folly/literal-never-match-frequent | 0 | 15095.65 ± 1.5% | not timed | not timed | 21158.47 ± 0.2% | 2015.38 ± 0.6% | not timed | not timed | 15179.48 ± 1.1% | | 0.99 | 0.71 | 7.49 |
| folly/literal-never-match-tricksy | 1 | 16429.91 ± 1.6% | not timed | not timed | 4061.10 ± 13.7% | 1255.21 ± 5.3% | not timed | not timed | 16502.39 ± 0.4% | | 1.00 | 4.05 | 13.09 |
| grep/every-line | 239963 | 1149.53 ± 0.6% | not timed | not timed | 723.71 ± 1.2% | 313.69 ± 38.8% | not timed | not timed | 1153.01 ± 2.3% | | 1.00 | 1.59 | 3.66 |
| grep/long-words-ascii | 5073 | 476.08 ± 3.5% | not timed | not timed | 400.68 ± 0.9% | 39.98 ± 6.2% | not timed | not timed | 478.07 ± 0.3% | | 1.00 | 1.19 | 11.91 |
| imported/leipzig/twain | 811 | 21985.98 ± 0.7% | not timed | not timed | 20418.78 ± 1.3% | 9542.80 ± 18.0% | not timed | not timed | 22023.84 ± 0.8% | | 1.00 | 1.08 | 2.30 |
| imported/leipzig/twain-insensitive | 965 | 10636.85 ± 1.7% | not timed | not timed | 8669.92 ± 0.7% | 38.54 ± 0.3% | not timed | not timed | 10662.37 ± 1.5% | | 1.00 | 1.23 | 275.98 |
| imported/leipzig/shing | 1540 | 15693.70 ± 4.2% | not timed | not timed | 13436.00 ± 1.0% | 31.37 ± 0.2% | not timed | not timed | 15674.25 ± 3.9% | | 1.00 | 1.17 | 500.28 |
| imported/leipzig/huck-saw | 262 | 14101.84 ± 3.2% | not timed | not timed | 13346.77 ± 1.1% | 32.52 ± 0.5% | not timed | not timed | 14489.87 ± 3.8% | | 0.97 | 1.06 | 433.61 |
| imported/leipzig/word-ending-nn | 262 | 494.00 ± 0.1% | not timed | not timed | 491.21 ± 0.4% | 22.06 ± 0.7% | not timed | not timed | 494.15 ± 0.4% | | 1.00 | 1.01 | 22.39 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 7704.72 ± 1.9% | not timed | not timed | 3404.82 ± 0.7% | 9.55 ± 0.3% | not timed | not timed | 7735.95 ± 2.2% | | 1.00 | 2.26 | 807.17 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 12409.54 ± 3.9% | not timed | not timed | 12195.92 ± 0.9% | 17.45 ± 1.5% | not timed | not timed | 12671.58 ± 3.7% | | 0.98 | 1.02 | 710.99 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4408.31 ± 2.4% | not timed | not timed | 775.70 ± 2.1% | 9.89 ± 0.6% | not timed | not timed | 4381.89 ± 5.2% | | 1.01 | 5.68 | 445.75 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 11163.16 ± 3.3% | not timed | not timed | 491.39 ± 0.4% | 11.02 ± 2.0% | not timed | not timed | 11214.40 ± 3.4% | | 1.00 | 22.72 | 1013.00 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 10685.26 ± 2.3% | not timed | not timed | 490.49 ± 0.5% | 9.19 ± 2.0% | not timed | not timed | 10757.43 ± 3.0% | | 0.99 | 21.79 | 1163.29 |
| imported/leipzig/tom-river | 2 | 8871.71 ± 4.4% | not timed | not timed | 10009.36 ± 0.5% | 31.33 ± 0.2% | not timed | not timed | 9070.84 ± 4.5% | | 0.98 | 0.89 | 283.14 |
| imported/leipzig/ing | 78424 | 485.14 ± 0.5% | not timed | not timed | 454.39 ± 1.3% | 25.47 ± 3.4% | not timed | not timed | 484.50 ± 1.7% | | 1.00 | 1.07 | 19.05 |
| imported/leipzig/ing-whitespace | 55248 | 1528.90 ± 2.8% | not timed | not timed | 1738.06 ± 13.8% | 18.73 ± 3.2% | not timed | not timed | 1524.72 ± 3.6% | | 1.00 | 0.88 | 81.62 |
| imported/leipzig/awyer-inn | 209 | 7046.05 ± 2.4% | not timed | not timed | 8854.44 ± 0.4% | 20.85 ± 1.9% | not timed | not timed | 7152.49 ± 2.2% | | 0.99 | 0.80 | 338.01 |
| imported/leipzig/quotes-bounded | 8886 | 1918.13 ± 2.5% | not timed | not timed | 2656.00 ± 2.3% | 34.41 ± 1.4% | not timed | not timed | 1941.25 ± 3.5% | | 0.99 | 0.72 | 55.75 |
| imported/leipzig/non-ascii-alternate | 2 | 17177.37 ± 3.5% | not timed | not timed | 13688.65 ± 0.4% | 45.57 ± 2.0% | not timed | not timed | 17692.07 ± 5.3% | | 0.97 | 1.25 | 376.94 |
| imported/leipzig/math-symbols | 69 | 1889.28 ± 9.8% | not timed | not timed | 492.93 ± 0.4% | 33.28 ± 0.7% | not timed | not timed | 1948.94 ± 4.2% | | 0.97 | 3.83 | 56.77 |
| imported/leipzig/bounded-strings-ending-z | 0 | 493.94 ± 0.4% | not timed | not timed | 489.88 ± 1.0% | 23.01 ± 0.9% | not timed | not timed | 494.52 ± 0.1% | | 1.00 | 1.01 | 21.47 |
| imported/lh3lh3-reb/uri | 17549 | 787.50 ± 3.5% | not timed | not timed | 819.25 ± 1.8% | 24.43 ± 3.0% | not timed | not timed | 797.77 ± 4.4% | | 0.99 | 0.96 | 32.24 |
| imported/lh3lh3-reb/email | 15057 | 1229.25 ± 1.2% | not timed | not timed | 823.12 ± 1.1% | 27.90 ± 2.7% | not timed | not timed | 1233.23 ± 2.1% | | 1.00 | 1.49 | 44.06 |
| imported/lh3lh3-reb/date | 668 | 956.08 ± 5.8% | not timed | not timed | 738.68 ± 1.3% | 43.72 ± 4.3% | not timed | not timed | 961.76 ± 1.6% | | 0.99 | 1.29 | 21.87 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 624.12 ± 0.5% | not timed | not timed | 365.91 ± 0.5% | 13.89 ± 1.3% | not timed | not timed | 627.50 ± 1.3% | | 0.99 | 1.71 | 44.93 |
| imported/mariomka/email | 92 | 18783.72 ± 1.6% | not timed | not timed | 23710.84 ± 0.8% | 29.50 ± 1.2% | not timed | not timed | 18702.21 ± 1.1% | | 1.00 | 0.79 | 636.70 |
| imported/mariomka/uri | 5301 | 4938.19 ± 0.9% | not timed | not timed | 5663.00 ± 1.8% | 30.08 ± 0.7% | not timed | not timed | 4929.74 ± 6.7% | | 1.00 | 0.87 | 164.17 |
| imported/mariomka/ip | 5 | 1894.07 ± 5.4% | not timed | not timed | 1878.17 ± 0.6% | 20.16 ± 0.4% | not timed | not timed | 1909.58 ± 5.7% | | 0.99 | 1.01 | 93.94 |
| imported/rsc/no-exponential | 0 | 789.62 ± 1.6% | not timed | not timed | 329.61 ± 0.2% | 22.15 ± 3.8% | not timed | not timed | 789.63 ± 0.8% | | 1.00 | 2.40 | 35.64 |
| imported/rsc/literal | 1 | 1991.99 ± 10.6% | not timed | not timed | 2121.37 ± 5.7% | 212.17 ± 18.4% | not timed | not timed | 2220.86 ± 12.9% | | 0.90 | 0.94 | 9.39 |
| imported/rsc/not-literal | 2 | 814.06 ± 1.9% | not timed | not timed | 1055.56 ± 0.8% | 44.32 ± 14.6% | not timed | not timed | 814.00 ± 5.9% | | 1.00 | 0.77 | 18.37 |
| imported/rsc/match-class | 1 | 1626.62 ± 1.9% | not timed | not timed | 2142.35 ± 1.1% | 51.13 ± 0.6% | not timed | not timed | 1624.81 ± 0.7% | | 1.00 | 0.76 | 31.82 |
| imported/rsc/match-class-in-range | 1 | 1628.37 ± 3.6% | not timed | not timed | 3382.56 ± 0.6% | 55.76 ± 8.2% | not timed | not timed | 1625.90 ± 1.8% | | 1.00 | 0.48 | 29.20 |
| imported/rsc/match-class-unicode | 1 | 493.71 ± 1.1% | not timed | not timed | 459.21 ± 0.4% | 61.81 ± 8.4% | not timed | not timed | 494.89 ± 8.2% | | 1.00 | 1.08 | 7.99 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1137.15 ± 2.1% | not timed | not timed | 1076.48 ± 1.6% | 272.16 ± 6.2% | not timed | not timed | 1142.84 ± 2.2% | | 1.00 | 1.06 | 4.18 |
| imported/rsc/anchored-literal-long-non-match | 0 | 16931.15 ± 4.4% | not timed | not timed | 16084.29 ± 5.0% | 4119.74 ± 14.4% | not timed | not timed | 17041.20 ± 6.2% | | 0.99 | 1.05 | 4.11 |
| imported/rsc/anchored-literal-short-match | 4 | 590.43 ± 2.6% | not timed | not timed | 772.64 ± 0.5% | 84.46 ± 12.7% | not timed | not timed | 596.82 ± 4.1% | | 0.99 | 0.76 | 6.99 |
| imported/rsc/anchored-literal-long-match | 4 | 8866.58 ± 3.4% | not timed | not timed | 11543.28 ± 17.7% | 1223.84 ± 5.7% | not timed | not timed | 8927.39 ± 2.9% | | 0.99 | 0.77 | 7.24 |
| imported/rsc/one-pass-short | 17 | 527.24 ± 7.1% | not timed | not timed | 361.16 ± 0.6% | 30.49 ± 11.4% | not timed | not timed | 488.31 ± 13.9% | | 1.08 | 1.46 | 17.29 |
| imported/rsc/one-pass-short-not | 17 | 348.86 ± 8.0% | not timed | not timed | 346.67 ± 20.0% | 27.79 ± 14.7% | not timed | not timed | 346.68 ± 5.9% | | 1.01 | 1.01 | 12.55 |
| imported/rsc/one-pass-long-prefix | 26 | 511.90 ± 3.5% | not timed | not timed | 416.93 ± 1.6% | 96.48 ± 14.2% | not timed | not timed | 512.97 ± 2.5% | | 1.00 | 1.23 | 5.31 |
| imported/rsc/one-pass-long-prefix-not | 26 | 513.75 ± 11.2% | not timed | not timed | 422.25 ± 0.5% | 74.61 ± 24.1% | not timed | not timed | 514.55 ± 3.2% | | 1.00 | 1.22 | 6.89 |
| imported/rsc/long-needle1 | 31 | 28880.77 ± 0.8% | not timed | not timed | 25642.27 ± 0.8% | 3.70 ± 0.6% | not timed | not timed | 28820.91 ± 0.6% | | 1.00 | 1.13 | 7812.53 |
| imported/rsc/long-needle2 | 31 | 28510.36 ± 0.4% | not timed | not timed | 165.16 ± 2.9% | 3.71 ± 1.2% | not timed | not timed | 28570.60 ± 0.5% | | 1.00 | 172.62 | 7683.09 |
| imported/rsc/easy0-32 | 26 | 1667.59 ± 4.2% | not timed | not timed | 1917.52 ± 16.5% | 135.57 ± 15.7% | not timed | not timed | 1677.57 ± 4.9% | | 0.99 | 0.87 | 12.30 |
| imported/rsc/easy0-1k | 26 | 17762.85 ± 2.8% | not timed | not timed | 17574.42 ± 0.6% | 2482.08 ± 18.4% | not timed | not timed | 17793.84 ± 1.5% | | 1.00 | 1.01 | 7.16 |
| imported/rsc/easy0-32k | 26 | 36390.80 ± 6.1% | not timed | not timed | 30430.66 ± 0.4% | 19728.53 ± 0.4% | not timed | not timed | 36401.34 ± 1.4% | | 1.00 | 1.20 | 1.84 |
| imported/rsc/easy0-1mb | 26 | 32444.68 ± 0.5% | not timed | not timed | 24769.70 ± 5.7% | 37276.39 ± 0.5% | not timed | not timed | 32360.47 ± 1.0% | | 1.00 | 1.31 | 0.87 |
| imported/rsc/easy1-32 | 19 | 1016.45 ± 3.3% | not timed | not timed | 1029.10 ± 22.3% | 122.00 ± 22.0% | not timed | not timed | 1016.86 ± 8.4% | | 1.00 | 0.99 | 8.33 |
| imported/rsc/easy1-1k | 19 | 20653.83 ± 3.2% | not timed | not timed | 21023.01 ± 1.9% | 2470.10 ± 31.5% | not timed | not timed | 20858.68 ± 1.0% | | 0.99 | 0.98 | 8.36 |
| imported/rsc/easy1-32k | 19 | 655495.11 ± 15.8% | not timed | not timed | 663392.35 ± 0.6% | 21466.93 ± 0.7% | not timed | not timed | 654947.82 ± 3.4% | | 1.00 | 0.99 | 30.54 |
| imported/rsc/easy1-1mb | 19 | 20931559.38 ± 19.3% | not timed | not timed | 21217448.76 ± 0.3% | 40643.57 ± 1.1% | not timed | not timed | 20994304.74 ± 0.5% | | 1.00 | 0.99 | 515.00 |
| imported/rsc/medium-32 | 27 | 932.29 ± 7.9% | not timed | not timed | 953.45 ± 2.7% | 66.20 ± 14.6% | not timed | not timed | 935.53 ± 4.9% | | 1.00 | 0.98 | 14.08 |
| imported/rsc/medium-1k | 27 | 16657.60 ± 1.4% | not timed | not timed | 16929.62 ± 0.8% | 69.23 ± 2.5% | not timed | not timed | 16672.73 ± 0.5% | | 1.00 | 0.98 | 240.62 |
| imported/rsc/medium-32k | 27 | 521064.01 ± 0.3% | not timed | not timed | 530136.18 ± 2.2% | 50.20 ± 0.4% | not timed | not timed | 520106.24 ± 0.8% | | 1.00 | 0.98 | 10379.67 |
| imported/rsc/medium-1mb | 27 | 16618635.91 ± 0.2% | not timed | not timed | 17024724.04 ± 1.0% | 50.89 ± 1.7% | not timed | not timed | 16654523.06 ± 0.5% | | 1.00 | 0.98 | 326552.97 |
| imported/rsc/hard-32 | 58 | 443.50 ± 2.2% | not timed | not timed | 383.77 ± 0.5% | 47.63 ± 10.9% | not timed | not timed | 446.94 ± 0.6% | | 0.99 | 1.16 | 9.31 |
| imported/rsc/hard-1k | 27 | 16171.07 ± 5.4% | not timed | not timed | 15096.75 ± 1.4% | 35.73 ± 1.0% | not timed | not timed | 16211.06 ± 6.8% | | 1.00 | 1.07 | 452.63 |
| imported/rsc/hard-32k | 27 | 505116.61 ± 1.4% | not timed | not timed | 469614.34 ± 0.8% | 28.43 ± 2.1% | not timed | not timed | 505901.89 ± 0.9% | | 1.00 | 1.08 | 17766.52 |
| imported/rsc/hard-1mb | 51 | 8973299.79 ± 0.5% | not timed | not timed | 7843843.76 ± 1.6% | 28.46 ± 0.8% | not timed | not timed | 8962392.58 ± 0.4% | | 1.00 | 1.14 | 315332.98 |
| imported/rsc/reallyhard0-32 | 58 | 273.06 ± 3.0% | not timed | not timed | 231.61 ± 2.9% | 47.95 ± 38.2% | not timed | not timed | 272.98 ± 0.7% | | 1.00 | 1.18 | 5.70 |
| imported/rsc/reallyhard0-1k | 27 | 486.90 ± 0.3% | not timed | not timed | 481.39 ± 1.2% | 35.76 ± 1.1% | not timed | not timed | 486.66 ± 0.3% | | 1.00 | 1.01 | 13.62 |
| imported/rsc/reallyhard0-32k | 27 | 494.38 ± 0.7% | not timed | not timed | 494.98 ± 0.6% | 28.04 ± 0.9% | not timed | not timed | 493.16 ± 0.9% | | 1.00 | 1.00 | 17.63 |
| imported/rsc/reallyhard0-1mb | 51 | 495.21 ± 0.5% | not timed | not timed | 495.43 ± 2.3% | 28.41 ± 3.7% | not timed | not timed | 494.79 ± 0.7% | | 1.00 | 1.00 | 17.43 |
| imported/rsc/reallyreallyhard0-32 | 47 | 298.88 ± 1.8% | not timed | not timed | 210.87 ± 0.6% | 51.20 ± 14.7% | not timed | not timed | 299.63 ± 1.7% | | 1.00 | 1.42 | 5.84 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7085.48 ± 2.6% | not timed | not timed | 8096.43 ± 4.7% | 28.82 ± 7.0% | not timed | not timed | 7079.54 ± 6.9% | | 1.00 | 0.88 | 245.83 |
| imported/rsc/reallyreallyhard0-32k | 16 | 33293.68 ± 0.8% | not timed | not timed | 28523.26 ± 1.1% | 23.51 ± 0.7% | not timed | not timed | 33254.47 ± 1.8% | | 1.00 | 1.17 | 1416.08 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 28804.61 ± 1.1% | not timed | not timed | 25034.24 ± 7.8% | 23.55 ± 0.8% | not timed | not timed | 28793.99 ± 1.3% | | 1.00 | 1.15 | 1222.90 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 289.37 ± 1.8% | not timed | not timed | 212.24 ± 1.3% | 51.20 ± 14.0% | not timed | not timed | 289.22 ± 1.3% | | 1.00 | 1.36 | 5.65 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5694.49 ± 0.7% | not timed | not timed | 7733.39 ± 11.9% | 28.76 ± 0.6% | not timed | not timed | 5689.32 ± 0.4% | | 1.00 | 0.74 | 198.00 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 31982.32 ± 1.5% | not timed | not timed | 28511.51 ± 3.1% | 23.44 ± 0.6% | not timed | not timed | 32039.76 ± 0.7% | | 1.00 | 1.12 | 1364.47 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 28732.06 ± 1.0% | not timed | not timed | 25300.88 ± 0.5% | 23.59 ± 0.6% | not timed | not timed | 28704.97 ± 0.6% | | 1.00 | 1.14 | 1218.00 |
| imported/sherlock/name-sherlock | 776 | 25291.64 ± 5.1% | not timed | not timed | 23385.21 ± 0.7% | 9680.73 ± 22.8% | not timed | not timed | 25307.69 ± 1.7% | | 1.00 | 1.08 | 2.61 |
| imported/sherlock/name-holmes | 2766 | 18072.89 ± 2.1% | not timed | not timed | 18384.39 ± 3.0% | 3116.87 ± 16.0% | not timed | not timed | 18241.47 ± 1.5% | | 0.99 | 0.98 | 5.80 |
| imported/sherlock/name-sherlock-holmes | 1365 | 25315.66 ± 1.0% | not timed | not timed | 22956.87 ± 0.8% | 7773.76 ± 50.7% | not timed | not timed | 25382.33 ± 1.5% | | 1.00 | 1.10 | 3.26 |
| imported/sherlock/name-sherlock-casei | 816 | 22670.10 ± 0.5% | not timed | not timed | 7873.77 ± 1.0% | 29.15 ± 0.8% | not timed | not timed | 22719.02 ± 0.5% | | 1.00 | 2.88 | 777.67 |
| imported/sherlock/name-holmes-casei | 2802 | 14609.30 ± 1.4% | not timed | not timed | 5510.81 ± 0.6% | 39.77 ± 1.6% | not timed | not timed | 14645.77 ± 1.0% | | 1.00 | 2.65 | 367.31 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 20056.61 ± 0.8% | not timed | not timed | 7703.07 ± 2.4% | 29.08 ± 1.8% | not timed | not timed | 20021.66 ± 5.0% | | 1.00 | 2.60 | 689.61 |
| imported/sherlock/name-whitespace | 1461 | 17840.38 ± 1.6% | not timed | not timed | 18432.62 ± 0.8% | 6294.70 ± 19.8% | not timed | not timed | 17953.69 ± 3.8% | | 0.99 | 0.97 | 2.83 |
| imported/sherlock/name-alt1 | 1142 | 16476.90 ± 2.2% | not timed | not timed | 26766.18 ± 1.7% | 3877.27 ± 24.2% | not timed | not timed | 16517.54 ± 3.0% | | 1.00 | 0.62 | 4.25 |
| imported/sherlock/name-alt2 | 3542 | 11088.48 ± 3.1% | not timed | not timed | 6883.68 ± 0.6% | 31.58 ± 0.7% | not timed | not timed | 11061.75 ± 1.1% | | 1.00 | 1.61 | 351.15 |
| imported/sherlock/name-alt3 | 4507 | 8305.13 ± 6.9% | not timed | not timed | 6220.09 ± 1.8% | 10.05 ± 1.0% | not timed | not timed | 8323.09 ± 3.0% | | 1.00 | 1.34 | 826.45 |
| imported/sherlock/name-alt3-casei | 4593 | 1364.53 ± 1.8% | not timed | not timed | 1104.49 ± 0.3% | 6.12 ± 1.1% | not timed | not timed | 1374.38 ± 2.2% | | 0.99 | 1.24 | 223.03 |
| imported/sherlock/name-alt4 | 3686 | 7641.54 ± 1.0% | not timed | not timed | 6468.57 ± 0.5% | 31.79 ± 0.8% | not timed | not timed | 7668.03 ± 0.3% | | 1.00 | 1.18 | 240.40 |
| imported/sherlock/name-alt4-casei | 4254 | 3136.79 ± 2.3% | not timed | not timed | 3274.37 ± 3.0% | 17.38 ± 0.7% | not timed | not timed | 3145.76 ± 2.4% | | 1.00 | 0.96 | 180.51 |
| imported/sherlock/name-alt5 | 4028 | 9888.86 ± 2.1% | not timed | not timed | 6616.34 ± 1.3% | 22.27 ± 1.0% | not timed | not timed | 9861.38 ± 3.1% | | 1.00 | 1.49 | 443.97 |
| imported/sherlock/name-alt5-casei | 4104 | 4864.37 ± 6.3% | not timed | not timed | 2295.89 ± 8.3% | 12.75 ± 0.5% | not timed | not timed | 4870.51 ± 14.7% | | 1.00 | 2.12 | 381.60 |
| imported/sherlock/no-match-uncommon | 0 | 28888.48 ± 0.8% | not timed | not timed | 24632.83 ± 0.8% | 36465.92 ± 6.3% | not timed | not timed | 28867.61 ± 4.5% | | 1.00 | 1.17 | 0.79 |
| imported/sherlock/no-match-common | 0 | 28657.24 ± 0.3% | not timed | not timed | 24637.09 ± 0.4% | 1558.34 ± 1.6% | not timed | not timed | 28725.28 ± 0.6% | | 1.00 | 1.16 | 18.39 |
| imported/sherlock/no-match-really-common | 0 | 24852.96 ± 3.9% | not timed | not timed | 24076.81 ± 3.2% | 1551.45 ± 0.3% | not timed | not timed | 24885.83 ± 1.2% | | 1.00 | 1.03 | 16.02 |
| imported/sherlock/the-lower | 21654 | 2178.26 ± 1.7% | not timed | not timed | 1885.04 ± 5.6% | 222.92 ± 22.2% | not timed | not timed | 2177.99 ± 5.2% | | 1.00 | 1.16 | 9.77 |
| imported/sherlock/the-upper | 2223 | 14442.98 ± 4.7% | not timed | not timed | 15720.72 ± 2.5% | 2389.09 ± 20.5% | not timed | not timed | 14436.90 ± 4.2% | | 1.00 | 0.92 | 6.05 |
| imported/sherlock/the-casei | 23961 | 1996.45 ± 5.9% | not timed | not timed | 1121.60 ± 1.0% | 35.55 ± 8.0% | not timed | not timed | 2000.02 ± 19.5% | | 1.00 | 1.78 | 56.16 |
| imported/sherlock/everything-greedy | 581881 | 254.68 ± 7.1% | not timed | not timed | 145.12 ± 1.0% | 24.60 ± 22.4% | not timed | not timed | 255.24 ± 0.7% | | 1.00 | 1.76 | 10.35 |
| imported/sherlock/everything-greedy-nl | 594933 | 414.99 ± 0.3% | not timed | not timed | 186.89 ± 0.7% | 26.33 ± 3.8% | not timed | not timed | 414.62 ± 0.5% | | 1.00 | 2.22 | 15.76 |
| imported/sherlock/letters | 447175 | 52.31 ± 1.1% | not timed | not timed | 32.65 ± 3.1% | 4.19 ± 27.1% | not timed | not timed | 52.24 ± 8.1% | | 1.00 | 1.60 | 12.50 |
| imported/sherlock/letters-upper | 14180 | 357.97 ± 2.1% | not timed | not timed | 310.79 ± 0.6% | 25.07 ± 26.7% | not timed | not timed | 361.81 ± 2.1% | | 0.99 | 1.15 | 14.28 |
| imported/sherlock/letters-lower | 432995 | 52.52 ± 1.6% | not timed | not timed | 33.37 ± 1.6% | 4.81 ± 43.2% | not timed | not timed | 52.31 ± 1.4% | | 1.00 | 1.57 | 10.91 |
| imported/sherlock/words | 447639 | 99.77 ± 4.1% | not timed | not timed | 72.46 ± 0.2% | 11.88 ± 17.6% | not timed | not timed | 100.15 ± 0.4% | | 1.00 | 1.38 | 8.40 |
| imported/sherlock/before-holmes | 4073 | 10000.25 ± 1.3% | not timed | not timed | 11393.94 ± 1.9% | 21.63 ± 0.4% | not timed | not timed | 10004.44 ± 1.3% | | 1.00 | 0.88 | 462.42 |
| imported/sherlock/before-after-holmes | 2593 | 9502.74 ± 2.3% | not timed | not timed | 12120.33 ± 2.2% | 21.65 ± 0.7% | not timed | not timed | 9558.13 ± 8.9% | | 0.99 | 0.78 | 439.01 |
| imported/sherlock/holmes-cochar-watson | 150 | 7360.67 ± 1.1% | not timed | not timed | 5591.17 ± 1.0% | 31.80 ± 0.6% | not timed | not timed | 7350.68 ± 0.6% | | 1.00 | 1.32 | 231.50 |
| imported/sherlock/holmes-coword-watson | 14309 | 1016.88 ± 0.6% | not timed | not timed | 1006.95 ± 0.4% | 6.42 ± 0.6% | not timed | not timed | 1014.48 ± 0.5% | | 1.00 | 1.01 | 158.30 |
| imported/sherlock/quotes | 14437 | 1219.91 ± 1.4% | not timed | not timed | 1601.11 ± 3.0% | 31.11 ± 0.8% | not timed | not timed | 1222.09 ± 0.6% | | 1.00 | 0.76 | 39.21 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20681.11 ± 1.0% | not timed | not timed | 19948.01 ± 8.7% | 36.97 ± 1.5% | not timed | not timed | 20692.86 ± 0.8% | | 1.00 | 1.04 | 559.41 |
| imported/sherlock/word-ending-n | 35297 | 375.28 ± 1.4% | not timed | not timed | 334.83 ± 0.8% | 20.79 ± 11.3% | not timed | not timed | 375.39 ± 13.4% | | 1.00 | 1.12 | 18.05 |
| imported/sherlock/repeated-class-negation | 2130 | 11046.23 ± 4.1% | not timed | not timed | 14126.95 ± 2.3% | 9.60 ± 1.1% | not timed | not timed | 11009.24 ± 5.3% | | 1.00 | 0.78 | 1150.50 |
| imported/sherlock/ing-suffix | 20547 | 460.52 ± 0.4% | not timed | not timed | 421.37 ± 1.2% | 25.65 ± 0.9% | not timed | not timed | 460.07 ± 0.9% | | 1.00 | 1.09 | 17.96 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1336.81 ± 1.2% | not timed | not timed | 2090.99 ± 6.2% | 18.64 ± 24.0% | not timed | not timed | 1341.78 ± 2.9% | | 1.00 | 0.64 | 71.71 |
| opt/accelerate/whole-line | 239963 | 427.50 ± 0.9% | not timed | not timed | 340.71 ± 0.3% | 86.33 ± 18.8% | not timed | not timed | 426.72 ± 0.9% | | 1.00 | 1.25 | 4.95 |
| opt/accelerate/non-dna | 16745 | 410.75 ± 0.9% | not timed | not timed | 387.58 ± 0.9% | 28.67 ± 16.9% | not timed | not timed | 411.70 ± 0.4% | | 1.00 | 1.06 | 14.33 |
| opt/backtrack/words-english | 40536 | 108.93 ± 2.3% | not timed | not timed | 98.34 ± 0.3% | 17.13 ± 7.5% | not timed | not timed | 109.00 ± 2.0% | | 1.00 | 1.11 | 6.36 |
| opt/fixed-length/too-small-ascii | 0 | 1055.86 ± 8.3% | not timed | not timed | 769.74 ± 1.9% | 104.00 ± 4.5% | not timed | not timed | 1058.75 ± 1.0% | | 1.00 | 1.37 | 10.15 |
| opt/fixed-length/too-big-ascii | 0 | 9086.77 ± 2.1% | not timed | not timed | 6354.89 ± 12.2% | 128.88 ± 2.3% | not timed | not timed | 9070.10 ± 1.5% | | 1.00 | 1.43 | 70.51 |
| opt/fixed-length/go33484-1 | 0 | 1744895.59 ± 1.5% | not timed | not timed | 1206843.76 ± 1.0% | 67225.30 ± 2.9% | not timed | not timed | 1748862.90 ± 0.2% | | 1.00 | 1.45 | 25.96 |
| opt/fixed-length/go33484-2 | 0 | 1744619.08 ± 1.0% | not timed | not timed | 1230051.98 ± 1.3% | 36192.91 ± 1.4% | not timed | not timed | 1744607.08 ± 0.4% | | 1.00 | 1.42 | 48.20 |
| opt/fixed-length/go33484-3 | 0 | 174284.02 ± 1.2% | not timed | not timed | 121249.14 ± 1.7% | 850.65 ± 1.6% | not timed | not timed | 174257.60 ± 2.5% | | 1.00 | 1.44 | 204.88 |
| opt/literal-alt/one-pattern | 1 | 511.00 ± 2.0% | not timed | not timed | 504.27 ± 0.4% | 0.36 ± 0.9% | not timed | not timed | 512.31 ± 1.9% | | 1.00 | 1.01 | 1428.59 |
| opt/onepass/fn-predicate | 916 | 361.12 ± 1.1% | not timed | not timed | 339.74 ± 3.7% | 172.13 ± 37.8% | not timed | not timed | 362.25 ± 0.7% | | 1.00 | 1.06 | 2.10 |
| opt/onepass/first-three-words-english | 35128 | 140.25 ± 9.7% | not timed | not timed | 187.34 ± 1.2% | 74.08 ± 18.4% | not timed | not timed | 140.43 ± 9.4% | | 1.00 | 0.75 | 1.89 |
| opt/prefilter/literal-english | 1 | 28349.11 ± 1.6% | not timed | not timed | 25287.85 ± 0.5% | 18453.80 ± 0.2% | not timed | not timed | 28378.91 ± 0.6% | | 1.00 | 1.12 | 1.54 |
| opt/prefilter/literal-casei-english | 1 | 22583.90 ± 0.7% | not timed | not timed | 9121.60 ± 0.5% | 29.42 ± 1.6% | not timed | not timed | 22527.40 ± 0.6% | | 1.00 | 2.48 | 767.67 |
| opt/prefilter/literal-russian | 1 | 29266.96 ± 0.8% | not timed | not timed | 25498.81 ± 0.9% | 1490.98 ± 7.6% | not timed | not timed | 29258.82 ± 0.5% | | 1.00 | 1.15 | 19.63 |
| opt/prefilter/literal-casei-russian | 1 | 16772.70 ± 1.6% | not timed | not timed | 7214.87 ± 0.5% | 31.92 ± 0.5% | not timed | not timed | 16720.12 ± 3.0% | | 1.00 | 2.32 | 525.52 |
| opt/prefilter/rust-functions | 948 | 9729.08 ± 12.0% | not timed | not timed | 8674.02 ± 2.3% | 1598.82 ± 0.9% | not timed | not timed | 9786.85 ± 1.3% | | 0.99 | 1.12 | 6.09 |
| opt/reverse-anchored/word-end | 1 | 30378344.54 ± 2.5% | not timed | not timed | 29349434.87 ± 0.6% | 47.15 ± 1.6% | not timed | not timed | 30340026.64 ± 1.5% | | 1.00 | 1.04 | 644265.76 |
| opt/reverse-inner/holmes | 2593 | 9452.42 ± 2.0% | not timed | not timed | 12107.93 ± 3.5% | 21.66 ± 1.1% | not timed | not timed | 9468.16 ± 2.6% | | 1.00 | 0.78 | 436.36 |
| opt/reverse-inner/email | 47 | 27466.93 ± 0.8% | not timed | not timed | 28035.25 ± 0.2% | 29.60 ± 0.6% | not timed | not timed | 27607.78 ± 1.1% | | 0.99 | 0.98 | 927.88 |
| opt/reverse-inner/factored-prefix | 3542 | 486.93 ± 0.4% | not timed | not timed | 481.60 ± 0.2% | 11.32 ± 1.0% | not timed | not timed | 486.85 ± 0.4% | | 1.00 | 1.01 | 43.01 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17025.19 ± 0.6% | not timed | not timed | 495.09 ± 0.2% | 67.23 ± 4.6% | not timed | not timed | 17064.65 ± 0.2% | | 1.00 | 34.39 | 253.25 |
| opt/reverse-inner/no-quadratic-forward | 0 | 578.16 ± 5.0% | not timed | not timed | 226.99 ± 2.5% | 25.01 ± 4.3% | not timed | not timed | 576.38 ± 7.6% | | 1.00 | 2.55 | 23.12 |
| opt/reverse-suffix/holmes | 4073 | 10037.57 ± 2.0% | not timed | not timed | 11309.51 ± 11.8% | 21.63 ± 2.3% | not timed | not timed | 10051.12 ± 0.7% | | 1.00 | 0.89 | 464.08 |
| opt/reverse-suffix/no-quadratic | 0 | 17061.49 ± 1.8% | not timed | not timed | 493.10 ± 0.7% | 66.99 ± 3.8% | not timed | not timed | 17144.07 ± 1.4% | | 1.00 | 34.60 | 254.67 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 154.73 ± 16.1% | not timed | not timed | 159.32 ± 2.0% | 13.24 ± 49.6% | not timed | not timed | 152.44 ± 4.3% | | 1.02 | 0.97 | 11.69 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 154.87 ± 3.2% | not timed | not timed | 158.18 ± 1.0% | 13.11 ± 16.7% | not timed | not timed | 155.22 ± 2.0% | | 1.00 | 0.98 | 11.81 |
| reported/i1095-word-repetition/unicode-search | 512 | 118.45 ± 65.4% | not timed | not timed | 0.47 ± 0.6% | 100.52 ± 1.8% | not timed | not timed | 118.65 ± 65.8% | | 1.00 | 252.37 | 1.18 |
| reported/i1095-word-repetition/ascii-search | 256 | 263.13 ± 3.6% | not timed | not timed | 247.85 ± 1.2% | 90.47 ± 6.8% | not timed | not timed | 261.45 ± 0.3% | | 1.01 | 1.06 | 2.91 |
| reported/i13-subset-regex/original-ascii | 4094 | 7616.00 ± 2.3% | not timed | not timed | 3371.77 ± 0.9% | 9.55 ± 0.5% | not timed | not timed | 7707.87 ± 2.1% | | 0.99 | 2.26 | 797.67 |
| reported/i13-subset-regex/original-unicode | 4094 | 7631.88 ± 1.9% | not timed | not timed | 188.50 ± 1.7% | 9.55 ± 0.3% | not timed | not timed | 7664.12 ± 1.8% | | 1.00 | 40.49 | 798.87 |
| reported/i13-subset-regex/big-ascii | 1955 | 7269.29 ± 1.7% | not timed | not timed | 50.96 ± 2.6% | 8.36 ± 0.8% | not timed | not timed | 7272.53 ± 5.2% | | 1.00 | 142.64 | 869.67 |
| reported/i13-subset-regex/big-unicode | 1955 | 7274.07 ± 1.7% | not timed | not timed | 9.10 ± 55.1% | 8.35 ± 0.7% | not timed | not timed | 7237.72 ± 3.3% | | 1.01 | 799.60 | 870.88 |
| reported/i13-subset-regex/huge-ascii | 55 | 6802.43 ± 2.6% | not timed | not timed | 8.59 ± 0.4% | 7.90 ± 0.3% | not timed | not timed | 6819.99 ± 1.2% | | 1.00 | 791.83 | 861.37 |
| reported/i13-subset-regex/huge-unicode | 55 | 6708.35 ± 2.6% | not timed | not timed | 8.57 ± 0.6% | 7.90 ± 1.1% | not timed | not timed | 6770.36 ± 4.4% | | 0.99 | 782.76 | 849.40 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.05 ± 0.3% | not timed | not timed | 8.37 ± 0.7% | 7.92 ± 0.1% | not timed | not timed | 6.04 ± 0.3% | | 1.00 | 0.72 | 0.76 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.84 ± 1.0% | not timed | not timed | 8.03 ± 0.4% | 7.90 ± 1.1% | not timed | not timed | 6.05 ± 1.3% | | 0.97 | 0.73 | 0.74 |
| reported/i787-keywords/ascii | 5674 | 438.76 ± 2.9% | not timed | not timed | 112.37 ± 1.9% | 6.24 ± 0.5% | not timed | not timed | 444.60 ± 3.3% | | 0.99 | 3.90 | 70.29 |
| reported/i787-keywords/opt-ascii | 5674 | 443.59 ± 2.2% | not timed | not timed | 233.13 ± 7.1% | 10.14 ± 0.1% | not timed | not timed | 442.23 ± 2.6% | | 1.00 | 1.90 | 43.75 |
| slow/quadratic-regex-1x | 100 | 7.02 ± 0.7% | not timed | not timed | 5.30 ± 0.3% | 0.05 ± 2.3% | not timed | not timed | 7.04 ± 0.4% | | 1.00 | 1.32 | 146.43 |
| slow/quadratic-regex-2x | 199 | 3.08 ± 0.4% | not timed | not timed | 2.59 ± 1.4% | 0.01 ± 1.6% | not timed | not timed | 3.06 ± 4.2% | | 1.01 | 1.19 | 249.89 |
| slow/quadratic-haystack-1x | 100 | 23.32 ± 2.9% | not timed | not timed | 10.57 ± 0.7% | 0.93 ± 16.2% | not timed | not timed | 23.31 ± 2.0% | | 1.00 | 2.21 | 24.96 |
| slow/quadratic-haystack-2x | 200 | 21.15 ± 0.5% | not timed | not timed | 5.15 ± 0.6% | 0.52 ± 7.0% | not timed | not timed | 21.16 ± 2.3% | | 1.00 | 4.11 | 40.59 |
| unicode/codepoints/any-one | 1112064 | 299.30 ± 0.8% | not timed | not timed | 236.96 ± 2.1% | 15.18 ± 12.4% | not timed | not timed | 299.24 ± 0.5% | | 1.00 | 1.26 | 19.71 |
| unicode/codepoints/any-all | 4382592 | 224.79 ± 0.8% | not timed | not timed | 224.68 ± 0.1% | 98.26 ± 2.7% | not timed | not timed | 225.26 ± 0.4% | | 1.00 | 1.00 | 2.29 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.43 ± 2.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 495.24 ± 0.2% | not timed | not timed | 493.96 ± 1.3% | 136.24 ± 2.1% | not timed | not timed | 495.25 ± 0.7% | | 1.00 | 1.00 | 3.64 |
| unicode/overlapping-words/ascii | 6156 | 32.81 ± 5.1% | not timed | not timed | 39.30 ± 0.8% | 3.67 ± 14.7% | not timed | not timed | 33.25 ± 1.0% | | 0.99 | 0.83 | 8.93 |
| unicode/overlapping-words/english | 6156 | 18.04 ± 0.8% | not timed | not timed | 2.17 ± 1.1% | 2.20 ± 0.8% | not timed | not timed | 16.43 ± 1.0% | | 1.10 | 8.30 | 8.19 |
| unicode/overlapping-words/russian | 5710 | 6.52 ± 0.7% | not timed | not timed | 2.07 ± 1.2% | 5.73 ± 11.4% | not timed | not timed | 4.49 ± 1.8% | | 1.45 | 3.14 | 1.14 |
| unicode/word/boundary-any-english | 450561 | 103.95 ± 0.7% | not timed | not timed | 72.06 ± 0.8% | 10.17 ± 32.8% | not timed | not timed | 103.67 ± 0.3% | | 1.00 | 1.44 | 10.22 |
| unicode/word/boundary-long-english | 3466 | 497.47 ± 0.5% | not timed | not timed | 487.14 ± 0.9% | 28.34 ± 2.4% | not timed | not timed | 497.82 ± 0.2% | | 1.00 | 1.02 | 17.55 |
| unicode/word/around-holmes-english | 27 | 27287.08 ± 0.7% | not timed | not timed | 25243.35 ± 0.5% | 18.92 ± 6.3% | not timed | not timed | 27368.27 ± 0.6% | | 1.00 | 1.08 | 1442.44 |
| wild/bibleref/long | 874 | 466.94 ± 1.0% | not timed | not timed | 471.38 ± 1.4% | 5.54 ± 2.0% | not timed | not timed | 466.30 ± 0.5% | | 1.00 | 0.99 | 84.34 |
| wild/bibleref/short | 30 | 22.53 ± 7.5% | not timed | not timed | 30.91 ± 0.3% | 13.15 ± 16.1% | not timed | not timed | 23.00 ± 3.5% | | 0.98 | 0.73 | 1.71 |
| wild/bibleref/line | 874 | 410.18 ± 0.4% | not timed | not timed | 224.93 ± 0.7% | 7.99 ± 0.8% | not timed | not timed | 409.76 ± 0.7% | | 1.00 | 1.82 | 51.36 |
| wild/caddy/caddy | 6 | 372.40 ± 15.6% | not timed | not timed | 228.43 ± 1.3% | 68.41 ± 14.1% | not timed | not timed | 374.16 ± 1.1% | | 1.00 | 1.63 | 5.44 |
| wild/dot-star-capture/rust-src-tools | 6 | 988.25 ± 4.2% | not timed | not timed | 283.31 ± 1.1% | 13.00 ± 0.7% | not timed | not timed | 992.08 ± 10.0% | | 1.00 | 3.49 | 75.99 |
| wild/ruff/noqa | 84 | 438.03 ± 0.8% | not timed | not timed | 435.13 ± 1.2% | 18.41 ± 3.0% | not timed | not timed | 438.25 ± 1.2% | | 1.00 | 1.01 | 23.79 |
| wild/ruff/unnecessary-coding-comment | 16 | 870.98 ± 3.3% | not timed | not timed | 566.18 ± 3.2% | 118.89 ± 13.6% | not timed | not timed | 870.61 ± 0.5% | | 1.00 | 1.54 | 7.33 |
| wild/ruff/string-quote-prefix | 2972 | 1270.51 ± 9.9% | not timed | not timed | 456.65 ± 0.8% | 323.00 ± 31.8% | not timed | not timed | 1268.77 ± 2.9% | | 1.00 | 2.78 | 3.93 |
| wild/ruff/space-around-operator | 1224378 | 194.04 ± 1.5% | not timed | not timed | 190.71 ± 0.4% | 16.43 ± 2.2% | not timed | not timed | 194.40 ± 1.6% | | 1.00 | 1.02 | 11.81 |
| wild/ruff/shebang | 282 | 878.06 ± 5.6% | not timed | not timed | 333.13 ± 6.2% | 90.64 ± 10.6% | not timed | not timed | 877.36 ± 1.7% | | 1.00 | 2.64 | 9.69 |
| wild/rustsec-cargo-audit/original-unix | 471 | 12645.60 ± 1.7% | not timed | not timed | 14135.19 ± 1.3% | 6074.95 ± 0.9% | not timed | not timed | 12676.90 ± 4.2% | | 1.00 | 0.89 | 2.08 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12159.71 ± 1.0% | not timed | not timed | 13579.76 ± 1.6% | 5689.10 ± 13.0% | not timed | not timed | 12103.01 ± 11.4% | | 1.00 | 0.90 | 2.14 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12426.76 ± 1.4% | not timed | not timed | 13838.84 ± 1.2% | 5829.76 ± 0.5% | not timed | not timed | 12459.13 ± 1.3% | | 1.00 | 0.90 | 2.13 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 10856.29 ± 2.4% | not timed | not timed | 13828.81 ± 0.1% | 5945.98 ± 0.7% | not timed | not timed | 10880.76 ± 3.1% | | 1.00 | 0.79 | 1.83 |
| wild/url/search | 234965 | 371.85 ± 2.6% | not timed | not timed | 56.67 ± 1.2% | 2.04 ± 0.8% | not timed | not timed | 372.15 ± 0.5% | | 1.00 | 6.56 | 182.25 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 2.8% | not timed | not timed | 0.01 ± 1.3% | 0.01 ± 18.9% | not timed | not timed | 0.02 ± 3.3% | | 1.01 | 3.31 | 3.73 |
| dictionary/compile/english-15 | 1 | 0.28 ± 16.5% | not timed | not timed | 0.06 ± 0.5% | 0.10 ± 12.2% | not timed | not timed | 0.28 ± 1.6% | | 0.99 | 4.32 | 2.91 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 4.9% | not timed | not timed | 0.02 ± 1.4% | 29.54 ± 16.2% | not timed | not timed | 0.19 ± 11.8% | | 0.98 | 10.05 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 34.04 ± 11.2% | not timed | not timed | 11.87 ± 0.9% | 51.30 ± 23.4% | not timed | not timed | 34.94 ± 2.0% | | 0.97 | 2.87 | 0.66 |
| reported/i787-keywords/compile | 1 | 33.39 ± 4.1% | not timed | not timed | 1.72 ± 1.0% | 16.06 ± 11.7% | not timed | not timed | 33.27 ± 5.1% | | 1.00 | 19.46 | 2.08 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 413.94 ± 6.0% | not timed | not timed | 123.22 ± 1.0% | 540.25 ± 32.0% | not timed | not timed | 417.66 ± 8.2% | | 0.99 | 3.36 | 0.77 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 50.07 ± 2.2% | not timed | not timed | 3.63 ± 0.8% | 38.42 ± 26.4% | not timed | not timed | 50.56 ± 6.5% | | 0.99 | 13.80 | 1.30 |
| unicode/compile/one-letter | 53 | 5.87 ± 9.2% | not timed | not timed | 4.67 ± 2.5% | 51.76 ± 9.2% | not timed | not timed | 6.06 ± 4.7% | | 0.97 | 1.26 | 0.11 |
| unicode/compile/fifty-letters | 1 | 0.86 ± 4.8% | not timed | not timed | 0.10 ± 1.1% | 49.12 ± 17.2% | not timed | not timed | 0.88 ± 3.8% | | 0.98 | 8.56 | 0.0176 |
| unicode/compile/fifty-letters-ascii | 1 | 189.79 ± 3.8% | not timed | not timed | 51.82 ± 1.3% | 194.85 ± 21.7% | not timed | not timed | 189.91 ± 6.5% | | 1.00 | 3.66 | 0.97 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 428.47 ± 2.1% | not timed | not timed | 38.83 ± 1.6% | 601.40 ± 29.7% | not timed | not timed | 430.93 ± 5.4% | | 0.99 | 11.03 | 0.71 |
| unicode/compile/match-every-line-ascii | 4 | 746.93 ± 4.2% | not timed | not timed | 143.93 ± 0.8% | 518.04 ± 22.2% | not timed | not timed | 753.20 ± 4.9% | | 0.99 | 5.19 | 1.44 |
| unicode/compile/negated-class-matches-codepoint | 1 | 355.94 ± 5.3% | not timed | not timed | 41.92 ± 0.7% | 1140.49 ± 7.3% | not timed | not timed | 355.53 ± 20.9% | | 1.00 | 8.49 | 0.31 |
| wild/bibleref/compile | 3 | 4.87 ± 16.3% | not timed | not timed | 1.79 ± 9.2% | 29.62 ± 14.4% | not timed | not timed | 4.61 ± 21.1% | | 1.06 | 2.72 | 0.16 |
| wild/url/compile | 1 | 0.55 ± 12.7% | not timed | not timed | 0.14 ± 0.4% | 0.39 ± 14.4% | not timed | not timed | 0.55 ± 12.4% | | 1.00 | 4.03 | 1.40 |

