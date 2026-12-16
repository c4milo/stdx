# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1018-aws |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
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
| literal: a word | 217 | 36437.18 ± 6.8% | 11937.61 ± 0.8% | 38.06 ± 2.9% | 32816.73 ± 0.3% | 12935.07 ± 4.1% | 14.87 ± 0.3% | 113.03 ± 0.5% | 36436.72 ± 0.5% | 3.05 | 1.00 | 1.11 | 2.82 |
| literal: a word that is not there | 0 | 42536.82 ± 0.7% | 10575.67 ± 0.8% | 38.27 ± 2.7% | 36305.89 ± 1.0% | 40485.63 ± 0.4% | 14.42 ± 6.1% | 108.81 ± 0.5% | 42570.43 ± 0.3% | 4.02 | 1.00 | 1.17 | 1.05 |
| literal: one of four words | 661 | 13746.82 ± 0.7% | 1807.48 ± 0.8% | 20.14 ± 2.9% | 9682.61 ± 0.7% | 29.15 ± 0.7% | 4.32 ± 0.1% | 8.55 ± 0.6% | 13754.16 ± 1.3% | 7.61 | 1.00 | 1.42 | 471.52 |
| literal: a word in any case | 217 | 30831.81 ± 0.5% | 1940.20 ± 0.3% | 26.95 ± 0.5% | 10038.78 ± 0.2% | 58.34 ± 0.5% | refused | differs | 30868.91 ± 0.7% | 15.89 | 1.00 | 3.07 | 528.48 |
| literal: an href attribute | 33 | 28745.33 ± 0.3% | 647.58 ± 0.5% | 34.39 ± 0.6% | 29123.00 ± 1.5% | 2607.32 ± 3.8% | 10.64 ± 0.5% | 95.17 ± 0.5% | 28764.24 ± 0.5% | 44.39 | 1.00 | 0.99 | 11.02 |
| literal: a word, second text | 123 | 37246.73 ± 0.4% | 4948.70 ± 0.5% | 37.79 ± 0.4% | 32634.49 ± 0.5% | 9179.70 ± 4.0% | 19.48 ± 0.5% | 91.71 ± 0.5% | 37261.62 ± 0.3% | 7.53 | 1.00 | 1.14 | 4.06 |
| class: two capitalized words | 1331 | 1102.69 ± 0.8% | 640.22 ± 0.3% | 35.52 ± 1.7% | 611.43 ± 0.1% | 48.80 ± 18.5% | 12.65 ± 0.2% | 82.66 ± 0.5% | 1103.29 ± 0.3% | 1.72 | 1.00 | 1.80 | 22.60 |
| class: a word that ends in ing | 3399 | 610.72 ± 0.3% | 610.60 ± 0.3% | 23.79 ± 0.5% | 574.64 ± 0.7% | 35.33 ± 1.9% | 7.16 ± 0.2% | 22.93 ± 0.8% | 610.41 ± 0.3% | 1.00 | 1.00 | 1.06 | 17.29 |
| class: a word in capitals | 2332 | 1591.38 ± 0.2% | 650.78 ± 0.2% | 37.26 ± 0.7% | 602.89 ± 0.3% | 52.97 ± 0.8% | 15.20 ± 0.2% | 101.05 ± 1.1% | 1593.01 ± 0.6% | 2.45 | 1.00 | 2.64 | 30.04 |
| class: a number | 8288 | 3093.76 ± 0.2% | 893.99 ± 0.3% | 36.23 ± 0.3% | 2119.59 ± 0.2% | 52.22 ± 18.2% | 0.42 ± 0.2% | 74.86 ± 0.5% | 3104.92 ± 1.0% | 3.46 | 1.00 | 1.46 | 59.24 |
| class: two capitalized words, second text | 5359 | 547.08 ± 0.1% | 556.24 ± 0.1% | 32.36 ± 2.9% | 506.47 ± 0.8% | 42.44 ± 13.4% | 16.63 ± 0.2% | 75.86 ± 0.2% | 547.51 ± 1.3% | 0.98 | 1.00 | 1.08 | 12.89 |
| other: a word between two words | 6104 | 893.92 ± 0.8% | 634.74 ± 0.2% | 31.76 ± 0.7% | 875.17 ± 0.2% | 137.79 ± 10.1% | 9.66 ± 0.4% | 85.79 ± 0.4% | 894.35 ± 0.5% | 1.41 | 1.00 | 1.02 | 6.49 |
| other: a number before a unit, second text | 1481 | 9606.48 ± 0.9% | 1225.52 ± 0.3% | 35.69 ± 2.0% | 9594.26 ± 0.3% | 48.88 ± 16.9% | 17.26 ± 0.2% | 80.39 ± 0.4% | 9565.39 ± 2.4% | 7.84 | 1.00 | 1.00 | 196.53 |
| other: a heading's start tag | 110 | 20822.48 ± 0.3% | 787.85 ± 0.1% | 37.17 ± 1.7% | 2691.90 ± 1.6% | 1911.45 ± 1.7% | 13.21 ± 0.1% | 118.43 ± 0.6% | 20745.17 ± 0.4% | 26.43 | 1.00 | 7.74 | 10.89 |
| other: a whole word | 217 | 27598.43 ± 0.6% | 638.39 ± 0.4% | 36.36 ± 2.6% | 26131.30 ± 0.4% | 60.31 ± 0.4% | 12.58 ± 0.3% | 65.01 ± 0.8% | 27626.71 ± 0.5% | 43.23 | 1.00 | 1.06 | 457.57 |
| other: a line's first word, second text | 3716 | 2690.97 ± 2.6% | 629.10 ± 0.2% | 38.00 ± 1.2% | 2444.32 ± 0.7% | 81.52 ± 4.8% | refused | refused | 2693.49 ± 1.9% | 4.28 | 1.00 | 1.10 | 33.01 |
| other: fourteen octets before an x | 87 | 32862.47 ± 0.4% | 313.03 ± 0.5% | 9.53 ± 0.7% | 4128.69 ± 2.0% | 11.55 ± 0.6% | differs | 19.32 ± 0.7% | 32749.04 ± 3.5% | 104.98 | 1.00 | 7.96 | 2846.14 |
| other: a Greek word | 21815 | 626.40 ± 0.3% | 478.22 ± 0.2% | 49.90 ± 1.0% | 310.69 ± 0.4% | 53.68 ± 0.9% | differs | refused | 628.86 ± 0.8% | 1.31 | 1.00 | 2.02 | 11.67 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 31.71 ± 1.1% | 31.91 ± 6.3% | 1.20 ± 3.5% | 21.32 ± 1.7% | 3.20 ± 1.8% | differs | 4.76 ± 2.4% | 31.61 ± 4.6% | 0.99 | 1.00 | 1.49 | 9.92 |
| a UUID | 32895 | 29.77 ± 0.5% | 29.65 ± 1.2% | 0.94 ± 1.6% | 16.41 ± 0.2% | 3.26 ± 3.5% | 0.65 ± 0.2% | 3.82 ± 1.8% | 29.73 ± 1.2% | 1.00 | 1.00 | 1.81 | 9.14 |
| an IPv4 address | 33176 | 38.98 ± 2.9% | 38.90 ± 1.1% | 2.54 ± 2.9% | 31.31 ± 1.8% | 8.13 ± 0.8% | differs | 4.67 ± 6.9% | 39.01 ± 0.9% | 1.00 | 1.00 | 1.24 | 4.80 |
| a date and time | 32954 | 40.29 ± 4.9% | 39.86 ± 2.1% | 1.89 ± 13.6% | 23.68 ± 1.7% | 10.25 ± 1.2% | 1.19 ± 9.1% | 8.29 ± 4.2% | 40.20 ± 4.4% | 1.01 | 1.00 | 1.70 | 3.93 |
| a field path | 32606 | 33.80 ± 1.8% | 33.73 ± 1.6% | 1.34 ± 3.3% | 24.68 ± 4.6% | 3.70 ± 4.4% | differs | 3.13 ± 1.0% | 33.82 ± 1.5% | 1.00 | 1.00 | 1.37 | 9.14 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.59 ± 4.2% | 12.66 ± 9.8% | 12.75 ± 4.7% | 14.37 ± 3.5% | 6.80 ± 3.5% | 0.95 ± 11.3% | none | 12.63 ± 7.6% | 0.99 | 1.00 | 0.88 | 1.85 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 273.12 ± 6.7% | 274.62 ± 0.5% | 320.05 ± 6.7% | 115.35 ± 2.5% | 256.84 ± 18.7% | 700.03 ± 8.0% | 3650.07 ± 2.7% | 274.08 ± 1.0% | 0.99 | 1.00 | 2.37 | 1.06 |
| a UUID | 62 | 177.83 ± 0.4% | 177.93 ± 0.3% | 195.68 ± 0.6% | 61.91 ± 3.6% | 117.01 ± 5.0% | 254.61 ± 2.1% | 4539.39 ± 0.8% | 178.09 ± 0.5% | 1.00 | 1.00 | 2.87 | 1.52 |
| an IPv4 address | 29 | 542.40 ± 15.5% | 543.02 ± 14.4% | 743.83 ± 3.3% | 98.83 ± 28.6% | 146.99 ± 9.9% | 435.20 ± 7.5% | 8453.57 ± 11.8% | 541.10 ± 11.0% | 1.00 | 1.00 | 5.49 | 3.69 |
| a date and time | 56 | 410.82 ± 0.4% | 410.52 ± 0.6% | 516.95 ± 0.3% | 95.46 ± 0.9% | 166.79 ± 11.1% | 452.63 ± 0.5% | 4805.66 ± 0.6% | 411.88 ± 0.3% | 1.00 | 1.00 | 4.30 | 2.46 |
| a field path | 39 | 271.39 ± 0.8% | 271.39 ± 0.4% | 315.41 ± 1.2% | 104.97 ± 2.2% | 246.05 ± 7.0% | 731.78 ± 3.7% | 4718.85 ± 1.8% | 271.22 ± 0.4% | 1.00 | 1.00 | 2.59 | 1.10 |
| literal: a word | 7 | 814.82 ± 0.6% | 894.66 ± 0.2% | 1564.71 ± 0.4% | 712.24 ± 1.3% | 811.32 ± 1.8% | 1433.72 ± 3.2% | 33299.59 ± 4.3% | 814.83 ± 0.2% | 0.91 | 1.00 | 1.14 | 1.00 |
| literal: a word that is not there | 8 | 784.41 ± 0.6% | 866.73 ± 1.9% | 1469.11 ± 10.4% | 649.76 ± 0.4% | 769.32 ± 19.6% | 1342.74 ± 0.9% | 31529.93 ± 2.8% | 785.15 ± 9.4% | 0.91 | 1.00 | 1.21 | 1.02 |
| literal: one of four words | 26 | 323.57 ± 0.2% | 511.80 ± 0.3% | 677.60 ± 0.9% | 51.28 ± 0.8% | 303.94 ± 2.3% | 504.89 ± 2.6% | 15229.54 ± 2.9% | 323.44 ± 0.9% | 0.63 | 1.00 | 6.31 | 1.06 |
| literal: a word in any case | 11 | 559.19 ± 1.1% | 596.44 ± 0.2% | 856.62 ± 0.3% | 17.75 ± 4.4% | 844.88 ± 7.5% | refused | 25635.62 ± 2.4% | 558.59 ± 0.3% | 0.94 | 1.00 | 31.51 | 0.66 |
| literal: an href attribute | 12 | 426.30 ± 0.8% | 443.75 ± 0.4% | 576.10 ± 0.5% | 50.04 ± 1.5% | 611.62 ± 3.2% | 1184.89 ± 1.6% | 23488.73 ± 2.7% | 426.13 ± 0.7% | 0.96 | 1.00 | 8.52 | 0.70 |
| literal: a word, second text | 10 | 726.06 ± 4.5% | 814.73 ± 1.0% | 1330.85 ± 0.6% | 574.01 ± 1.7% | 683.52 ± 1.0% | 1171.21 ± 1.0% | 28084.65 ± 6.2% | 726.42 ± 0.5% | 0.89 | 1.00 | 1.26 | 1.06 |
| class: two capitalized words | 23 | 604.91 ± 0.4% | 657.27 ± 0.6% | 971.02 ± 0.2% | 134.30 ± 0.9% | 626.56 ± 2.3% | 1120.49 ± 0.7% | 7151.99 ± 0.7% | 605.10 ± 1.3% | 0.92 | 1.00 | 4.50 | 0.97 |
| class: a word that ends in ing | 9 | 723.81 ± 0.2% | 840.86 ± 0.2% | 1472.42 ± 3.9% | 172.28 ± 3.1% | 929.25 ± 12.1% | 1687.91 ± 4.1% | 19211.28 ± 1.5% | 723.01 ± 0.3% | 0.86 | 1.00 | 4.20 | 0.78 |
| class: a word in capitals | 16 | 675.26 ± 0.5% | 745.68 ± 0.4% | 1217.32 ± 0.7% | 181.79 ± 1.7% | 932.15 ± 8.2% | 1577.62 ± 0.6% | 9221.95 ± 1.2% | 675.46 ± 0.2% | 0.91 | 1.00 | 3.71 | 0.72 |
| class: a number | 6 | 814.45 ± 0.3% | 917.31 ± 0.3% | 1693.34 ± 0.8% | 44.36 ± 1.3% | 1732.18 ± 1.1% | 3012.89 ± 1.9% | 28054.40 ± 1.7% | 814.40 ± 4.8% | 0.89 | 1.00 | 18.36 | 0.47 |
| class: two capitalized words, second text | 23 | 601.85 ± 6.8% | 655.56 ± 0.7% | 970.97 ± 1.0% | 132.50 ± 1.2% | 631.79 ± 2.0% | 1139.87 ± 0.4% | 7118.51 ± 1.1% | 605.67 ± 0.5% | 0.92 | 0.99 | 4.54 | 0.95 |
| other: a word between two words | 13 | 697.51 ± 0.3% | 733.82 ± 0.2% | 1164.44 ± 0.6% | 177.20 ± 1.0% | 623.40 ± 10.1% | 1207.51 ± 0.9% | 16290.60 ± 2.5% | 697.74 ± 3.6% | 0.95 | 1.00 | 3.94 | 1.12 |
| other: a number before a unit, second text | 15 | 501.44 ± 0.3% | 562.18 ± 0.6% | 806.84 ± 0.6% | 41.93 ± 0.7% | 783.09 ± 6.7% | 1375.46 ± 3.5% | 16523.07 ± 3.5% | 501.52 ± 6.2% | 0.89 | 1.00 | 11.96 | 0.64 |
| other: a heading's start tag | 13 | 445.22 ± 0.3% | 455.54 ± 0.4% | 597.33 ± 0.4% | 48.03 ± 0.4% | 764.50 ± 3.3% | 1264.21 ± 5.9% | 20168.34 ± 2.1% | 446.62 ± 1.0% | 0.98 | 1.00 | 9.27 | 0.58 |
| other: a whole word | 11 | 732.69 ± 0.5% | 794.06 ± 4.6% | 1287.84 ± 0.4% | 159.10 ± 1.0% | 720.68 ± 2.4% | 1238.01 ± 1.1% | 27809.43 ± 1.0% | 735.78 ± 0.5% | 0.92 | 1.00 | 4.61 | 1.02 |
| other: a line's first word, second text | 17 | 684.46 ± 0.3% | 736.81 ± 1.1% | 1177.48 ± 0.4% | 171.91 ± 3.0% | 869.32 ± 8.0% | refused | refused | 684.85 ± 0.4% | 0.93 | 1.00 | 3.98 | 0.79 |
| other: fourteen octets before an x | 16 | 115.05 ± 0.6% | 168.14 ± 0.5% | 190.75 ± 0.4% | 18.54 ± 0.4% | 547.67 ± 12.8% | 612.12 ± 1.5% | 15169.14 ± 1.9% | 115.13 ± 0.2% | 0.68 | 1.00 | 6.20 | 0.21 |
| other: a Greek word | 8 | 568.09 ± 1.6% | 769.68 ± 0.5% | 1338.47 ± 7.9% | 61.54 ± 0.1% | 1714.75 ± 1.3% | 2874.44 ± 0.5% | refused | 568.28 ± 0.3% | 0.74 | 1.00 | 9.23 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 39251.42 ± 3.6% | not timed | not timed | 29055.07 ± 0.5% | 2790.62 ± 13.2% | not timed | not timed | 39233.28 ± 0.7% | | 1.00 | 1.35 | 14.07 |
| 01-literal/sherlock-casei-en | 522 | 30790.58 ± 1.2% | not timed | not timed | 8488.95 ± 0.2% | 40.16 ± 0.6% | not timed | not timed | 30930.83 ± 1.2% | | 1.00 | 3.63 | 766.66 |
| 01-literal/sherlock-ru | 724 | 36322.88 ± 1.4% | not timed | not timed | 28306.59 ± 0.3% | 1607.85 ± 2.9% | not timed | not timed | 36401.83 ± 0.9% | | 1.00 | 1.28 | 22.59 |
| 01-literal/sherlock-casei-ru | 746 | 11016.39 ± 0.5% | not timed | not timed | 6470.27 ± 1.2% | 42.79 ± 0.4% | not timed | not timed | 11056.14 ± 0.4% | | 1.00 | 1.70 | 257.44 |
| 01-literal/sherlock-zh | 30 | 40755.20 ± 0.6% | not timed | not timed | 35110.53 ± 0.8% | 1601.10 ± 0.5% | not timed | not timed | 40885.24 ± 0.2% | | 1.00 | 1.16 | 25.45 |
| 02-literal-alternate/sherlock-en | 714 | 12614.26 ± 4.5% | not timed | not timed | 9428.77 ± 0.3% | 22.33 ± 6.1% | not timed | not timed | 12623.81 ± 0.9% | | 1.00 | 1.34 | 564.83 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2236.17 ± 1.3% | not timed | not timed | 2308.02 ± 0.2% | 13.66 ± 5.6% | not timed | not timed | 2243.72 ± 0.9% | | 1.00 | 0.97 | 163.66 |
| 02-literal-alternate/sherlock-ru | 899 | 9391.44 ± 0.8% | not timed | not timed | 5083.44 ± 0.6% | 28.95 ± 0.5% | not timed | not timed | 9432.94 ± 0.2% | | 1.00 | 1.85 | 324.41 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2338.55 ± 0.3% | not timed | not timed | 1248.11 ± 0.4% | 11.83 ± 0.9% | not timed | not timed | 2336.91 ± 0.6% | | 1.00 | 1.87 | 197.64 |
| 02-literal-alternate/sherlock-zh | 207 | 17057.25 ± 0.4% | not timed | not timed | 10743.16 ± 0.1% | 41.55 ± 1.0% | not timed | not timed | 17075.91 ± 0.2% | | 1.00 | 1.59 | 410.50 |
| 03-date/ascii | 111817 | 148.06 ± 1.0% | not timed | not timed | 110.00 ± 0.4% | 0.27 ± 2.7% | not timed | not timed | 147.62 ± 1.4% | | 1.00 | 1.35 | 543.80 |
| 04-ruff-noqa/real | 84 | 571.74 ± 0.2% | not timed | not timed | 568.66 ± 0.6% | 25.58 ± 2.0% | not timed | not timed | 570.85 ± 6.1% | | 1.00 | 1.01 | 22.35 |
| 04-ruff-noqa/tweaked | 44 | 959.19 ± 10.5% | not timed | not timed | 561.95 ± 0.5% | 395.89 ± 11.8% | not timed | not timed | 971.38 ± 4.3% | | 0.99 | 1.71 | 2.42 |
| 05-lexer-veryl/single | 124800 | 5.34 ± 3.8% | not timed | not timed | 5.79 ± 0.8% | 0.27 ± 7.9% | not timed | not timed | 5.35 ± 5.2% | | 1.00 | 0.92 | 19.64 |
| 06-cloud-flare-redos/original | 107 | 525.58 ± 0.4% | not timed | not timed | 260.92 ± 0.5% | 31.57 ± 10.5% | not timed | not timed | 525.50 ± 0.6% | | 1.00 | 2.01 | 16.65 |
| 06-cloud-flare-redos/simplified-short | 102 | 454.59 ± 0.4% | not timed | not timed | 267.15 ± 7.1% | 35.13 ± 0.3% | not timed | not timed | 455.72 ± 0.5% | | 1.00 | 1.70 | 12.94 |
| 06-cloud-flare-redos/simplified-long | 10000 | 612.48 ± 0.2% | not timed | not timed | 279.56 ± 0.2% | 38.00 ± 0.7% | not timed | not timed | 612.15 ± 2.0% | | 1.00 | 2.19 | 16.12 |
| 07-unicode-character-data/parse-line | 558784 | 254.14 ± 1.7% | not timed | not timed | 206.88 ± 6.6% | 53.35 ± 0.8% | not timed | not timed | 253.40 ± 1.8% | | 1.00 | 1.23 | 4.76 |
| 08-words/all-english | 56691 | 136.56 ± 0.4% | not timed | not timed | 93.11 ± 0.7% | 15.31 ± 2.5% | not timed | not timed | 137.01 ± 1.1% | | 1.00 | 1.47 | 8.92 |
| 08-words/long-english | 839 | 651.76 ± 0.6% | not timed | not timed | 622.91 ± 0.1% | 37.64 ± 1.0% | not timed | not timed | 653.55 ± 0.6% | | 1.00 | 1.05 | 17.32 |
| 09-aws-keys/full | 0 | 1104.26 ± 1.6% | not timed | not timed | 572.82 ± 0.4% | 80.04 ± 4.2% | not timed | not timed | 1118.56 ± 4.3% | | 0.99 | 1.93 | 13.80 |
| 09-aws-keys/quick | 0 | 1134.03 ± 4.0% | not timed | not timed | 906.91 ± 0.9% | 413.78 ± 5.4% | not timed | not timed | 1122.06 ± 3.5% | | 1.01 | 1.25 | 2.74 |
| 10-bounded-repeat/letters-en | 1833 | 598.28 ± 1.7% | not timed | not timed | 548.04 ± 0.2% | 23.86 ± 0.5% | not timed | not timed | 600.06 ± 0.9% | | 1.00 | 1.09 | 25.07 |
| 10-bounded-repeat/letters-ru | 3475 | 526.57 ± 1.7% | not timed | not timed | 492.11 ± 0.8% | 24.44 ± 10.7% | not timed | not timed | 526.57 ± 1.3% | | 1.00 | 1.07 | 21.54 |
| 10-bounded-repeat/context | 53 | 120.64 ± 3.1% | not timed | not timed | 73.35 ± 3.5% | 24.28 ± 0.2% | not timed | not timed | 120.81 ± 2.7% | | 1.00 | 1.64 | 4.97 |
| 10-bounded-repeat/capitals | 11 | 667.28 ± 8.5% | not timed | not timed | 638.47 ± 0.7% | 44.47 ± 0.5% | not timed | not timed | 666.79 ± 8.4% | | 1.00 | 1.05 | 15.00 |
| 11-unstructured-to-json/extract | 600 | 85.85 ± 0.8% | not timed | not timed | 80.86 ± 0.5% | 63.64 ± 0.9% | not timed | not timed | 85.88 ± 0.5% | | 1.00 | 1.06 | 1.35 |
| 12-dictionary/single | 1 | 566.64 ± 2.2% | not timed | not timed | 545.83 ± 0.5% | 0.52 ± 0.4% | not timed | not timed | 566.21 ± 1.4% | | 1.00 | 1.04 | 1081.95 |
| 14-quadratic/1x | 100 | 30.95 ± 1.4% | not timed | not timed | 13.45 ± 0.4% | 1.23 ± 1.8% | not timed | not timed | 31.05 ± 1.0% | | 1.00 | 2.30 | 25.07 |
| 14-quadratic/2x | 200 | 28.00 ± 1.2% | not timed | not timed | 6.58 ± 0.4% | 0.69 ± 0.7% | not timed | not timed | 28.18 ± 7.8% | | 0.99 | 4.25 | 40.62 |
| 14-quadratic/10x | 1000 | 14.40 ± 0.4% | not timed | not timed | 1.29 ± 0.2% | 0.15 ± 8.8% | not timed | not timed | 14.41 ± 0.4% | | 1.00 | 11.16 | 96.15 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.40 ± 0.8% | not timed | not timed | 0.45 ± 0.7% | 0.65 ± 2.8% | not timed | not timed | 1.40 ± 0.6% | | 1.00 | 3.11 | 2.15 |
| 04-ruff-noqa/compile-real | 1 | 145.84 ± 0.8% | not timed | not timed | 15.70 ± 5.3% | 174.06 ± 1.2% | not timed | not timed | 146.11 ± 0.9% | | 1.00 | 9.29 | 0.84 |
| 05-lexer-veryl/compile-single | 1 | 18.58 ± 0.3% | not timed | not timed | 3.06 ± 0.4% | 7.70 ± 1.4% | not timed | not timed | 18.47 ± 6.8% | | 1.01 | 6.08 | 2.41 |
| 07-unicode-character-data/compile | 1 | 155.20 ± 0.8% | not timed | not timed | 32.70 ± 0.8% | 43.72 ± 1.0% | not timed | not timed | 155.47 ± 0.5% | | 1.00 | 4.75 | 3.55 |
| 09-aws-keys/compile-full | 1 | 59.39 ± 0.4% | not timed | not timed | 9.07 ± 0.4% | 27.61 ± 0.6% | not timed | not timed | 59.50 ± 0.5% | | 1.00 | 6.55 | 2.15 |
| 09-aws-keys/compile-quick | 1 | 221.12 ± 0.9% | not timed | not timed | 60.47 ± 5.3% | 160.32 ± 3.9% | not timed | not timed | 221.46 ± 0.7% | | 1.00 | 3.66 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 64.25 ± 0.6% | not timed | not timed | 14.43 ± 0.5% | 20.00 ± 10.1% | not timed | not timed | 64.34 ± 0.8% | | 1.00 | 4.45 | 3.21 |
| 10-bounded-repeat/compile-capitals | 1 | 86.56 ± 0.4% | not timed | not timed | 10.93 ± 0.4% | 28.94 ± 1.2% | not timed | not timed | 86.74 ± 0.3% | | 1.00 | 7.92 | 2.99 |
| 11-unstructured-to-json/compile | 1 | 234.79 ± 0.6% | not timed | not timed | 51.08 ± 0.3% | 82.33 ± 2.6% | not timed | not timed | 236.02 ± 0.6% | | 0.99 | 4.60 | 2.85 |
| 12-dictionary/compile-single | 1 | 0.37 ± 1.9% | not timed | not timed | 0.08 ± 6.1% | 0.12 ± 11.9% | not timed | not timed | 0.37 ± 1.1% | | 1.00 | 4.60 | 3.03 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.13 ± 2.2% | not timed | not timed | 7.74 ± 1.9% | 0.81 ± 10.3% | not timed | not timed | 7.20 ± 6.2% | | 0.99 | 0.92 | 8.77 |
| dictionary/search/english-10 | 690 | 425.70 ± 6.8% | not timed | not timed | 130.45 ± 1.4% | 0.01 ± 0.7% | not timed | not timed | 423.98 ± 6.8% | | 1.00 | 3.26 | 68160.55 |
| dictionary/search/english-15 | 15 | 572.40 ± 1.6% | not timed | not timed | 548.21 ± 0.1% | 0.49 ± 0.7% | not timed | not timed | 572.26 ± 1.4% | | 1.00 | 1.04 | 1177.72 |
| folly/awyer-inn-busted | 1 | 23459.78 ± 0.3% | not timed | not timed | 135.02 ± 0.7% | 55.73 ± 4.0% | not timed | not timed | 23480.27 ± 0.9% | | 1.00 | 173.75 | 420.92 |
| folly/literal-never-match-rare | 0 | 29211.19 ± 0.3% | not timed | not timed | 27198.81 ± 0.3% | 29039.05 ± 0.2% | not timed | not timed | 29244.80 ± 0.3% | | 1.00 | 1.07 | 1.01 |
| folly/literal-never-match-frequent | 0 | 18630.44 ± 0.4% | not timed | not timed | 27103.71 ± 0.5% | 2582.75 ± 0.4% | not timed | not timed | 18631.97 ± 0.2% | | 1.00 | 0.69 | 7.21 |
| folly/literal-never-match-tricksy | 1 | 24494.47 ± 0.3% | not timed | not timed | 5612.97 ± 9.5% | 1623.43 ± 0.3% | not timed | not timed | 24534.91 ± 0.2% | | 1.00 | 4.36 | 15.09 |
| grep/every-line | 239963 | 1484.88 ± 4.8% | not timed | not timed | 942.23 ± 0.5% | 403.17 ± 24.7% | not timed | not timed | 1492.27 ± 2.3% | | 1.00 | 1.58 | 3.68 |
| grep/long-words-ascii | 5073 | 631.40 ± 3.4% | not timed | not timed | 515.32 ± 0.6% | 53.44 ± 6.7% | not timed | not timed | 631.56 ± 3.5% | | 1.00 | 1.23 | 11.82 |
| imported/leipzig/twain | 811 | 27868.22 ± 3.1% | not timed | not timed | 26414.40 ± 1.2% | 12454.00 ± 9.9% | not timed | not timed | 27989.34 ± 0.5% | | 1.00 | 1.06 | 2.24 |
| imported/leipzig/twain-insensitive | 965 | 13818.47 ± 2.5% | not timed | not timed | 7073.11 ± 0.5% | 53.41 ± 2.0% | not timed | not timed | 14016.38 ± 2.4% | | 0.99 | 1.95 | 258.73 |
| imported/leipzig/shing | 1540 | 20447.28 ± 2.7% | not timed | not timed | 17552.16 ± 0.5% | 41.10 ± 1.0% | not timed | not timed | 20623.13 ± 3.3% | | 0.99 | 1.16 | 497.54 |
| imported/leipzig/huck-saw | 262 | 18163.72 ± 3.7% | not timed | not timed | 15412.18 ± 0.7% | 42.41 ± 1.5% | not timed | not timed | 18726.40 ± 4.4% | | 0.97 | 1.18 | 428.29 |
| imported/leipzig/word-ending-nn | 262 | 637.92 ± 0.2% | not timed | not timed | 639.81 ± 0.8% | 30.23 ± 0.8% | not timed | not timed | 637.92 ± 0.2% | | 1.00 | 1.00 | 21.10 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10091.60 ± 1.0% | not timed | not timed | 4247.88 ± 0.7% | 12.42 ± 0.5% | not timed | not timed | 10089.26 ± 1.6% | | 1.00 | 2.38 | 812.65 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16168.90 ± 2.9% | not timed | not timed | 14328.72 ± 1.0% | 22.76 ± 0.4% | not timed | not timed | 16082.33 ± 6.5% | | 1.01 | 1.13 | 710.46 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5730.11 ± 1.1% | not timed | not timed | 954.21 ± 0.4% | 13.69 ± 0.4% | not timed | not timed | 5778.69 ± 1.4% | | 0.99 | 6.01 | 418.45 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14454.94 ± 4.3% | not timed | not timed | 637.21 ± 0.2% | 14.33 ± 0.5% | not timed | not timed | 14790.19 ± 2.7% | | 0.98 | 22.68 | 1009.03 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13941.71 ± 3.2% | not timed | not timed | 638.01 ± 0.7% | 11.95 ± 0.7% | not timed | not timed | 14109.88 ± 4.4% | | 0.99 | 21.85 | 1166.37 |
| imported/leipzig/tom-river | 2 | 10999.87 ± 1.9% | not timed | not timed | 11852.52 ± 0.3% | 40.91 ± 0.3% | not timed | not timed | 11185.89 ± 1.8% | | 0.98 | 0.93 | 268.86 |
| imported/leipzig/ing | 78424 | 624.49 ± 0.5% | not timed | not timed | 593.55 ± 0.5% | 33.02 ± 3.8% | not timed | not timed | 623.92 ± 1.4% | | 1.00 | 1.05 | 18.92 |
| imported/leipzig/ing-whitespace | 55248 | 1871.29 ± 1.6% | not timed | not timed | 2323.89 ± 0.9% | 24.01 ± 2.7% | not timed | not timed | 1877.67 ± 2.4% | | 1.00 | 0.81 | 77.93 |
| imported/leipzig/awyer-inn | 209 | 9128.00 ± 2.8% | not timed | not timed | 7069.06 ± 1.0% | 26.73 ± 0.8% | not timed | not timed | 9113.34 ± 4.1% | | 1.00 | 1.29 | 341.54 |
| imported/leipzig/quotes-bounded | 8886 | 2196.10 ± 2.9% | not timed | not timed | 3426.58 ± 0.3% | 44.01 ± 0.4% | not timed | not timed | 2241.87 ± 3.3% | | 0.98 | 0.64 | 49.90 |
| imported/leipzig/non-ascii-alternate | 2 | 23619.95 ± 1.9% | not timed | not timed | 15957.27 ± 0.6% | 62.98 ± 1.0% | not timed | not timed | 23942.35 ± 1.2% | | 0.99 | 1.48 | 375.07 |
| imported/leipzig/math-symbols | 69 | 2209.96 ± 8.2% | not timed | not timed | 638.32 ± 0.2% | 44.57 ± 0.3% | not timed | not timed | 2331.33 ± 10.2% | | 0.95 | 3.46 | 49.58 |
| imported/leipzig/bounded-strings-ending-z | 0 | 639.67 ± 0.3% | not timed | not timed | 632.75 ± 2.3% | 30.20 ± 0.3% | not timed | not timed | 639.70 ± 0.2% | | 1.00 | 1.01 | 21.18 |
| imported/lh3lh3-reb/uri | 17549 | 1064.22 ± 0.8% | not timed | not timed | 1053.13 ± 0.5% | 34.17 ± 2.0% | not timed | not timed | 1063.08 ± 1.7% | | 1.00 | 1.01 | 31.14 |
| imported/lh3lh3-reb/email | 15057 | 1339.89 ± 3.1% | not timed | not timed | 1075.87 ± 0.4% | 37.69 ± 2.8% | not timed | not timed | 1337.93 ± 1.2% | | 1.00 | 1.25 | 35.55 |
| imported/lh3lh3-reb/date | 668 | 1087.15 ± 3.0% | not timed | not timed | 971.18 ± 0.4% | 60.58 ± 4.3% | not timed | not timed | 1084.28 ± 3.2% | | 1.00 | 1.12 | 17.95 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 821.05 ± 8.5% | not timed | not timed | 477.14 ± 0.5% | 19.00 ± 1.6% | not timed | not timed | 823.46 ± 4.1% | | 1.00 | 1.72 | 43.20 |
| imported/mariomka/email | 92 | 22005.09 ± 1.6% | not timed | not timed | 25974.71 ± 6.3% | 39.01 ± 0.8% | not timed | not timed | 22035.95 ± 5.4% | | 1.00 | 0.85 | 564.04 |
| imported/mariomka/uri | 5301 | 6353.40 ± 0.9% | not timed | not timed | 7211.06 ± 0.7% | 39.25 ± 1.0% | not timed | not timed | 6364.92 ± 1.6% | | 1.00 | 0.88 | 161.85 |
| imported/mariomka/ip | 5 | 2482.08 ± 2.4% | not timed | not timed | 2448.61 ± 0.3% | 26.45 ± 0.6% | not timed | not timed | 2474.52 ± 2.7% | | 1.00 | 1.01 | 93.84 |
| imported/rsc/no-exponential | 0 | 965.73 ± 0.7% | not timed | not timed | 646.16 ± 0.4% | 30.87 ± 0.9% | not timed | not timed | 962.86 ± 1.1% | | 1.00 | 1.49 | 31.28 |
| imported/rsc/literal | 1 | 2916.92 ± 3.2% | not timed | not timed | 2757.51 ± 0.4% | 260.41 ± 16.5% | not timed | not timed | 2976.51 ± 6.2% | | 0.98 | 1.06 | 11.20 |
| imported/rsc/not-literal | 2 | 1203.36 ± 8.0% | not timed | not timed | 1425.08 ± 5.1% | 64.17 ± 8.4% | not timed | not timed | 1219.87 ± 9.9% | | 0.99 | 0.84 | 18.75 |
| imported/rsc/match-class | 1 | 2437.09 ± 6.8% | not timed | not timed | 2746.78 ± 3.6% | 74.61 ± 2.6% | not timed | not timed | 2445.98 ± 2.3% | | 1.00 | 0.89 | 32.66 |
| imported/rsc/match-class-in-range | 1 | 2434.30 ± 9.0% | not timed | not timed | 4368.05 ± 0.3% | 77.55 ± 2.1% | not timed | not timed | 2432.52 ± 9.2% | | 1.00 | 0.56 | 31.39 |
| imported/rsc/match-class-unicode | 1 | 638.57 ± 0.6% | not timed | not timed | 595.36 ± 0.5% | 83.76 ± 0.7% | not timed | not timed | 639.06 ± 0.1% | | 1.00 | 1.07 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1605.10 ± 2.1% | not timed | not timed | 1504.06 ± 1.0% | 417.99 ± 1.6% | not timed | not timed | 1603.30 ± 1.0% | | 1.00 | 1.07 | 3.84 |
| imported/rsc/anchored-literal-long-non-match | 0 | 24077.36 ± 3.1% | not timed | not timed | 22498.62 ± 1.1% | 6308.92 ± 5.1% | not timed | not timed | 23685.45 ± 9.7% | | 1.02 | 1.07 | 3.82 |
| imported/rsc/anchored-literal-short-match | 4 | 871.92 ± 10.1% | not timed | not timed | 1001.40 ± 3.1% | 107.73 ± 12.9% | not timed | not timed | 880.14 ± 7.1% | | 0.99 | 0.87 | 8.09 |
| imported/rsc/anchored-literal-long-match | 4 | 13278.79 ± 4.8% | not timed | not timed | 15152.23 ± 1.1% | 1633.48 ± 4.4% | not timed | not timed | 13302.27 ± 8.1% | | 1.00 | 0.88 | 8.13 |
| imported/rsc/one-pass-short | 17 | 681.57 ± 3.8% | not timed | not timed | 482.45 ± 0.6% | 43.50 ± 8.9% | not timed | not timed | 688.24 ± 3.2% | | 0.99 | 1.41 | 15.67 |
| imported/rsc/one-pass-short-not | 17 | 466.89 ± 2.1% | not timed | not timed | 446.42 ± 0.7% | 36.45 ± 14.5% | not timed | not timed | 467.31 ± 1.6% | | 1.00 | 1.05 | 12.81 |
| imported/rsc/one-pass-long-prefix | 26 | 663.65 ± 4.8% | not timed | not timed | 551.66 ± 0.3% | 130.30 ± 12.1% | not timed | not timed | 675.05 ± 1.3% | | 0.98 | 1.20 | 5.09 |
| imported/rsc/one-pass-long-prefix-not | 26 | 668.20 ± 2.9% | not timed | not timed | 543.20 ± 0.6% | 100.21 ± 14.3% | not timed | not timed | 675.01 ± 7.6% | | 0.99 | 1.23 | 6.67 |
| imported/rsc/long-needle1 | 31 | 42422.30 ± 0.5% | not timed | not timed | 37565.71 ± 5.9% | 4.57 ± 5.7% | not timed | not timed | 42415.02 ± 0.4% | | 1.00 | 1.13 | 9275.36 |
| imported/rsc/long-needle2 | 31 | 42128.23 ± 0.5% | not timed | not timed | 258.13 ± 0.4% | 4.59 ± 7.4% | not timed | not timed | 42196.36 ± 0.5% | | 1.00 | 163.21 | 9187.76 |
| imported/rsc/easy0-32 | 26 | 2338.30 ± 2.5% | not timed | not timed | 2641.25 ± 12.6% | 193.67 ± 18.3% | not timed | not timed | 2339.62 ± 13.9% | | 1.00 | 0.89 | 12.07 |
| imported/rsc/easy0-1k | 26 | 23642.89 ± 2.5% | not timed | not timed | 19042.12 ± 1.2% | 2717.08 ± 20.8% | not timed | not timed | 24018.10 ± 10.1% | | 0.98 | 1.24 | 8.70 |
| imported/rsc/easy0-32k | 26 | 54488.46 ± 2.1% | not timed | not timed | 39630.13 ± 0.2% | 27630.37 ± 20.9% | not timed | not timed | 54702.75 ± 0.2% | | 1.00 | 1.37 | 1.97 |
| imported/rsc/easy0-1mb | 26 | 49560.77 ± 0.9% | not timed | not timed | 36413.96 ± 0.7% | 58247.10 ± 0.2% | not timed | not timed | 49623.54 ± 0.1% | | 1.00 | 1.36 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1319.50 ± 7.0% | not timed | not timed | 1362.35 ± 0.4% | 186.19 ± 11.7% | not timed | not timed | 1321.69 ± 6.2% | | 1.00 | 0.97 | 7.09 |
| imported/rsc/easy1-1k | 19 | 27088.76 ± 6.5% | not timed | not timed | 28118.49 ± 0.3% | 3251.77 ± 8.6% | not timed | not timed | 27210.93 ± 1.8% | | 1.00 | 0.96 | 8.33 |
| imported/rsc/easy1-32k | 19 | 857082.21 ± 5.0% | not timed | not timed | 867915.45 ± 11.7% | 30410.45 ± 16.5% | not timed | not timed | 856976.89 ± 0.5% | | 1.00 | 0.99 | 28.18 |
| imported/rsc/easy1-1mb | 19 | 27442530.68 ± 0.9% | not timed | not timed | 28191358.99 ± 0.6% | 60415.77 ± 0.1% | not timed | not timed | 27459026.31 ± 0.3% | | 1.00 | 0.97 | 454.23 |
| imported/rsc/medium-32 | 27 | 1229.24 ± 10.2% | not timed | not timed | 1262.78 ± 0.4% | 94.86 ± 8.8% | not timed | not timed | 1229.65 ± 0.9% | | 1.00 | 0.97 | 12.96 |
| imported/rsc/medium-1k | 27 | 21978.28 ± 1.2% | not timed | not timed | 22429.32 ± 0.4% | 97.64 ± 0.8% | not timed | not timed | 21866.98 ± 1.2% | | 1.01 | 0.98 | 225.08 |
| imported/rsc/medium-32k | 27 | 682835.89 ± 1.3% | not timed | not timed | 700109.72 ± 0.6% | 64.72 ± 1.1% | not timed | not timed | 684743.62 ± 1.3% | | 1.00 | 0.98 | 10550.99 |
| imported/rsc/medium-1mb | 27 | 21891958.39 ± 1.7% | not timed | not timed | 22322221.96 ± 8.4% | 66.02 ± 0.9% | not timed | not timed | 21825998.08 ± 3.0% | | 1.00 | 0.98 | 331608.82 |
| imported/rsc/hard-32 | 58 | 572.95 ± 2.4% | not timed | not timed | 482.85 ± 0.3% | 64.71 ± 11.0% | not timed | not timed | 572.83 ± 1.3% | | 1.00 | 1.19 | 8.85 |
| imported/rsc/hard-1k | 27 | 19967.43 ± 4.1% | not timed | not timed | 19603.32 ± 0.3% | 53.00 ± 0.3% | not timed | not timed | 20385.64 ± 4.3% | | 0.98 | 1.02 | 376.76 |
| imported/rsc/hard-32k | 27 | 632693.41 ± 4.0% | not timed | not timed | 609476.42 ± 0.4% | 39.40 ± 0.4% | not timed | not timed | 628386.84 ± 3.3% | | 1.01 | 1.04 | 16059.27 |
| imported/rsc/hard-1mb | 51 | 10538129.26 ± 3.3% | not timed | not timed | 8712735.45 ± 0.7% | 39.59 ± 0.6% | not timed | not timed | 10500811.23 ± 1.4% | | 1.00 | 1.21 | 266195.59 |
| imported/rsc/reallyhard0-32 | 58 | 334.38 ± 2.9% | not timed | not timed | 290.68 ± 0.4% | 65.53 ± 10.0% | not timed | not timed | 334.37 ± 0.6% | | 1.00 | 1.15 | 5.10 |
| imported/rsc/reallyhard0-1k | 27 | 630.40 ± 0.5% | not timed | not timed | 625.13 ± 0.3% | 53.22 ± 0.4% | not timed | not timed | 629.92 ± 0.6% | | 1.00 | 1.01 | 11.85 |
| imported/rsc/reallyhard0-32k | 27 | 640.44 ± 0.7% | not timed | not timed | 641.77 ± 0.4% | 39.58 ± 0.5% | not timed | not timed | 640.25 ± 0.4% | | 1.00 | 1.00 | 16.18 |
| imported/rsc/reallyhard0-1mb | 51 | 640.99 ± 0.3% | not timed | not timed | 642.37 ± 0.4% | 39.73 ± 7.3% | not timed | not timed | 640.03 ± 0.3% | | 1.00 | 1.00 | 16.14 |
| imported/rsc/reallyreallyhard0-32 | 47 | 386.62 ± 8.4% | not timed | not timed | 264.47 ± 0.1% | 76.25 ± 8.4% | not timed | not timed | 392.49 ± 7.6% | | 0.99 | 1.46 | 5.07 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9405.93 ± 0.6% | not timed | not timed | 9470.17 ± 10.5% | 41.24 ± 0.5% | not timed | not timed | 9413.95 ± 9.8% | | 1.00 | 0.99 | 228.08 |
| imported/rsc/reallyreallyhard0-32k | 16 | 49353.17 ± 0.3% | not timed | not timed | 37207.32 ± 0.2% | 30.65 ± 7.0% | not timed | not timed | 49383.28 ± 0.3% | | 1.00 | 1.33 | 1610.31 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 42152.72 ± 0.5% | not timed | not timed | 36081.95 ± 1.0% | 30.62 ± 0.6% | not timed | not timed | 42246.86 ± 7.7% | | 1.00 | 1.17 | 1376.75 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 379.63 ± 3.1% | not timed | not timed | 247.45 ± 0.3% | 76.19 ± 14.3% | not timed | not timed | 380.26 ± 1.6% | | 1.00 | 1.53 | 4.98 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7411.46 ± 0.4% | not timed | not timed | 9018.61 ± 2.0% | 41.22 ± 1.2% | not timed | not timed | 7421.50 ± 0.5% | | 1.00 | 0.82 | 179.79 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 47272.49 ± 0.6% | not timed | not timed | 36820.29 ± 7.5% | 30.62 ± 0.5% | not timed | not timed | 47322.05 ± 2.1% | | 1.00 | 1.28 | 1544.00 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 41967.91 ± 0.5% | not timed | not timed | 35968.79 ± 0.8% | 30.69 ± 0.3% | not timed | not timed | 41905.97 ± 0.9% | | 1.00 | 1.17 | 1367.58 |
| imported/sherlock/name-sherlock | 776 | 35569.11 ± 2.9% | not timed | not timed | 33286.34 ± 0.1% | 11793.07 ± 19.6% | not timed | not timed | 35756.50 ± 1.8% | | 0.99 | 1.07 | 3.02 |
| imported/sherlock/name-holmes | 2766 | 23976.08 ± 8.0% | not timed | not timed | 24037.65 ± 0.3% | 4037.28 ± 6.5% | not timed | not timed | 23526.73 ± 7.6% | | 1.02 | 1.00 | 5.94 |
| imported/sherlock/name-sherlock-holmes | 1365 | 36433.47 ± 6.3% | not timed | not timed | 32700.37 ± 0.8% | 9728.71 ± 14.4% | not timed | not timed | 36485.20 ± 1.5% | | 1.00 | 1.11 | 3.74 |
| imported/sherlock/name-sherlock-casei | 816 | 31759.83 ± 0.8% | not timed | not timed | 10193.47 ± 4.6% | 40.44 ± 0.3% | not timed | not timed | 31797.36 ± 0.4% | | 1.00 | 3.12 | 785.33 |
| imported/sherlock/name-holmes-casei | 2802 | 19809.43 ± 1.9% | not timed | not timed | 7057.56 ± 0.7% | 54.23 ± 6.6% | not timed | not timed | 19832.40 ± 8.6% | | 1.00 | 2.81 | 365.30 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 28528.71 ± 0.9% | not timed | not timed | 9954.28 ± 0.5% | 40.26 ± 1.0% | not timed | not timed | 28580.35 ± 0.4% | | 1.00 | 2.87 | 708.65 |
| imported/sherlock/name-whitespace | 1461 | 24355.52 ± 2.4% | not timed | not timed | 26267.51 ± 0.5% | 7733.79 ± 22.3% | not timed | not timed | 24702.26 ± 2.5% | | 0.99 | 0.93 | 3.15 |
| imported/sherlock/name-alt1 | 1142 | 23145.80 ± 0.5% | not timed | not timed | 35102.81 ± 4.0% | 5211.46 ± 27.7% | not timed | not timed | 23139.86 ± 2.2% | | 1.00 | 0.66 | 4.44 |
| imported/sherlock/name-alt2 | 3542 | 15106.24 ± 0.4% | not timed | not timed | 8807.35 ± 0.6% | 41.60 ± 0.4% | not timed | not timed | 15101.53 ± 0.6% | | 1.00 | 1.72 | 363.09 |
| imported/sherlock/name-alt3 | 4507 | 10637.42 ± 1.6% | not timed | not timed | 7905.05 ± 0.5% | 13.15 ± 0.6% | not timed | not timed | 10644.60 ± 1.3% | | 1.00 | 1.35 | 808.94 |
| imported/sherlock/name-alt3-casei | 4593 | 1758.94 ± 1.4% | not timed | not timed | 1386.63 ± 0.4% | 8.29 ± 0.7% | not timed | not timed | 1763.21 ± 0.7% | | 1.00 | 1.27 | 212.27 |
| imported/sherlock/name-alt4 | 3686 | 10125.07 ± 0.5% | not timed | not timed | 8216.04 ± 0.2% | 41.52 ± 0.6% | not timed | not timed | 10119.15 ± 0.3% | | 1.00 | 1.23 | 243.87 |
| imported/sherlock/name-alt4-casei | 4254 | 3976.99 ± 4.0% | not timed | not timed | 4031.80 ± 0.2% | 23.86 ± 0.6% | not timed | not timed | 4023.63 ± 3.3% | | 0.99 | 0.99 | 166.67 |
| imported/sherlock/name-alt5 | 4028 | 12679.41 ± 0.3% | not timed | not timed | 8429.67 ± 1.2% | 28.79 ± 8.7% | not timed | not timed | 12652.55 ± 0.7% | | 1.00 | 1.50 | 440.34 |
| imported/sherlock/name-alt5-casei | 4104 | 5801.11 ± 14.5% | not timed | not timed | 2999.09 ± 0.4% | 17.53 ± 0.5% | not timed | not timed | 5884.56 ± 10.6% | | 0.99 | 1.93 | 330.97 |
| imported/sherlock/no-match-uncommon | 0 | 42557.23 ± 0.2% | not timed | not timed | 37133.06 ± 5.5% | 54230.49 ± 0.7% | not timed | not timed | 42510.76 ± 6.2% | | 1.00 | 1.15 | 0.78 |
| imported/sherlock/no-match-common | 0 | 42160.77 ± 0.1% | not timed | not timed | 37098.22 ± 0.3% | 1992.17 ± 0.4% | not timed | not timed | 42197.31 ± 5.7% | | 1.00 | 1.14 | 21.16 |
| imported/sherlock/no-match-really-common | 0 | 31417.74 ± 7.3% | not timed | not timed | 31863.57 ± 0.9% | 1993.71 ± 0.3% | not timed | not timed | 31428.23 ± 1.3% | | 1.00 | 0.99 | 15.76 |
| imported/sherlock/the-lower | 21654 | 2697.89 ± 1.6% | not timed | not timed | 2460.96 ± 0.5% | 275.52 ± 15.9% | not timed | not timed | 2692.57 ± 2.9% | | 1.00 | 1.10 | 9.79 |
| imported/sherlock/the-upper | 2223 | 18795.85 ± 2.5% | not timed | not timed | 21293.30 ± 0.7% | 3052.96 ± 13.9% | not timed | not timed | 18923.40 ± 2.3% | | 0.99 | 0.88 | 6.16 |
| imported/sherlock/the-casei | 23961 | 2498.48 ± 1.4% | not timed | not timed | 1469.54 ± 0.4% | 48.09 ± 12.2% | not timed | not timed | 2499.11 ± 0.3% | | 1.00 | 1.70 | 51.95 |
| imported/sherlock/everything-greedy | 581881 | 328.55 ± 0.8% | not timed | not timed | 200.24 ± 0.2% | 35.23 ± 38.8% | not timed | not timed | 329.47 ± 1.2% | | 1.00 | 1.64 | 9.33 |
| imported/sherlock/everything-greedy-nl | 594933 | 537.93 ± 0.7% | not timed | not timed | 255.37 ± 0.6% | 40.14 ± 0.6% | not timed | not timed | 538.08 ± 0.2% | | 1.00 | 2.11 | 13.40 |
| imported/sherlock/letters | 447175 | 70.78 ± 23.3% | not timed | not timed | 41.85 ± 0.4% | 5.64 ± 21.7% | not timed | not timed | 71.29 ± 1.2% | | 0.99 | 1.69 | 12.55 |
| imported/sherlock/letters-upper | 14180 | 473.64 ± 1.7% | not timed | not timed | 404.23 ± 0.9% | 33.80 ± 28.1% | not timed | not timed | 474.42 ± 0.6% | | 1.00 | 1.17 | 14.01 |
| imported/sherlock/letters-lower | 432995 | 72.18 ± 1.6% | not timed | not timed | 42.77 ± 0.3% | 6.62 ± 41.4% | not timed | not timed | 72.19 ± 1.7% | | 1.00 | 1.69 | 10.90 |
| imported/sherlock/words | 447639 | 131.66 ± 1.4% | not timed | not timed | 92.25 ± 3.1% | 14.90 ± 6.2% | not timed | not timed | 131.79 ± 0.6% | | 1.00 | 1.43 | 8.84 |
| imported/sherlock/before-holmes | 4073 | 13247.03 ± 0.6% | not timed | not timed | 14572.33 ± 2.1% | 28.10 ± 5.2% | not timed | not timed | 13274.15 ± 1.5% | | 1.00 | 0.91 | 471.35 |
| imported/sherlock/before-after-holmes | 2593 | 12893.40 ± 0.5% | not timed | not timed | 16085.69 ± 0.6% | 28.15 ± 0.4% | not timed | not timed | 12925.70 ± 1.3% | | 1.00 | 0.80 | 458.04 |
| imported/sherlock/holmes-cochar-watson | 150 | 8399.36 ± 0.5% | not timed | not timed | 7073.96 ± 0.5% | 41.67 ± 0.5% | not timed | not timed | 8415.09 ± 0.5% | | 1.00 | 1.19 | 201.57 |
| imported/sherlock/holmes-coword-watson | 14309 | 1322.09 ± 0.1% | not timed | not timed | 1293.59 ± 0.5% | 7.81 ± 0.8% | not timed | not timed | 1315.39 ± 0.3% | | 1.01 | 1.02 | 169.31 |
| imported/sherlock/quotes | 14437 | 1474.53 ± 1.3% | not timed | not timed | 2050.25 ± 1.3% | 40.67 ± 0.6% | not timed | not timed | 1477.81 ± 0.7% | | 1.00 | 0.72 | 36.25 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 29313.36 ± 0.2% | not timed | not timed | 28394.47 ± 0.2% | 48.09 ± 0.7% | not timed | not timed | 29345.29 ± 0.6% | | 1.00 | 1.03 | 609.58 |
| imported/sherlock/word-ending-n | 35297 | 494.09 ± 1.2% | not timed | not timed | 434.58 ± 0.6% | 28.29 ± 29.0% | not timed | not timed | 494.97 ± 0.2% | | 1.00 | 1.14 | 17.46 |
| imported/sherlock/repeated-class-negation | 2130 | 15660.76 ± 1.3% | not timed | not timed | 17713.44 ± 2.0% | 12.54 ± 0.2% | not timed | not timed | 15709.44 ± 1.7% | | 1.00 | 0.88 | 1248.75 |
| imported/sherlock/ing-suffix | 20547 | 591.56 ± 0.5% | not timed | not timed | 545.61 ± 0.2% | 33.75 ± 0.7% | not timed | not timed | 591.34 ± 0.6% | | 1.00 | 1.08 | 17.53 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1690.96 ± 0.8% | not timed | not timed | 2718.88 ± 1.3% | 24.33 ± 18.3% | not timed | not timed | 1688.69 ± 1.1% | | 1.00 | 0.62 | 69.50 |
| opt/accelerate/whole-line | 239963 | 559.06 ± 0.5% | not timed | not timed | 441.66 ± 0.2% | 111.18 ± 18.0% | not timed | not timed | 560.80 ± 1.3% | | 1.00 | 1.27 | 5.03 |
| opt/accelerate/non-dna | 16745 | 534.60 ± 1.3% | not timed | not timed | 505.09 ± 0.2% | 37.71 ± 25.5% | not timed | not timed | 534.47 ± 0.2% | | 1.00 | 1.06 | 14.18 |
| opt/backtrack/words-english | 40536 | 139.77 ± 2.1% | not timed | not timed | 122.44 ± 0.4% | 24.09 ± 10.7% | not timed | not timed | 139.68 ± 0.7% | | 1.00 | 1.14 | 5.80 |
| opt/fixed-length/too-small-ascii | 0 | 1419.42 ± 1.7% | not timed | not timed | 996.22 ± 3.7% | 140.92 ± 2.3% | not timed | not timed | 1420.47 ± 2.0% | | 1.00 | 1.42 | 10.07 |
| opt/fixed-length/too-big-ascii | 0 | 12952.58 ± 1.1% | not timed | not timed | 8176.55 ± 1.6% | 172.79 ± 1.3% | not timed | not timed | 12962.80 ± 1.4% | | 1.00 | 1.58 | 74.96 |
| opt/fixed-length/go33484-1 | 0 | 2493453.38 ± 1.6% | not timed | not timed | 1581279.75 ± 1.7% | 108200.07 ± 0.7% | not timed | not timed | 2477330.19 ± 1.1% | | 1.01 | 1.58 | 23.04 |
| opt/fixed-length/go33484-2 | 0 | 2467664.60 ± 1.2% | not timed | not timed | 1574024.74 ± 1.8% | 48398.54 ± 1.5% | not timed | not timed | 2488148.58 ± 0.9% | | 0.99 | 1.57 | 50.99 |
| opt/fixed-length/go33484-3 | 0 | 246573.54 ± 2.5% | not timed | not timed | 154996.86 ± 1.5% | 1105.29 ± 0.8% | not timed | not timed | 246674.39 ± 1.0% | | 1.00 | 1.59 | 223.08 |
| opt/literal-alt/one-pattern | 1 | 658.08 ± 2.4% | not timed | not timed | 653.84 ± 5.2% | 0.50 ± 0.7% | not timed | not timed | 658.73 ± 0.8% | | 1.00 | 1.01 | 1320.67 |
| opt/onepass/fn-predicate | 916 | 469.87 ± 4.2% | not timed | not timed | 442.16 ± 0.2% | 235.34 ± 15.5% | not timed | not timed | 469.53 ± 0.9% | | 1.00 | 1.06 | 2.00 |
| opt/onepass/first-three-words-english | 35128 | 192.35 ± 11.9% | not timed | not timed | 242.14 ± 0.7% | 97.12 ± 13.2% | not timed | not timed | 192.92 ± 1.3% | | 1.00 | 0.79 | 1.98 |
| opt/prefilter/literal-english | 1 | 41750.11 ± 1.5% | not timed | not timed | 36326.73 ± 0.9% | 24476.27 ± 0.5% | not timed | not timed | 41780.54 ± 0.5% | | 1.00 | 1.15 | 1.71 |
| opt/prefilter/literal-casei-english | 1 | 32198.59 ± 0.5% | not timed | not timed | 11868.75 ± 0.4% | 40.48 ± 0.5% | not timed | not timed | 32238.49 ± 0.5% | | 1.00 | 2.71 | 795.40 |
| opt/prefilter/literal-russian | 1 | 42927.78 ± 0.3% | not timed | not timed | 36548.38 ± 0.2% | 2172.74 ± 7.8% | not timed | not timed | 42886.02 ± 0.4% | | 1.00 | 1.17 | 19.76 |
| opt/prefilter/literal-casei-russian | 1 | 23753.06 ± 0.2% | not timed | not timed | 8967.29 ± 0.8% | 42.49 ± 4.5% | not timed | not timed | 23746.65 ± 0.2% | | 1.00 | 2.65 | 559.05 |
| opt/prefilter/rust-functions | 948 | 12744.33 ± 0.5% | not timed | not timed | 11332.51 ± 0.3% | 2073.32 ± 0.8% | not timed | not timed | 12752.20 ± 0.4% | | 1.00 | 1.12 | 6.15 |
| opt/reverse-anchored/word-end | 1 | 40281498.47 ± 0.6% | not timed | not timed | 37730761.27 ± 0.7% | 64.26 ± 0.5% | not timed | not timed | 40307505.89 ± 0.4% | | 1.00 | 1.07 | 626819.35 |
| opt/reverse-inner/holmes | 2593 | 12935.29 ± 1.0% | not timed | not timed | 16060.40 ± 0.4% | 27.73 ± 0.4% | not timed | not timed | 12957.08 ± 1.0% | | 1.00 | 0.81 | 466.42 |
| opt/reverse-inner/email | 47 | 29190.04 ± 3.8% | not timed | not timed | 29662.60 ± 1.7% | 38.11 ± 0.8% | not timed | not timed | 29178.09 ± 1.8% | | 1.00 | 0.98 | 766.02 |
| opt/reverse-inner/factored-prefix | 3542 | 630.69 ± 1.2% | not timed | not timed | 624.93 ± 1.0% | 14.33 ± 0.9% | not timed | not timed | 630.75 ± 3.7% | | 1.00 | 1.01 | 44.00 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23065.18 ± 7.8% | not timed | not timed | 642.71 ± 0.2% | 101.86 ± 0.4% | not timed | not timed | 23047.22 ± 0.9% | | 1.00 | 35.89 | 226.45 |
| opt/reverse-inner/no-quadratic-forward | 0 | 747.93 ± 2.0% | not timed | not timed | 296.27 ± 0.2% | 34.80 ± 0.7% | not timed | not timed | 748.13 ± 2.0% | | 1.00 | 2.52 | 21.49 |
| opt/reverse-suffix/holmes | 4073 | 13247.05 ± 1.2% | not timed | not timed | 14736.74 ± 8.2% | 27.69 ± 0.6% | not timed | not timed | 13253.81 ± 11.2% | | 1.00 | 0.90 | 478.37 |
| opt/reverse-suffix/no-quadratic | 0 | 23043.45 ± 2.1% | not timed | not timed | 643.17 ± 0.2% | 103.16 ± 3.6% | not timed | not timed | 23051.70 ± 0.2% | | 1.00 | 35.83 | 223.37 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 210.05 ± 11.6% | not timed | not timed | 229.58 ± 1.1% | 18.20 ± 27.7% | not timed | not timed | 205.53 ± 8.4% | | 1.02 | 0.91 | 11.54 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 210.04 ± 4.7% | not timed | not timed | 228.50 ± 2.8% | 17.51 ± 19.5% | not timed | not timed | 207.13 ± 4.0% | | 1.01 | 0.92 | 12.00 |
| reported/i1095-word-repetition/unicode-search | 512 | 152.97 ± 34.0% | not timed | not timed | 0.62 ± 0.6% | 131.67 ± 8.2% | not timed | not timed | 154.32 ± 37.3% | | 0.99 | 247.60 | 1.16 |
| reported/i1095-word-repetition/ascii-search | 256 | 345.37 ± 0.4% | not timed | not timed | 321.01 ± 1.0% | 119.41 ± 4.3% | not timed | not timed | 342.73 ± 1.4% | | 1.01 | 1.08 | 2.89 |
| reported/i13-subset-regex/original-ascii | 4094 | 10087.15 ± 0.6% | not timed | not timed | 4271.00 ± 4.5% | 12.40 ± 0.6% | not timed | not timed | 10072.60 ± 3.5% | | 1.00 | 2.36 | 813.78 |
| reported/i13-subset-regex/original-unicode | 4094 | 10047.92 ± 2.0% | not timed | not timed | 246.49 ± 1.7% | 12.36 ± 1.4% | not timed | not timed | 10110.98 ± 3.4% | | 0.99 | 40.76 | 812.90 |
| reported/i13-subset-regex/big-ascii | 1955 | 9426.92 ± 1.7% | not timed | not timed | 63.79 ± 2.6% | 10.82 ± 0.5% | not timed | not timed | 9407.42 ± 1.3% | | 1.00 | 147.79 | 871.61 |
| reported/i13-subset-regex/big-unicode | 1955 | 9360.13 ± 1.8% | not timed | not timed | 11.93 ± 55.2% | 10.83 ± 0.5% | not timed | not timed | 9381.23 ± 1.6% | | 1.00 | 784.88 | 864.30 |
| reported/i13-subset-regex/huge-ascii | 55 | 8788.58 ± 1.5% | not timed | not timed | 11.35 ± 0.6% | 10.12 ± 0.7% | not timed | not timed | 8792.18 ± 1.6% | | 1.00 | 774.29 | 868.85 |
| reported/i13-subset-regex/huge-unicode | 55 | 8697.19 ± 0.9% | not timed | not timed | 11.21 ± 0.7% | 10.06 ± 1.1% | not timed | not timed | 8738.74 ± 1.8% | | 1.00 | 775.53 | 864.27 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.64 ± 0.6% | not timed | not timed | 11.32 ± 0.6% | 10.05 ± 0.9% | not timed | not timed | 7.83 ± 1.0% | | 0.97 | 0.67 | 0.76 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.56 ± 0.8% | not timed | not timed | 10.82 ± 0.7% | 9.99 ± 0.6% | not timed | not timed | 7.83 ± 0.9% | | 0.97 | 0.70 | 0.76 |
| reported/i787-keywords/ascii | 5674 | 552.29 ± 0.9% | not timed | not timed | 153.41 ± 0.3% | 8.08 ± 0.6% | not timed | not timed | 553.26 ± 0.8% | | 1.00 | 3.60 | 68.34 |
| reported/i787-keywords/opt-ascii | 5674 | 551.80 ± 1.1% | not timed | not timed | 293.76 ± 0.9% | 12.57 ± 24.1% | not timed | not timed | 553.17 ± 1.9% | | 1.00 | 1.88 | 43.91 |
| slow/quadratic-regex-1x | 100 | 8.61 ± 3.2% | not timed | not timed | 6.73 ± 0.8% | 0.06 ± 0.6% | not timed | not timed | 8.62 ± 1.4% | | 1.00 | 1.28 | 134.12 |
| slow/quadratic-regex-2x | 199 | 3.84 ± 0.3% | not timed | not timed | 3.31 ± 0.4% | 0.02 ± 1.5% | not timed | not timed | 3.84 ± 6.2% | | 1.00 | 1.16 | 231.86 |
| slow/quadratic-haystack-1x | 100 | 30.97 ± 2.0% | not timed | not timed | 13.48 ± 0.5% | 1.29 ± 8.4% | not timed | not timed | 30.99 ± 8.9% | | 1.00 | 2.30 | 24.01 |
| slow/quadratic-haystack-2x | 200 | 28.03 ± 2.7% | not timed | not timed | 6.58 ± 0.4% | 0.70 ± 8.3% | not timed | not timed | 28.17 ± 2.7% | | 1.00 | 4.26 | 40.34 |
| unicode/codepoints/any-one | 1112064 | 383.93 ± 0.6% | not timed | not timed | 312.79 ± 0.6% | 18.31 ± 13.8% | not timed | not timed | 378.90 ± 8.5% | | 1.01 | 1.23 | 20.96 |
| unicode/codepoints/any-all | 4382592 | 290.00 ± 0.2% | not timed | not timed | 288.42 ± 1.0% | 146.07 ± 0.6% | not timed | not timed | 289.94 ± 0.4% | | 1.00 | 1.01 | 1.99 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.78 ± 0.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 636.80 ± 0.7% | not timed | not timed | 639.51 ± 0.2% | 186.20 ± 1.9% | not timed | not timed | 635.94 ± 1.3% | | 1.00 | 1.00 | 3.42 |
| unicode/overlapping-words/ascii | 6156 | 40.70 ± 1.1% | not timed | not timed | 51.85 ± 0.4% | 4.91 ± 6.4% | not timed | not timed | 40.73 ± 0.7% | | 1.00 | 0.78 | 8.29 |
| unicode/overlapping-words/english | 6156 | 20.39 ± 2.8% | not timed | not timed | 3.81 ± 0.7% | 2.91 ± 1.5% | not timed | not timed | 18.31 ± 1.3% | | 1.11 | 5.35 | 7.00 |
| unicode/overlapping-words/russian | 5710 | 8.37 ± 10.1% | not timed | not timed | 3.36 ± 1.1% | 7.37 ± 10.5% | not timed | not timed | 7.67 ± 8.7% | | 1.09 | 2.49 | 1.14 |
| unicode/word/boundary-any-english | 450561 | 135.50 ± 1.1% | not timed | not timed | 92.74 ± 0.4% | 13.24 ± 24.4% | not timed | not timed | 135.84 ± 0.8% | | 1.00 | 1.46 | 10.24 |
| unicode/word/boundary-long-english | 3466 | 643.53 ± 0.1% | not timed | not timed | 629.40 ± 0.2% | 38.10 ± 0.6% | not timed | not timed | 644.21 ± 0.6% | | 1.00 | 1.02 | 16.89 |
| unicode/word/around-holmes-english | 27 | 37317.29 ± 0.4% | not timed | not timed | 36045.44 ± 1.2% | 26.17 ± 0.4% | not timed | not timed | 37315.46 ± 0.7% | | 1.00 | 1.04 | 1426.00 |
| wild/bibleref/long | 874 | 603.99 ± 0.5% | not timed | not timed | 609.58 ± 1.8% | 9.50 ± 0.4% | not timed | not timed | 603.20 ± 0.4% | | 1.00 | 0.99 | 63.56 |
| wild/bibleref/short | 30 | 28.96 ± 12.4% | not timed | not timed | 38.04 ± 0.4% | 18.06 ± 16.4% | not timed | not timed | 28.12 ± 11.7% | | 1.03 | 0.76 | 1.60 |
| wild/bibleref/line | 874 | 529.73 ± 7.1% | not timed | not timed | 288.27 ± 0.3% | 10.87 ± 0.7% | not timed | not timed | 530.02 ± 1.9% | | 1.00 | 1.84 | 48.72 |
| wild/caddy/caddy | 6 | 469.60 ± 3.5% | not timed | not timed | 281.71 ± 3.2% | 88.00 ± 8.2% | not timed | not timed | 468.33 ± 10.5% | | 1.00 | 1.67 | 5.34 |
| wild/dot-star-capture/rust-src-tools | 6 | 1523.60 ± 0.6% | not timed | not timed | 351.21 ± 1.0% | 18.05 ± 0.4% | not timed | not timed | 1523.00 ± 0.9% | | 1.00 | 4.34 | 84.43 |
| wild/ruff/noqa | 84 | 569.36 ± 0.6% | not timed | not timed | 565.30 ± 0.7% | 25.59 ± 1.5% | not timed | not timed | 569.40 ± 0.6% | | 1.00 | 1.01 | 22.25 |
| wild/ruff/unnecessary-coding-comment | 16 | 1114.67 ± 1.5% | not timed | not timed | 744.79 ± 0.3% | 156.73 ± 3.8% | not timed | not timed | 1117.62 ± 1.0% | | 1.00 | 1.50 | 7.11 |
| wild/ruff/string-quote-prefix | 2972 | 1322.34 ± 1.4% | not timed | not timed | 533.05 ± 7.1% | 402.22 ± 9.9% | not timed | not timed | 1317.85 ± 2.3% | | 1.00 | 2.48 | 3.29 |
| wild/ruff/space-around-operator | 1224378 | 258.37 ± 2.1% | not timed | not timed | 246.00 ± 1.0% | 22.09 ± 2.5% | not timed | not timed | 259.64 ± 6.3% | | 1.00 | 1.05 | 11.70 |
| wild/ruff/shebang | 282 | 982.63 ± 0.4% | not timed | not timed | 432.23 ± 1.1% | 141.66 ± 13.4% | not timed | not timed | 985.72 ± 0.4% | | 1.00 | 2.27 | 6.94 |
| wild/rustsec-cargo-audit/original-unix | 471 | 16090.24 ± 1.4% | not timed | not timed | 17447.30 ± 1.1% | 7575.93 ± 2.5% | not timed | not timed | 16086.18 ± 1.2% | | 1.00 | 0.92 | 2.12 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15411.74 ± 0.8% | not timed | not timed | 16855.39 ± 1.2% | 7167.49 ± 5.9% | not timed | not timed | 15439.01 ± 0.9% | | 1.00 | 0.91 | 2.15 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15871.48 ± 1.1% | not timed | not timed | 17320.29 ± 0.9% | 7380.96 ± 0.9% | not timed | not timed | 15896.54 ± 1.0% | | 1.00 | 0.92 | 2.15 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14161.71 ± 2.9% | not timed | not timed | 17140.68 ± 2.8% | 7527.43 ± 17.2% | not timed | not timed | 14222.09 ± 1.3% | | 1.00 | 0.83 | 1.88 |
| wild/url/search | 234965 | 483.25 ± 1.1% | not timed | not timed | 75.28 ± 1.2% | 2.68 ± 1.2% | not timed | not timed | 484.11 ± 0.9% | | 1.00 | 6.42 | 180.19 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.5% | not timed | not timed | 0.01 ± 1.3% | 0.01 ± 23.8% | not timed | not timed | 0.03 ± 57.8% | | 0.99 | 3.51 | 4.15 |
| dictionary/compile/english-15 | 1 | 0.37 ± 5.0% | not timed | not timed | 0.08 ± 1.0% | 0.11 ± 19.5% | not timed | not timed | 0.37 ± 2.0% | | 0.99 | 4.35 | 3.28 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 10.4% | not timed | not timed | 0.02 ± 3.7% | 39.46 ± 8.4% | not timed | not timed | 0.24 ± 8.3% | | 0.97 | 9.32 | 0.0059 |
| reported/i1095-word-repetition/ascii-compile | 1 | 43.98 ± 10.9% | not timed | not timed | 16.26 ± 0.3% | 67.68 ± 11.0% | not timed | not timed | 44.10 ± 10.3% | | 1.00 | 2.71 | 0.65 |
| reported/i787-keywords/compile | 1 | 42.89 ± 2.5% | not timed | not timed | 2.30 ± 0.9% | 19.60 ± 27.7% | not timed | not timed | 42.75 ± 0.4% | | 1.00 | 18.67 | 2.19 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 420.81 ± 4.4% | not timed | not timed | 158.95 ± 0.8% | 715.61 ± 12.9% | not timed | not timed | 427.75 ± 3.4% | | 0.98 | 2.65 | 0.59 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 58.17 ± 4.5% | not timed | not timed | 4.99 ± 1.0% | 51.33 ± 7.7% | not timed | not timed | 59.90 ± 4.9% | | 0.97 | 11.65 | 1.13 |
| unicode/compile/one-letter | 53 | 7.72 ± 16.6% | not timed | not timed | 6.06 ± 0.5% | 70.36 ± 8.8% | not timed | not timed | 7.69 ± 4.1% | | 1.00 | 1.27 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.06 ± 14.9% | not timed | not timed | 0.13 ± 0.9% | 73.54 ± 18.3% | not timed | not timed | 1.10 ± 1.9% | | 0.97 | 8.09 | 0.0145 |
| unicode/compile/fifty-letters-ascii | 1 | 221.64 ± 3.5% | not timed | not timed | 71.26 ± 1.1% | 244.79 ± 25.9% | not timed | not timed | 224.86 ± 2.8% | | 0.99 | 3.11 | 0.91 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 486.97 ± 5.0% | not timed | not timed | 50.96 ± 0.6% | 831.17 ± 16.4% | not timed | not timed | 490.71 ± 8.5% | | 0.99 | 9.56 | 0.59 |
| unicode/compile/match-every-line-ascii | 4 | 780.09 ± 10.4% | not timed | not timed | 200.02 ± 0.4% | 830.85 ± 5.8% | not timed | not timed | 793.23 ± 4.3% | | 0.98 | 3.90 | 0.94 |
| unicode/compile/negated-class-matches-codepoint | 1 | 388.36 ± 3.9% | not timed | not timed | 55.13 ± 5.8% | 1559.99 ± 3.8% | not timed | not timed | 395.00 ± 3.4% | | 0.98 | 7.04 | 0.25 |
| wild/bibleref/compile | 3 | 6.56 ± 7.0% | not timed | not timed | 2.38 ± 9.6% | 36.33 ± 13.5% | not timed | not timed | 6.75 ± 15.9% | | 0.97 | 2.75 | 0.18 |
| wild/url/compile | 1 | 0.72 ± 18.8% | not timed | not timed | 0.19 ± 0.7% | 0.47 ± 23.7% | not timed | not timed | 0.73 ± 0.6% | | 1.00 | 3.90 | 1.54 |

