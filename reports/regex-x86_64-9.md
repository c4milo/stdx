# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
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
| literal: a word | 217 | 64467.77 ± 2.5% | 14917.59 ± 4.8% | 54.29 ± 3.8% | 51268.17 ± 0.8% | 15631.00 ± 11.0% | 15.33 ± 3.0% | 157.59 ± 14.5% | 64381.51 ± 1.2% | 4.32 | 1.00 | 1.26 | 4.12 |
| literal: a word that is not there | 0 | 81152.60 ± 9.0% | 14418.87 ± 2.9% | 50.93 ± 9.9% | 62438.41 ± 2.2% | 53867.43 ± 3.8% | 14.86 ± 5.9% | 140.47 ± 2.9% | 81627.26 ± 1.5% | 5.63 | 0.99 | 1.30 | 1.51 |
| literal: one of four words | 661 | 19735.05 ± 1.4% | 2220.75 ± 1.2% | 29.46 ± 2.6% | 14298.11 ± 1.6% | 38.26 ± 1.8% | 5.07 ± 2.9% | 12.69 ± 1.9% | 19772.79 ± 1.4% | 8.89 | 1.00 | 1.38 | 515.79 |
| literal: a word in any case | 217 | 60409.51 ± 2.0% | 2428.76 ± 4.4% | 39.89 ± 4.8% | 14327.87 ± 4.5% | 73.56 ± 4.7% | refused | differs | 60577.10 ± 4.9% | 24.87 | 1.00 | 4.22 | 821.25 |
| literal: an href attribute | 33 | 53938.96 ± 3.3% | 753.07 ± 1.7% | 48.01 ± 6.5% | 45220.53 ± 5.7% | 3647.39 ± 5.6% | 11.43 ± 3.5% | 138.86 ± 3.8% | 53874.01 ± 3.3% | 71.63 | 1.00 | 1.19 | 14.79 |
| literal: a word, second text | 123 | 70376.70 ± 4.7% | 8117.75 ± 3.8% | 54.01 ± 7.7% | 50178.52 ± 21.7% | 14610.75 ± 43.2% | 21.84 ± 10.5% | 135.63 ± 43.5% | 69842.81 ± 4.3% | 8.67 | 1.01 | 1.40 | 4.82 |
| class: two capitalized words | 1331 | 1317.63 ± 4.9% | 730.45 ± 5.2% | 51.60 ± 9.7% | 689.10 ± 4.3% | 61.92 ± 11.6% | 13.96 ± 5.5% | 107.43 ± 6.4% | 1360.62 ± 6.2% | 1.80 | 0.97 | 1.91 | 21.28 |
| class: a word that ends in ing | 3399 | 706.89 ± 4.8% | 707.35 ± 12.0% | 35.00 ± 21.2% | 646.69 ± 3.7% | 47.39 ± 2.3% | 8.31 ± 3.4% | 30.64 ± 2.4% | 721.94 ± 2.9% | 1.00 | 0.98 | 1.09 | 14.92 |
| class: a word in capitals | 2332 | 1944.50 ± 15.1% | 746.65 ± 4.3% | 55.34 ± 2.1% | 684.18 ± 5.6% | 68.35 ± 19.1% | 17.01 ± 4.7% | 140.85 ± 4.2% | 1992.93 ± 6.1% | 2.60 | 0.98 | 2.84 | 28.45 |
| class: a number | 8288 | 4139.59 ± 4.4% | 1028.69 ± 4.3% | 54.22 ± 13.7% | 2420.21 ± 4.1% | 63.34 ± 20.2% | 0.46 ± 1.8% | 97.59 ± 6.3% | 4259.34 ± 2.2% | 4.02 | 0.97 | 1.71 | 65.35 |
| class: two capitalized words, second text | 5359 | 639.52 ± 2.6% | 649.50 ± 2.5% | 47.55 ± 10.0% | 592.42 ± 0.9% | 52.69 ± 6.9% | 18.67 ± 1.0% | 101.56 ± 2.1% | 643.70 ± 1.6% | 0.98 | 0.99 | 1.08 | 12.14 |
| other: a word between two words | 6104 | 1173.31 ± 1.2% | 746.67 ± 1.9% | 46.08 ± 4.1% | 1008.13 ± 4.7% | 177.22 ± 2.7% | 10.73 ± 0.1% | 117.84 ± 25.3% | 1174.12 ± 12.5% | 1.57 | 1.00 | 1.16 | 6.62 |
| other: a number before a unit, second text | 1481 | 13270.24 ± 2.8% | 1605.39 ± 1.7% | 52.29 ± 8.1% | 10979.61 ± 1.5% | 61.87 ± 9.8% | 19.49 ± 1.7% | 108.84 ± 7.1% | 12938.83 ± 7.1% | 8.27 | 1.03 | 1.21 | 214.48 |
| other: a heading's start tag | 110 | 29707.62 ± 13.0% | 872.31 ± 0.9% | 50.73 ± 4.0% | 3297.20 ± 1.0% | 2516.95 ± 5.7% | 13.77 ± 1.0% | 163.89 ± 0.5% | 29787.06 ± 0.9% | 34.06 | 1.00 | 9.01 | 11.80 |
| other: a whole word | 217 | 39416.91 ± 1.1% | 710.02 ± 0.5% | 52.51 ± 3.1% | 36692.49 ± 3.2% | 73.99 ± 5.7% | 13.74 ± 1.0% | 83.17 ± 1.3% | 39211.18 ± 2.5% | 55.52 | 1.01 | 1.07 | 532.74 |
| other: a line's first word, second text | 3716 | 3970.28 ± 3.3% | 707.34 ± 1.3% | 54.02 ± 12.4% | 3462.42 ± 32.6% | 99.27 ± 3.2% | refused | refused | 4023.08 ± 1.9% | 5.61 | 0.99 | 1.15 | 39.99 |
| other: fourteen octets before an x | 87 | 47808.15 ± 14.9% | 356.50 ± 4.0% | 13.55 ± 1.2% | 4746.15 ± 4.9% | 14.30 ± 2.8% | differs | 25.30 ± 6.2% | 47381.52 ± 4.4% | 134.10 | 1.01 | 10.07 | 3344.27 |
| other: a Greek word | 21815 | 704.28 ± 0.8% | 536.06 ± 1.9% | 66.43 ± 1.7% | 367.94 ± 3.8% | 59.60 ± 20.4% | differs | refused | 706.03 ± 2.4% | 1.31 | 1.00 | 1.91 | 11.82 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 37.68 ± 1.3% | 37.66 ± 1.5% | 1.63 ± 9.3% | 22.97 ± 4.5% | 3.57 ± 3.3% | differs | 5.47 ± 6.0% | 37.67 ± 2.8% | 1.00 | 1.00 | 1.64 | 10.56 |
| a UUID | 32895 | 34.13 ± 1.0% | 34.12 ± 2.1% | 1.26 ± 0.7% | 18.20 ± 0.4% | 3.50 ± 2.1% | 0.73 ± 1.2% | 4.70 ± 2.1% | 34.21 ± 0.5% | 1.00 | 1.00 | 1.87 | 9.76 |
| an IPv4 address | 33176 | 46.87 ± 2.7% | 48.67 ± 4.4% | 3.61 ± 3.7% | 35.16 ± 3.8% | 9.13 ± 2.5% | differs | 5.95 ± 2.2% | 48.53 ± 3.5% | 0.96 | 0.97 | 1.33 | 5.14 |
| a date and time | 32954 | 46.82 ± 4.1% | 46.93 ± 2.1% | 2.70 ± 3.3% | 26.15 ± 2.7% | 10.99 ± 3.0% | 1.30 ± 4.4% | 11.26 ± 9.9% | 46.76 ± 4.1% | 1.00 | 1.00 | 1.79 | 4.26 |
| a field path | 32606 | 40.36 ± 2.1% | 40.44 ± 3.1% | 1.85 ± 3.2% | 27.29 ± 9.5% | 4.59 ± 9.9% | differs | 3.93 ± 3.0% | 40.38 ± 1.7% | 1.00 | 1.00 | 1.48 | 8.79 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 15.75 ± 1.6% | 15.44 ± 2.1% | 15.58 ± 18.2% | 16.85 ± 13.0% | 7.44 ± 2.2% | 1.04 ± 1.6% | none | 14.74 ± 1.4% | 1.02 | 1.07 | 0.93 | 2.12 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 410.11 ± 4.4% | 408.43 ± 2.3% | 475.00 ± 2.4% | 132.47 ± 2.9% | 321.89 ± 1.9% | 892.70 ± 1.8% | 5691.01 ± 3.3% | 407.22 ± 1.6% | 1.00 | 1.01 | 3.10 | 1.27 |
| a UUID | 62 | 276.35 ± 3.1% | 279.98 ± 2.3% | 310.35 ± 3.7% | 71.59 ± 2.0% | 159.00 ± 12.2% | 313.76 ± 1.7% | 6882.18 ± 10.0% | 276.78 ± 1.8% | 0.99 | 1.00 | 3.86 | 1.74 |
| an IPv4 address | 29 | 690.41 ± 1.7% | 684.72 ± 1.8% | 902.40 ± 6.1% | 117.34 ± 1.1% | 204.01 ± 1.6% | 580.68 ± 2.0% | 12492.51 ± 0.4% | 691.45 ± 2.7% | 1.01 | 1.00 | 5.88 | 3.38 |
| a date and time | 56 | 503.56 ± 1.5% | 503.26 ± 0.9% | 610.81 ± 1.3% | 110.48 ± 2.4% | 218.25 ± 12.1% | 569.97 ± 1.3% | 7124.73 ± 5.5% | 501.11 ± 2.1% | 1.00 | 1.00 | 4.56 | 2.31 |
| a field path | 39 | 440.97 ± 2.4% | 443.29 ± 2.2% | 528.27 ± 0.9% | 124.69 ± 2.0% | 307.29 ± 1.7% | 920.65 ± 1.5% | 7196.79 ± 2.9% | 442.38 ± 1.8% | 0.99 | 1.00 | 3.54 | 1.44 |
| literal: a word | 7 | 1090.35 ± 3.4% | 1200.17 ± 4.1% | 1912.43 ± 22.3% | 822.76 ± 4.7% | 1013.06 ± 4.4% | 1858.60 ± 3.9% | 47563.44 ± 3.2% | 1107.26 ± 5.0% | 0.91 | 0.98 | 1.33 | 1.08 |
| literal: a word that is not there | 8 | 1049.16 ± 6.0% | 1142.90 ± 7.3% | 1767.92 ± 16.0% | 771.76 ± 0.5% | 980.26 ± 3.9% | 1778.81 ± 3.9% | 46911.08 ± 4.1% | 1049.85 ± 2.2% | 0.92 | 1.00 | 1.36 | 1.07 |
| literal: one of four words | 26 | 412.12 ± 3.1% | 631.24 ± 3.9% | 788.66 ± 3.6% | 65.68 ± 4.3% | 383.22 ± 7.8% | 675.29 ± 2.8% | 23670.84 ± 5.8% | 407.61 ± 3.2% | 0.65 | 1.01 | 6.27 | 1.08 |
| literal: a word in any case | 11 | 739.44 ± 3.5% | 793.68 ± 2.1% | 1066.71 ± 5.2% | 22.81 ± 2.6% | 1075.45 ± 11.3% | refused | 36852.29 ± 6.1% | 737.35 ± 5.3% | 0.93 | 1.00 | 32.41 | 0.69 |
| literal: an href attribute | 12 | 564.77 ± 4.4% | 595.13 ± 1.5% | 737.82 ± 3.6% | 59.78 ± 1.0% | 739.81 ± 2.0% | 1516.08 ± 2.9% | 34437.11 ± 2.8% | 564.26 ± 2.9% | 0.95 | 1.00 | 9.45 | 0.76 |
| literal: a word, second text | 10 | 953.28 ± 3.4% | 1067.61 ± 2.0% | 1591.03 ± 2.9% | 692.42 ± 3.2% | 858.52 ± 2.4% | 1567.52 ± 2.5% | 45346.10 ± 2.6% | 959.25 ± 2.1% | 0.89 | 0.99 | 1.38 | 1.11 |
| class: two capitalized words | 23 | 811.77 ± 7.5% | 873.06 ± 6.4% | 1170.22 ± 2.1% | 153.47 ± 3.0% | 789.79 ± 10.4% | 1470.47 ± 7.4% | 9517.95 ± 7.6% | 808.40 ± 6.5% | 0.93 | 1.00 | 5.29 | 1.03 |
| class: a word that ends in ing | 9 | 988.96 ± 2.6% | 1136.96 ± 4.4% | 1774.05 ± 2.6% | 199.49 ± 4.2% | 1120.12 ± 14.8% | 2252.39 ± 10.4% | 24690.05 ± 3.3% | 991.71 ± 4.2% | 0.87 | 1.00 | 4.96 | 0.88 |
| class: a word in capitals | 16 | 945.87 ± 6.1% | 1008.38 ± 15.8% | 1498.70 ± 6.4% | 200.66 ± 1.7% | 1184.67 ± 3.5% | 2014.22 ± 1.5% | 12348.63 ± 1.8% | 941.15 ± 1.3% | 0.94 | 1.01 | 4.71 | 0.80 |
| class: a number | 6 | 1193.94 ± 1.1% | 1326.30 ± 2.5% | 2174.12 ± 5.1% | 58.16 ± 4.5% | 2171.72 ± 0.6% | 3773.05 ± 2.5% | 35676.72 ± 0.6% | 1201.53 ± 2.1% | 0.90 | 0.99 | 20.53 | 0.55 |
| class: two capitalized words, second text | 23 | 835.51 ± 4.5% | 867.59 ± 5.5% | 1192.05 ± 2.5% | 157.49 ± 12.8% | 821.09 ± 37.3% | 1452.89 ± 32.0% | 9752.83 ± 3.4% | 819.74 ± 5.7% | 0.96 | 1.02 | 5.31 | 1.02 |
| other: a word between two words | 13 | 932.59 ± 13.8% | 1017.67 ± 3.7% | 1445.51 ± 3.8% | 207.81 ± 5.1% | 793.36 ± 7.8% | 1575.94 ± 5.5% | 23572.89 ± 28.3% | 934.44 ± 5.4% | 0.92 | 1.00 | 4.49 | 1.18 |
| other: a number before a unit, second text | 15 | 724.98 ± 2.8% | 849.32 ± 4.7% | 1172.49 ± 2.5% | 55.38 ± 4.0% | 949.04 ± 6.7% | 1770.65 ± 19.9% | 23939.54 ± 3.0% | 718.21 ± 4.7% | 0.85 | 1.01 | 13.09 | 0.76 |
| other: a heading's start tag | 13 | 604.81 ± 4.4% | 610.60 ± 11.3% | 777.76 ± 4.4% | 59.80 ± 5.2% | 930.78 ± 14.3% | 1758.11 ± 4.9% | 30376.93 ± 5.2% | 614.35 ± 6.6% | 0.99 | 0.98 | 10.11 | 0.65 |
| other: a whole word | 11 | 1003.19 ± 5.7% | 1098.02 ± 3.7% | 1639.97 ± 4.5% | 192.50 ± 3.0% | 937.05 ± 11.7% | 1706.74 ± 2.2% | 43993.41 ± 6.0% | 997.79 ± 8.3% | 0.91 | 1.01 | 5.21 | 1.07 |
| other: a line's first word, second text | 17 | 932.63 ± 5.8% | 1034.80 ± 4.1% | 1539.09 ± 5.7% | 194.42 ± 3.0% | 1073.03 ± 3.7% | refused | refused | 918.08 ± 3.3% | 0.90 | 1.02 | 4.80 | 0.87 |
| other: fourteen octets before an x | 16 | 163.96 ± 17.0% | 234.80 ± 7.4% | 263.35 ± 4.5% | 22.55 ± 4.1% | 692.63 ± 4.1% | 763.49 ± 3.6% | 21177.56 ± 4.6% | 165.78 ± 23.1% | 0.70 | 0.99 | 7.27 | 0.24 |
| other: a Greek word | 8 | 842.04 ± 4.0% | 1087.35 ± 5.0% | 1720.82 ± 5.3% | 74.83 ± 4.8% | 2192.66 ± 3.4% | 3788.39 ± 4.6% | refused | 853.05 ± 6.6% | 0.77 | 0.99 | 11.25 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 70396.96 ± 3.2% | not timed | not timed | 44358.32 ± 3.0% | 3624.04 ± 17.9% | not timed | not timed | 70531.88 ± 13.9% | | 1.00 | 1.59 | 19.42 |
| 01-literal/sherlock-casei-en | 522 | 66157.36 ± 1.3% | not timed | not timed | 11330.54 ± 1.4% | 51.25 ± 2.9% | not timed | not timed | 66054.49 ± 1.4% | | 1.00 | 5.84 | 1290.90 |
| 01-literal/sherlock-ru | 724 | 64810.46 ± 2.7% | not timed | not timed | 43408.07 ± 3.6% | 2428.88 ± 3.3% | not timed | not timed | 65238.52 ± 4.0% | | 0.99 | 1.49 | 26.68 |
| 01-literal/sherlock-casei-ru | 746 | 14898.56 ± 3.3% | not timed | not timed | 9292.02 ± 4.0% | 56.43 ± 4.0% | not timed | not timed | 14811.24 ± 2.6% | | 1.01 | 1.60 | 264.04 |
| 01-literal/sherlock-zh | 30 | 80198.28 ± 3.7% | not timed | not timed | 59138.21 ± 5.1% | 2107.10 ± 3.5% | not timed | not timed | 81644.12 ± 4.4% | | 0.98 | 1.36 | 38.06 |
| 02-literal-alternate/sherlock-en | 714 | 16808.78 ± 2.7% | not timed | not timed | 13659.83 ± 1.5% | 29.22 ± 9.4% | not timed | not timed | 16856.21 ± 2.8% | | 1.00 | 1.23 | 575.19 |
| 02-literal-alternate/sherlock-casei-en | 725 | 3140.48 ± 7.6% | not timed | not timed | 2985.61 ± 3.2% | 18.67 ± 6.8% | not timed | not timed | 3163.50 ± 4.3% | | 0.99 | 1.05 | 168.20 |
| 02-literal-alternate/sherlock-ru | 899 | 12726.76 ± 3.0% | not timed | not timed | 7332.77 ± 4.4% | 38.59 ± 3.0% | not timed | not timed | 12919.30 ± 5.0% | | 0.99 | 1.74 | 329.77 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2777.88 ± 4.2% | not timed | not timed | 1424.71 ± 5.3% | 15.97 ± 17.8% | not timed | not timed | 2752.51 ± 1.8% | | 1.01 | 1.95 | 173.99 |
| 02-literal-alternate/sherlock-zh | 207 | 24186.43 ± 3.0% | not timed | not timed | 15704.91 ± 4.7% | 54.10 ± 4.6% | not timed | not timed | 24055.49 ± 5.8% | | 1.01 | 1.54 | 447.09 |
| 03-date/ascii | 111817 | 187.24 ± 2.5% | not timed | not timed | 128.86 ± 0.5% | 0.31 ± 6.9% | not timed | not timed | 187.07 ± 0.7% | | 1.00 | 1.45 | 601.17 |
| 04-ruff-noqa/real | 84 | 689.96 ± 10.1% | not timed | not timed | 699.81 ± 5.4% | 31.45 ± 1.9% | not timed | not timed | 689.43 ± 2.0% | | 1.00 | 0.99 | 21.94 |
| 04-ruff-noqa/tweaked | 44 | 1248.37 ± 3.4% | not timed | not timed | 703.23 ± 6.7% | 496.67 ± 10.3% | not timed | not timed | 1273.64 ± 7.0% | | 0.98 | 1.78 | 2.51 |
| 05-lexer-veryl/single | 124800 | 7.39 ± 6.5% | not timed | not timed | 7.88 ± 5.3% | 0.35 ± 9.9% | not timed | not timed | 7.43 ± 7.9% | | 0.99 | 0.94 | 21.28 |
| 06-cloud-flare-redos/original | 107 | 604.91 ± 4.4% | not timed | not timed | 291.59 ± 18.8% | 40.06 ± 45.7% | not timed | not timed | 596.13 ± 3.1% | | 1.01 | 2.07 | 15.10 |
| 06-cloud-flare-redos/simplified-short | 102 | 578.23 ± 3.4% | not timed | not timed | 301.36 ± 2.7% | 42.38 ± 5.0% | not timed | not timed | 585.49 ± 3.7% | | 0.99 | 1.92 | 13.64 |
| 06-cloud-flare-redos/simplified-long | 10000 | 687.99 ± 3.4% | not timed | not timed | 324.67 ± 3.5% | 45.36 ± 2.4% | not timed | not timed | 690.78 ± 4.7% | | 1.00 | 2.12 | 15.17 |
| 07-unicode-character-data/parse-line | 558784 | 327.15 ± 7.5% | not timed | not timed | 262.47 ± 5.3% | 66.11 ± 8.4% | not timed | not timed | 338.47 ± 4.3% | | 0.97 | 1.25 | 4.95 |
| 08-words/all-english | 56691 | 163.05 ± 33.5% | not timed | not timed | 103.60 ± 3.3% | 18.75 ± 11.6% | not timed | not timed | 162.71 ± 5.0% | | 1.00 | 1.57 | 8.70 |
| 08-words/long-english | 839 | 737.72 ± 2.9% | not timed | not timed | 694.73 ± 1.3% | 49.71 ± 1.4% | not timed | not timed | 732.04 ± 3.5% | | 1.01 | 1.06 | 14.84 |
| 09-aws-keys/full | 0 | 1326.42 ± 1.6% | not timed | not timed | 708.23 ± 10.4% | 96.22 ± 3.0% | not timed | not timed | 1323.18 ± 1.0% | | 1.00 | 1.87 | 13.79 |
| 09-aws-keys/quick | 0 | 1510.32 ± 13.1% | not timed | not timed | 1238.58 ± 4.9% | 544.40 ± 8.0% | not timed | not timed | 1519.45 ± 2.6% | | 0.99 | 1.22 | 2.77 |
| 10-bounded-repeat/letters-en | 1833 | 823.83 ± 5.4% | not timed | not timed | 727.55 ± 20.9% | 29.42 ± 3.9% | not timed | not timed | 825.90 ± 4.2% | | 1.00 | 1.13 | 28.00 |
| 10-bounded-repeat/letters-ru | 3475 | 706.72 ± 1.4% | not timed | not timed | 642.43 ± 1.3% | 28.81 ± 14.0% | not timed | not timed | 707.36 ± 2.3% | | 1.00 | 1.10 | 24.53 |
| 10-bounded-repeat/context | 53 | 147.15 ± 3.7% | not timed | not timed | 92.91 ± 8.7% | 29.95 ± 5.3% | not timed | not timed | 141.57 ± 1.8% | | 1.04 | 1.58 | 4.91 |
| 10-bounded-repeat/capitals | 11 | 765.99 ± 9.0% | not timed | not timed | 716.18 ± 3.0% | 53.07 ± 16.4% | not timed | not timed | 756.42 ± 7.4% | | 1.01 | 1.07 | 14.43 |
| 11-unstructured-to-json/extract | 600 | 111.56 ± 4.3% | not timed | not timed | 104.77 ± 1.5% | 76.08 ± 3.5% | not timed | not timed | 111.11 ± 2.5% | | 1.00 | 1.06 | 1.47 |
| 12-dictionary/single | 1 | 643.48 ± 1.8% | not timed | not timed | 613.91 ± 1.3% | 0.62 ± 4.5% | not timed | not timed | 647.67 ± 4.0% | | 0.99 | 1.05 | 1039.71 |
| 14-quadratic/1x | 100 | 40.43 ± 1.3% | not timed | not timed | 16.86 ± 1.7% | 1.44 ± 2.8% | not timed | not timed | 41.48 ± 0.7% | | 0.97 | 2.40 | 28.15 |
| 14-quadratic/2x | 200 | 36.45 ± 21.7% | not timed | not timed | 8.00 ± 5.0% | 0.78 ± 7.3% | not timed | not timed | 38.19 ± 22.1% | | 0.95 | 4.55 | 46.79 |
| 14-quadratic/10x | 1000 | 21.99 ± 4.7% | not timed | not timed | 1.49 ± 3.7% | 0.18 ± 5.7% | not timed | not timed | 22.09 ± 4.6% | | 1.00 | 14.73 | 122.06 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.74 ± 3.1% | not timed | not timed | 0.53 ± 2.0% | 0.85 ± 1.2% | not timed | not timed | 1.74 ± 2.1% | | 1.00 | 3.27 | 2.05 |
| 04-ruff-noqa/compile-real | 1 | 202.94 ± 1.0% | not timed | not timed | 20.89 ± 28.5% | 228.68 ± 2.9% | not timed | not timed | 202.36 ± 16.4% | | 1.00 | 9.71 | 0.89 |
| 05-lexer-veryl/compile-single | 1 | 22.04 ± 2.6% | not timed | not timed | 3.87 ± 2.4% | 10.96 ± 7.7% | not timed | not timed | 22.26 ± 4.1% | | 0.99 | 5.69 | 2.01 |
| 07-unicode-character-data/compile | 1 | 191.60 ± 2.5% | not timed | not timed | 40.82 ± 6.0% | 60.71 ± 2.6% | not timed | not timed | 197.05 ± 5.9% | | 0.97 | 4.69 | 3.16 |
| 09-aws-keys/compile-full | 1 | 77.92 ± 5.2% | not timed | not timed | 12.82 ± 17.8% | 38.20 ± 4.3% | not timed | not timed | 78.78 ± 6.5% | | 0.99 | 6.08 | 2.04 |
| 09-aws-keys/compile-quick | 1 | 304.65 ± 2.2% | not timed | not timed | 78.11 ± 2.6% | 221.59 ± 3.5% | not timed | not timed | 304.48 ± 3.6% | | 1.00 | 3.90 | 1.37 |
| 10-bounded-repeat/compile-context | 1 | 87.18 ± 3.5% | not timed | not timed | 17.66 ± 4.4% | 27.66 ± 4.9% | not timed | not timed | 86.63 ± 9.6% | | 1.01 | 4.94 | 3.15 |
| 10-bounded-repeat/compile-capitals | 1 | 129.20 ± 21.3% | not timed | not timed | 13.16 ± 1.0% | 40.32 ± 14.0% | not timed | not timed | 127.75 ± 3.2% | | 1.01 | 9.82 | 3.20 |
| 11-unstructured-to-json/compile | 1 | 312.42 ± 4.1% | not timed | not timed | 66.04 ± 4.3% | 117.24 ± 4.0% | not timed | not timed | 312.87 ± 3.2% | | 1.00 | 4.73 | 2.66 |
| 12-dictionary/compile-single | 1 | 0.45 ± 5.0% | not timed | not timed | 0.10 ± 3.8% | 0.15 ± 10.5% | not timed | not timed | 0.45 ± 4.2% | | 0.99 | 4.48 | 2.91 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.17 ± 5.4% | not timed | not timed | 10.08 ± 5.0% | 0.89 ± 27.3% | not timed | not timed | 10.19 ± 7.3% | | 1.00 | 1.01 | 11.47 |
| dictionary/search/english-10 | 690 | 497.97 ± 6.7% | not timed | not timed | 233.35 ± 3.6% | 0.01 ± 2.9% | not timed | not timed | 490.67 ± 6.6% | | 1.01 | 2.13 | 47613.24 |
| dictionary/search/english-15 | 15 | 643.71 ± 3.1% | not timed | not timed | 619.28 ± 4.8% | 0.58 ± 3.8% | not timed | not timed | 642.00 ± 4.6% | | 1.00 | 1.04 | 1113.78 |
| folly/awyer-inn-busted | 1 | 36736.41 ± 4.6% | not timed | not timed | 163.87 ± 2.2% | 71.93 ± 5.4% | not timed | not timed | 36330.74 ± 5.9% | | 1.01 | 224.17 | 510.69 |
| folly/literal-never-match-rare | 0 | 85409.97 ± 3.7% | not timed | not timed | 66620.08 ± 25.6% | 88458.83 ± 9.3% | not timed | not timed | 86412.94 ± 3.4% | | 0.99 | 1.28 | 0.97 |
| folly/literal-never-match-frequent | 0 | 70603.87 ± 3.9% | not timed | not timed | 65331.38 ± 20.3% | 3053.47 ± 4.5% | not timed | not timed | 70878.02 ± 5.3% | | 1.00 | 1.08 | 23.12 |
| folly/literal-never-match-tricksy | 1 | 40574.60 ± 4.4% | not timed | not timed | 8435.33 ± 6.3% | 3762.81 ± 25.3% | not timed | not timed | 40225.41 ± 3.0% | | 1.01 | 4.81 | 10.78 |
| grep/every-line | 239963 | 1803.70 ± 5.0% | not timed | not timed | 1275.15 ± 4.0% | 505.87 ± 12.9% | not timed | not timed | 1809.56 ± 23.7% | | 1.00 | 1.41 | 3.57 |
| grep/long-words-ascii | 5073 | 722.40 ± 4.1% | not timed | not timed | 603.67 ± 2.9% | 65.60 ± 10.4% | not timed | not timed | 723.46 ± 2.5% | | 1.00 | 1.20 | 11.01 |
| imported/leipzig/twain | 811 | 74757.75 ± 3.3% | not timed | not timed | 59441.18 ± 29.1% | 14779.20 ± 11.5% | not timed | not timed | 75122.43 ± 8.8% | | 1.00 | 1.26 | 5.06 |
| imported/leipzig/twain-insensitive | 965 | 22247.52 ± 3.3% | not timed | not timed | 17191.29 ± 2.2% | 63.11 ± 3.5% | not timed | not timed | 22280.06 ± 2.3% | | 1.00 | 1.29 | 352.53 |
| imported/leipzig/shing | 1540 | 40405.15 ± 4.6% | not timed | not timed | 27977.78 ± 1.1% | 51.81 ± 3.2% | not timed | not timed | 41131.91 ± 22.5% | | 0.98 | 1.44 | 779.94 |
| imported/leipzig/huck-saw | 262 | 34262.06 ± 2.6% | not timed | not timed | 23552.37 ± 1.7% | 51.91 ± 2.2% | not timed | not timed | 33801.24 ± 2.6% | | 1.01 | 1.45 | 660.00 |
| imported/leipzig/word-ending-nn | 262 | 709.79 ± 1.0% | not timed | not timed | 710.13 ± 1.3% | 39.48 ± 3.1% | not timed | not timed | 712.80 ± 1.6% | | 1.00 | 1.00 | 17.98 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 14301.08 ± 4.2% | not timed | not timed | 5404.49 ± 1.6% | 15.34 ± 4.2% | not timed | not timed | 14182.23 ± 2.7% | | 1.01 | 2.65 | 932.57 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 27955.07 ± 2.1% | not timed | not timed | 21677.18 ± 1.7% | 29.10 ± 5.6% | not timed | not timed | 27761.77 ± 1.2% | | 1.01 | 1.29 | 960.71 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6556.64 ± 11.8% | not timed | not timed | 1136.58 ± 4.1% | 17.86 ± 1.7% | not timed | not timed | 6563.33 ± 2.6% | | 1.00 | 5.77 | 367.09 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 23836.09 ± 5.5% | not timed | not timed | 714.16 ± 2.4% | 18.78 ± 3.6% | not timed | not timed | 23963.39 ± 6.7% | | 0.99 | 33.38 | 1268.89 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 22222.94 ± 2.6% | not timed | not timed | 710.51 ± 5.7% | 16.32 ± 3.1% | not timed | not timed | 22161.69 ± 4.1% | | 1.00 | 31.28 | 1361.45 |
| imported/leipzig/tom-river | 2 | 16532.74 ± 2.1% | not timed | not timed | 17036.16 ± 2.4% | 51.76 ± 1.6% | not timed | not timed | 16393.44 ± 1.6% | | 1.01 | 0.97 | 319.41 |
| imported/leipzig/ing | 78424 | 699.42 ± 1.1% | not timed | not timed | 660.21 ± 2.2% | 42.38 ± 6.3% | not timed | not timed | 697.56 ± 0.9% | | 1.00 | 1.06 | 16.50 |
| imported/leipzig/ing-whitespace | 55248 | 2346.53 ± 13.5% | not timed | not timed | 2825.31 ± 2.9% | 32.14 ± 3.5% | not timed | not timed | 2346.76 ± 3.2% | | 1.00 | 0.83 | 73.00 |
| imported/leipzig/awyer-inn | 209 | 12671.87 ± 0.8% | not timed | not timed | 17361.03 ± 1.1% | 33.75 ± 7.5% | not timed | not timed | 12643.45 ± 0.7% | | 1.00 | 0.73 | 375.51 |
| imported/leipzig/quotes-bounded | 8886 | 2787.36 ± 1.2% | not timed | not timed | 3847.93 ± 1.1% | 56.22 ± 3.2% | not timed | not timed | 2789.38 ± 2.0% | | 1.00 | 0.72 | 49.58 |
| imported/leipzig/non-ascii-alternate | 2 | 62377.68 ± 2.8% | not timed | not timed | 24206.94 ± 1.1% | 80.97 ± 5.0% | not timed | not timed | 62096.32 ± 3.3% | | 1.00 | 2.58 | 770.34 |
| imported/leipzig/math-symbols | 69 | 4194.64 ± 6.1% | not timed | not timed | 702.25 ± 1.1% | 54.56 ± 2.8% | not timed | not timed | 4211.09 ± 5.4% | | 1.00 | 5.97 | 76.87 |
| imported/leipzig/bounded-strings-ending-z | 0 | 700.59 ± 1.0% | not timed | not timed | 700.38 ± 1.3% | 37.19 ± 0.8% | not timed | not timed | 700.22 ± 1.4% | | 1.00 | 1.00 | 18.84 |
| imported/lh3lh3-reb/uri | 17549 | 1249.08 ± 4.3% | not timed | not timed | 1468.90 ± 1.4% | 40.43 ± 4.1% | not timed | not timed | 1272.90 ± 3.1% | | 0.98 | 0.85 | 30.90 |
| imported/lh3lh3-reb/email | 15057 | 1957.10 ± 3.5% | not timed | not timed | 1426.35 ± 0.5% | 41.56 ± 3.8% | not timed | not timed | 1944.46 ± 3.0% | | 1.01 | 1.37 | 47.09 |
| imported/lh3lh3-reb/date | 668 | 1482.78 ± 2.8% | not timed | not timed | 1233.12 ± 2.9% | 68.97 ± 5.7% | not timed | not timed | 1502.25 ± 3.1% | | 0.99 | 1.20 | 21.50 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 915.35 ± 1.0% | not timed | not timed | 525.31 ± 0.6% | 21.66 ± 1.9% | not timed | not timed | 916.45 ± 1.0% | | 1.00 | 1.74 | 42.26 |
| imported/mariomka/email | 92 | 47910.20 ± 1.0% | not timed | not timed | 70205.94 ± 1.1% | 48.66 ± 6.4% | not timed | not timed | 48179.49 ± 24.5% | | 0.99 | 0.68 | 984.62 |
| imported/mariomka/uri | 5301 | 8172.66 ± 38.3% | not timed | not timed | 9092.84 ± 4.7% | 49.04 ± 12.5% | not timed | not timed | 8238.99 ± 5.0% | | 0.99 | 0.90 | 166.66 |
| imported/mariomka/ip | 5 | 2878.70 ± 2.7% | not timed | not timed | 2824.10 ± 0.8% | 32.14 ± 7.9% | not timed | not timed | 2885.39 ± 5.6% | | 1.00 | 1.02 | 89.58 |
| imported/rsc/no-exponential | 0 | 1099.84 ± 3.3% | not timed | not timed | 722.78 ± 37.0% | 34.53 ± 2.1% | not timed | not timed | 1140.16 ± 1.3% | | 0.96 | 1.52 | 31.85 |
| imported/rsc/literal | 1 | 4008.23 ± 9.7% | not timed | not timed | 2985.21 ± 0.1% | 325.22 ± 7.6% | not timed | not timed | 4029.10 ± 11.8% | | 0.99 | 1.34 | 12.32 |
| imported/rsc/not-literal | 2 | 1604.34 ± 5.8% | not timed | not timed | 1330.02 ± 0.4% | 75.74 ± 2.1% | not timed | not timed | 1586.70 ± 6.2% | | 1.01 | 1.21 | 21.18 |
| imported/rsc/match-class | 1 | 3053.18 ± 16.4% | not timed | not timed | 3047.51 ± 1.3% | 96.54 ± 2.6% | not timed | not timed | 3091.34 ± 1.3% | | 0.99 | 1.00 | 31.63 |
| imported/rsc/match-class-in-range | 1 | 3060.32 ± 23.1% | not timed | not timed | 4712.27 ± 1.1% | 99.52 ± 5.7% | not timed | not timed | 3103.11 ± 13.1% | | 0.99 | 0.65 | 30.75 |
| imported/rsc/match-class-unicode | 1 | 692.25 ± 3.0% | not timed | not timed | 637.15 ± 1.4% | 116.57 ± 6.2% | not timed | not timed | 689.60 ± 0.8% | | 1.00 | 1.09 | 5.94 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2255.88 ± 12.3% | not timed | not timed | 1720.49 ± 0.9% | 435.12 ± 26.5% | not timed | not timed | 2253.47 ± 1.2% | | 1.00 | 1.31 | 5.18 |
| imported/rsc/anchored-literal-long-non-match | 0 | 33786.53 ± 1.9% | not timed | not timed | 25822.23 ± 1.9% | 6673.54 ± 4.3% | not timed | not timed | 33585.32 ± 1.9% | | 1.01 | 1.31 | 5.06 |
| imported/rsc/anchored-literal-short-match | 4 | 1148.43 ± 47.8% | not timed | not timed | 933.09 ± 7.6% | 148.92 ± 9.1% | not timed | not timed | 1165.04 ± 3.6% | | 0.99 | 1.23 | 7.71 |
| imported/rsc/anchored-literal-long-match | 4 | 17347.43 ± 4.4% | not timed | not timed | 14022.99 ± 21.4% | 2216.75 ± 3.7% | not timed | not timed | 17298.52 ± 14.4% | | 1.00 | 1.24 | 7.83 |
| imported/rsc/one-pass-short | 17 | 761.07 ± 17.2% | not timed | not timed | 449.03 ± 2.2% | 48.88 ± 7.4% | not timed | not timed | 804.02 ± 1.4% | | 0.95 | 1.69 | 15.57 |
| imported/rsc/one-pass-short-not | 17 | 461.05 ± 4.0% | not timed | not timed | 463.48 ± 1.4% | 46.49 ± 18.2% | not timed | not timed | 458.15 ± 1.3% | | 1.01 | 0.99 | 9.92 |
| imported/rsc/one-pass-long-prefix | 26 | 772.84 ± 7.7% | not timed | not timed | 521.37 ± 4.0% | 185.10 ± 21.4% | not timed | not timed | 712.21 ± 1.3% | | 1.09 | 1.48 | 4.18 |
| imported/rsc/one-pass-long-prefix-not | 26 | 670.97 ± 4.0% | not timed | not timed | 531.01 ± 2.6% | 124.99 ± 6.7% | not timed | not timed | 787.26 ± 8.6% | | 0.85 | 1.26 | 5.37 |
| imported/rsc/long-needle1 | 31 | 86674.50 ± 17.5% | not timed | not timed | 66499.94 ± 1.6% | 5.76 ± 4.9% | not timed | not timed | 87392.57 ± 5.0% | | 0.99 | 1.30 | 15044.26 |
| imported/rsc/long-needle2 | 31 | 86502.44 ± 3.2% | not timed | not timed | 364.00 ± 4.7% | 5.94 ± 5.8% | not timed | not timed | 86880.92 ± 4.0% | | 1.00 | 237.65 | 14553.09 |
| imported/rsc/easy0-32 | 26 | 2933.85 ± 5.2% | not timed | not timed | 2793.02 ± 2.2% | 213.41 ± 31.3% | not timed | not timed | 2962.19 ± 3.2% | | 0.99 | 1.05 | 13.75 |
| imported/rsc/easy0-1k | 26 | 32594.64 ± 21.8% | not timed | not timed | 31274.74 ± 4.3% | 3502.89 ± 7.9% | not timed | not timed | 32843.06 ± 2.2% | | 0.99 | 1.04 | 9.31 |
| imported/rsc/easy0-32k | 26 | 82714.81 ± 5.7% | not timed | not timed | 64211.08 ± 5.9% | 38878.53 ± 50.2% | not timed | not timed | 83853.58 ± 8.8% | | 0.99 | 1.29 | 2.13 |
| imported/rsc/easy0-1mb | 26 | 95357.96 ± 4.3% | not timed | not timed | 66682.38 ± 29.0% | 98827.40 ± 24.0% | not timed | not timed | 95161.32 ± 2.7% | | 1.00 | 1.43 | 0.96 |
| imported/rsc/easy1-32 | 19 | 1215.16 ± 3.4% | not timed | not timed | 1199.17 ± 6.3% | 215.16 ± 12.6% | not timed | not timed | 1213.90 ± 7.2% | | 1.00 | 1.01 | 5.65 |
| imported/rsc/easy1-1k | 19 | 24745.78 ± 6.1% | not timed | not timed | 25419.60 ± 2.4% | 3617.91 ± 10.2% | not timed | not timed | 24653.59 ± 3.2% | | 1.00 | 0.97 | 6.84 |
| imported/rsc/easy1-32k | 19 | 783022.55 ± 1.3% | not timed | not timed | 847086.74 ± 0.8% | 42395.39 ± 21.8% | not timed | not timed | 780381.20 ± 6.5% | | 1.00 | 0.92 | 18.47 |
| imported/rsc/easy1-1mb | 19 | 25174075.45 ± 7.5% | not timed | not timed | 25909574.52 ± 1.4% | 97077.11 ± 6.9% | not timed | not timed | 24928772.24 ± 2.4% | | 1.01 | 0.97 | 259.32 |
| imported/rsc/medium-32 | 27 | 1078.54 ± 5.0% | not timed | not timed | 1141.75 ± 4.3% | 112.71 ± 7.7% | not timed | not timed | 1107.28 ± 1.4% | | 0.97 | 0.94 | 9.57 |
| imported/rsc/medium-1k | 27 | 19754.50 ± 1.3% | not timed | not timed | 20947.25 ± 1.4% | 114.30 ± 21.3% | not timed | not timed | 19742.66 ± 5.9% | | 1.00 | 0.94 | 172.83 |
| imported/rsc/medium-32k | 27 | 619391.78 ± 1.1% | not timed | not timed | 636848.54 ± 2.9% | 76.49 ± 1.8% | not timed | not timed | 619666.09 ± 2.4% | | 1.00 | 0.97 | 8098.15 |
| imported/rsc/medium-1mb | 27 | 19790930.40 ± 0.6% | not timed | not timed | 19714175.73 ± 0.9% | 78.72 ± 1.1% | not timed | not timed | 19730952.02 ± 1.7% | | 1.00 | 1.00 | 251408.88 |
| imported/rsc/hard-32 | 58 | 566.39 ± 7.8% | not timed | not timed | 518.50 ± 1.4% | 72.30 ± 3.2% | not timed | not timed | 567.17 ± 3.1% | | 1.00 | 1.09 | 7.83 |
| imported/rsc/hard-1k | 27 | 19371.30 ± 0.6% | not timed | not timed | 17865.32 ± 1.5% | 60.38 ± 2.0% | not timed | not timed | 19391.15 ± 1.1% | | 1.00 | 1.08 | 320.81 |
| imported/rsc/hard-32k | 27 | 611420.01 ± 1.6% | not timed | not timed | 619555.64 ± 10.9% | 48.47 ± 0.8% | not timed | not timed | 611590.44 ± 1.1% | | 1.00 | 0.99 | 12613.94 |
| imported/rsc/hard-1mb | 51 | 11211955.73 ± 5.5% | not timed | not timed | 10444066.40 ± 4.2% | 48.52 ± 2.8% | not timed | not timed | 11198231.13 ± 6.0% | | 1.00 | 1.07 | 231087.52 |
| imported/rsc/reallyhard0-32 | 58 | 383.12 ± 2.6% | not timed | not timed | 344.77 ± 2.7% | 74.46 ± 4.5% | not timed | not timed | 384.02 ± 3.2% | | 1.00 | 1.11 | 5.15 |
| imported/rsc/reallyhard0-1k | 27 | 700.47 ± 5.1% | not timed | not timed | 696.28 ± 13.9% | 60.03 ± 53.0% | not timed | not timed | 700.87 ± 10.3% | | 1.00 | 1.01 | 11.67 |
| imported/rsc/reallyhard0-32k | 27 | 713.51 ± 0.6% | not timed | not timed | 713.62 ± 2.9% | 48.77 ± 23.6% | not timed | not timed | 714.62 ± 1.0% | | 1.00 | 1.00 | 14.63 |
| imported/rsc/reallyhard0-1mb | 51 | 716.07 ± 0.7% | not timed | not timed | 716.05 ± 1.7% | 48.90 ± 33.7% | not timed | not timed | 712.92 ± 1.1% | | 1.00 | 1.00 | 14.64 |
| imported/rsc/reallyreallyhard0-32 | 47 | 447.11 ± 2.7% | not timed | not timed | 271.51 ± 0.9% | 91.57 ± 6.7% | not timed | not timed | 439.98 ± 18.9% | | 1.02 | 1.65 | 4.88 |
| imported/rsc/reallyreallyhard0-1k | 16 | 11207.74 ± 1.3% | not timed | not timed | 10800.60 ± 11.1% | 50.28 ± 3.2% | not timed | not timed | 11239.02 ± 4.3% | | 1.00 | 1.04 | 222.92 |
| imported/rsc/reallyreallyhard0-32k | 16 | 72920.70 ± 5.8% | not timed | not timed | 57718.61 ± 0.6% | 39.49 ± 1.8% | not timed | not timed | 73384.03 ± 0.6% | | 0.99 | 1.26 | 1846.63 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 84213.89 ± 0.6% | not timed | not timed | 66483.69 ± 0.9% | 39.92 ± 0.4% | not timed | not timed | 84148.09 ± 1.3% | | 1.00 | 1.27 | 2109.81 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 428.16 ± 1.2% | not timed | not timed | 276.08 ± 2.6% | 93.75 ± 11.3% | not timed | not timed | 422.60 ± 9.6% | | 1.01 | 1.55 | 4.57 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 8709.88 ± 6.6% | not timed | not timed | 10796.02 ± 11.5% | 49.97 ± 2.1% | not timed | not timed | 8750.73 ± 9.0% | | 1.00 | 0.81 | 174.31 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 69870.79 ± 2.3% | not timed | not timed | 57832.13 ± 0.3% | 39.60 ± 13.9% | not timed | not timed | 70113.74 ± 76.9% | | 1.00 | 1.21 | 1764.52 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 83651.27 ± 1.9% | not timed | not timed | 66093.56 ± 0.9% | 39.83 ± 0.8% | not timed | not timed | 83009.90 ± 7.8% | | 1.01 | 1.27 | 2099.97 |
| imported/sherlock/name-sherlock | 776 | 67110.80 ± 2.7% | not timed | not timed | 52376.64 ± 0.9% | 15649.43 ± 11.4% | not timed | not timed | 67055.31 ± 3.0% | | 1.00 | 1.28 | 4.29 |
| imported/sherlock/name-holmes | 2766 | 41085.46 ± 3.8% | not timed | not timed | 35855.38 ± 2.8% | 4933.86 ± 11.8% | not timed | not timed | 41268.97 ± 2.6% | | 1.00 | 1.15 | 8.33 |
| imported/sherlock/name-sherlock-holmes | 1365 | 67733.84 ± 3.3% | not timed | not timed | 53449.47 ± 4.3% | 12485.66 ± 9.2% | not timed | not timed | 67639.11 ± 8.6% | | 1.00 | 1.27 | 5.42 |
| imported/sherlock/name-sherlock-casei | 816 | 65006.41 ± 1.9% | not timed | not timed | 14432.81 ± 1.3% | 51.70 ± 2.0% | not timed | not timed | 65690.68 ± 1.3% | | 0.99 | 4.50 | 1257.31 |
| imported/sherlock/name-holmes-casei | 2802 | 32630.41 ± 1.5% | not timed | not timed | 8972.60 ± 1.4% | 63.12 ± 28.3% | not timed | not timed | 32469.73 ± 2.7% | | 1.00 | 3.64 | 516.93 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 53817.06 ± 2.4% | not timed | not timed | 13971.49 ± 5.8% | 51.40 ± 2.7% | not timed | not timed | 53638.21 ± 1.5% | | 1.00 | 3.85 | 1046.99 |
| imported/sherlock/name-whitespace | 1461 | 35821.92 ± 3.3% | not timed | not timed | 37166.03 ± 1.5% | 11777.28 ± 24.0% | not timed | not timed | 36316.02 ± 2.7% | | 0.99 | 0.96 | 3.04 |
| imported/sherlock/name-alt1 | 1142 | 41143.22 ± 3.3% | not timed | not timed | 44532.98 ± 2.3% | 6594.21 ± 22.4% | not timed | not timed | 40997.79 ± 28.7% | | 1.00 | 0.92 | 6.24 |
| imported/sherlock/name-alt2 | 3542 | 23548.67 ± 3.2% | not timed | not timed | 12128.31 ± 2.0% | 53.68 ± 0.9% | not timed | not timed | 23408.62 ± 2.0% | | 1.01 | 1.94 | 438.70 |
| imported/sherlock/name-alt3 | 4507 | 14932.08 ± 4.0% | not timed | not timed | 11069.02 ± 2.4% | 16.47 ± 1.5% | not timed | not timed | 14915.43 ± 5.7% | | 1.00 | 1.35 | 906.75 |
| imported/sherlock/name-alt3-casei | 4593 | 2444.61 ± 9.1% | not timed | not timed | 1661.17 ± 24.5% | 10.58 ± 13.7% | not timed | not timed | 2466.60 ± 15.2% | | 0.99 | 1.47 | 231.11 |
| imported/sherlock/name-alt4 | 3686 | 12453.23 ± 8.4% | not timed | not timed | 9508.41 ± 7.4% | 53.83 ± 3.7% | not timed | not timed | 12553.52 ± 3.7% | | 0.99 | 1.31 | 231.35 |
| imported/sherlock/name-alt4-casei | 4254 | 6916.49 ± 3.7% | not timed | not timed | 5074.06 ± 2.8% | 31.42 ± 26.4% | not timed | not timed | 6879.40 ± 1.9% | | 1.01 | 1.36 | 220.12 |
| imported/sherlock/name-alt5 | 4028 | 19094.42 ± 1.1% | not timed | not timed | 11681.45 ± 2.0% | 37.97 ± 2.7% | not timed | not timed | 18959.49 ± 2.1% | | 1.01 | 1.63 | 502.86 |
| imported/sherlock/name-alt5-casei | 4104 | 9204.56 ± 1.9% | not timed | not timed | 3774.88 ± 1.3% | 23.01 ± 1.8% | not timed | not timed | 9242.37 ± 2.1% | | 1.00 | 2.44 | 400.02 |
| imported/sherlock/no-match-uncommon | 0 | 90279.58 ± 4.4% | not timed | not timed | 89696.79 ± 1.2% | 78050.74 ± 1.3% | not timed | not timed | 90210.85 ± 5.1% | | 1.00 | 1.01 | 1.16 |
| imported/sherlock/no-match-common | 0 | 88290.64 ± 0.7% | not timed | not timed | 89378.25 ± 2.2% | 2355.61 ± 5.1% | not timed | not timed | 88845.00 ± 1.0% | | 0.99 | 0.99 | 37.48 |
| imported/sherlock/no-match-really-common | 0 | 73180.55 ± 1.9% | not timed | not timed | 66766.03 ± 17.7% | 2356.23 ± 0.6% | not timed | not timed | 72660.40 ± 8.2% | | 1.01 | 1.10 | 31.06 |
| imported/sherlock/the-lower | 21654 | 3949.52 ± 5.4% | not timed | not timed | 3871.64 ± 4.7% | 373.24 ± 17.0% | not timed | not timed | 4050.45 ± 4.8% | | 0.98 | 1.02 | 10.58 |
| imported/sherlock/the-upper | 2223 | 30845.29 ± 6.6% | not timed | not timed | 33174.35 ± 1.8% | 4171.68 ± 18.2% | not timed | not timed | 30849.20 ± 6.7% | | 1.00 | 0.93 | 7.39 |
| imported/sherlock/the-casei | 23961 | 3498.44 ± 3.7% | not timed | not timed | 1612.62 ± 3.3% | 58.42 ± 19.2% | not timed | not timed | 3490.94 ± 1.9% | | 1.00 | 2.17 | 59.88 |
| imported/sherlock/everything-greedy | 581881 | 369.26 ± 6.1% | not timed | not timed | 218.72 ± 0.7% | 46.16 ± 36.4% | not timed | not timed | 369.61 ± 5.6% | | 1.00 | 1.69 | 8.00 |
| imported/sherlock/everything-greedy-nl | 594933 | 595.35 ± 1.6% | not timed | not timed | 290.26 ± 0.7% | 52.59 ± 3.2% | not timed | not timed | 595.95 ± 0.9% | | 1.00 | 2.05 | 11.32 |
| imported/sherlock/letters | 447175 | 89.39 ± 2.9% | not timed | not timed | 44.89 ± 0.3% | 8.70 ± 43.3% | not timed | not timed | 89.85 ± 1.2% | | 0.99 | 1.99 | 10.27 |
| imported/sherlock/letters-upper | 14180 | 533.50 ± 2.9% | not timed | not timed | 430.12 ± 3.5% | 42.90 ± 40.9% | not timed | not timed | 535.88 ± 4.8% | | 1.00 | 1.24 | 12.44 |
| imported/sherlock/letters-lower | 432995 | 89.16 ± 37.3% | not timed | not timed | 44.11 ± 0.9% | 8.34 ± 6.9% | not timed | not timed | 87.47 ± 1.5% | | 1.02 | 2.02 | 10.70 |
| imported/sherlock/words | 447639 | 152.11 ± 2.1% | not timed | not timed | 105.70 ± 8.8% | 20.32 ± 10.5% | not timed | not timed | 152.68 ± 8.3% | | 1.00 | 1.44 | 7.49 |
| imported/sherlock/before-holmes | 4073 | 17067.27 ± 1.3% | not timed | not timed | 16328.08 ± 1.5% | 36.94 ± 1.2% | not timed | not timed | 17170.59 ± 11.9% | | 0.99 | 1.05 | 462.05 |
| imported/sherlock/before-after-holmes | 2593 | 16503.76 ± 2.7% | not timed | not timed | 19011.77 ± 2.3% | 36.52 ± 2.9% | not timed | not timed | 16866.13 ± 2.5% | | 0.98 | 0.87 | 451.95 |
| imported/sherlock/holmes-cochar-watson | 150 | 11826.06 ± 35.0% | not timed | not timed | 9622.29 ± 3.7% | 52.52 ± 7.0% | not timed | not timed | 11831.37 ± 5.1% | | 1.00 | 1.23 | 225.18 |
| imported/sherlock/holmes-coword-watson | 14309 | 1488.82 ± 1.1% | not timed | not timed | 1466.01 ± 0.6% | 10.93 ± 0.7% | not timed | not timed | 1491.18 ± 1.0% | | 1.00 | 1.02 | 136.26 |
| imported/sherlock/quotes | 14437 | 1786.55 ± 1.6% | not timed | not timed | 2827.96 ± 1.3% | 52.80 ± 1.4% | not timed | not timed | 1783.79 ± 0.5% | | 1.00 | 0.63 | 33.84 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 44486.80 ± 0.6% | not timed | not timed | 39312.59 ± 16.5% | 59.33 ± 0.6% | not timed | not timed | 44538.46 ± 1.8% | | 1.00 | 1.13 | 749.87 |
| imported/sherlock/word-ending-n | 35297 | 542.82 ± 1.1% | not timed | not timed | 475.06 ± 0.9% | 37.13 ± 15.8% | not timed | not timed | 545.38 ± 2.9% | | 1.00 | 1.14 | 14.62 |
| imported/sherlock/repeated-class-negation | 2130 | 21489.34 ± 3.3% | not timed | not timed | 22548.42 ± 2.4% | 15.17 ± 13.8% | not timed | not timed | 21463.80 ± 6.1% | | 1.00 | 0.95 | 1416.18 |
| imported/sherlock/ing-suffix | 20547 | 669.48 ± 0.5% | not timed | not timed | 590.10 ± 2.0% | 41.98 ± 17.6% | not timed | not timed | 670.49 ± 3.3% | | 1.00 | 1.13 | 15.95 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 2059.85 ± 2.1% | not timed | not timed | 3590.30 ± 2.2% | 31.35 ± 1.9% | not timed | not timed | 2059.76 ± 1.5% | | 1.00 | 0.57 | 65.69 |
| opt/accelerate/whole-line | 239963 | 639.27 ± 4.7% | not timed | not timed | 498.93 ± 1.8% | 129.36 ± 23.8% | not timed | not timed | 642.83 ± 8.9% | | 0.99 | 1.28 | 4.94 |
| opt/accelerate/non-dna | 16745 | 581.31 ± 2.5% | not timed | not timed | 554.65 ± 1.6% | 43.18 ± 26.3% | not timed | not timed | 577.22 ± 2.1% | | 1.01 | 1.05 | 13.46 |
| opt/backtrack/words-english | 40536 | 180.81 ± 3.2% | not timed | not timed | 139.96 ± 0.7% | 30.61 ± 13.3% | not timed | not timed | 180.13 ± 16.7% | | 1.00 | 1.29 | 5.91 |
| opt/fixed-length/too-small-ascii | 0 | 1661.86 ± 9.6% | not timed | not timed | 1038.89 ± 11.2% | 161.48 ± 12.2% | not timed | not timed | 1659.40 ± 10.9% | | 1.00 | 1.60 | 10.29 |
| opt/fixed-length/too-big-ascii | 0 | 17449.98 ± 12.4% | not timed | not timed | 8803.90 ± 12.6% | 208.56 ± 5.4% | not timed | not timed | 17543.43 ± 40.3% | | 0.99 | 1.98 | 83.67 |
| opt/fixed-length/go33484-1 | 0 | 3152001.12 ± 32.7% | not timed | not timed | 1681405.75 ± 11.7% | 121202.52 ± 2.2% | not timed | not timed | 3431912.09 ± 4.3% | | 0.92 | 1.87 | 26.01 |
| opt/fixed-length/go33484-2 | 0 | 3392609.92 ± 2.1% | not timed | not timed | 1672188.86 ± 4.5% | 44686.39 ± 5.8% | not timed | not timed | 3398520.32 ± 4.2% | | 1.00 | 2.03 | 75.92 |
| opt/fixed-length/go33484-3 | 0 | 343193.91 ± 2.7% | not timed | not timed | 168379.54 ± 1.0% | 1287.05 ± 0.9% | not timed | not timed | 342525.80 ± 2.6% | | 1.00 | 2.04 | 266.65 |
| opt/literal-alt/one-pattern | 1 | 751.48 ± 1.2% | not timed | not timed | 702.65 ± 0.8% | 0.62 ± 1.7% | not timed | not timed | 742.86 ± 1.1% | | 1.01 | 1.07 | 1212.73 |
| opt/onepass/fn-predicate | 916 | 598.63 ± 3.5% | not timed | not timed | 513.85 ± 2.3% | 287.41 ± 15.4% | not timed | not timed | 600.11 ± 4.0% | | 1.00 | 1.16 | 2.08 |
| opt/onepass/first-three-words-english | 35128 | 228.66 ± 10.2% | not timed | not timed | 306.03 ± 3.3% | 110.85 ± 15.0% | not timed | not timed | 226.60 ± 20.2% | | 1.01 | 0.75 | 2.06 |
| opt/prefilter/literal-english | 1 | 88749.99 ± 6.2% | not timed | not timed | 67723.27 ± 1.3% | 34981.67 ± 0.5% | not timed | not timed | 89374.91 ± 2.9% | | 0.99 | 1.31 | 2.54 |
| opt/prefilter/literal-casei-english | 1 | 68921.16 ± 10.0% | not timed | not timed | 18140.86 ± 4.3% | 50.90 ± 8.3% | not timed | not timed | 68567.66 ± 3.3% | | 1.01 | 3.80 | 1353.96 |
| opt/prefilter/literal-russian | 1 | 88094.84 ± 3.3% | not timed | not timed | 66495.68 ± 2.4% | 4133.81 ± 4.7% | not timed | not timed | 87887.38 ± 4.5% | | 1.00 | 1.32 | 21.31 |
| opt/prefilter/literal-casei-russian | 1 | 36199.04 ± 2.4% | not timed | not timed | 12968.79 ± 4.1% | 55.74 ± 40.7% | not timed | not timed | 36076.97 ± 2.1% | | 1.00 | 2.79 | 649.41 |
| opt/prefilter/rust-functions | 948 | 19717.52 ± 10.1% | not timed | not timed | 15628.84 ± 9.8% | 2354.89 ± 12.9% | not timed | not timed | 19844.77 ± 2.5% | | 0.99 | 1.26 | 8.37 |
| opt/reverse-anchored/word-end | 1 | 49745749.04 ± 2.0% | not timed | not timed | 36025470.59 ± 10.1% | 81.42 ± 49.0% | not timed | not timed | 49622965.55 ± 7.8% | | 1.00 | 1.38 | 610971.03 |
| opt/reverse-inner/holmes | 2593 | 16684.76 ± 3.7% | not timed | not timed | 18817.81 ± 2.9% | 37.18 ± 2.1% | not timed | not timed | 17025.02 ± 2.3% | | 0.98 | 0.89 | 448.75 |
| opt/reverse-inner/email | 47 | 90265.04 ± 2.2% | not timed | not timed | 96764.92 ± 2.3% | 47.88 ± 10.6% | not timed | not timed | 85115.08 ± 29.3% | | 1.06 | 0.93 | 1885.11 |
| opt/reverse-inner/factored-prefix | 3542 | 699.11 ± 0.7% | not timed | not timed | 687.53 ± 1.1% | 19.50 ± 3.8% | not timed | not timed | 697.06 ± 2.5% | | 1.00 | 1.02 | 35.85 |
| opt/reverse-inner/no-quadratic-backward | 0 | 32452.91 ± 4.9% | not timed | not timed | 709.30 ± 1.6% | 114.52 ± 16.1% | not timed | not timed | 33146.70 ± 2.6% | | 0.98 | 45.75 | 283.39 |
| opt/reverse-inner/no-quadratic-forward | 0 | 819.98 ± 28.7% | not timed | not timed | 327.28 ± 7.4% | 38.49 ± 34.4% | not timed | not timed | 828.90 ± 10.3% | | 0.99 | 2.51 | 21.31 |
| opt/reverse-suffix/holmes | 4073 | 17253.40 ± 2.8% | not timed | not timed | 16560.87 ± 4.1% | 37.01 ± 30.9% | not timed | not timed | 17324.66 ± 3.8% | | 1.00 | 1.04 | 466.21 |
| opt/reverse-suffix/no-quadratic | 0 | 32678.97 ± 3.2% | not timed | not timed | 710.42 ± 1.5% | 118.66 ± 8.0% | not timed | not timed | 32532.34 ± 3.8% | | 1.00 | 46.00 | 275.40 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 259.57 ± 9.5% | not timed | not timed | 269.43 ± 1.9% | 24.36 ± 7.9% | not timed | not timed | 239.72 ± 32.5% | | 1.08 | 0.96 | 10.65 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 267.06 ± 14.1% | not timed | not timed | 260.33 ± 1.5% | 23.77 ± 28.6% | not timed | not timed | 262.97 ± 23.8% | | 1.02 | 1.03 | 11.23 |
| reported/i1095-word-repetition/unicode-search | 512 | 347.83 ± 13.8% | not timed | not timed | 0.81 ± 38.2% | 166.65 ± 2.8% | not timed | not timed | 347.08 ± 14.8% | | 1.00 | 426.93 | 2.09 |
| reported/i1095-word-repetition/ascii-search | 256 | 377.23 ± 5.9% | not timed | not timed | 360.52 ± 0.9% | 157.41 ± 1.6% | not timed | not timed | 377.10 ± 1.3% | | 1.00 | 1.05 | 2.40 |
| reported/i13-subset-regex/original-ascii | 4094 | 13934.93 ± 3.1% | not timed | not timed | 5417.57 ± 3.4% | 14.66 ± 5.0% | not timed | not timed | 13954.71 ± 2.2% | | 1.00 | 2.57 | 950.68 |
| reported/i13-subset-regex/original-unicode | 4094 | 14069.61 ± 1.6% | not timed | not timed | 293.17 ± 2.5% | 14.99 ± 2.3% | not timed | not timed | 14154.49 ± 0.9% | | 0.99 | 47.99 | 938.37 |
| reported/i13-subset-regex/big-ascii | 1955 | 13189.88 ± 3.0% | not timed | not timed | 74.73 ± 3.8% | 12.82 ± 3.0% | not timed | not timed | 13129.62 ± 2.2% | | 1.00 | 176.50 | 1029.02 |
| reported/i13-subset-regex/big-unicode | 1955 | 13137.66 ± 1.7% | not timed | not timed | 13.67 ± 55.7% | 12.91 ± 6.9% | not timed | not timed | 13074.38 ± 3.3% | | 1.00 | 961.17 | 1017.60 |
| reported/i13-subset-regex/huge-ascii | 55 | 11950.78 ± 4.1% | not timed | not timed | 13.09 ± 1.9% | 11.89 ± 3.1% | not timed | not timed | 11819.98 ± 32.2% | | 1.01 | 912.73 | 1005.33 |
| reported/i13-subset-regex/huge-unicode | 55 | 11766.62 ± 25.2% | not timed | not timed | 12.40 ± 0.6% | 11.76 ± 3.2% | not timed | not timed | 11785.13 ± 1.3% | | 1.00 | 948.60 | 1000.94 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 9.79 ± 1.2% | not timed | not timed | 12.94 ± 0.9% | 11.60 ± 3.8% | not timed | not timed | 9.67 ± 1.7% | | 1.01 | 0.76 | 0.84 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 10.52 ± 5.1% | not timed | not timed | 13.43 ± 6.4% | 12.46 ± 2.8% | not timed | not timed | 10.50 ± 1.3% | | 1.00 | 0.78 | 0.84 |
| reported/i787-keywords/ascii | 5674 | 703.37 ± 3.3% | not timed | not timed | 218.10 ± 5.4% | 10.54 ± 25.5% | not timed | not timed | 705.32 ± 4.6% | | 1.00 | 3.22 | 66.70 |
| reported/i787-keywords/opt-ascii | 5674 | 674.10 ± 16.1% | not timed | not timed | 344.37 ± 2.9% | 17.10 ± 13.2% | not timed | not timed | 675.99 ± 5.2% | | 1.00 | 1.96 | 39.43 |
| slow/quadratic-regex-1x | 100 | 10.62 ± 4.7% | not timed | not timed | 8.36 ± 12.8% | 0.08 ± 5.5% | not timed | not timed | 10.55 ± 5.5% | | 1.01 | 1.27 | 130.80 |
| slow/quadratic-regex-2x | 199 | 4.66 ± 5.0% | not timed | not timed | 4.10 ± 14.9% | 0.02 ± 11.3% | not timed | not timed | 4.59 ± 2.7% | | 1.02 | 1.14 | 229.40 |
| slow/quadratic-haystack-1x | 100 | 41.10 ± 4.5% | not timed | not timed | 17.32 ± 20.7% | 1.54 ± 7.6% | not timed | not timed | 42.20 ± 17.6% | | 0.97 | 2.37 | 26.69 |
| slow/quadratic-haystack-2x | 200 | 38.38 ± 5.5% | not timed | not timed | 8.00 ± 5.5% | 0.81 ± 4.8% | not timed | not timed | 38.89 ± 4.8% | | 0.99 | 4.80 | 47.55 |
| unicode/codepoints/any-one | 1112064 | 498.55 ± 3.9% | not timed | not timed | 377.00 ± 3.5% | 29.93 ± 21.4% | not timed | not timed | 498.34 ± 12.1% | | 1.00 | 1.32 | 16.66 |
| unicode/codepoints/any-all | 4382592 | 354.53 ± 1.8% | not timed | not timed | 348.68 ± 6.8% | 184.30 ± 3.9% | not timed | not timed | 350.69 ± 3.1% | | 1.01 | 1.02 | 1.92 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.67 ± 2.7% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 715.77 ± 1.0% | not timed | not timed | 714.77 ± 2.1% | 225.34 ± 1.2% | not timed | not timed | 715.71 ± 16.5% | | 1.00 | 1.00 | 3.18 |
| unicode/overlapping-words/ascii | 6156 | 58.24 ± 3.0% | not timed | not timed | 57.35 ± 2.2% | 6.07 ± 6.5% | not timed | not timed | 59.10 ± 5.9% | | 0.99 | 1.02 | 9.60 |
| unicode/overlapping-words/english | 6156 | 34.33 ± 12.0% | not timed | not timed | 7.00 ± 7.1% | 3.79 ± 8.7% | not timed | not timed | 33.69 ± 24.7% | | 1.02 | 4.90 | 9.05 |
| unicode/overlapping-words/russian | 5710 | 14.91 ± 2.3% | not timed | not timed | 6.31 ± 3.6% | 9.62 ± 7.1% | not timed | not timed | 14.67 ± 5.9% | | 1.02 | 2.36 | 1.55 |
| unicode/word/boundary-any-english | 450561 | 171.08 ± 11.6% | not timed | not timed | 109.34 ± 4.2% | 20.07 ± 13.8% | not timed | not timed | 165.75 ± 4.9% | | 1.03 | 1.56 | 8.53 |
| unicode/word/boundary-long-english | 3466 | 721.30 ± 4.1% | not timed | not timed | 704.66 ± 3.5% | 50.24 ± 4.7% | not timed | not timed | 723.24 ± 4.7% | | 1.00 | 1.02 | 14.36 |
| unicode/word/around-holmes-english | 27 | 84241.07 ± 5.3% | not timed | not timed | 66166.89 ± 4.0% | 34.31 ± 7.2% | not timed | not timed | 86324.72 ± 4.3% | | 0.98 | 1.27 | 2455.13 |
| wild/bibleref/long | 874 | 703.55 ± 5.4% | not timed | not timed | 712.16 ± 2.1% | 11.57 ± 6.7% | not timed | not timed | 705.45 ± 2.8% | | 1.00 | 0.99 | 60.79 |
| wild/bibleref/short | 30 | 37.64 ± 4.4% | not timed | not timed | 47.93 ± 6.0% | 23.22 ± 18.9% | not timed | not timed | 38.70 ± 1.8% | | 0.97 | 0.79 | 1.62 |
| wild/bibleref/line | 874 | 729.37 ± 4.4% | not timed | not timed | 356.59 ± 3.2% | 14.02 ± 5.7% | not timed | not timed | 727.38 ± 4.4% | | 1.00 | 2.05 | 52.02 |
| wild/caddy/caddy | 6 | 630.80 ± 4.7% | not timed | not timed | 355.38 ± 4.0% | 105.59 ± 13.3% | not timed | not timed | 639.50 ± 7.6% | | 0.99 | 1.77 | 5.97 |
| wild/dot-star-capture/rust-src-tools | 6 | 2096.16 ± 2.1% | not timed | not timed | 481.63 ± 3.5% | 23.43 ± 1.0% | not timed | not timed | 2118.16 ± 2.8% | | 0.99 | 4.35 | 89.47 |
| wild/ruff/noqa | 84 | 682.12 ± 5.4% | not timed | not timed | 681.70 ± 18.0% | 31.20 ± 4.6% | not timed | not timed | 684.89 ± 14.0% | | 1.00 | 1.00 | 21.86 |
| wild/ruff/unnecessary-coding-comment | 16 | 1352.90 ± 5.2% | not timed | not timed | 902.34 ± 3.0% | 199.10 ± 17.9% | not timed | not timed | 1332.37 ± 5.2% | | 1.02 | 1.50 | 6.80 |
| wild/ruff/string-quote-prefix | 2972 | 2070.62 ± 5.8% | not timed | not timed | 789.09 ± 29.9% | 454.60 ± 33.6% | not timed | not timed | 2057.90 ± 23.7% | | 1.01 | 2.62 | 4.55 |
| wild/ruff/space-around-operator | 1224378 | 322.70 ± 6.9% | not timed | not timed | 284.76 ± 15.0% | 27.31 ± 5.1% | not timed | not timed | 311.44 ± 5.8% | | 1.04 | 1.13 | 11.82 |
| wild/ruff/shebang | 282 | 1430.99 ± 6.8% | not timed | not timed | 540.55 ± 4.7% | 162.92 ± 19.8% | not timed | not timed | 1418.23 ± 4.3% | | 1.01 | 2.65 | 8.78 |
| wild/rustsec-cargo-audit/original-unix | 471 | 30619.01 ± 3.7% | not timed | not timed | 33969.06 ± 4.2% | 12432.80 ± 3.4% | not timed | not timed | 30796.05 ± 7.2% | | 0.99 | 0.90 | 2.46 |
| wild/rustsec-cargo-audit/original-windows | 462 | 29535.40 ± 2.9% | not timed | not timed | 31598.47 ± 3.4% | 11628.51 ± 5.3% | not timed | not timed | 28772.38 ± 4.8% | | 1.03 | 0.93 | 2.54 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 29825.31 ± 4.0% | not timed | not timed | 32865.17 ± 6.9% | 11681.68 ± 5.5% | not timed | not timed | 29613.51 ± 7.0% | | 1.01 | 0.91 | 2.55 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 26664.40 ± 5.8% | not timed | not timed | 32341.53 ± 2.6% | 11652.51 ± 24.0% | not timed | not timed | 26519.52 ± 3.3% | | 1.01 | 0.82 | 2.29 |
| wild/url/search | 234965 | 564.74 ± 4.5% | not timed | not timed | 88.75 ± 2.8% | 3.66 ± 2.9% | not timed | not timed | 570.10 ± 3.1% | | 0.99 | 6.36 | 154.25 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.04 ± 24.1% | not timed | not timed | 0.01 ± 43.6% | 0.01 ± 13.8% | not timed | not timed | 0.04 ± 10.6% | | 0.97 | 2.76 | 3.97 |
| dictionary/compile/english-15 | 1 | 0.46 ± 3.4% | not timed | not timed | 0.11 ± 0.9% | 0.16 ± 16.6% | not timed | not timed | 0.44 ± 12.6% | | 1.04 | 4.07 | 2.89 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.38 ± 2.9% | not timed | not timed | 0.03 ± 6.9% | 50.35 ± 4.7% | not timed | not timed | 0.38 ± 8.8% | | 1.00 | 12.31 | 0.0075 |
| reported/i1095-word-repetition/ascii-compile | 1 | 59.08 ± 4.3% | not timed | not timed | 19.91 ± 1.1% | 85.43 ± 5.5% | not timed | not timed | 59.65 ± 3.6% | | 0.99 | 2.97 | 0.69 |
| reported/i787-keywords/compile | 1 | 51.04 ± 5.2% | not timed | not timed | 3.25 ± 4.2% | 25.85 ± 39.0% | not timed | not timed | 53.32 ± 6.5% | | 0.96 | 15.70 | 1.97 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 637.28 ± 15.9% | not timed | not timed | 193.01 ± 4.8% | 833.09 ± 10.6% | not timed | not timed | 672.53 ± 5.7% | | 0.95 | 3.30 | 0.76 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 76.36 ± 4.4% | not timed | not timed | 7.12 ± 1.8% | 64.09 ± 20.7% | not timed | not timed | 77.29 ± 7.3% | | 0.99 | 10.72 | 1.19 |
| unicode/compile/one-letter | 53 | 10.62 ± 11.0% | not timed | not timed | 7.97 ± 23.3% | 94.04 ± 5.9% | not timed | not timed | 10.71 ± 14.3% | | 0.99 | 1.33 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.58 ± 9.6% | not timed | not timed | 0.17 ± 3.6% | 87.98 ± 7.3% | not timed | not timed | 1.67 ± 8.9% | | 0.95 | 9.28 | 0.0180 |
| unicode/compile/fifty-letters-ascii | 1 | 322.11 ± 9.4% | not timed | not timed | 84.70 ± 2.9% | 280.26 ± 18.6% | not timed | not timed | 318.26 ± 5.3% | | 1.01 | 3.80 | 1.15 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 611.24 ± 14.8% | not timed | not timed | 62.72 ± 4.0% | 986.48 ± 9.0% | not timed | not timed | 675.41 ± 17.5% | | 0.90 | 9.75 | 0.62 |
| unicode/compile/match-every-line-ascii | 4 | 1159.96 ± 14.7% | not timed | not timed | 217.54 ± 1.8% | 983.26 ± 8.6% | not timed | not timed | 1162.20 ± 5.1% | | 1.00 | 5.33 | 1.18 |
| unicode/compile/negated-class-matches-codepoint | 1 | 557.93 ± 13.6% | not timed | not timed | 68.81 ± 6.0% | 1884.05 ± 9.1% | not timed | not timed | 609.22 ± 5.0% | | 0.92 | 8.11 | 0.30 |
| wild/bibleref/compile | 3 | 9.63 ± 8.3% | not timed | not timed | 3.30 ± 2.2% | 45.98 ± 11.5% | not timed | not timed | 9.64 ± 3.0% | | 1.00 | 2.92 | 0.21 |
| wild/url/compile | 1 | 0.88 ± 7.2% | not timed | not timed | 0.23 ± 2.5% | 0.63 ± 10.5% | not timed | not timed | 0.93 ± 6.1% | | 0.95 | 3.79 | 1.39 |

