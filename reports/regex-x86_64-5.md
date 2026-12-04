# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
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
| literal: a word | 217 | 63812.84 ± 5.6% | 14874.20 ± 4.2% | 46.38 ± 3.2% | 50300.30 ± 3.5% | 15265.82 ± 3.5% | 15.14 ± 2.1% | 154.67 ± 3.5% | 63914.91 ± 3.0% | 4.29 | 1.00 | 1.27 | 4.18 |
| literal: a word that is not there | 0 | 80144.21 ± 2.1% | 14206.49 ± 1.0% | 44.60 ± 3.2% | 62018.83 ± 2.7% | 53789.33 ± 2.2% | 14.53 ± 2.5% | 143.94 ± 3.6% | 79823.08 ± 3.6% | 5.64 | 1.00 | 1.29 | 1.49 |
| literal: one of four words | 661 | 19352.30 ± 5.4% | 2158.87 ± 2.4% | 26.74 ± 2.4% | 14199.35 ± 1.8% | 37.33 ± 3.9% | 4.94 ± 1.5% | 12.58 ± 4.0% | 19566.92 ± 1.4% | 8.96 | 0.99 | 1.36 | 518.40 |
| literal: a word in any case | 217 | 57027.60 ± 74.0% | 2343.13 ± 33.7% | 34.13 ± 7.9% | 13908.11 ± 4.3% | 69.30 ± 11.8% | refused | differs | 58148.29 ± 4.0% | 24.34 | 0.98 | 4.10 | 822.86 |
| literal: an href attribute | 33 | 49734.49 ± 7.2% | 692.51 ± 2.1% | 39.25 ± 1.4% | 42978.87 ± 4.7% | 3384.27 ± 0.6% | 10.54 ± 1.4% | 124.57 ± 6.6% | 49395.38 ± 27.1% | 71.82 | 1.01 | 1.16 | 14.70 |
| literal: a word, second text | 123 | 65597.42 ± 1.8% | 7635.70 ± 3.6% | 44.31 ± 5.4% | 48351.97 ± 2.4% | 14141.67 ± 2.2% | 20.39 ± 1.4% | 119.25 ± 1.9% | 64947.02 ± 6.8% | 8.59 | 1.01 | 1.36 | 4.64 |
| class: two capitalized words | 1331 | 1264.13 ± 1.0% | 711.43 ± 2.6% | 41.49 ± 2.4% | 668.37 ± 2.7% | 59.61 ± 21.7% | 13.49 ± 1.4% | 100.33 ± 5.5% | 1264.63 ± 3.4% | 1.78 | 1.00 | 1.89 | 21.21 |
| class: a word that ends in ing | 3399 | 676.15 ± 2.4% | 675.41 ± 1.2% | 29.98 ± 1.4% | 617.36 ± 2.7% | 43.71 ± 7.8% | 7.60 ± 1.7% | 28.82 ± 4.0% | 680.88 ± 2.2% | 1.00 | 0.99 | 1.10 | 15.47 |
| class: a word in capitals | 2332 | 1850.53 ± 13.6% | 700.49 ± 3.0% | 42.08 ± 2.1% | 647.51 ± 1.3% | 62.37 ± 10.6% | 15.74 ± 2.8% | 125.75 ± 8.7% | 1854.92 ± 2.5% | 2.64 | 1.00 | 2.86 | 29.67 |
| class: a number | 8288 | 3992.87 ± 2.6% | 975.83 ± 4.2% | 43.20 ± 7.4% | 2192.10 ± 37.7% | 59.50 ± 47.8% | 0.43 ± 3.4% | 90.48 ± 24.2% | 3900.01 ± 17.4% | 4.09 | 1.02 | 1.82 | 67.11 |
| class: two capitalized words, second text | 5359 | 610.04 ± 2.0% | 605.74 ± 10.9% | 38.59 ± 3.1% | 554.97 ± 6.6% | 49.34 ± 40.5% | 17.33 ± 1.2% | 92.37 ± 4.6% | 608.42 ± 5.0% | 1.01 | 1.00 | 1.10 | 12.36 |
| other: a word between two words | 6104 | 1106.67 ± 7.9% | 697.34 ± 26.1% | 38.48 ± 2.6% | 934.37 ± 2.8% | 162.41 ± 17.4% | 9.93 ± 1.6% | 107.76 ± 5.4% | 1093.60 ± 34.0% | 1.59 | 1.01 | 1.18 | 6.81 |
| other: a number before a unit, second text | 1481 | 12323.16 ± 32.3% | 1492.50 ± 1.0% | 42.89 ± 9.0% | 10584.87 ± 1.6% | 58.73 ± 1.8% | 18.76 ± 1.9% | 99.99 ± 7.3% | 12523.14 ± 2.2% | 8.26 | 0.98 | 1.16 | 209.82 |
| other: a heading's start tag | 110 | 28913.35 ± 4.3% | 862.84 ± 5.2% | 43.86 ± 5.1% | 3220.93 ± 6.2% | 2403.77 ± 10.3% | 13.38 ± 1.9% | 157.66 ± 3.0% | 28957.05 ± 6.4% | 33.51 | 1.00 | 8.98 | 12.03 |
| other: a whole word | 217 | 38248.09 ± 3.4% | 692.16 ± 3.7% | 41.15 ± 9.1% | 34528.71 ± 5.3% | 72.00 ± 4.5% | 12.77 ± 3.0% | 78.64 ± 1.3% | 37580.90 ± 4.2% | 55.26 | 1.02 | 1.11 | 531.22 |
| other: a line's first word, second text | 3716 | 3958.39 ± 2.8% | 700.58 ± 28.5% | 48.53 ± 28.5% | 3402.03 ± 5.1% | 97.48 ± 7.1% | refused | refused | 4049.39 ± 5.1% | 5.65 | 0.98 | 1.16 | 40.61 |
| other: fourteen octets before an x | 87 | 45564.07 ± 21.8% | 378.94 ± 6.5% | 12.52 ± 20.1% | 4958.71 ± 57.8% | 14.33 ± 3.0% | differs | 25.92 ± 7.4% | 46406.42 ± 6.1% | 120.24 | 0.98 | 9.19 | 3180.24 |
| other: a Greek word | 21815 | 693.12 ± 2.3% | 523.60 ± 7.7% | 60.29 ± 3.2% | 349.80 ± 4.8% | 59.72 ± 3.9% | differs | refused | 684.27 ± 4.1% | 1.32 | 1.01 | 1.98 | 11.61 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 38.35 ± 4.0% | 37.84 ± 1.6% | 1.54 ± 12.0% | 23.71 ± 2.9% | 3.59 ± 6.8% | differs | 5.62 ± 4.3% | 38.46 ± 40.2% | 1.01 | 1.00 | 1.62 | 10.69 |
| a UUID | 32895 | 34.87 ± 29.3% | 35.12 ± 4.0% | 1.22 ± 35.4% | 18.44 ± 4.2% | 3.53 ± 7.4% | 0.73 ± 1.3% | 4.45 ± 7.1% | 34.89 ± 22.7% | 0.99 | 1.00 | 1.89 | 9.88 |
| an IPv4 address | 33176 | 47.06 ± 3.3% | 47.28 ± 3.7% | 3.35 ± 5.3% | 34.36 ± 6.1% | 8.99 ± 2.2% | differs | 5.78 ± 6.2% | 46.36 ± 5.8% | 1.00 | 1.02 | 1.37 | 5.24 |
| a date and time | 32954 | 46.43 ± 6.9% | 46.53 ± 0.8% | 2.52 ± 7.4% | 25.70 ± 3.4% | 10.24 ± 4.7% | 1.28 ± 5.1% | 10.59 ± 21.2% | 45.36 ± 2.5% | 1.00 | 1.02 | 1.81 | 4.53 |
| a field path | 32606 | 41.17 ± 6.7% | 40.70 ± 3.6% | 1.85 ± 10.7% | 27.58 ± 2.4% | 4.76 ± 6.2% | differs | 4.12 ± 20.6% | 41.23 ± 3.9% | 1.01 | 1.00 | 1.49 | 8.65 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 15.27 ± 9.2% | 15.28 ± 26.4% | 15.67 ± 7.2% | 17.01 ± 5.3% | 7.30 ± 27.6% | 1.03 ± 25.0% | none | 15.03 ± 83.8% | 1.00 | 1.02 | 0.90 | 2.09 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 358.53 ± 27.1% | 356.52 ± 2.7% | 423.54 ± 4.3% | 132.69 ± 37.6% | 316.37 ± 9.9% | 862.40 ± 8.7% | 5727.35 ± 3.4% | 357.14 ± 3.4% | 1.01 | 1.00 | 2.70 | 1.13 |
| a UUID | 62 | 238.03 ± 14.3% | 240.45 ± 4.7% | 264.02 ± 2.3% | 74.81 ± 13.2% | 156.15 ± 3.2% | 310.66 ± 6.9% | 7234.30 ± 3.8% | 240.03 ± 1.5% | 0.99 | 0.99 | 3.18 | 1.52 |
| an IPv4 address | 29 | 646.63 ± 18.2% | 649.74 ± 3.1% | 902.78 ± 2.5% | 117.69 ± 6.3% | 200.00 ± 1.9% | 542.36 ± 3.0% | 12841.06 ± 26.8% | 645.97 ± 4.8% | 1.00 | 1.00 | 5.49 | 3.23 |
| a date and time | 56 | 481.89 ± 2.5% | 478.44 ± 4.5% | 602.47 ± 4.8% | 112.09 ± 6.1% | 217.60 ± 4.4% | 550.41 ± 8.4% | 7836.97 ± 2.9% | 475.23 ± 9.0% | 1.01 | 1.01 | 4.30 | 2.21 |
| a field path | 39 | 354.87 ± 5.3% | 358.64 ± 3.8% | 417.38 ± 3.7% | 124.27 ± 4.2% | 299.09 ± 10.9% | 894.63 ± 3.5% | 7130.18 ± 4.2% | 358.18 ± 2.6% | 0.99 | 0.99 | 2.86 | 1.19 |
| literal: a word | 7 | 1017.57 ± 2.2% | 1097.47 ± 1.9% | 1929.62 ± 2.8% | 790.82 ± 1.9% | 992.78 ± 18.2% | 1766.29 ± 3.1% | 47095.75 ± 4.3% | 1017.88 ± 1.6% | 0.93 | 1.00 | 1.29 | 1.02 |
| literal: a word that is not there | 8 | 971.11 ± 2.5% | 1050.68 ± 3.1% | 1805.09 ± 1.5% | 731.22 ± 1.9% | 966.39 ± 22.9% | 1681.55 ± 2.9% | 46508.60 ± 2.3% | 968.85 ± 1.4% | 0.92 | 1.00 | 1.33 | 1.00 |
| literal: one of four words | 26 | 388.46 ± 4.9% | 608.47 ± 5.9% | 789.74 ± 2.1% | 65.68 ± 4.8% | 387.65 ± 1.9% | 655.91 ± 1.5% | 27778.61 ± 4.8% | 391.21 ± 1.5% | 0.64 | 0.99 | 5.91 | 1.00 |
| literal: a word in any case | 11 | 699.27 ± 1.8% | 745.76 ± 1.1% | 1070.24 ± 4.2% | 22.48 ± 2.2% | 1074.15 ± 2.7% | refused | 39018.85 ± 2.9% | 697.94 ± 3.2% | 0.94 | 1.00 | 31.11 | 0.65 |
| literal: an href attribute | 12 | 534.37 ± 3.6% | 556.55 ± 3.2% | 723.53 ± 5.5% | 59.78 ± 16.2% | 736.13 ± 2.5% | 1439.75 ± 1.7% | 33206.99 ± 0.9% | 534.29 ± 31.9% | 0.96 | 1.00 | 8.94 | 0.73 |
| literal: a word, second text | 10 | 886.08 ± 6.6% | 970.25 ± 3.1% | 1604.08 ± 2.7% | 675.32 ± 3.4% | 831.57 ± 6.5% | 1443.12 ± 15.4% | 43600.25 ± 3.3% | 894.12 ± 4.1% | 0.91 | 0.99 | 1.31 | 1.07 |
| class: two capitalized words | 23 | 726.54 ± 3.5% | 789.31 ± 6.2% | 1132.72 ± 8.0% | 156.92 ± 4.5% | 787.93 ± 45.2% | 1392.84 ± 4.3% | 9413.90 ± 2.5% | 737.90 ± 2.9% | 0.92 | 0.98 | 4.63 | 0.92 |
| class: a word that ends in ing | 9 | 906.31 ± 2.4% | 1034.38 ± 4.2% | 1754.64 ± 2.4% | 203.55 ± 5.2% | 1143.36 ± 7.6% | 2195.97 ± 5.6% | 24863.68 ± 3.8% | 877.58 ± 4.4% | 0.88 | 1.03 | 4.45 | 0.79 |
| class: a word in capitals | 16 | 864.40 ± 3.8% | 919.63 ± 1.4% | 1446.51 ± 1.0% | 206.50 ± 39.5% | 1208.37 ± 4.7% | 2025.75 ± 3.8% | 12937.38 ± 3.3% | 845.57 ± 4.7% | 0.94 | 1.02 | 4.19 | 0.72 |
| class: a number | 6 | 1058.01 ± 11.6% | 1199.15 ± 12.1% | 2160.65 ± 1.8% | 59.97 ± 5.6% | 2220.30 ± 7.9% | 3700.92 ± 9.1% | 37789.36 ± 2.1% | 1081.96 ± 6.9% | 0.88 | 0.98 | 17.64 | 0.48 |
| class: two capitalized words, second text | 23 | 767.24 ± 8.0% | 822.28 ± 4.0% | 1162.59 ± 5.8% | 158.16 ± 4.8% | 811.38 ± 3.8% | 1422.44 ± 3.5% | 9930.95 ± 4.6% | 754.02 ± 6.8% | 0.93 | 1.02 | 4.85 | 0.95 |
| other: a word between two words | 13 | 888.34 ± 10.2% | 941.47 ± 3.0% | 1447.48 ± 4.6% | 213.78 ± 2.3% | 768.14 ± 42.8% | 1530.21 ± 4.6% | 23903.21 ± 1.5% | 882.80 ± 9.0% | 0.94 | 1.01 | 4.16 | 1.16 |
| other: a number before a unit, second text | 15 | 619.25 ± 23.6% | 714.86 ± 4.5% | 1040.99 ± 13.8% | 55.30 ± 47.9% | 931.12 ± 1.2% | 1670.59 ± 4.5% | 23808.32 ± 29.2% | 621.09 ± 17.5% | 0.87 | 1.00 | 11.20 | 0.67 |
| other: a heading's start tag | 13 | 560.66 ± 10.7% | 574.52 ± 1.7% | 736.92 ± 15.7% | 57.54 ± 2.3% | 914.34 ± 3.8% | 1583.82 ± 10.2% | 27865.34 ± 9.2% | 548.79 ± 11.1% | 0.98 | 1.02 | 9.74 | 0.61 |
| other: a whole word | 11 | 911.57 ± 4.8% | 972.93 ± 0.8% | 1548.90 ± 3.0% | 186.88 ± 1.6% | 837.72 ± 8.8% | 1536.79 ± 30.1% | 43531.30 ± 4.0% | 908.79 ± 3.7% | 0.94 | 1.00 | 4.88 | 1.09 |
| other: a line's first word, second text | 17 | 834.76 ± 4.0% | 919.40 ± 3.9% | 1510.44 ± 2.2% | 194.04 ± 1.7% | 1040.54 ± 21.0% | refused | refused | 833.97 ± 13.0% | 0.91 | 1.00 | 4.30 | 0.80 |
| other: fourteen octets before an x | 16 | 162.61 ± 13.7% | 229.06 ± 15.5% | 257.86 ± 8.2% | 22.12 ± 9.5% | 673.52 ± 117.0% | 722.48 ± 3.9% | 20790.47 ± 2.2% | 162.48 ± 6.6% | 0.71 | 1.00 | 7.35 | 0.24 |
| other: a Greek word | 8 | 704.32 ± 15.0% | 947.28 ± 5.4% | 1587.21 ± 31.4% | 73.54 ± 3.3% | 2023.30 ± 7.9% | 3401.74 ± 3.6% | refused | 709.47 ± 2.7% | 0.74 | 0.99 | 9.58 | 0.35 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 68703.83 ± 5.2% | not timed | not timed | 44276.93 ± 6.6% | 3617.10 ± 22.7% | not timed | not timed | 69493.55 ± 4.3% | | 0.99 | 1.55 | 18.99 |
| 01-literal/sherlock-casei-en | 522 | 66467.67 ± 7.1% | not timed | not timed | 11409.38 ± 3.2% | 52.89 ± 2.0% | not timed | not timed | 67936.71 ± 3.2% | | 0.98 | 5.83 | 1256.68 |
| 01-literal/sherlock-ru | 724 | 64858.49 ± 1.7% | not timed | not timed | 42723.47 ± 14.8% | 2378.77 ± 10.6% | not timed | not timed | 64729.28 ± 4.0% | | 1.00 | 1.52 | 27.27 |
| 01-literal/sherlock-casei-ru | 746 | 14559.28 ± 1.6% | not timed | not timed | 9170.13 ± 0.7% | 55.29 ± 1.9% | not timed | not timed | 14475.98 ± 0.8% | | 1.01 | 1.59 | 263.32 |
| 01-literal/sherlock-zh | 30 | 79912.09 ± 5.1% | not timed | not timed | 57187.76 ± 4.2% | 2117.90 ± 6.6% | not timed | not timed | 79358.31 ± 3.4% | | 1.01 | 1.40 | 37.73 |
| 02-literal-alternate/sherlock-en | 714 | 16677.18 ± 1.4% | not timed | not timed | 13345.05 ± 1.4% | 28.68 ± 2.4% | not timed | not timed | 16723.38 ± 1.3% | | 1.00 | 1.25 | 581.49 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2995.13 ± 6.3% | not timed | not timed | 2872.57 ± 1.1% | 17.92 ± 9.3% | not timed | not timed | 3026.47 ± 6.0% | | 0.99 | 1.04 | 167.09 |
| 02-literal-alternate/sherlock-ru | 899 | 12362.89 ± 1.6% | not timed | not timed | 7248.82 ± 2.9% | 37.15 ± 1.9% | not timed | not timed | 12372.09 ± 2.0% | | 1.00 | 1.71 | 332.79 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2717.69 ± 3.0% | not timed | not timed | 1432.94 ± 0.3% | 15.99 ± 1.6% | not timed | not timed | 2717.35 ± 2.9% | | 1.00 | 1.90 | 169.98 |
| 02-literal-alternate/sherlock-zh | 207 | 23807.30 ± 4.2% | not timed | not timed | 15845.74 ± 3.5% | 52.63 ± 18.5% | not timed | not timed | 24168.25 ± 2.2% | | 0.99 | 1.50 | 452.38 |
| 03-date/ascii | 111817 | 174.77 ± 2.0% | not timed | not timed | 121.32 ± 2.6% | 0.31 ± 5.4% | not timed | not timed | 178.77 ± 0.9% | | 0.98 | 1.44 | 568.14 |
| 04-ruff-noqa/real | 84 | 672.26 ± 43.9% | not timed | not timed | 670.55 ± 4.2% | 25.75 ± 3.9% | not timed | not timed | 677.13 ± 1.0% | | 0.99 | 1.00 | 26.10 |
| 04-ruff-noqa/tweaked | 44 | 1178.62 ± 96.2% | not timed | not timed | 676.18 ± 5.8% | 466.35 ± 10.3% | not timed | not timed | 1191.35 ± 40.7% | | 0.99 | 1.74 | 2.53 |
| 05-lexer-veryl/single | 124800 | 6.98 ± 10.6% | not timed | not timed | 7.57 ± 2.4% | 0.33 ± 15.9% | not timed | not timed | 6.58 ± 15.5% | | 1.06 | 0.92 | 20.98 |
| 06-cloud-flare-redos/original | 107 | 581.29 ± 4.9% | not timed | not timed | 281.88 ± 6.9% | 38.34 ± 15.0% | not timed | not timed | 579.77 ± 0.9% | | 1.00 | 2.06 | 15.16 |
| 06-cloud-flare-redos/simplified-short | 102 | 562.25 ± 1.6% | not timed | not timed | 289.95 ± 1.7% | 40.42 ± 2.3% | not timed | not timed | 563.27 ± 2.1% | | 1.00 | 1.94 | 13.91 |
| 06-cloud-flare-redos/simplified-long | 10000 | 670.63 ± 1.5% | not timed | not timed | 311.23 ± 8.7% | 44.16 ± 2.5% | not timed | not timed | 675.58 ± 1.8% | | 0.99 | 2.15 | 15.19 |
| 07-unicode-character-data/parse-line | 558784 | 325.37 ± 5.5% | not timed | not timed | 248.73 ± 13.2% | 63.91 ± 3.3% | not timed | not timed | 332.69 ± 6.1% | | 0.98 | 1.31 | 5.09 |
| 08-words/all-english | 56691 | 162.08 ± 1.4% | not timed | not timed | 104.72 ± 3.0% | 18.57 ± 13.7% | not timed | not timed | 164.72 ± 3.1% | | 0.98 | 1.55 | 8.73 |
| 08-words/long-english | 839 | 714.29 ± 3.7% | not timed | not timed | 683.05 ± 1.7% | 49.05 ± 10.9% | not timed | not timed | 717.90 ± 2.2% | | 0.99 | 1.05 | 14.56 |
| 09-aws-keys/full | 0 | 1319.88 ± 2.3% | not timed | not timed | 696.04 ± 3.4% | 95.27 ± 1.5% | not timed | not timed | 1335.12 ± 1.1% | | 0.99 | 1.90 | 13.85 |
| 09-aws-keys/quick | 0 | 1508.60 ± 2.5% | not timed | not timed | 1226.50 ± 1.3% | 538.41 ± 14.5% | not timed | not timed | 1502.85 ± 15.2% | | 1.00 | 1.23 | 2.80 |
| 10-bounded-repeat/letters-en | 1833 | 814.31 ± 3.5% | not timed | not timed | 699.93 ± 2.0% | 29.21 ± 1.9% | not timed | not timed | 819.35 ± 1.2% | | 0.99 | 1.16 | 27.88 |
| 10-bounded-repeat/letters-ru | 3475 | 694.98 ± 1.8% | not timed | not timed | 639.47 ± 2.1% | 30.07 ± 18.0% | not timed | not timed | 700.38 ± 3.4% | | 0.99 | 1.09 | 23.11 |
| 10-bounded-repeat/context | 53 | 132.96 ± 3.0% | not timed | not timed | 90.53 ± 0.9% | 29.22 ± 1.8% | not timed | not timed | 138.77 ± 4.3% | | 0.96 | 1.47 | 4.55 |
| 10-bounded-repeat/capitals | 11 | 743.84 ± 32.8% | not timed | not timed | 708.35 ± 2.9% | 51.14 ± 9.7% | not timed | not timed | 747.59 ± 10.3% | | 0.99 | 1.05 | 14.54 |
| 11-unstructured-to-json/extract | 600 | 108.09 ± 1.7% | not timed | not timed | 101.78 ± 3.4% | 72.95 ± 2.9% | not timed | not timed | 109.67 ± 2.4% | | 0.99 | 1.06 | 1.48 |
| 12-dictionary/single | 1 | 637.61 ± 4.0% | not timed | not timed | 607.71 ± 48.7% | 0.62 ± 4.2% | not timed | not timed | 638.36 ± 22.0% | | 1.00 | 1.05 | 1023.79 |
| 14-quadratic/1x | 100 | 39.84 ± 1.5% | not timed | not timed | 16.54 ± 2.2% | 1.40 ± 2.9% | not timed | not timed | 40.84 ± 2.6% | | 0.98 | 2.41 | 28.50 |
| 14-quadratic/2x | 200 | 36.66 ± 2.8% | not timed | not timed | 7.85 ± 5.1% | 0.77 ± 3.9% | not timed | not timed | 36.89 ± 25.4% | | 0.99 | 4.67 | 47.69 |
| 14-quadratic/10x | 1000 | 21.62 ± 2.3% | not timed | not timed | 1.44 ± 3.7% | 0.17 ± 3.7% | not timed | not timed | 21.81 ± 30.2% | | 0.99 | 15.01 | 128.49 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.70 ± 9.8% | not timed | not timed | 0.53 ± 3.2% | 0.82 ± 7.1% | not timed | not timed | 1.71 ± 7.0% | | 1.00 | 3.21 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 177.53 ± 2.2% | not timed | not timed | 20.97 ± 14.6% | 219.77 ± 5.6% | not timed | not timed | 177.95 ± 1.8% | | 1.00 | 8.47 | 0.81 |
| 05-lexer-veryl/compile-single | 1 | 21.78 ± 2.9% | not timed | not timed | 3.89 ± 5.2% | 10.81 ± 19.8% | not timed | not timed | 21.67 ± 8.8% | | 1.01 | 5.60 | 2.02 |
| 07-unicode-character-data/compile | 1 | 184.99 ± 4.5% | not timed | not timed | 40.16 ± 3.1% | 59.72 ± 6.3% | not timed | not timed | 182.78 ± 4.8% | | 1.01 | 4.61 | 3.10 |
| 09-aws-keys/compile-full | 1 | 73.60 ± 3.2% | not timed | not timed | 12.45 ± 1.4% | 37.01 ± 26.0% | not timed | not timed | 73.75 ± 1.2% | | 1.00 | 5.91 | 1.99 |
| 09-aws-keys/compile-quick | 1 | 278.54 ± 3.1% | not timed | not timed | 77.40 ± 1.1% | 210.44 ± 6.7% | not timed | not timed | 275.65 ± 3.7% | | 1.01 | 3.60 | 1.32 |
| 10-bounded-repeat/compile-context | 1 | 81.57 ± 1.2% | not timed | not timed | 17.21 ± 10.8% | 26.17 ± 4.0% | not timed | not timed | 81.71 ± 2.3% | | 1.00 | 4.74 | 3.12 |
| 10-bounded-repeat/compile-capitals | 1 | 120.61 ± 3.4% | not timed | not timed | 12.51 ± 3.4% | 37.87 ± 5.0% | not timed | not timed | 120.56 ± 2.7% | | 1.00 | 9.64 | 3.19 |
| 11-unstructured-to-json/compile | 1 | 276.59 ± 2.3% | not timed | not timed | 62.81 ± 12.2% | 107.78 ± 5.3% | not timed | not timed | 278.73 ± 0.6% | | 0.99 | 4.40 | 2.57 |
| 12-dictionary/compile-single | 1 | 0.44 ± 2.6% | not timed | not timed | 0.10 ± 3.8% | 0.13 ± 28.7% | not timed | not timed | 0.44 ± 3.0% | | 1.00 | 4.61 | 3.51 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.91 ± 6.7% | not timed | not timed | 9.78 ± 3.3% | 0.83 ± 22.3% | not timed | not timed | 10.00 ± 6.7% | | 0.99 | 1.01 | 11.97 |
| dictionary/search/english-10 | 690 | 491.72 ± 4.6% | not timed | not timed | 220.16 ± 7.3% | 0.01 ± 2.8% | not timed | not timed | 466.39 ± 6.2% | | 1.05 | 2.23 | 47830.85 |
| dictionary/search/english-15 | 15 | 618.64 ± 0.7% | not timed | not timed | 597.02 ± 1.0% | 0.58 ± 2.1% | not timed | not timed | 626.05 ± 2.9% | | 0.99 | 1.04 | 1075.05 |
| folly/awyer-inn-busted | 1 | 35094.11 ± 2.4% | not timed | not timed | 159.44 ± 1.1% | 68.41 ± 0.6% | not timed | not timed | 34879.55 ± 1.7% | | 1.01 | 220.11 | 512.97 |
| folly/literal-never-match-rare | 0 | 83031.02 ± 2.1% | not timed | not timed | 66118.67 ± 2.0% | 86578.37 ± 2.1% | not timed | not timed | 82607.71 ± 1.5% | | 1.01 | 1.26 | 0.96 |
| folly/literal-never-match-frequent | 0 | 68732.54 ± 2.1% | not timed | not timed | 63661.90 ± 1.1% | 2919.56 ± 0.5% | not timed | not timed | 69242.12 ± 1.5% | | 0.99 | 1.08 | 23.54 |
| folly/literal-never-match-tricksy | 1 | 39086.59 ± 15.9% | not timed | not timed | 8281.02 ± 3.2% | 3607.28 ± 3.3% | not timed | not timed | 39116.92 ± 2.4% | | 1.00 | 4.72 | 10.84 |
| grep/every-line | 239963 | 1738.80 ± 2.0% | not timed | not timed | 1242.14 ± 2.4% | 488.70 ± 18.4% | not timed | not timed | 1737.48 ± 4.1% | | 1.00 | 1.40 | 3.56 |
| grep/long-words-ascii | 5073 | 698.09 ± 2.4% | not timed | not timed | 587.63 ± 1.4% | 64.06 ± 8.7% | not timed | not timed | 704.09 ± 1.3% | | 0.99 | 1.19 | 10.90 |
| imported/leipzig/twain | 811 | 72661.60 ± 1.9% | not timed | not timed | 57012.87 ± 3.6% | 14482.94 ± 3.3% | not timed | not timed | 72964.20 ± 4.1% | | 1.00 | 1.27 | 5.02 |
| imported/leipzig/twain-insensitive | 965 | 21963.72 ± 2.5% | not timed | not timed | 16782.02 ± 2.3% | 63.22 ± 12.7% | not timed | not timed | 21990.70 ± 4.2% | | 1.00 | 1.31 | 347.41 |
| imported/leipzig/shing | 1540 | 42730.56 ± 10.6% | not timed | not timed | 27138.89 ± 3.3% | 49.77 ± 3.0% | not timed | not timed | 42806.73 ± 10.3% | | 1.00 | 1.57 | 858.54 |
| imported/leipzig/huck-saw | 262 | 33360.88 ± 1.3% | not timed | not timed | 23086.82 ± 0.8% | 49.85 ± 18.4% | not timed | not timed | 33409.65 ± 15.9% | | 1.00 | 1.45 | 669.22 |
| imported/leipzig/word-ending-nn | 262 | 694.03 ± 2.0% | not timed | not timed | 690.19 ± 2.4% | 38.46 ± 8.1% | not timed | not timed | 688.56 ± 2.3% | | 1.01 | 1.01 | 18.05 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 14109.25 ± 64.1% | not timed | not timed | 5298.64 ± 3.2% | 14.75 ± 6.5% | not timed | not timed | 14036.73 ± 21.1% | | 1.01 | 2.66 | 956.65 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 27450.20 ± 48.1% | not timed | not timed | 21315.27 ± 2.0% | 28.58 ± 6.4% | not timed | not timed | 27571.48 ± 1.4% | | 1.00 | 1.29 | 960.45 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6471.84 ± 2.8% | not timed | not timed | 1091.97 ± 3.2% | 17.20 ± 7.5% | not timed | not timed | 6326.10 ± 7.5% | | 1.02 | 5.93 | 376.25 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 23411.04 ± 3.3% | not timed | not timed | 706.01 ± 2.7% | 18.33 ± 3.0% | not timed | not timed | 23429.55 ± 3.1% | | 1.00 | 33.16 | 1277.19 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 21916.59 ± 4.0% | not timed | not timed | 698.71 ± 15.1% | 15.93 ± 2.3% | not timed | not timed | 21498.01 ± 18.2% | | 1.02 | 31.37 | 1375.68 |
| imported/leipzig/tom-river | 2 | 16346.78 ± 1.2% | not timed | not timed | 16968.43 ± 0.5% | 50.31 ± 4.9% | not timed | not timed | 16286.05 ± 35.1% | | 1.00 | 0.96 | 324.94 |
| imported/leipzig/ing | 78424 | 686.76 ± 3.2% | not timed | not timed | 648.60 ± 1.4% | 41.19 ± 8.3% | not timed | not timed | 691.56 ± 2.0% | | 0.99 | 1.06 | 16.67 |
| imported/leipzig/ing-whitespace | 55248 | 2304.58 ± 2.7% | not timed | not timed | 2740.38 ± 1.2% | 31.56 ± 6.6% | not timed | not timed | 2288.00 ± 0.8% | | 1.01 | 0.84 | 73.03 |
| imported/leipzig/awyer-inn | 209 | 12578.82 ± 2.0% | not timed | not timed | 17237.55 ± 1.9% | 33.37 ± 2.9% | not timed | not timed | 12516.23 ± 2.5% | | 1.01 | 0.73 | 376.95 |
| imported/leipzig/quotes-bounded | 8886 | 2791.92 ± 2.7% | not timed | not timed | 3795.00 ± 3.6% | 56.41 ± 5.9% | not timed | not timed | 2778.08 ± 2.7% | | 1.00 | 0.74 | 49.50 |
| imported/leipzig/non-ascii-alternate | 2 | 62783.25 ± 2.8% | not timed | not timed | 24394.17 ± 1.2% | 82.66 ± 8.8% | not timed | not timed | 62685.57 ± 1.2% | | 1.00 | 2.57 | 759.57 |
| imported/leipzig/math-symbols | 69 | 4227.01 ± 2.3% | not timed | not timed | 710.74 ± 1.5% | 55.04 ± 13.4% | not timed | not timed | 4216.31 ± 0.8% | | 1.00 | 5.95 | 76.80 |
| imported/leipzig/bounded-strings-ending-z | 0 | 700.46 ± 2.9% | not timed | not timed | 704.69 ± 1.7% | 37.45 ± 4.3% | not timed | not timed | 702.68 ± 1.3% | | 1.00 | 0.99 | 18.70 |
| imported/lh3lh3-reb/uri | 17549 | 1272.38 ± 1.7% | not timed | not timed | 1488.05 ± 1.7% | 40.03 ± 8.3% | not timed | not timed | 1274.12 ± 3.4% | | 1.00 | 0.86 | 31.78 |
| imported/lh3lh3-reb/email | 15057 | 1947.07 ± 32.9% | not timed | not timed | 1455.26 ± 1.6% | 43.10 ± 5.7% | not timed | not timed | 1948.30 ± 2.7% | | 1.00 | 1.34 | 45.18 |
| imported/lh3lh3-reb/date | 668 | 1523.10 ± 8.3% | not timed | not timed | 1267.87 ± 8.2% | 69.05 ± 11.6% | not timed | not timed | 1524.24 ± 3.1% | | 1.00 | 1.20 | 22.06 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 915.86 ± 5.2% | not timed | not timed | 533.99 ± 5.1% | 21.82 ± 5.5% | not timed | not timed | 918.45 ± 8.5% | | 1.00 | 1.72 | 41.98 |
| imported/mariomka/email | 92 | 48089.96 ± 2.0% | not timed | not timed | 71031.30 ± 1.2% | 48.39 ± 2.0% | not timed | not timed | 49293.58 ± 1.7% | | 0.98 | 0.68 | 993.73 |
| imported/mariomka/uri | 5301 | 8426.52 ± 47.9% | not timed | not timed | 9218.12 ± 5.6% | 49.59 ± 13.9% | not timed | not timed | 8521.78 ± 2.1% | | 0.99 | 0.91 | 169.94 |
| imported/mariomka/ip | 5 | 2895.31 ± 2.9% | not timed | not timed | 2851.66 ± 12.7% | 32.30 ± 1.8% | not timed | not timed | 2901.75 ± 4.9% | | 1.00 | 1.02 | 89.63 |
| imported/rsc/no-exponential | 0 | 1121.98 ± 1.9% | not timed | not timed | 687.08 ± 2.9% | 34.70 ± 2.4% | not timed | not timed | 1169.50 ± 3.5% | | 0.96 | 1.63 | 32.33 |
| imported/rsc/literal | 1 | 4020.18 ± 9.1% | not timed | not timed | 3000.68 ± 1.8% | 339.82 ± 14.2% | not timed | not timed | 4050.13 ± 6.9% | | 0.99 | 1.34 | 11.83 |
| imported/rsc/not-literal | 2 | 1566.55 ± 5.3% | not timed | not timed | 1349.21 ± 2.3% | 71.05 ± 17.5% | not timed | not timed | 1598.60 ± 53.1% | | 0.98 | 1.16 | 22.05 |
| imported/rsc/match-class | 1 | 3107.23 ± 19.9% | not timed | not timed | 3021.35 ± 9.6% | 96.70 ± 36.5% | not timed | not timed | 3110.80 ± 8.5% | | 1.00 | 1.03 | 32.13 |
| imported/rsc/match-class-in-range | 1 | 3063.72 ± 8.8% | not timed | not timed | 4671.85 ± 1.9% | 97.21 ± 2.1% | not timed | not timed | 3094.14 ± 2.1% | | 0.99 | 0.66 | 31.52 |
| imported/rsc/match-class-unicode | 1 | 682.77 ± 1.3% | not timed | not timed | 646.08 ± 3.4% | 116.09 ± 12.9% | not timed | not timed | 668.14 ± 7.7% | | 1.02 | 1.06 | 5.88 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2294.12 ± 4.0% | not timed | not timed | 1700.00 ± 39.4% | 440.34 ± 6.1% | not timed | not timed | 2282.59 ± 14.8% | | 1.01 | 1.35 | 5.21 |
| imported/rsc/anchored-literal-long-non-match | 0 | 33955.13 ± 63.8% | not timed | not timed | 25227.27 ± 31.4% | 6449.62 ± 100.8% | not timed | not timed | 33661.14 ± 5.9% | | 1.01 | 1.35 | 5.26 |
| imported/rsc/anchored-literal-short-match | 4 | 1204.26 ± 3.6% | not timed | not timed | 919.96 ± 18.6% | 143.74 ± 12.9% | not timed | not timed | 1244.89 ± 3.3% | | 0.97 | 1.31 | 8.38 |
| imported/rsc/anchored-literal-long-match | 4 | 18269.04 ± 2.5% | not timed | not timed | 14093.32 ± 0.9% | 2187.77 ± 2.7% | not timed | not timed | 18640.79 ± 9.7% | | 0.98 | 1.30 | 8.35 |
| imported/rsc/one-pass-short | 17 | 794.49 ± 4.3% | not timed | not timed | 440.07 ± 2.6% | 48.75 ± 5.9% | not timed | not timed | 839.37 ± 1.9% | | 0.95 | 1.81 | 16.30 |
| imported/rsc/one-pass-short-not | 17 | 449.87 ± 2.7% | not timed | not timed | 463.50 ± 41.2% | 45.60 ± 33.1% | not timed | not timed | 399.04 ± 14.5% | | 1.13 | 0.97 | 9.87 |
| imported/rsc/one-pass-long-prefix | 26 | 658.25 ± 2.8% | not timed | not timed | 461.73 ± 2.0% | 174.72 ± 10.8% | not timed | not timed | 711.53 ± 4.3% | | 0.93 | 1.43 | 3.77 |
| imported/rsc/one-pass-long-prefix-not | 26 | 678.43 ± 6.1% | not timed | not timed | 488.98 ± 2.3% | 108.66 ± 15.2% | not timed | not timed | 696.45 ± 3.0% | | 0.97 | 1.39 | 6.24 |
| imported/rsc/long-needle1 | 31 | 85563.07 ± 13.4% | not timed | not timed | 65109.62 ± 2.2% | 5.82 ± 3.2% | not timed | not timed | 86421.03 ± 1.6% | | 0.99 | 1.31 | 14691.81 |
| imported/rsc/long-needle2 | 31 | 86985.33 ± 1.3% | not timed | not timed | 342.40 ± 4.3% | 5.81 ± 2.3% | not timed | not timed | 86558.92 ± 2.5% | | 1.00 | 254.05 | 14961.29 |
| imported/rsc/easy0-32 | 26 | 2893.61 ± 1.6% | not timed | not timed | 2805.51 ± 2.2% | 221.68 ± 8.9% | not timed | not timed | 2892.80 ± 8.8% | | 1.00 | 1.03 | 13.05 |
| imported/rsc/easy0-1k | 26 | 32028.14 ± 12.0% | not timed | not timed | 29930.11 ± 3.7% | 3352.97 ± 5.7% | not timed | not timed | 31885.91 ± 2.7% | | 1.00 | 1.07 | 9.55 |
| imported/rsc/easy0-32k | 26 | 81106.40 ± 1.6% | not timed | not timed | 62787.66 ± 1.9% | 38160.29 ± 1.5% | not timed | not timed | 80518.02 ± 13.0% | | 1.01 | 1.29 | 2.13 |
| imported/rsc/easy0-1mb | 26 | 96474.40 ± 18.8% | not timed | not timed | 65322.75 ± 1.0% | 98544.01 ± 6.7% | not timed | not timed | 96935.33 ± 4.0% | | 1.00 | 1.48 | 0.98 |
| imported/rsc/easy1-32 | 19 | 1244.43 ± 22.1% | not timed | not timed | 1237.57 ± 43.3% | 204.67 ± 16.9% | not timed | not timed | 1257.50 ± 4.4% | | 0.99 | 1.01 | 6.08 |
| imported/rsc/easy1-1k | 19 | 25785.96 ± 5.5% | not timed | not timed | 26461.78 ± 11.3% | 3548.53 ± 8.0% | not timed | not timed | 25439.36 ± 33.1% | | 1.01 | 0.97 | 7.27 |
| imported/rsc/easy1-32k | 19 | 814355.11 ± 1.7% | not timed | not timed | 728138.47 ± 22.4% | 42001.36 ± 31.0% | not timed | not timed | 807163.41 ± 3.3% | | 1.01 | 1.12 | 19.39 |
| imported/rsc/easy1-1mb | 19 | 25934803.62 ± 3.7% | not timed | not timed | 23790786.04 ± 17.3% | 96611.66 ± 12.4% | not timed | not timed | 25250370.66 ± 8.3% | | 1.03 | 1.09 | 268.44 |
| imported/rsc/medium-32 | 27 | 1106.11 ± 3.8% | not timed | not timed | 1122.52 ± 23.6% | 107.00 ± 9.3% | not timed | not timed | 1043.46 ± 3.0% | | 1.06 | 0.99 | 10.34 |
| imported/rsc/medium-1k | 27 | 19669.86 ± 7.3% | not timed | not timed | 18860.17 ± 0.6% | 110.00 ± 49.8% | not timed | not timed | 18537.30 ± 1.0% | | 1.06 | 1.04 | 178.82 |
| imported/rsc/medium-32k | 27 | 620642.66 ± 3.0% | not timed | not timed | 602276.24 ± 1.9% | 74.90 ± 3.6% | not timed | not timed | 581881.32 ± 11.4% | | 1.07 | 1.03 | 8286.42 |
| imported/rsc/medium-1mb | 27 | 19185961.73 ± 35.6% | not timed | not timed | 19660474.82 ± 6.3% | 74.85 ± 41.4% | not timed | not timed | 17973524.08 ± 72.4% | | 1.07 | 0.98 | 256324.43 |
| imported/rsc/hard-32 | 58 | 550.07 ± 4.1% | not timed | not timed | 494.07 ± 29.5% | 73.46 ± 26.1% | not timed | not timed | 545.67 ± 1.8% | | 1.01 | 1.11 | 7.49 |
| imported/rsc/hard-1k | 27 | 18632.01 ± 3.5% | not timed | not timed | 19090.50 ± 60.3% | 56.26 ± 86.1% | not timed | not timed | 18678.77 ± 11.5% | | 1.00 | 0.98 | 331.17 |
| imported/rsc/hard-32k | 27 | 606119.46 ± 4.0% | not timed | not timed | 602739.92 ± 2.8% | 47.39 ± 2.0% | not timed | not timed | 599894.78 ± 30.1% | | 1.01 | 1.01 | 12789.58 |
| imported/rsc/hard-1mb | 51 | 11009374.75 ± 1.5% | not timed | not timed | 9959117.75 ± 4.7% | 47.80 ± 19.7% | not timed | not timed | 10892829.38 ± 10.5% | | 1.01 | 1.11 | 230301.83 |
| imported/rsc/reallyhard0-32 | 58 | 357.33 ± 5.9% | not timed | not timed | 329.58 ± 1.6% | 72.36 ± 8.9% | not timed | not timed | 373.99 ± 4.2% | | 0.96 | 1.08 | 4.94 |
| imported/rsc/reallyhard0-1k | 27 | 684.59 ± 1.7% | not timed | not timed | 675.60 ± 1.7% | 58.08 ± 25.5% | not timed | not timed | 684.21 ± 2.0% | | 1.00 | 1.01 | 11.79 |
| imported/rsc/reallyhard0-32k | 27 | 695.18 ± 1.3% | not timed | not timed | 696.09 ± 1.8% | 47.02 ± 3.6% | not timed | not timed | 697.30 ± 0.9% | | 1.00 | 1.00 | 14.78 |
| imported/rsc/reallyhard0-1mb | 51 | 692.88 ± 1.0% | not timed | not timed | 693.88 ± 1.7% | 46.95 ± 3.9% | not timed | not timed | 693.42 ± 1.7% | | 1.00 | 1.00 | 14.76 |
| imported/rsc/reallyreallyhard0-32 | 47 | 434.49 ± 2.8% | not timed | not timed | 262.43 ± 1.0% | 91.61 ± 5.9% | not timed | not timed | 432.55 ± 2.4% | | 1.00 | 1.66 | 4.74 |
| imported/rsc/reallyreallyhard0-1k | 16 | 11061.73 ± 0.9% | not timed | not timed | 10529.20 ± 2.4% | 48.45 ± 2.9% | not timed | not timed | 10972.71 ± 1.2% | | 1.01 | 1.05 | 228.33 |
| imported/rsc/reallyreallyhard0-32k | 16 | 71994.12 ± 1.4% | not timed | not timed | 55877.47 ± 3.0% | 38.27 ± 4.1% | not timed | not timed | 72148.73 ± 3.0% | | 1.00 | 1.29 | 1880.97 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 83886.47 ± 4.0% | not timed | not timed | 64796.37 ± 2.5% | 39.20 ± 1.4% | not timed | not timed | 83116.85 ± 2.9% | | 1.01 | 1.29 | 2139.89 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 423.11 ± 3.3% | not timed | not timed | 267.35 ± 2.0% | 93.73 ± 7.7% | not timed | not timed | 412.27 ± 3.2% | | 1.03 | 1.58 | 4.51 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 8334.97 ± 4.5% | not timed | not timed | 10414.01 ± 3.8% | 48.15 ± 1.5% | not timed | not timed | 8355.23 ± 7.1% | | 1.00 | 0.80 | 173.10 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 67197.72 ± 1.5% | not timed | not timed | 55168.66 ± 42.2% | 38.40 ± 1.7% | not timed | not timed | 67532.14 ± 0.7% | | 1.00 | 1.22 | 1750.07 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 80300.55 ± 1.3% | not timed | not timed | 63627.12 ± 2.4% | 38.63 ± 1.1% | not timed | not timed | 80450.02 ± 1.2% | | 1.00 | 1.26 | 2078.78 |
| imported/sherlock/name-sherlock | 776 | 65096.49 ± 5.7% | not timed | not timed | 50651.02 ± 1.0% | 16276.26 ± 13.3% | not timed | not timed | 65387.27 ± 5.8% | | 1.00 | 1.29 | 4.00 |
| imported/sherlock/name-holmes | 2766 | 40081.63 ± 2.2% | not timed | not timed | 34812.25 ± 1.5% | 5119.08 ± 3.9% | not timed | not timed | 40283.19 ± 5.1% | | 0.99 | 1.15 | 7.83 |
| imported/sherlock/name-sherlock-holmes | 1365 | 64786.41 ± 6.2% | not timed | not timed | 51865.20 ± 5.9% | 13427.43 ± 6.0% | not timed | not timed | 66910.55 ± 6.2% | | 0.97 | 1.25 | 4.82 |
| imported/sherlock/name-sherlock-casei | 816 | 64997.15 ± 0.4% | not timed | not timed | 14313.31 ± 4.1% | 50.99 ± 23.9% | not timed | not timed | 64844.24 ± 1.3% | | 1.00 | 4.54 | 1274.61 |
| imported/sherlock/name-holmes-casei | 2802 | 32422.69 ± 3.8% | not timed | not timed | 8790.70 ± 0.9% | 62.19 ± 2.2% | not timed | not timed | 31928.04 ± 3.9% | | 1.02 | 3.69 | 521.37 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 53603.23 ± 1.7% | not timed | not timed | 13833.33 ± 5.7% | 51.20 ± 1.1% | not timed | not timed | 52801.00 ± 2.5% | | 1.02 | 3.87 | 1047.01 |
| imported/sherlock/name-whitespace | 1461 | 35785.58 ± 7.3% | not timed | not timed | 35667.38 ± 1.6% | 11619.81 ± 20.9% | not timed | not timed | 35482.30 ± 2.2% | | 1.01 | 1.00 | 3.08 |
| imported/sherlock/name-alt1 | 1142 | 40217.42 ± 2.1% | not timed | not timed | 42846.31 ± 8.7% | 6506.66 ± 90.0% | not timed | not timed | 40440.28 ± 2.5% | | 0.99 | 0.94 | 6.18 |
| imported/sherlock/name-alt2 | 3542 | 22655.54 ± 3.1% | not timed | not timed | 11819.24 ± 3.1% | 52.35 ± 3.6% | not timed | not timed | 22726.46 ± 2.2% | | 1.00 | 1.92 | 432.80 |
| imported/sherlock/name-alt3 | 4507 | 14473.02 ± 39.1% | not timed | not timed | 10857.98 ± 9.2% | 16.19 ± 17.3% | not timed | not timed | 14348.93 ± 6.8% | | 1.01 | 1.33 | 893.91 |
| imported/sherlock/name-alt3-casei | 4593 | 2397.57 ± 7.9% | not timed | not timed | 1607.35 ± 0.7% | 10.32 ± 4.1% | not timed | not timed | 2400.80 ± 8.9% | | 1.00 | 1.49 | 232.28 |
| imported/sherlock/name-alt4 | 3686 | 12108.60 ± 13.5% | not timed | not timed | 9034.18 ± 1.4% | 52.41 ± 1.7% | not timed | not timed | 12122.77 ± 3.5% | | 1.00 | 1.34 | 231.04 |
| imported/sherlock/name-alt4-casei | 4254 | 6891.91 ± 5.3% | not timed | not timed | 4957.73 ± 2.7% | 29.52 ± 23.4% | not timed | not timed | 6899.06 ± 3.0% | | 1.00 | 1.39 | 233.49 |
| imported/sherlock/name-alt5 | 4028 | 18620.97 ± 0.9% | not timed | not timed | 11454.33 ± 3.1% | 37.49 ± 1.0% | not timed | not timed | 18682.43 ± 2.5% | | 1.00 | 1.63 | 496.70 |
| imported/sherlock/name-alt5-casei | 4104 | 8982.61 ± 2.5% | not timed | not timed | 3641.81 ± 1.3% | 22.45 ± 2.1% | not timed | not timed | 9051.08 ± 0.9% | | 0.99 | 2.47 | 400.10 |
| imported/sherlock/no-match-uncommon | 0 | 88331.84 ± 3.3% | not timed | not timed | 83871.74 ± 9.4% | 74956.97 ± 63.3% | not timed | not timed | 88288.55 ± 1.6% | | 1.00 | 1.05 | 1.18 |
| imported/sherlock/no-match-common | 0 | 86130.27 ± 0.3% | not timed | not timed | 84524.68 ± 6.6% | 2310.82 ± 1.1% | not timed | not timed | 86352.64 ± 1.2% | | 1.00 | 1.02 | 37.27 |
| imported/sherlock/no-match-really-common | 0 | 70865.03 ± 0.7% | not timed | not timed | 61776.14 ± 0.8% | 2299.26 ± 0.8% | not timed | not timed | 70828.95 ± 1.3% | | 1.00 | 1.15 | 30.82 |
| imported/sherlock/the-lower | 21654 | 3837.21 ± 14.2% | not timed | not timed | 3894.80 ± 1.2% | 366.11 ± 23.9% | not timed | not timed | 3846.00 ± 2.5% | | 1.00 | 0.99 | 10.48 |
| imported/sherlock/the-upper | 2223 | 29234.14 ± 5.0% | not timed | not timed | 33027.73 ± 40.2% | 4175.85 ± 75.5% | not timed | not timed | 30680.84 ± 4.2% | | 0.95 | 0.89 | 7.00 |
| imported/sherlock/the-casei | 23961 | 3483.00 ± 3.0% | not timed | not timed | 1654.24 ± 3.6% | 58.38 ± 23.3% | not timed | not timed | 3485.74 ± 2.6% | | 1.00 | 2.11 | 59.67 |
| imported/sherlock/everything-greedy | 581881 | 359.91 ± 10.0% | not timed | not timed | 213.71 ± 45.7% | 45.59 ± 45.2% | not timed | not timed | 355.06 ± 3.5% | | 1.01 | 1.68 | 7.90 |
| imported/sherlock/everything-greedy-nl | 594933 | 581.58 ± 1.3% | not timed | not timed | 279.38 ± 3.9% | 51.51 ± 3.0% | not timed | not timed | 583.50 ± 3.8% | | 1.00 | 2.08 | 11.29 |
| imported/sherlock/letters | 447175 | 90.26 ± 18.5% | not timed | not timed | 42.62 ± 11.9% | 8.94 ± 30.1% | not timed | not timed | 92.48 ± 5.4% | | 0.98 | 2.12 | 10.09 |
| imported/sherlock/letters-upper | 14180 | 516.49 ± 1.7% | not timed | not timed | 429.18 ± 1.0% | 39.85 ± 23.5% | not timed | not timed | 531.30 ± 2.1% | | 0.97 | 1.20 | 12.96 |
| imported/sherlock/letters-lower | 432995 | 92.63 ± 3.4% | not timed | not timed | 44.57 ± 6.1% | 8.00 ± 18.4% | not timed | not timed | 92.79 ± 23.6% | | 1.00 | 2.08 | 11.57 |
| imported/sherlock/words | 447639 | 148.55 ± 12.6% | not timed | not timed | 104.10 ± 3.0% | 20.16 ± 4.1% | not timed | not timed | 152.38 ± 1.6% | | 0.97 | 1.43 | 7.37 |
| imported/sherlock/before-holmes | 4073 | 16935.99 ± 11.9% | not timed | not timed | 16102.53 ± 2.0% | 36.48 ± 8.8% | not timed | not timed | 17069.62 ± 1.3% | | 0.99 | 1.05 | 464.21 |
| imported/sherlock/before-after-holmes | 2593 | 16728.30 ± 13.0% | not timed | not timed | 19181.20 ± 31.2% | 36.89 ± 5.5% | not timed | not timed | 16723.80 ± 51.2% | | 1.00 | 0.87 | 453.43 |
| imported/sherlock/holmes-cochar-watson | 150 | 11773.93 ± 2.9% | not timed | not timed | 9511.07 ± 1.3% | 52.00 ± 1.8% | not timed | not timed | 11793.12 ± 1.0% | | 1.00 | 1.24 | 226.41 |
| imported/sherlock/holmes-coword-watson | 14309 | 1490.33 ± 1.3% | not timed | not timed | 1448.01 ± 2.1% | 11.01 ± 2.1% | not timed | not timed | 1476.72 ± 1.9% | | 1.01 | 1.03 | 135.30 |
| imported/sherlock/quotes | 14437 | 1753.70 ± 6.8% | not timed | not timed | 2757.58 ± 10.6% | 51.89 ± 4.3% | not timed | not timed | 1752.58 ± 3.6% | | 1.00 | 0.64 | 33.80 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 43988.26 ± 11.2% | not timed | not timed | 39226.00 ± 35.2% | 58.75 ± 6.4% | not timed | not timed | 44176.03 ± 5.7% | | 1.00 | 1.12 | 748.77 |
| imported/sherlock/word-ending-n | 35297 | 549.13 ± 2.5% | not timed | not timed | 470.87 ± 2.5% | 36.11 ± 39.7% | not timed | not timed | 550.08 ± 2.2% | | 1.00 | 1.17 | 15.21 |
| imported/sherlock/repeated-class-negation | 2130 | 21414.54 ± 2.3% | not timed | not timed | 22137.58 ± 1.4% | 14.96 ± 11.3% | not timed | not timed | 21609.22 ± 12.7% | | 0.99 | 0.97 | 1431.01 |
| imported/sherlock/ing-suffix | 20547 | 663.16 ± 2.1% | not timed | not timed | 581.73 ± 1.6% | 41.96 ± 25.5% | not timed | not timed | 661.47 ± 4.6% | | 1.00 | 1.14 | 15.81 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 2022.80 ± 1.0% | not timed | not timed | 3480.04 ± 1.1% | 30.64 ± 3.9% | not timed | not timed | 2006.35 ± 1.1% | | 1.01 | 0.58 | 66.02 |
| opt/accelerate/whole-line | 239963 | 636.73 ± 11.7% | not timed | not timed | 487.66 ± 2.3% | 122.56 ± 17.8% | not timed | not timed | 646.20 ± 2.3% | | 0.99 | 1.31 | 5.20 |
| opt/accelerate/non-dna | 16745 | 566.42 ± 6.3% | not timed | not timed | 546.93 ± 2.1% | 45.72 ± 27.0% | not timed | not timed | 570.19 ± 3.5% | | 0.99 | 1.04 | 12.39 |
| opt/backtrack/words-english | 40536 | 178.20 ± 4.8% | not timed | not timed | 137.33 ± 1.3% | 30.18 ± 9.7% | not timed | not timed | 180.14 ± 4.8% | | 0.99 | 1.30 | 5.90 |
| opt/fixed-length/too-small-ascii | 0 | 1835.10 ± 33.2% | not timed | not timed | 1122.51 ± 1.8% | 163.59 ± 4.4% | not timed | not timed | 2108.61 ± 20.5% | | 0.87 | 1.63 | 11.22 |
| opt/fixed-length/too-big-ascii | 0 | 16928.53 ± 4.1% | not timed | not timed | 8654.16 ± 1.4% | 210.34 ± 2.5% | not timed | not timed | 16942.76 ± 6.1% | | 1.00 | 1.96 | 80.48 |
| opt/fixed-length/go33484-1 | 0 | 3482323.75 ± 3.4% | not timed | not timed | 1699385.95 ± 2.7% | 120668.20 ± 2.0% | not timed | not timed | 3529123.59 ± 5.6% | | 0.99 | 2.05 | 28.86 |
| opt/fixed-length/go33484-2 | 0 | 3478004.82 ± 3.9% | not timed | not timed | 1697987.73 ± 7.7% | 44988.99 ± 8.3% | not timed | not timed | 3493039.58 ± 8.1% | | 1.00 | 2.05 | 77.31 |
| opt/fixed-length/go33484-3 | 0 | 313842.54 ± 2.3% | not timed | not timed | 168254.15 ± 1.7% | 1253.11 ± 1.7% | not timed | not timed | 320221.07 ± 67.4% | | 0.98 | 1.87 | 250.45 |
| opt/literal-alt/one-pattern | 1 | 732.71 ± 2.2% | not timed | not timed | 687.13 ± 3.6% | 0.62 ± 1.5% | not timed | not timed | 749.40 ± 2.1% | | 0.98 | 1.07 | 1176.87 |
| opt/onepass/fn-predicate | 916 | 583.98 ± 13.5% | not timed | not timed | 511.65 ± 3.2% | 283.14 ± 15.4% | not timed | not timed | 587.75 ± 2.0% | | 0.99 | 1.14 | 2.06 |
| opt/onepass/first-three-words-english | 35128 | 232.73 ± 4.5% | not timed | not timed | 298.90 ± 15.6% | 108.48 ± 39.3% | not timed | not timed | 235.83 ± 4.5% | | 0.99 | 0.78 | 2.15 |
| opt/prefilter/literal-english | 1 | 87148.31 ± 2.6% | not timed | not timed | 66375.17 ± 0.4% | 34407.34 ± 0.9% | not timed | not timed | 86985.71 ± 2.8% | | 1.00 | 1.31 | 2.53 |
| opt/prefilter/literal-casei-english | 1 | 64945.74 ± 3.4% | not timed | not timed | 17645.32 ± 7.8% | 50.30 ± 2.5% | not timed | not timed | 65043.07 ± 1.6% | | 1.00 | 3.68 | 1291.23 |
| opt/prefilter/literal-russian | 1 | 87476.25 ± 7.5% | not timed | not timed | 65697.75 ± 0.7% | 4020.13 ± 0.6% | not timed | not timed | 86949.25 ± 2.2% | | 1.01 | 1.33 | 21.76 |
| opt/prefilter/literal-casei-russian | 1 | 35227.03 ± 2.2% | not timed | not timed | 12724.11 ± 9.0% | 54.31 ± 3.9% | not timed | not timed | 35703.62 ± 30.4% | | 0.99 | 2.77 | 648.59 |
| opt/prefilter/rust-functions | 948 | 19450.20 ± 0.8% | not timed | not timed | 15907.55 ± 5.7% | 2367.03 ± 15.9% | not timed | not timed | 19524.98 ± 1.5% | | 1.00 | 1.22 | 8.22 |
| opt/reverse-anchored/word-end | 1 | 49963206.48 ± 8.1% | not timed | not timed | 36915748.34 ± 3.8% | 73.03 ± 8.5% | not timed | not timed | 49798473.74 ± 29.1% | | 1.00 | 1.35 | 684188.01 |
| opt/reverse-inner/holmes | 2593 | 16852.80 ± 1.2% | not timed | not timed | 18831.78 ± 4.4% | 35.29 ± 17.9% | not timed | not timed | 16910.92 ± 46.4% | | 1.00 | 0.89 | 477.59 |
| opt/reverse-inner/email | 47 | 89202.98 ± 5.3% | not timed | not timed | 95560.11 ± 1.1% | 46.26 ± 17.8% | not timed | not timed | 89469.42 ± 1.4% | | 1.00 | 0.93 | 1928.23 |
| opt/reverse-inner/factored-prefix | 3542 | 691.55 ± 0.9% | not timed | not timed | 682.65 ± 1.1% | 17.82 ± 5.6% | not timed | not timed | 684.62 ± 1.3% | | 1.01 | 1.01 | 38.81 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31920.12 ± 3.7% | not timed | not timed | 696.60 ± 5.8% | 116.89 ± 2.3% | not timed | not timed | 32017.30 ± 8.7% | | 1.00 | 45.82 | 273.09 |
| opt/reverse-inner/no-quadratic-forward | 0 | 808.41 ± 2.5% | not timed | not timed | 322.95 ± 1.0% | 37.78 ± 1.5% | not timed | not timed | 809.30 ± 0.6% | | 1.00 | 2.50 | 21.40 |
| opt/reverse-suffix/holmes | 4073 | 17082.47 ± 3.7% | not timed | not timed | 16078.14 ± 2.5% | 35.05 ± 2.1% | not timed | not timed | 17059.11 ± 1.7% | | 1.00 | 1.06 | 487.41 |
| opt/reverse-suffix/no-quadratic | 0 | 32421.21 ± 2.2% | not timed | not timed | 705.66 ± 2.3% | 116.99 ± 4.8% | not timed | not timed | 31896.18 ± 20.8% | | 1.02 | 45.94 | 277.13 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 258.80 ± 4.0% | not timed | not timed | 270.36 ± 5.0% | 24.27 ± 17.5% | not timed | not timed | 264.61 ± 3.8% | | 0.98 | 0.96 | 10.67 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 248.00 ± 13.0% | not timed | not timed | 261.28 ± 3.6% | 23.21 ± 17.5% | not timed | not timed | 260.04 ± 2.1% | | 0.95 | 0.95 | 10.69 |
| reported/i1095-word-repetition/unicode-search | 512 | 330.18 ± 25.0% | not timed | not timed | 0.79 ± 1.3% | 163.11 ± 2.1% | not timed | not timed | 329.27 ± 25.3% | | 1.00 | 420.59 | 2.02 |
| reported/i1095-word-repetition/ascii-search | 256 | 370.26 ± 2.9% | not timed | not timed | 352.74 ± 48.7% | 155.18 ± 35.0% | not timed | not timed | 374.82 ± 13.5% | | 0.99 | 1.05 | 2.39 |
| reported/i13-subset-regex/original-ascii | 4094 | 14333.40 ± 2.0% | not timed | not timed | 5402.89 ± 2.8% | 15.00 ± 2.5% | not timed | not timed | 14293.66 ± 2.0% | | 1.00 | 2.65 | 955.39 |
| reported/i13-subset-regex/original-unicode | 4094 | 14148.25 ± 4.8% | not timed | not timed | 286.79 ± 3.0% | 14.59 ± 3.2% | not timed | not timed | 14113.36 ± 3.1% | | 1.00 | 49.33 | 970.00 |
| reported/i13-subset-regex/big-ascii | 1955 | 13084.14 ± 1.4% | not timed | not timed | 75.16 ± 2.9% | 12.83 ± 4.3% | not timed | not timed | 13251.46 ± 3.0% | | 0.99 | 174.08 | 1019.73 |
| reported/i13-subset-regex/big-unicode | 1955 | 12954.33 ± 4.5% | not timed | not timed | 13.41 ± 59.3% | 12.82 ± 3.7% | not timed | not timed | 12900.53 ± 27.4% | | 1.00 | 966.04 | 1010.45 |
| reported/i13-subset-regex/huge-ascii | 55 | 12049.15 ± 2.3% | not timed | not timed | 12.54 ± 0.9% | 12.06 ± 3.0% | not timed | not timed | 12053.35 ± 4.3% | | 1.00 | 961.18 | 998.79 |
| reported/i13-subset-regex/huge-unicode | 55 | 12175.61 ± 3.9% | not timed | not timed | 13.14 ± 4.3% | 12.22 ± 4.5% | not timed | not timed | 12196.55 ± 1.6% | | 1.00 | 926.91 | 996.08 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 9.62 ± 1.6% | not timed | not timed | 12.99 ± 2.4% | 12.13 ± 2.6% | not timed | not timed | 9.62 ± 3.4% | | 1.00 | 0.74 | 0.79 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 9.53 ± 6.2% | not timed | not timed | 12.93 ± 3.2% | 12.25 ± 5.2% | not timed | not timed | 9.71 ± 3.2% | | 0.98 | 0.74 | 0.78 |
| reported/i787-keywords/ascii | 5674 | 664.85 ± 5.1% | not timed | not timed | 212.77 ± 2.7% | 10.25 ± 2.7% | not timed | not timed | 673.46 ± 1.8% | | 0.99 | 3.12 | 64.87 |
| reported/i787-keywords/opt-ascii | 5674 | 670.55 ± 1.2% | not timed | not timed | 335.57 ± 2.0% | 17.18 ± 17.3% | not timed | not timed | 673.35 ± 2.2% | | 1.00 | 2.00 | 39.03 |
| slow/quadratic-regex-1x | 100 | 10.39 ± 0.8% | not timed | not timed | 8.29 ± 1.2% | 0.08 ± 1.5% | not timed | not timed | 10.42 ± 2.8% | | 1.00 | 1.25 | 134.75 |
| slow/quadratic-regex-2x | 199 | 4.44 ± 1.8% | not timed | not timed | 3.92 ± 3.3% | 0.02 ± 2.3% | not timed | not timed | 4.48 ± 2.1% | | 0.99 | 1.13 | 222.82 |
| slow/quadratic-haystack-1x | 100 | 40.20 ± 3.3% | not timed | not timed | 16.12 ± 10.9% | 1.34 ± 40.2% | not timed | not timed | 40.69 ± 3.3% | | 0.99 | 2.49 | 29.98 |
| slow/quadratic-haystack-2x | 200 | 36.47 ± 14.8% | not timed | not timed | 7.85 ± 2.1% | 0.79 ± 6.0% | not timed | not timed | 36.76 ± 37.2% | | 0.99 | 4.65 | 46.04 |
| unicode/codepoints/any-one | 1112064 | 472.61 ± 2.8% | not timed | not timed | 358.43 ± 7.6% | 27.53 ± 7.1% | not timed | not timed | 489.23 ± 5.4% | | 0.97 | 1.32 | 17.16 |
| unicode/codepoints/any-all | 4382592 | 334.90 ± 1.5% | not timed | not timed | 332.49 ± 2.5% | 176.75 ± 1.5% | not timed | not timed | 330.05 ± 2.0% | | 1.01 | 1.01 | 1.89 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.75 ± 10.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 712.18 ± 2.1% | not timed | not timed | 709.10 ± 1.0% | 222.25 ± 0.9% | not timed | not timed | 713.31 ± 3.4% | | 1.00 | 1.00 | 3.20 |
| unicode/overlapping-words/ascii | 6156 | 58.78 ± 2.2% | not timed | not timed | 56.61 ± 4.2% | 6.19 ± 16.9% | not timed | not timed | 58.59 ± 42.6% | | 1.00 | 1.04 | 9.50 |
| unicode/overlapping-words/english | 6156 | 25.61 ± 17.2% | not timed | not timed | 5.30 ± 2.3% | 3.67 ± 15.1% | not timed | not timed | 25.37 ± 2.4% | | 1.01 | 4.83 | 6.98 |
| unicode/overlapping-words/russian | 5710 | 10.98 ± 6.7% | not timed | not timed | 4.85 ± 9.9% | 9.20 ± 7.4% | not timed | not timed | 11.23 ± 2.4% | | 0.98 | 2.26 | 1.19 |
| unicode/word/boundary-any-english | 450561 | 162.91 ± 3.7% | not timed | not timed | 103.82 ± 3.9% | 18.45 ± 9.4% | not timed | not timed | 167.18 ± 5.1% | | 0.97 | 1.57 | 8.83 |
| unicode/word/boundary-long-english | 3466 | 696.60 ± 2.7% | not timed | not timed | 681.90 ± 1.5% | 48.69 ± 1.5% | not timed | not timed | 696.09 ± 0.5% | | 1.00 | 1.02 | 14.31 |
| unicode/word/around-holmes-english | 27 | 79283.42 ± 2.9% | not timed | not timed | 63139.44 ± 4.9% | 32.94 ± 3.8% | not timed | not timed | 80031.72 ± 2.1% | | 0.99 | 1.26 | 2406.77 |
| wild/bibleref/long | 874 | 658.16 ± 1.3% | not timed | not timed | 668.85 ± 2.1% | 10.77 ± 3.3% | not timed | not timed | 661.16 ± 1.1% | | 1.00 | 0.98 | 61.10 |
| wild/bibleref/short | 30 | 35.78 ± 6.8% | not timed | not timed | 44.55 ± 1.8% | 23.20 ± 23.4% | not timed | not timed | 35.86 ± 3.0% | | 1.00 | 0.80 | 1.54 |
| wild/bibleref/line | 874 | 675.46 ± 3.8% | not timed | not timed | 324.17 ± 2.2% | 13.15 ± 9.1% | not timed | not timed | 680.38 ± 2.7% | | 0.99 | 2.08 | 51.38 |
| wild/caddy/caddy | 6 | 601.96 ± 6.7% | not timed | not timed | 339.69 ± 2.6% | 102.40 ± 10.8% | not timed | not timed | 596.03 ± 12.4% | | 1.01 | 1.77 | 5.88 |
| wild/dot-star-capture/rust-src-tools | 6 | 2045.65 ± 3.1% | not timed | not timed | 462.95 ± 3.0% | 22.58 ± 8.9% | not timed | not timed | 2061.36 ± 0.9% | | 0.99 | 4.42 | 90.59 |
| wild/ruff/noqa | 84 | 666.50 ± 70.2% | not timed | not timed | 665.32 ± 26.1% | 31.04 ± 6.2% | not timed | not timed | 673.23 ± 2.6% | | 0.99 | 1.00 | 21.47 |
| wild/ruff/unnecessary-coding-comment | 16 | 1317.48 ± 18.5% | not timed | not timed | 882.12 ± 2.0% | 197.92 ± 14.9% | not timed | not timed | 1323.33 ± 1.7% | | 1.00 | 1.49 | 6.66 |
| wild/ruff/string-quote-prefix | 2972 | 2021.92 ± 29.5% | not timed | not timed | 663.40 ± 6.7% | 428.33 ± 29.2% | not timed | not timed | 2040.32 ± 16.8% | | 0.99 | 3.05 | 4.72 |
| wild/ruff/space-around-operator | 1224378 | 298.68 ± 2.7% | not timed | not timed | 284.40 ± 3.8% | 26.07 ± 5.7% | not timed | not timed | 301.30 ± 2.4% | | 0.99 | 1.05 | 11.46 |
| wild/ruff/shebang | 282 | 1319.84 ± 3.1% | not timed | not timed | 512.19 ± 1.3% | 153.89 ± 11.0% | not timed | not timed | 1349.80 ± 1.6% | | 0.98 | 2.58 | 8.58 |
| wild/rustsec-cargo-audit/original-unix | 471 | 29586.28 ± 36.9% | not timed | not timed | 31618.25 ± 2.3% | 11825.43 ± 1.9% | not timed | not timed | 29654.94 ± 14.1% | | 1.00 | 0.94 | 2.50 |
| wild/rustsec-cargo-audit/original-windows | 462 | 28265.04 ± 1.8% | not timed | not timed | 29726.59 ± 3.4% | 10909.03 ± 28.8% | not timed | not timed | 28157.62 ± 2.6% | | 1.00 | 0.95 | 2.59 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 28918.55 ± 33.6% | not timed | not timed | 31373.39 ± 83.3% | 11226.78 ± 73.1% | not timed | not timed | 28993.40 ± 16.5% | | 1.00 | 0.92 | 2.58 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 26432.07 ± 0.7% | not timed | not timed | 31327.91 ± 1.5% | 11427.83 ± 2.3% | not timed | not timed | 26297.68 ± 2.0% | | 1.01 | 0.84 | 2.31 |
| wild/url/search | 234965 | 523.13 ± 3.3% | not timed | not timed | 81.68 ± 1.9% | 3.44 ± 4.8% | not timed | not timed | 528.69 ± 1.9% | | 0.99 | 6.40 | 151.93 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.04 ± 13.0% | not timed | not timed | 0.01 ± 4.4% | 0.01 ± 25.0% | not timed | not timed | 0.04 ± 20.2% | | 1.00 | 3.01 | 4.87 |
| dictionary/compile/english-15 | 1 | 0.43 ± 13.5% | not timed | not timed | 0.10 ± 4.8% | 0.14 ± 10.1% | not timed | not timed | 0.43 ± 1.2% | | 1.00 | 4.33 | 3.11 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.35 ± 21.4% | not timed | not timed | 0.03 ± 11.9% | 46.17 ± 11.2% | not timed | not timed | 0.35 ± 54.1% | | 1.00 | 11.20 | 0.0075 |
| reported/i1095-word-repetition/ascii-compile | 1 | 54.91 ± 48.5% | not timed | not timed | 18.54 ± 2.9% | 74.38 ± 5.7% | not timed | not timed | 54.42 ± 8.7% | | 1.01 | 2.96 | 0.74 |
| reported/i787-keywords/compile | 1 | 49.60 ± 8.9% | not timed | not timed | 3.07 ± 3.3% | 23.24 ± 8.4% | not timed | not timed | 50.67 ± 2.6% | | 0.98 | 16.16 | 2.13 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 564.44 ± 8.7% | not timed | not timed | 191.86 ± 7.0% | 768.97 ± 3.0% | not timed | not timed | 568.79 ± 4.7% | | 0.99 | 2.94 | 0.73 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 65.22 ± 10.4% | not timed | not timed | 6.88 ± 1.2% | 62.61 ± 16.3% | not timed | not timed | 71.44 ± 12.0% | | 0.91 | 9.48 | 1.04 |
| unicode/compile/one-letter | 53 | 9.78 ± 4.6% | not timed | not timed | 7.52 ± 4.9% | 81.46 ± 17.5% | not timed | not timed | 9.84 ± 5.2% | | 0.99 | 1.30 | 0.12 |
| unicode/compile/fifty-letters | 1 | 1.64 ± 5.3% | not timed | not timed | 0.16 ± 2.8% | 74.49 ± 11.6% | not timed | not timed | 1.64 ± 8.5% | | 1.00 | 10.06 | 0.0220 |
| unicode/compile/fifty-letters-ascii | 1 | 280.01 ± 9.6% | not timed | not timed | 81.52 ± 2.3% | 243.44 ± 16.6% | not timed | not timed | 279.65 ± 35.2% | | 1.00 | 3.43 | 1.15 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 595.92 ± 8.9% | not timed | not timed | 59.09 ± 1.8% | 894.44 ± 1.5% | not timed | not timed | 611.31 ± 7.5% | | 0.97 | 10.08 | 0.67 |
| unicode/compile/match-every-line-ascii | 4 | 970.84 ± 14.0% | not timed | not timed | 210.08 ± 44.2% | 876.59 ± 14.8% | not timed | not timed | 965.38 ± 10.7% | | 1.01 | 4.62 | 1.11 |
| unicode/compile/negated-class-matches-codepoint | 1 | 517.33 ± 7.9% | not timed | not timed | 64.63 ± 2.5% | 1716.23 ± 21.4% | not timed | not timed | 532.04 ± 5.8% | | 0.97 | 8.00 | 0.30 |
| wild/bibleref/compile | 3 | 8.81 ± 4.8% | not timed | not timed | 3.15 ± 1.3% | 40.89 ± 7.2% | not timed | not timed | 8.90 ± 4.4% | | 0.99 | 2.80 | 0.22 |
| wild/url/compile | 1 | 0.88 ± 5.3% | not timed | not timed | 0.22 ± 9.4% | 0.59 ± 25.6% | not timed | not timed | 0.90 ± 9.9% | | 0.98 | 4.03 | 1.49 |

