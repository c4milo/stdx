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
| literal: a word | 217 | 36501.53 ± 0.2% | 11945.78 ± 0.2% | 38.26 ± 2.9% | 32763.81 ± 0.2% | 12877.37 ± 3.6% | 14.80 ± 0.1% | 113.24 ± 0.8% | 36475.20 ± 0.2% | 3.06 | 1.00 | 1.11 | 2.83 |
| literal: a word that is not there | 0 | 42627.68 ± 0.2% | 10576.67 ± 1.1% | 38.49 ± 0.8% | 36307.96 ± 0.3% | 40503.64 ± 1.9% | 14.37 ± 0.1% | 109.33 ± 0.7% | 42631.63 ± 9.5% | 4.03 | 1.00 | 1.17 | 1.05 |
| literal: one of four words | 661 | 13783.95 ± 0.6% | 1811.30 ± 0.2% | 20.20 ± 0.4% | 9703.51 ± 0.4% | 29.15 ± 1.1% | 4.31 ± 1.9% | 8.60 ± 1.6% | 13774.38 ± 1.2% | 7.61 | 1.00 | 1.42 | 472.80 |
| literal: a word in any case | 217 | 30952.03 ± 0.3% | 1939.11 ± 0.2% | 26.95 ± 0.2% | 10055.51 ± 0.3% | 58.62 ± 0.3% | refused | differs | 30937.87 ± 0.5% | 15.96 | 1.00 | 3.08 | 528.05 |
| literal: an href attribute | 33 | 28801.25 ± 0.5% | 648.84 ± 0.4% | 34.37 ± 0.4% | 29322.23 ± 0.6% | 2613.86 ± 1.0% | 10.58 ± 0.1% | 95.49 ± 0.8% | 28861.10 ± 0.1% | 44.39 | 1.00 | 0.98 | 11.02 |
| literal: a word, second text | 123 | 36418.39 ± 0.3% | 4921.94 ± 0.4% | 37.46 ± 0.7% | 31744.38 ± 0.2% | 9094.37 ± 8.5% | 19.16 ± 0.3% | 91.97 ± 0.4% | 36405.04 ± 0.6% | 7.40 | 1.00 | 1.15 | 4.00 |
| class: two capitalized words | 1331 | 1102.15 ± 0.5% | 642.08 ± 0.2% | 35.66 ± 1.7% | 612.20 ± 0.2% | 49.15 ± 0.4% | 12.58 ± 0.2% | 82.80 ± 0.2% | 1102.34 ± 0.2% | 1.72 | 1.00 | 1.80 | 22.42 |
| class: a word that ends in ing | 3399 | 611.12 ± 0.1% | 611.31 ± 0.2% | 23.80 ± 1.6% | 575.81 ± 0.2% | 35.34 ± 14.0% | 7.09 ± 0.2% | 22.95 ± 0.4% | 611.98 ± 0.4% | 1.00 | 1.00 | 1.06 | 17.29 |
| class: a word in capitals | 2332 | 1590.74 ± 1.5% | 649.78 ± 0.8% | 37.29 ± 0.6% | 603.57 ± 0.3% | 52.32 ± 1.5% | 15.10 ± 0.1% | 101.19 ± 0.1% | 1591.20 ± 0.4% | 2.45 | 1.00 | 2.64 | 30.41 |
| class: a number | 8288 | 3103.99 ± 0.4% | 894.52 ± 0.2% | 36.48 ± 1.7% | 2124.25 ± 0.3% | 52.67 ± 17.3% | 0.42 ± 0.1% | 75.23 ± 1.2% | 3103.72 ± 0.5% | 3.47 | 1.00 | 1.46 | 58.93 |
| class: two capitalized words, second text | 5359 | 547.16 ± 0.2% | 555.14 ± 1.3% | 32.30 ± 1.5% | 506.77 ± 0.1% | 42.63 ± 11.8% | 16.42 ± 0.1% | 75.80 ± 0.3% | 546.89 ± 0.8% | 0.99 | 1.00 | 1.08 | 12.84 |
| other: a word between two words | 6104 | 894.66 ± 0.2% | 634.58 ± 0.5% | 31.76 ± 0.4% | 875.94 ± 0.3% | 137.76 ± 15.5% | 9.59 ± 0.1% | 85.61 ± 0.6% | 890.93 ± 0.5% | 1.41 | 1.00 | 1.02 | 6.49 |
| other: a number before a unit, second text | 1481 | 9520.33 ± 0.5% | 1222.72 ± 0.8% | 35.78 ± 2.6% | 9529.48 ± 0.4% | 48.93 ± 6.0% | 17.04 ± 0.5% | 80.22 ± 0.5% | 9546.54 ± 1.2% | 7.79 | 1.00 | 1.00 | 194.59 |
| other: a heading's start tag | 110 | 20772.82 ± 0.5% | 787.81 ± 0.1% | 37.23 ± 1.3% | 2702.44 ± 1.1% | 1910.69 ± 8.9% | 13.15 ± 0.4% | 118.67 ± 1.3% | 20849.79 ± 0.3% | 26.37 | 1.00 | 7.69 | 10.87 |
| other: a whole word | 217 | 27533.80 ± 0.2% | 638.99 ± 0.4% | 36.55 ± 1.2% | 26164.39 ± 0.3% | 60.31 ± 0.7% | 12.50 ± 1.1% | 64.86 ± 4.3% | 27604.45 ± 1.3% | 43.09 | 1.00 | 1.05 | 456.52 |
| other: a line's first word, second text | 3716 | 2692.53 ± 2.1% | 629.38 ± 0.4% | 37.86 ± 1.7% | 2437.52 ± 0.3% | 81.96 ± 4.9% | refused | refused | 2696.07 ± 1.5% | 4.28 | 1.00 | 1.10 | 32.85 |
| other: fourteen octets before an x | 87 | 32801.59 ± 0.4% | 310.78 ± 0.8% | 9.52 ± 0.3% | 4161.64 ± 0.6% | 11.61 ± 1.2% | differs | 19.31 ± 0.3% | 32729.36 ± 0.7% | 105.55 | 1.00 | 7.88 | 2824.34 |
| other: a Greek word | 21815 | 628.20 ± 0.6% | 477.39 ± 0.5% | 49.71 ± 0.6% | 310.63 ± 0.5% | 63.35 ± 8.0% | differs | refused | 627.25 ± 0.9% | 1.32 | 1.00 | 2.02 | 9.92 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 31.93 ± 0.1% | 31.98 ± 1.5% | 1.20 ± 0.7% | 21.45 ± 0.1% | 3.20 ± 0.5% | differs | 4.80 ± 0.8% | 31.96 ± 0.8% | 1.00 | 1.00 | 1.49 | 9.98 |
| a UUID | 32895 | 29.46 ± 0.8% | 29.56 ± 0.8% | 0.93 ± 1.5% | 16.47 ± 0.4% | 3.25 ± 1.0% | 0.71 ± 0.3% | 3.81 ± 1.1% | 29.48 ± 0.9% | 1.00 | 1.00 | 1.79 | 9.07 |
| an IPv4 address | 33176 | 39.01 ± 0.2% | 39.00 ± 0.8% | 2.55 ± 0.3% | 31.59 ± 0.4% | 8.12 ± 1.6% | differs | 4.70 ± 0.5% | 39.02 ± 0.5% | 1.00 | 1.00 | 1.23 | 4.81 |
| a date and time | 32954 | 40.32 ± 0.4% | 40.28 ± 0.5% | 1.90 ± 2.5% | 23.93 ± 0.3% | 10.26 ± 0.6% | 1.30 ± 0.3% | 8.40 ± 1.6% | 40.28 ± 0.6% | 1.00 | 1.00 | 1.69 | 3.93 |
| a field path | 32606 | 33.71 ± 0.6% | 33.67 ± 1.5% | 1.34 ± 0.2% | 24.75 ± 0.3% | 3.70 ± 1.0% | differs | 3.11 ± 0.7% | 33.54 ± 1.6% | 1.00 | 1.00 | 1.36 | 9.12 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 12.70 ± 1.8% | 13.00 ± 0.7% | 12.82 ± 1.4% | 14.56 ± 3.2% | 6.84 ± 3.4% | 1.04 ± 0.8% | none | 12.96 ± 0.8% | 0.98 | 0.98 | 0.87 | 1.86 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 285.99 ± 0.5% | 286.15 ± 0.5% | 336.19 ± 0.5% | 116.08 ± 0.8% | 259.56 ± 10.9% | 701.12 ± 1.1% | 3624.79 ± 1.3% | 286.27 ± 6.2% | 1.00 | 1.00 | 2.46 | 1.10 |
| a UUID | 62 | 185.23 ± 0.5% | 185.43 ± 0.3% | 206.02 ± 0.4% | 60.77 ± 1.4% | 118.25 ± 2.1% | 255.87 ± 1.7% | 4535.55 ± 2.4% | 185.59 ± 0.8% | 1.00 | 1.00 | 3.05 | 1.57 |
| an IPv4 address | 29 | 541.07 ± 0.8% | 541.56 ± 0.2% | 744.56 ± 3.8% | 100.95 ± 0.5% | 158.57 ± 0.8% | 433.32 ± 1.0% | 8690.95 ± 1.1% | 541.32 ± 5.2% | 1.00 | 1.00 | 5.36 | 3.41 |
| a date and time | 56 | 407.22 ± 0.2% | 407.34 ± 0.3% | 509.69 ± 1.6% | 96.99 ± 0.3% | 167.55 ± 1.2% | 460.51 ± 0.9% | 4810.09 ± 1.0% | 407.24 ± 3.1% | 1.00 | 1.00 | 4.20 | 2.43 |
| a field path | 39 | 286.76 ± 0.3% | 286.75 ± 0.5% | 336.71 ± 0.3% | 106.22 ± 1.7% | 238.91 ± 12.1% | 720.40 ± 1.9% | 4709.32 ± 2.3% | 286.70 ± 2.0% | 1.00 | 1.00 | 2.70 | 1.20 |
| literal: a word | 7 | 827.51 ± 0.6% | 898.63 ± 0.9% | 1570.62 ± 0.5% | 724.22 ± 1.2% | 814.78 ± 2.1% | 1462.44 ± 0.3% | 33206.73 ± 0.9% | 826.17 ± 0.7% | 0.92 | 1.00 | 1.14 | 1.02 |
| literal: a word that is not there | 8 | 793.50 ± 1.1% | 869.57 ± 0.3% | 1476.91 ± 0.3% | 668.37 ± 0.6% | 765.08 ± 9.3% | 1360.78 ± 0.6% | 31632.12 ± 2.9% | 791.63 ± 0.6% | 0.91 | 1.00 | 1.19 | 1.04 |
| literal: one of four words | 26 | 317.31 ± 0.4% | 511.06 ± 0.6% | 675.72 ± 1.0% | 51.54 ± 0.2% | 302.05 ± 14.9% | 504.05 ± 0.3% | 15194.90 ± 1.4% | 316.97 ± 0.4% | 0.62 | 1.00 | 6.16 | 1.05 |
| literal: a word in any case | 11 | 566.14 ± 0.2% | 602.47 ± 0.3% | 868.90 ± 0.1% | 17.74 ± 0.8% | 855.53 ± 1.2% | refused | 25796.17 ± 0.6% | 565.51 ± 0.3% | 0.94 | 1.00 | 31.91 | 0.66 |
| literal: an href attribute | 12 | 428.67 ± 0.5% | 443.31 ± 4.3% | 576.44 ± 0.6% | 50.23 ± 0.3% | 624.63 ± 1.1% | 1174.09 ± 0.7% | 23961.29 ± 2.7% | 429.01 ± 1.0% | 0.97 | 1.00 | 8.53 | 0.69 |
| literal: a word, second text | 10 | 733.85 ± 0.6% | 812.09 ± 0.6% | 1329.52 ± 0.7% | 603.43 ± 1.2% | 674.04 ± 13.8% | 1180.53 ± 0.7% | 27950.35 ± 2.7% | 732.60 ± 0.8% | 0.90 | 1.00 | 1.22 | 1.09 |
| class: two capitalized words | 23 | 603.11 ± 0.8% | 649.09 ± 1.2% | 954.50 ± 3.3% | 134.19 ± 2.5% | 631.39 ± 2.9% | 1131.46 ± 0.9% | 7106.67 ± 0.8% | 602.32 ± 1.1% | 0.93 | 1.00 | 4.49 | 0.96 |
| class: a word that ends in ing | 9 | 727.97 ± 0.9% | 835.18 ± 4.2% | 1455.38 ± 0.5% | 173.19 ± 0.9% | 936.99 ± 0.8% | 1695.60 ± 1.1% | 19168.78 ± 2.3% | 729.51 ± 0.9% | 0.87 | 1.00 | 4.20 | 0.78 |
| class: a word in capitals | 16 | 671.01 ± 0.7% | 732.04 ± 4.0% | 1178.75 ± 1.0% | 180.98 ± 2.4% | 943.66 ± 12.6% | 1587.74 ± 0.7% | 9187.57 ± 0.7% | 671.38 ± 0.4% | 0.92 | 1.00 | 3.71 | 0.71 |
| class: a number | 6 | 814.55 ± 0.6% | 903.37 ± 0.7% | 1649.98 ± 0.5% | 44.26 ± 0.9% | 1736.76 ± 1.9% | 2973.85 ± 2.8% | 27774.70 ± 1.8% | 813.03 ± 0.4% | 0.90 | 1.00 | 18.40 | 0.47 |
| class: two capitalized words, second text | 23 | 606.23 ± 0.4% | 653.16 ± 0.7% | 957.89 ± 0.4% | 135.85 ± 1.3% | 637.64 ± 0.6% | 1105.67 ± 0.5% | 7146.86 ± 1.8% | 605.96 ± 0.4% | 0.93 | 1.00 | 4.46 | 0.95 |
| other: a word between two words | 13 | 699.48 ± 0.3% | 736.36 ± 0.3% | 1153.58 ± 0.5% | 184.07 ± 1.4% | 628.35 ± 1.8% | 1227.92 ± 1.0% | 16264.04 ± 2.1% | 701.09 ± 0.3% | 0.95 | 1.00 | 3.80 | 1.11 |
| other: a number before a unit, second text | 15 | 516.24 ± 0.6% | 575.76 ± 0.7% | 831.64 ± 0.6% | 41.81 ± 0.6% | 790.43 ± 7.2% | 1373.25 ± 0.5% | 16730.32 ± 2.5% | 516.45 ± 0.4% | 0.90 | 1.00 | 12.35 | 0.65 |
| other: a heading's start tag | 13 | 444.78 ± 0.4% | 454.83 ± 1.2% | 594.70 ± 6.2% | 48.20 ± 0.7% | 771.55 ± 20.6% | 1281.71 ± 0.8% | 20392.81 ± 2.5% | 444.85 ± 0.7% | 0.98 | 1.00 | 9.23 | 0.58 |
| other: a whole word | 11 | 734.20 ± 0.3% | 791.37 ± 0.6% | 1280.91 ± 0.3% | 159.02 ± 0.4% | 723.96 ± 1.3% | 1236.05 ± 5.4% | 27511.46 ± 3.8% | 734.28 ± 0.1% | 0.93 | 1.00 | 4.62 | 1.01 |
| other: a line's first word, second text | 17 | 684.77 ± 0.3% | 736.41 ± 4.1% | 1178.62 ± 0.6% | 171.09 ± 5.4% | 881.18 ± 1.4% | refused | refused | 685.62 ± 0.4% | 0.93 | 1.00 | 4.00 | 0.78 |
| other: fourteen octets before an x | 16 | 117.27 ± 0.3% | 166.39 ± 6.8% | 188.40 ± 4.2% | 18.64 ± 0.2% | 552.63 ± 1.9% | 604.67 ± 1.0% | 15297.47 ± 1.7% | 117.18 ± 0.4% | 0.70 | 1.00 | 6.29 | 0.21 |
| other: a Greek word | 8 | 569.39 ± 0.4% | 774.01 ± 4.1% | 1352.49 ± 0.3% | 61.54 ± 0.5% | 1732.68 ± 4.3% | 2864.25 ± 4.0% | refused | 568.56 ± 0.7% | 0.74 | 1.00 | 9.25 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 38497.69 ± 1.3% | not timed | not timed | 28707.36 ± 0.4% | 2816.86 ± 4.1% | not timed | not timed | 38601.10 ± 0.3% | | 1.00 | 1.34 | 13.67 |
| 01-literal/sherlock-casei-en | 522 | 30208.16 ± 1.4% | not timed | not timed | 8371.60 ± 4.3% | 40.34 ± 0.7% | not timed | not timed | 30439.15 ± 1.4% | | 0.99 | 3.61 | 748.84 |
| 01-literal/sherlock-ru | 724 | 36415.08 ± 1.2% | not timed | not timed | 28346.04 ± 0.4% | 1593.07 ± 1.6% | not timed | not timed | 36547.68 ± 1.1% | | 1.00 | 1.28 | 22.86 |
| 01-literal/sherlock-casei-ru | 746 | 11021.90 ± 0.6% | not timed | not timed | 6529.26 ± 0.4% | 42.82 ± 3.9% | not timed | not timed | 11078.06 ± 0.5% | | 0.99 | 1.69 | 257.40 |
| 01-literal/sherlock-zh | 30 | 40873.32 ± 0.3% | not timed | not timed | 35211.67 ± 0.1% | 1601.84 ± 1.7% | not timed | not timed | 40955.52 ± 0.3% | | 1.00 | 1.16 | 25.52 |
| 02-literal-alternate/sherlock-en | 714 | 12389.35 ± 1.7% | not timed | not timed | 9309.76 ± 1.7% | 22.40 ± 2.7% | not timed | not timed | 12415.93 ± 0.9% | | 1.00 | 1.33 | 553.19 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2236.49 ± 2.8% | not timed | not timed | 2299.40 ± 4.4% | 13.70 ± 1.6% | not timed | not timed | 2242.69 ± 0.9% | | 1.00 | 0.97 | 163.19 |
| 02-literal-alternate/sherlock-ru | 899 | 9444.96 ± 0.9% | not timed | not timed | 5085.78 ± 0.3% | 28.96 ± 0.3% | not timed | not timed | 9469.79 ± 0.3% | | 1.00 | 1.86 | 326.10 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2337.26 ± 0.7% | not timed | not timed | 1251.00 ± 0.1% | 11.88 ± 0.4% | not timed | not timed | 2336.78 ± 0.9% | | 1.00 | 1.87 | 196.72 |
| 02-literal-alternate/sherlock-zh | 207 | 17075.45 ± 0.0% | not timed | not timed | 10767.91 ± 0.2% | 41.59 ± 0.9% | not timed | not timed | 17078.51 ± 0.2% | | 1.00 | 1.59 | 410.58 |
| 03-date/ascii | 111817 | 148.40 ± 2.0% | not timed | not timed | 110.39 ± 3.3% | 0.27 ± 2.1% | not timed | not timed | 148.34 ± 0.5% | | 1.00 | 1.34 | 544.27 |
| 04-ruff-noqa/real | 84 | 571.28 ± 0.4% | not timed | not timed | 566.36 ± 0.1% | 25.66 ± 2.4% | not timed | not timed | 571.58 ± 0.3% | | 1.00 | 1.01 | 22.26 |
| 04-ruff-noqa/tweaked | 44 | 990.31 ± 4.3% | not timed | not timed | 564.80 ± 0.1% | 456.08 ± 13.3% | not timed | not timed | 991.26 ± 0.4% | | 1.00 | 1.75 | 2.17 |
| 05-lexer-veryl/single | 124800 | 5.26 ± 2.7% | not timed | not timed | 5.80 ± 0.4% | 0.27 ± 7.1% | not timed | not timed | 5.28 ± 0.3% | | 1.00 | 0.91 | 19.45 |
| 06-cloud-flare-redos/original | 107 | 525.83 ± 0.3% | not timed | not timed | 261.92 ± 0.2% | 32.14 ± 1.3% | not timed | not timed | 526.74 ± 0.3% | | 1.00 | 2.01 | 16.36 |
| 06-cloud-flare-redos/simplified-short | 102 | 456.39 ± 0.4% | not timed | not timed | 267.30 ± 0.3% | 35.20 ± 0.3% | not timed | not timed | 456.10 ± 0.4% | | 1.00 | 1.71 | 12.97 |
| 06-cloud-flare-redos/simplified-long | 10000 | 613.36 ± 0.1% | not timed | not timed | 279.86 ± 0.2% | 38.00 ± 0.5% | not timed | not timed | 613.20 ± 0.2% | | 1.00 | 2.19 | 16.14 |
| 07-unicode-character-data/parse-line | 558784 | 253.37 ± 3.6% | not timed | not timed | 207.12 ± 0.3% | 54.10 ± 4.2% | not timed | not timed | 254.70 ± 2.5% | | 0.99 | 1.22 | 4.68 |
| 08-words/all-english | 56691 | 136.75 ± 3.0% | not timed | not timed | 92.93 ± 0.7% | 15.47 ± 8.9% | not timed | not timed | 136.97 ± 1.0% | | 1.00 | 1.47 | 8.84 |
| 08-words/long-english | 839 | 654.55 ± 0.2% | not timed | not timed | 624.54 ± 0.4% | 38.07 ± 1.8% | not timed | not timed | 654.25 ± 0.2% | | 1.00 | 1.05 | 17.19 |
| 09-aws-keys/full | 0 | 1156.59 ± 3.5% | not timed | not timed | 582.15 ± 0.5% | 83.97 ± 5.4% | not timed | not timed | 1179.74 ± 2.3% | | 0.98 | 1.99 | 13.77 |
| 09-aws-keys/quick | 0 | 1242.96 ± 0.5% | not timed | not timed | 910.98 ± 0.1% | 525.67 ± 19.0% | not timed | not timed | 1245.70 ± 0.6% | | 1.00 | 1.36 | 2.36 |
| 10-bounded-repeat/letters-en | 1833 | 599.51 ± 3.3% | not timed | not timed | 550.45 ± 0.4% | 24.14 ± 0.9% | not timed | not timed | 602.69 ± 1.3% | | 0.99 | 1.09 | 24.84 |
| 10-bounded-repeat/letters-ru | 3475 | 527.93 ± 1.5% | not timed | not timed | 492.99 ± 0.4% | 25.30 ± 7.7% | not timed | not timed | 527.71 ± 1.4% | | 1.00 | 1.07 | 20.87 |
| 10-bounded-repeat/context | 53 | 122.42 ± 3.1% | not timed | not timed | 75.23 ± 0.8% | 24.29 ± 0.4% | not timed | not timed | 121.74 ± 2.0% | | 1.01 | 1.63 | 5.04 |
| 10-bounded-repeat/capitals | 11 | 669.88 ± 7.9% | not timed | not timed | 640.70 ± 0.7% | 44.65 ± 0.3% | not timed | not timed | 670.02 ± 8.1% | | 1.00 | 1.05 | 15.00 |
| 11-unstructured-to-json/extract | 600 | 86.70 ± 0.7% | not timed | not timed | 80.95 ± 1.0% | 64.27 ± 10.5% | not timed | not timed | 86.28 ± 0.7% | | 1.00 | 1.07 | 1.35 |
| 12-dictionary/single | 1 | 568.85 ± 1.7% | not timed | not timed | 549.59 ± 0.3% | 0.53 ± 0.4% | not timed | not timed | 568.36 ± 1.5% | | 1.00 | 1.04 | 1079.14 |
| 14-quadratic/1x | 100 | 31.11 ± 1.5% | not timed | not timed | 13.52 ± 0.2% | 1.26 ± 2.4% | not timed | not timed | 31.16 ± 0.9% | | 1.00 | 2.30 | 24.74 |
| 14-quadratic/2x | 200 | 28.18 ± 1.3% | not timed | not timed | 6.61 ± 0.3% | 0.69 ± 0.6% | not timed | not timed | 28.17 ± 0.9% | | 1.00 | 4.26 | 40.67 |
| 14-quadratic/10x | 1000 | 14.42 ± 0.7% | not timed | not timed | 1.29 ± 0.3% | 0.15 ± 1.0% | not timed | not timed | 14.44 ± 0.3% | | 1.00 | 11.14 | 95.90 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.40 ± 0.3% | not timed | not timed | 0.45 ± 0.4% | 0.67 ± 2.4% | not timed | not timed | 1.40 ± 0.5% | | 1.00 | 3.11 | 2.10 |
| 04-ruff-noqa/compile-real | 1 | 146.34 ± 1.2% | not timed | not timed | 15.46 ± 0.7% | 176.24 ± 0.8% | not timed | not timed | 146.26 ± 0.3% | | 1.00 | 9.47 | 0.83 |
| 05-lexer-veryl/compile-single | 1 | 17.85 ± 1.1% | not timed | not timed | 3.05 ± 0.9% | 7.83 ± 2.2% | not timed | not timed | 17.80 ± 0.8% | | 1.00 | 5.84 | 2.28 |
| 07-unicode-character-data/compile | 1 | 152.87 ± 8.2% | not timed | not timed | 32.12 ± 0.3% | 44.30 ± 2.1% | not timed | not timed | 152.92 ± 1.4% | | 1.00 | 4.76 | 3.45 |
| 09-aws-keys/compile-full | 1 | 58.62 ± 0.4% | not timed | not timed | 8.99 ± 0.6% | 27.87 ± 5.5% | not timed | not timed | 58.56 ± 0.2% | | 1.00 | 6.52 | 2.10 |
| 09-aws-keys/compile-quick | 1 | 222.19 ± 5.2% | not timed | not timed | 59.16 ± 2.8% | 167.46 ± 6.0% | not timed | not timed | 222.41 ± 0.6% | | 1.00 | 3.76 | 1.33 |
| 10-bounded-repeat/compile-context | 1 | 64.05 ± 0.3% | not timed | not timed | 14.48 ± 0.4% | 20.90 ± 3.3% | not timed | not timed | 63.95 ± 0.3% | | 1.00 | 4.42 | 3.06 |
| 10-bounded-repeat/compile-capitals | 1 | 87.51 ± 0.7% | not timed | not timed | 10.96 ± 0.3% | 29.42 ± 0.6% | not timed | not timed | 86.27 ± 0.6% | | 1.01 | 7.98 | 2.97 |
| 11-unstructured-to-json/compile | 1 | 232.19 ± 1.0% | not timed | not timed | 50.68 ± 0.6% | 84.19 ± 3.4% | not timed | not timed | 233.14 ± 0.9% | | 1.00 | 4.58 | 2.76 |
| 12-dictionary/compile-single | 1 | 0.37 ± 1.2% | not timed | not timed | 0.08 ± 10.2% | 0.12 ± 25.8% | not timed | not timed | 0.37 ± 0.6% | | 0.99 | 4.54 | 3.20 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.99 ± 4.3% | not timed | not timed | 7.84 ± 3.0% | 0.84 ± 16.4% | not timed | not timed | 7.17 ± 3.9% | | 0.97 | 0.89 | 8.36 |
| dictionary/search/english-10 | 690 | 426.03 ± 7.0% | not timed | not timed | 130.70 ± 1.7% | 0.01 ± 0.3% | not timed | not timed | 423.74 ± 6.8% | | 1.01 | 3.26 | 65405.36 |
| dictionary/search/english-15 | 15 | 572.55 ± 1.6% | not timed | not timed | 546.84 ± 0.2% | 0.50 ± 0.4% | not timed | not timed | 571.80 ± 1.3% | | 1.00 | 1.05 | 1151.96 |
| folly/awyer-inn-busted | 1 | 23487.26 ± 5.4% | not timed | not timed | 134.96 ± 0.9% | 55.66 ± 0.7% | not timed | not timed | 23510.09 ± 0.1% | | 1.00 | 174.03 | 421.96 |
| folly/literal-never-match-rare | 0 | 29565.07 ± 0.5% | not timed | not timed | 28916.88 ± 0.3% | 29010.93 ± 0.3% | not timed | not timed | 29528.84 ± 0.4% | | 1.00 | 1.02 | 1.02 |
| folly/literal-never-match-frequent | 0 | 19132.54 ± 2.8% | not timed | not timed | 28824.23 ± 3.5% | 2579.71 ± 0.3% | not timed | not timed | 19146.11 ± 0.3% | | 1.00 | 0.66 | 7.42 |
| folly/literal-never-match-tricksy | 1 | 24553.48 ± 0.2% | not timed | not timed | 5591.74 ± 5.4% | 1624.90 ± 4.3% | not timed | not timed | 24562.19 ± 0.2% | | 1.00 | 4.39 | 15.11 |
| grep/every-line | 239963 | 1488.00 ± 4.5% | not timed | not timed | 939.34 ± 0.6% | 410.20 ± 15.5% | not timed | not timed | 1491.83 ± 1.9% | | 1.00 | 1.58 | 3.63 |
| grep/long-words-ascii | 5073 | 630.20 ± 0.2% | not timed | not timed | 516.39 ± 0.3% | 53.37 ± 6.8% | not timed | not timed | 630.64 ± 0.5% | | 1.00 | 1.22 | 11.81 |
| imported/leipzig/twain | 811 | 28975.26 ± 0.9% | not timed | not timed | 28075.81 ± 6.0% | 12716.41 ± 8.0% | not timed | not timed | 28995.45 ± 0.7% | | 1.00 | 1.03 | 2.28 |
| imported/leipzig/twain-insensitive | 965 | 13986.50 ± 1.7% | not timed | not timed | 7422.69 ± 0.4% | 53.56 ± 0.4% | not timed | not timed | 13961.56 ± 4.6% | | 1.00 | 1.88 | 261.13 |
| imported/leipzig/shing | 1540 | 21228.57 ± 9.0% | not timed | not timed | 17971.44 ± 1.4% | 41.58 ± 4.6% | not timed | not timed | 21418.52 ± 1.5% | | 0.99 | 1.18 | 510.51 |
| imported/leipzig/huck-saw | 262 | 18439.58 ± 5.2% | not timed | not timed | 15748.09 ± 0.6% | 41.39 ± 1.5% | not timed | not timed | 19066.52 ± 4.5% | | 0.97 | 1.17 | 445.54 |
| imported/leipzig/word-ending-nn | 262 | 636.71 ± 0.3% | not timed | not timed | 634.05 ± 0.8% | 29.30 ± 1.2% | not timed | not timed | 636.98 ± 0.3% | | 1.00 | 1.00 | 21.73 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10276.04 ± 0.9% | not timed | not timed | 4303.98 ± 5.2% | 12.58 ± 0.2% | not timed | not timed | 10325.28 ± 1.0% | | 1.00 | 2.39 | 816.71 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16347.23 ± 3.3% | not timed | not timed | 14577.31 ± 0.4% | 22.79 ± 0.2% | not timed | not timed | 16744.31 ± 3.3% | | 0.98 | 1.12 | 717.31 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5723.92 ± 1.8% | not timed | not timed | 953.31 ± 0.6% | 13.70 ± 0.5% | not timed | not timed | 5761.76 ± 1.6% | | 0.99 | 6.00 | 417.92 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14638.91 ± 9.1% | not timed | not timed | 637.99 ± 0.2% | 14.38 ± 0.6% | not timed | not timed | 14930.88 ± 4.4% | | 0.98 | 22.95 | 1017.98 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 14015.60 ± 3.9% | not timed | not timed | 639.22 ± 0.3% | 12.17 ± 0.3% | not timed | not timed | 14423.93 ± 3.3% | | 0.97 | 21.93 | 1151.31 |
| imported/leipzig/tom-river | 2 | 11115.22 ± 1.9% | not timed | not timed | 12052.89 ± 0.9% | 40.88 ± 1.6% | not timed | not timed | 11288.68 ± 1.7% | | 0.98 | 0.92 | 271.90 |
| imported/leipzig/ing | 78424 | 624.30 ± 1.3% | not timed | not timed | 592.56 ± 0.4% | 33.35 ± 4.0% | not timed | not timed | 624.22 ± 0.6% | | 1.00 | 1.05 | 18.72 |
| imported/leipzig/ing-whitespace | 55248 | 1871.21 ± 1.2% | not timed | not timed | 2326.68 ± 4.9% | 24.43 ± 3.2% | not timed | not timed | 1883.08 ± 0.9% | | 0.99 | 0.80 | 76.58 |
| imported/leipzig/awyer-inn | 209 | 9092.01 ± 2.8% | not timed | not timed | 7352.80 ± 0.3% | 27.73 ± 0.0% | not timed | not timed | 9297.23 ± 2.6% | | 0.98 | 1.24 | 327.87 |
| imported/leipzig/quotes-bounded | 8886 | 2176.49 ± 3.6% | not timed | not timed | 3426.33 ± 1.9% | 44.26 ± 0.4% | not timed | not timed | 2239.90 ± 3.7% | | 0.97 | 0.64 | 49.17 |
| imported/leipzig/non-ascii-alternate | 2 | 24641.69 ± 4.4% | not timed | not timed | 16417.31 ± 0.5% | 63.32 ± 2.4% | not timed | not timed | 24967.22 ± 1.4% | | 0.99 | 1.50 | 389.17 |
| imported/leipzig/math-symbols | 69 | 2180.42 ± 11.4% | not timed | not timed | 640.05 ± 0.1% | 44.70 ± 0.3% | not timed | not timed | 2337.17 ± 9.4% | | 0.93 | 3.41 | 48.78 |
| imported/leipzig/bounded-strings-ending-z | 0 | 641.60 ± 0.2% | not timed | not timed | 635.30 ± 1.0% | 30.38 ± 0.3% | not timed | not timed | 641.62 ± 0.4% | | 1.00 | 1.01 | 21.12 |
| imported/lh3lh3-reb/uri | 17549 | 1071.45 ± 1.2% | not timed | not timed | 1057.23 ± 0.3% | 34.28 ± 2.4% | not timed | not timed | 1074.19 ± 3.8% | | 1.00 | 1.01 | 31.25 |
| imported/lh3lh3-reb/email | 15057 | 1405.38 ± 12.5% | not timed | not timed | 1084.23 ± 0.9% | 37.83 ± 1.2% | not timed | not timed | 1562.74 ± 18.2% | | 0.90 | 1.30 | 37.15 |
| imported/lh3lh3-reb/date | 668 | 1171.28 ± 8.2% | not timed | not timed | 976.26 ± 0.3% | 60.89 ± 3.7% | not timed | not timed | 1243.23 ± 9.0% | | 0.94 | 1.20 | 19.23 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 823.23 ± 5.4% | not timed | not timed | 477.39 ± 0.2% | 19.08 ± 0.7% | not timed | not timed | 827.93 ± 2.1% | | 0.99 | 1.72 | 43.15 |
| imported/mariomka/email | 92 | 22549.63 ± 0.7% | not timed | not timed | 26478.34 ± 2.1% | 38.60 ± 2.9% | not timed | not timed | 22631.37 ± 0.6% | | 1.00 | 0.85 | 584.21 |
| imported/mariomka/uri | 5301 | 6444.71 ± 0.5% | not timed | not timed | 7302.98 ± 0.1% | 38.75 ± 0.5% | not timed | not timed | 6453.58 ± 0.7% | | 1.00 | 0.88 | 166.31 |
| imported/mariomka/ip | 5 | 2474.56 ± 3.1% | not timed | not timed | 2448.89 ± 0.2% | 26.43 ± 0.1% | not timed | not timed | 2473.12 ± 2.6% | | 1.00 | 1.01 | 93.61 |
| imported/rsc/no-exponential | 0 | 969.96 ± 2.3% | not timed | not timed | 646.93 ± 0.5% | 31.00 ± 0.6% | not timed | not timed | 963.71 ± 1.1% | | 1.01 | 1.50 | 31.29 |
| imported/rsc/literal | 1 | 2926.25 ± 9.7% | not timed | not timed | 2789.22 ± 0.4% | 261.58 ± 15.5% | not timed | not timed | 2963.68 ± 8.1% | | 0.99 | 1.05 | 11.19 |
| imported/rsc/not-literal | 2 | 1230.80 ± 1.1% | not timed | not timed | 1439.50 ± 0.3% | 64.66 ± 11.6% | not timed | not timed | 1230.18 ± 2.5% | | 1.00 | 0.86 | 19.03 |
| imported/rsc/match-class | 1 | 2435.73 ± 10.1% | not timed | not timed | 2764.20 ± 0.3% | 75.31 ± 9.0% | not timed | not timed | 2434.37 ± 1.6% | | 1.00 | 0.88 | 32.34 |
| imported/rsc/match-class-in-range | 1 | 2435.76 ± 2.1% | not timed | not timed | 4433.89 ± 0.9% | 78.53 ± 9.5% | not timed | not timed | 2441.47 ± 0.4% | | 1.00 | 0.55 | 31.02 |
| imported/rsc/match-class-unicode | 1 | 639.78 ± 2.0% | not timed | not timed | 596.51 ± 0.2% | 83.84 ± 8.8% | not timed | not timed | 639.13 ± 0.1% | | 1.00 | 1.07 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1601.98 ± 3.6% | not timed | not timed | 1501.81 ± 0.7% | 416.99 ± 11.9% | not timed | not timed | 1586.98 ± 1.8% | | 1.01 | 1.07 | 3.84 |
| imported/rsc/anchored-literal-long-non-match | 0 | 23890.17 ± 2.7% | not timed | not timed | 22675.25 ± 1.2% | 6278.46 ± 2.5% | not timed | not timed | 23745.06 ± 1.6% | | 1.01 | 1.05 | 3.81 |
| imported/rsc/anchored-literal-short-match | 4 | 888.63 ± 2.4% | not timed | not timed | 1019.56 ± 0.6% | 109.19 ± 5.6% | not timed | not timed | 895.24 ± 2.0% | | 0.99 | 0.87 | 8.14 |
| imported/rsc/anchored-literal-long-match | 4 | 13349.96 ± 1.3% | not timed | not timed | 15348.68 ± 16.0% | 1669.25 ± 3.2% | not timed | not timed | 13435.51 ± 1.1% | | 0.99 | 0.87 | 8.00 |
| imported/rsc/one-pass-short | 17 | 680.81 ± 2.1% | not timed | not timed | 484.51 ± 0.2% | 42.78 ± 9.5% | not timed | not timed | 685.47 ± 2.7% | | 0.99 | 1.41 | 15.91 |
| imported/rsc/one-pass-short-not | 17 | 468.52 ± 2.2% | not timed | not timed | 446.87 ± 0.3% | 37.37 ± 13.7% | not timed | not timed | 467.72 ± 1.8% | | 1.00 | 1.05 | 12.54 |
| imported/rsc/one-pass-long-prefix | 26 | 676.71 ± 1.7% | not timed | not timed | 549.59 ± 0.3% | 129.51 ± 14.3% | not timed | not timed | 673.83 ± 5.0% | | 1.00 | 1.23 | 5.23 |
| imported/rsc/one-pass-long-prefix-not | 26 | 677.41 ± 5.9% | not timed | not timed | 543.85 ± 0.5% | 95.19 ± 16.2% | not timed | not timed | 677.52 ± 2.1% | | 1.00 | 1.25 | 7.12 |
| imported/rsc/long-needle1 | 31 | 42400.26 ± 0.6% | not timed | not timed | 37570.65 ± 0.2% | 4.79 ± 1.3% | not timed | not timed | 42421.02 ± 0.4% | | 1.00 | 1.13 | 8847.80 |
| imported/rsc/long-needle2 | 31 | 42165.56 ± 0.3% | not timed | not timed | 258.09 ± 0.4% | 4.78 ± 0.6% | not timed | not timed | 42110.09 ± 0.6% | | 1.00 | 163.37 | 8822.36 |
| imported/rsc/easy0-32 | 26 | 2328.52 ± 2.4% | not timed | not timed | 2651.63 ± 0.5% | 192.05 ± 10.9% | not timed | not timed | 2334.83 ± 1.1% | | 1.00 | 0.88 | 12.12 |
| imported/rsc/easy0-1k | 26 | 23985.29 ± 0.6% | not timed | not timed | 19117.57 ± 0.8% | 3158.80 ± 28.5% | not timed | not timed | 24016.63 ± 1.5% | | 1.00 | 1.25 | 7.59 |
| imported/rsc/easy0-32k | 26 | 54694.77 ± 1.9% | not timed | not timed | 39637.82 ± 0.1% | 27872.77 ± 32.2% | not timed | not timed | 54667.91 ± 0.4% | | 1.00 | 1.38 | 1.96 |
| imported/rsc/easy0-1mb | 26 | 49603.88 ± 0.2% | not timed | not timed | 36377.41 ± 0.3% | 58281.26 ± 0.1% | not timed | not timed | 49604.09 ± 0.2% | | 1.00 | 1.36 | 0.85 |
| imported/rsc/easy1-32 | 19 | 1332.01 ± 6.4% | not timed | not timed | 1368.93 ± 0.3% | 178.48 ± 17.3% | not timed | not timed | 1332.43 ± 1.1% | | 1.00 | 0.97 | 7.46 |
| imported/rsc/easy1-1k | 19 | 26900.67 ± 8.5% | not timed | not timed | 28001.80 ± 0.2% | 3227.71 ± 12.4% | not timed | not timed | 27260.79 ± 1.7% | | 0.99 | 0.96 | 8.33 |
| imported/rsc/easy1-32k | 19 | 856237.04 ± 0.4% | not timed | not timed | 884465.61 ± 0.6% | 30291.40 ± 18.9% | not timed | not timed | 856208.17 ± 1.5% | | 1.00 | 0.97 | 28.27 |
| imported/rsc/easy1-1mb | 19 | 27442217.33 ± 0.2% | not timed | not timed | 28023886.04 ± 0.6% | 60416.16 ± 5.9% | not timed | not timed | 27422615.98 ± 0.5% | | 1.00 | 0.98 | 454.22 |
| imported/rsc/medium-32 | 27 | 1221.31 ± 3.1% | not timed | not timed | 1263.59 ± 7.9% | 94.32 ± 8.1% | not timed | not timed | 1230.30 ± 16.5% | | 0.99 | 0.97 | 12.95 |
| imported/rsc/medium-1k | 27 | 21918.28 ± 0.9% | not timed | not timed | 22367.52 ± 0.5% | 98.05 ± 0.9% | not timed | not timed | 21932.37 ± 0.9% | | 1.00 | 0.98 | 223.54 |
| imported/rsc/medium-32k | 27 | 679354.86 ± 2.1% | not timed | not timed | 696884.43 ± 0.1% | 64.04 ± 0.7% | not timed | not timed | 681895.44 ± 0.7% | | 1.00 | 0.97 | 10608.02 |
| imported/rsc/medium-1mb | 27 | 21758473.04 ± 0.9% | not timed | not timed | 22456328.19 ± 0.1% | 65.51 ± 0.9% | not timed | not timed | 21915641.35 ± 0.2% | | 0.99 | 0.97 | 332119.31 |
| imported/rsc/hard-32 | 58 | 572.25 ± 14.6% | not timed | not timed | 482.81 ± 0.2% | 65.39 ± 6.1% | not timed | not timed | 572.75 ± 0.3% | | 1.00 | 1.19 | 8.75 |
| imported/rsc/hard-1k | 27 | 20103.04 ± 4.1% | not timed | not timed | 19540.08 ± 10.7% | 53.15 ± 1.0% | not timed | not timed | 20123.40 ± 1.9% | | 1.00 | 1.03 | 378.25 |
| imported/rsc/hard-32k | 27 | 613644.43 ± 3.1% | not timed | not timed | 612032.58 ± 1.1% | 38.90 ± 0.8% | not timed | not timed | 626041.20 ± 3.5% | | 0.98 | 1.00 | 15776.87 |
| imported/rsc/hard-1mb | 51 | 10640039.76 ± 1.8% | not timed | not timed | 8164697.39 ± 0.2% | 39.17 ± 0.6% | not timed | not timed | 10546800.69 ± 3.3% | | 1.01 | 1.30 | 271635.21 |
| imported/rsc/reallyhard0-32 | 58 | 334.68 ± 1.8% | not timed | not timed | 292.28 ± 0.8% | 65.77 ± 9.8% | not timed | not timed | 335.25 ± 0.4% | | 1.00 | 1.15 | 5.09 |
| imported/rsc/reallyhard0-1k | 27 | 630.90 ± 0.1% | not timed | not timed | 626.08 ± 0.3% | 53.37 ± 0.4% | not timed | not timed | 631.48 ± 0.3% | | 1.00 | 1.01 | 11.82 |
| imported/rsc/reallyhard0-32k | 27 | 640.53 ± 0.3% | not timed | not timed | 641.94 ± 0.3% | 39.01 ± 0.9% | not timed | not timed | 641.03 ± 0.2% | | 1.00 | 1.00 | 16.42 |
| imported/rsc/reallyhard0-1mb | 51 | 640.99 ± 0.2% | not timed | not timed | 642.07 ± 0.5% | 39.13 ± 0.4% | not timed | not timed | 640.93 ± 0.5% | | 1.00 | 1.00 | 16.38 |
| imported/rsc/reallyreallyhard0-32 | 47 | 392.87 ± 1.6% | not timed | not timed | 264.19 ± 9.5% | 72.24 ± 8.4% | not timed | not timed | 392.55 ± 9.1% | | 1.00 | 1.49 | 5.44 |
| imported/rsc/reallyreallyhard0-1k | 16 | 9433.50 ± 0.1% | not timed | not timed | 9425.13 ± 2.6% | 41.24 ± 9.2% | not timed | not timed | 9406.43 ± 0.5% | | 1.00 | 1.00 | 228.75 |
| imported/rsc/reallyreallyhard0-32k | 16 | 49467.61 ± 0.1% | not timed | not timed | 37095.35 ± 8.9% | 30.31 ± 0.6% | not timed | not timed | 49434.48 ± 0.5% | | 1.00 | 1.33 | 1631.87 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 42385.05 ± 6.9% | not timed | not timed | 36144.21 ± 0.1% | 30.42 ± 0.5% | not timed | not timed | 42386.19 ± 0.2% | | 1.00 | 1.17 | 1393.31 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 376.08 ± 2.0% | not timed | not timed | 247.92 ± 0.3% | 75.42 ± 16.6% | not timed | not timed | 380.37 ± 2.3% | | 0.99 | 1.52 | 4.99 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 7417.72 ± 0.2% | not timed | not timed | 9058.52 ± 1.0% | 41.48 ± 0.7% | not timed | not timed | 7432.87 ± 0.5% | | 1.00 | 0.82 | 178.84 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 47373.17 ± 0.4% | not timed | not timed | 36907.69 ± 0.2% | 30.63 ± 0.3% | not timed | not timed | 47455.31 ± 0.1% | | 1.00 | 1.28 | 1546.40 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 42161.05 ± 0.1% | not timed | not timed | 36148.26 ± 0.1% | 30.79 ± 4.8% | not timed | not timed | 42173.67 ± 0.1% | | 1.00 | 1.17 | 1369.22 |
| imported/sherlock/name-sherlock | 776 | 36342.82 ± 0.8% | not timed | not timed | 33377.70 ± 1.4% | 12036.57 ± 24.8% | not timed | not timed | 36357.72 ± 1.8% | | 1.00 | 1.09 | 3.02 |
| imported/sherlock/name-holmes | 2766 | 24536.93 ± 1.7% | not timed | not timed | 24135.60 ± 0.5% | 4151.02 ± 1.0% | not timed | not timed | 24713.33 ± 1.9% | | 0.99 | 1.02 | 5.91 |
| imported/sherlock/name-sherlock-holmes | 1365 | 36563.14 ± 1.2% | not timed | not timed | 32859.17 ± 0.1% | 10792.84 ± 31.4% | not timed | not timed | 36568.21 ± 1.3% | | 1.00 | 1.11 | 3.39 |
| imported/sherlock/name-sherlock-casei | 816 | 31939.63 ± 0.2% | not timed | not timed | 10241.69 ± 0.2% | 40.41 ± 0.5% | not timed | not timed | 31946.31 ± 0.2% | | 1.00 | 3.12 | 790.32 |
| imported/sherlock/name-holmes-casei | 2802 | 19945.39 ± 3.2% | not timed | not timed | 7103.88 ± 0.3% | 54.47 ± 0.5% | not timed | not timed | 20012.97 ± 1.0% | | 1.00 | 2.81 | 366.19 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 28598.38 ± 0.3% | not timed | not timed | 9998.04 ± 0.2% | 40.47 ± 0.5% | not timed | not timed | 28684.05 ± 0.6% | | 1.00 | 2.86 | 706.61 |
| imported/sherlock/name-whitespace | 1461 | 24763.92 ± 2.2% | not timed | not timed | 26313.80 ± 0.4% | 8197.66 ± 22.3% | not timed | not timed | 24746.57 ± 1.0% | | 1.00 | 0.94 | 3.02 |
| imported/sherlock/name-alt1 | 1142 | 23188.97 ± 0.4% | not timed | not timed | 35127.23 ± 4.4% | 5209.57 ± 27.6% | not timed | not timed | 23172.55 ± 4.2% | | 1.00 | 0.66 | 4.45 |
| imported/sherlock/name-alt2 | 3542 | 15128.02 ± 3.5% | not timed | not timed | 8823.61 ± 0.3% | 41.69 ± 0.7% | not timed | not timed | 15176.53 ± 0.9% | | 1.00 | 1.71 | 362.90 |
| imported/sherlock/name-alt3 | 4507 | 10647.26 ± 1.2% | not timed | not timed | 7917.78 ± 0.4% | 13.21 ± 0.7% | not timed | not timed | 10620.94 ± 6.3% | | 1.00 | 1.34 | 806.06 |
| imported/sherlock/name-alt3-casei | 4593 | 1757.76 ± 2.0% | not timed | not timed | 1389.07 ± 0.8% | 8.30 ± 0.3% | not timed | not timed | 1763.56 ± 2.5% | | 1.00 | 1.27 | 211.74 |
| imported/sherlock/name-alt4 | 3686 | 10144.28 ± 8.1% | not timed | not timed | 8244.56 ± 0.3% | 41.60 ± 5.4% | not timed | not timed | 10155.85 ± 0.3% | | 1.00 | 1.23 | 243.88 |
| imported/sherlock/name-alt4-casei | 4254 | 3984.81 ± 4.0% | not timed | not timed | 4037.45 ± 0.9% | 23.93 ± 0.3% | not timed | not timed | 4004.45 ± 3.9% | | 1.00 | 0.99 | 166.53 |
| imported/sherlock/name-alt5 | 4028 | 12671.54 ± 0.3% | not timed | not timed | 8415.26 ± 0.3% | 28.86 ± 0.8% | not timed | not timed | 12645.10 ± 0.7% | | 1.00 | 1.51 | 439.00 |
| imported/sherlock/name-alt5-casei | 4104 | 5668.48 ± 10.4% | not timed | not timed | 3000.56 ± 0.4% | 17.53 ± 0.4% | not timed | not timed | 5747.76 ± 9.2% | | 0.99 | 1.89 | 323.37 |
| imported/sherlock/no-match-uncommon | 0 | 42614.39 ± 0.2% | not timed | not timed | 37218.05 ± 0.3% | 54325.86 ± 5.0% | not timed | not timed | 42631.22 ± 0.4% | | 1.00 | 1.14 | 0.78 |
| imported/sherlock/no-match-common | 0 | 42265.88 ± 0.1% | not timed | not timed | 37215.26 ± 0.3% | 1999.63 ± 0.3% | not timed | not timed | 42319.16 ± 0.1% | | 1.00 | 1.14 | 21.14 |
| imported/sherlock/no-match-really-common | 0 | 31484.57 ± 1.4% | not timed | not timed | 31856.45 ± 0.8% | 1991.25 ± 0.7% | not timed | not timed | 31467.22 ± 1.1% | | 1.00 | 0.99 | 15.81 |
| imported/sherlock/the-lower | 21654 | 2697.82 ± 1.0% | not timed | not timed | 2463.73 ± 0.7% | 298.37 ± 16.9% | not timed | not timed | 2712.89 ± 1.1% | | 0.99 | 1.10 | 9.04 |
| imported/sherlock/the-upper | 2223 | 18814.81 ± 1.4% | not timed | not timed | 21446.27 ± 0.9% | 3456.82 ± 16.7% | not timed | not timed | 18998.45 ± 2.1% | | 0.99 | 0.88 | 5.44 |
| imported/sherlock/the-casei | 23961 | 2501.31 ± 1.1% | not timed | not timed | 1472.85 ± 0.8% | 48.23 ± 36.1% | not timed | not timed | 2493.13 ± 0.9% | | 1.00 | 1.70 | 51.87 |
| imported/sherlock/everything-greedy | 581881 | 329.03 ± 0.5% | not timed | not timed | 200.52 ± 0.1% | 35.31 ± 37.5% | not timed | not timed | 328.30 ± 0.6% | | 1.00 | 1.64 | 9.32 |
| imported/sherlock/everything-greedy-nl | 594933 | 538.65 ± 0.2% | not timed | not timed | 255.69 ± 0.3% | 40.01 ± 4.2% | not timed | not timed | 538.84 ± 0.1% | | 1.00 | 2.11 | 13.46 |
| imported/sherlock/letters | 447175 | 71.21 ± 6.4% | not timed | not timed | 42.19 ± 0.7% | 6.78 ± 31.9% | not timed | not timed | 71.26 ± 0.8% | | 1.00 | 1.69 | 10.50 |
| imported/sherlock/letters-upper | 14180 | 475.74 ± 1.4% | not timed | not timed | 405.77 ± 1.9% | 34.08 ± 19.7% | not timed | not timed | 477.39 ± 2.5% | | 1.00 | 1.17 | 13.96 |
| imported/sherlock/letters-lower | 432995 | 72.74 ± 1.2% | not timed | not timed | 43.10 ± 0.3% | 6.63 ± 42.8% | not timed | not timed | 72.60 ± 1.0% | | 1.00 | 1.69 | 10.97 |
| imported/sherlock/words | 447639 | 131.02 ± 1.8% | not timed | not timed | 93.21 ± 0.3% | 15.75 ± 20.8% | not timed | not timed | 131.33 ± 0.6% | | 1.00 | 1.41 | 8.32 |
| imported/sherlock/before-holmes | 4073 | 13220.55 ± 0.8% | not timed | not timed | 14758.86 ± 1.0% | 28.10 ± 6.7% | not timed | not timed | 13217.30 ± 10.0% | | 1.00 | 0.90 | 470.49 |
| imported/sherlock/before-after-holmes | 2593 | 12923.66 ± 1.4% | not timed | not timed | 16044.45 ± 0.8% | 28.15 ± 0.5% | not timed | not timed | 12945.42 ± 1.4% | | 1.00 | 0.81 | 459.17 |
| imported/sherlock/holmes-cochar-watson | 150 | 8420.91 ± 0.5% | not timed | not timed | 7092.14 ± 0.1% | 41.78 ± 1.0% | not timed | not timed | 8441.32 ± 0.7% | | 1.00 | 1.19 | 201.58 |
| imported/sherlock/holmes-coword-watson | 14309 | 1324.74 ± 0.2% | not timed | not timed | 1300.24 ± 0.3% | 8.50 ± 0.4% | not timed | not timed | 1324.31 ± 0.3% | | 1.00 | 1.02 | 155.88 |
| imported/sherlock/quotes | 14437 | 1475.46 ± 1.4% | not timed | not timed | 2050.83 ± 0.9% | 40.64 ± 18.3% | not timed | not timed | 1480.60 ± 0.5% | | 1.00 | 0.72 | 36.31 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 29349.89 ± 0.7% | not timed | not timed | 28440.31 ± 0.2% | 48.14 ± 0.5% | not timed | not timed | 29343.52 ± 0.2% | | 1.00 | 1.03 | 609.63 |
| imported/sherlock/word-ending-n | 35297 | 494.21 ± 7.6% | not timed | not timed | 433.71 ± 0.1% | 28.31 ± 10.6% | not timed | not timed | 494.99 ± 0.5% | | 1.00 | 1.14 | 17.46 |
| imported/sherlock/repeated-class-negation | 2130 | 15741.01 ± 2.2% | not timed | not timed | 17820.44 ± 1.7% | 12.65 ± 0.2% | not timed | not timed | 15673.84 ± 2.1% | | 1.00 | 0.88 | 1244.43 |
| imported/sherlock/ing-suffix | 20547 | 592.59 ± 0.6% | not timed | not timed | 546.63 ± 0.2% | 33.85 ± 0.4% | not timed | not timed | 594.21 ± 0.4% | | 1.00 | 1.08 | 17.51 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1695.46 ± 0.6% | not timed | not timed | 2726.05 ± 0.6% | 24.51 ± 0.4% | not timed | not timed | 1692.55 ± 0.7% | | 1.00 | 0.62 | 69.18 |
| opt/accelerate/whole-line | 239963 | 561.11 ± 1.7% | not timed | not timed | 442.27 ± 0.2% | 112.18 ± 17.9% | not timed | not timed | 561.50 ± 2.3% | | 1.00 | 1.27 | 5.00 |
| opt/accelerate/non-dna | 16745 | 533.01 ± 6.1% | not timed | not timed | 505.27 ± 0.4% | 35.00 ± 19.9% | not timed | not timed | 535.39 ± 0.1% | | 1.00 | 1.05 | 15.23 |
| opt/backtrack/words-english | 40536 | 140.06 ± 1.2% | not timed | not timed | 122.10 ± 0.6% | 24.16 ± 8.9% | not timed | not timed | 140.16 ± 1.9% | | 1.00 | 1.15 | 5.80 |
| opt/fixed-length/too-small-ascii | 0 | 1410.03 ± 7.9% | not timed | not timed | 980.17 ± 2.7% | 142.76 ± 5.5% | not timed | not timed | 1419.67 ± 1.5% | | 0.99 | 1.44 | 9.88 |
| opt/fixed-length/too-big-ascii | 0 | 12825.37 ± 1.4% | not timed | not timed | 8087.28 ± 2.2% | 172.04 ± 7.1% | not timed | not timed | 12901.97 ± 1.4% | | 0.99 | 1.59 | 74.55 |
| opt/fixed-length/go33484-1 | 0 | 2476236.58 ± 0.6% | not timed | not timed | 1546613.72 ± 10.3% | 108551.50 ± 1.6% | not timed | not timed | 2481998.38 ± 1.5% | | 1.00 | 1.60 | 22.81 |
| opt/fixed-length/go33484-2 | 0 | 2475311.53 ± 1.2% | not timed | not timed | 1556695.63 ± 2.3% | 48723.26 ± 8.7% | not timed | not timed | 2475653.46 ± 1.6% | | 1.00 | 1.59 | 50.80 |
| opt/fixed-length/go33484-3 | 0 | 247273.12 ± 1.0% | not timed | not timed | 155038.55 ± 0.9% | 1108.44 ± 0.9% | not timed | not timed | 247270.89 ± 8.4% | | 1.00 | 1.59 | 223.08 |
| opt/literal-alt/one-pattern | 1 | 659.59 ± 3.6% | not timed | not timed | 654.66 ± 0.2% | 0.51 ± 0.4% | not timed | not timed | 659.62 ± 3.8% | | 1.00 | 1.01 | 1301.84 |
| opt/onepass/fn-predicate | 916 | 469.32 ± 0.8% | not timed | not timed | 443.94 ± 3.4% | 237.23 ± 16.6% | not timed | not timed | 471.01 ± 0.4% | | 1.00 | 1.06 | 1.98 |
| opt/onepass/first-three-words-english | 35128 | 192.29 ± 11.4% | not timed | not timed | 243.30 ± 0.3% | 98.37 ± 19.0% | not timed | not timed | 192.92 ± 0.5% | | 1.00 | 0.79 | 1.95 |
| opt/prefilter/literal-english | 1 | 41790.31 ± 1.5% | not timed | not timed | 36322.76 ± 0.4% | 24467.44 ± 10.0% | not timed | not timed | 41817.74 ± 0.4% | | 1.00 | 1.15 | 1.71 |
| opt/prefilter/literal-casei-english | 1 | 32268.05 ± 0.2% | not timed | not timed | 11893.16 ± 0.4% | 41.02 ± 0.8% | not timed | not timed | 32323.95 ± 0.2% | | 1.00 | 2.71 | 786.57 |
| opt/prefilter/literal-russian | 1 | 43046.33 ± 0.2% | not timed | not timed | 36563.45 ± 0.1% | 2227.63 ± 3.3% | not timed | not timed | 43003.46 ± 0.1% | | 1.00 | 1.18 | 19.32 |
| opt/prefilter/literal-casei-russian | 1 | 23742.55 ± 0.3% | not timed | not timed | 8985.94 ± 0.3% | 42.64 ± 0.6% | not timed | not timed | 23748.76 ± 0.2% | | 1.00 | 2.64 | 556.78 |
| opt/prefilter/rust-functions | 948 | 12870.00 ± 0.5% | not timed | not timed | 11466.56 ± 0.7% | 2111.86 ± 1.3% | not timed | not timed | 12856.20 ± 0.3% | | 1.00 | 1.12 | 6.09 |
| opt/reverse-anchored/word-end | 1 | 40337497.25 ± 0.7% | not timed | not timed | 37753211.99 ± 0.3% | 63.41 ± 0.4% | not timed | not timed | 40272523.83 ± 1.0% | | 1.00 | 1.07 | 636150.61 |
| opt/reverse-inner/holmes | 2593 | 12916.31 ± 1.4% | not timed | not timed | 16039.52 ± 4.9% | 28.16 ± 3.4% | not timed | not timed | 12916.98 ± 1.1% | | 1.00 | 0.81 | 458.75 |
| opt/reverse-inner/email | 47 | 29251.80 ± 0.3% | not timed | not timed | 29614.00 ± 0.2% | 38.63 ± 0.2% | not timed | not timed | 29268.54 ± 0.3% | | 1.00 | 0.99 | 757.27 |
| opt/reverse-inner/factored-prefix | 3542 | 631.31 ± 0.1% | not timed | not timed | 625.68 ± 0.1% | 15.07 ± 0.7% | not timed | not timed | 631.94 ± 0.3% | | 1.00 | 1.01 | 41.90 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23064.92 ± 5.0% | not timed | not timed | 643.44 ± 0.3% | 103.40 ± 0.7% | not timed | not timed | 23082.38 ± 0.4% | | 1.00 | 35.85 | 223.07 |
| opt/reverse-inner/no-quadratic-forward | 0 | 747.64 ± 1.9% | not timed | not timed | 296.54 ± 0.2% | 35.00 ± 0.4% | not timed | not timed | 748.28 ± 2.0% | | 1.00 | 2.52 | 21.36 |
| opt/reverse-suffix/holmes | 4073 | 13204.19 ± 0.7% | not timed | not timed | 14786.86 ± 0.4% | 28.09 ± 0.4% | not timed | not timed | 13236.43 ± 1.6% | | 1.00 | 0.89 | 470.00 |
| opt/reverse-suffix/no-quadratic | 0 | 23038.36 ± 0.2% | not timed | not timed | 642.72 ± 0.7% | 103.07 ± 1.9% | not timed | not timed | 23056.69 ± 0.5% | | 1.00 | 35.84 | 223.52 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 206.76 ± 7.4% | not timed | not timed | 230.70 ± 1.2% | 18.66 ± 13.5% | not timed | not timed | 210.02 ± 1.4% | | 0.98 | 0.90 | 11.08 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 209.40 ± 7.9% | not timed | not timed | 230.79 ± 1.8% | 19.05 ± 22.9% | not timed | not timed | 210.85 ± 0.7% | | 0.99 | 0.91 | 10.99 |
| reported/i1095-word-repetition/unicode-search | 512 | 153.66 ± 32.8% | not timed | not timed | 0.62 ± 0.2% | 131.45 ± 1.2% | not timed | not timed | 153.98 ± 32.0% | | 1.00 | 249.31 | 1.17 |
| reported/i1095-word-repetition/ascii-search | 256 | 345.91 ± 3.8% | not timed | not timed | 320.13 ± 2.6% | 119.89 ± 8.0% | not timed | not timed | 345.86 ± 1.7% | | 1.00 | 1.08 | 2.89 |
| reported/i13-subset-regex/original-ascii | 4094 | 10293.26 ± 0.9% | not timed | not timed | 4315.85 ± 0.5% | 12.57 ± 0.2% | not timed | not timed | 10350.59 ± 0.8% | | 0.99 | 2.38 | 818.89 |
| reported/i13-subset-regex/original-unicode | 4094 | 10285.49 ± 0.8% | not timed | not timed | 239.04 ± 2.0% | 12.57 ± 0.1% | not timed | not timed | 10327.35 ± 1.2% | | 1.00 | 43.03 | 818.57 |
| reported/i13-subset-regex/big-ascii | 1955 | 9584.39 ± 1.9% | not timed | not timed | 66.07 ± 3.4% | 10.91 ± 0.3% | not timed | not timed | 9608.48 ± 1.8% | | 1.00 | 145.06 | 878.51 |
| reported/i13-subset-regex/big-unicode | 1955 | 9523.59 ± 1.6% | not timed | not timed | 12.03 ± 55.3% | 10.89 ± 0.6% | not timed | not timed | 9556.39 ± 1.8% | | 1.00 | 791.56 | 874.53 |
| reported/i13-subset-regex/huge-ascii | 55 | 8955.88 ± 1.4% | not timed | not timed | 11.37 ± 0.1% | 10.10 ± 0.6% | not timed | not timed | 8962.32 ± 1.5% | | 1.00 | 787.81 | 886.30 |
| reported/i13-subset-regex/huge-unicode | 55 | 8877.63 ± 1.5% | not timed | not timed | 11.33 ± 0.3% | 10.13 ± 0.4% | not timed | not timed | 8890.19 ± 1.6% | | 1.00 | 783.69 | 876.05 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.86 ± 0.7% | not timed | not timed | 10.99 ± 0.3% | 10.11 ± 0.5% | not timed | not timed | 7.86 ± 0.4% | | 1.00 | 0.72 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.82 ± 0.7% | not timed | not timed | 11.34 ± 0.3% | 10.12 ± 0.5% | not timed | not timed | 7.88 ± 0.6% | | 0.99 | 0.69 | 0.77 |
| reported/i787-keywords/ascii | 5674 | 555.05 ± 1.0% | not timed | not timed | 153.58 ± 0.9% | 8.08 ± 0.2% | not timed | not timed | 555.66 ± 0.8% | | 1.00 | 3.61 | 68.71 |
| reported/i787-keywords/opt-ascii | 5674 | 552.89 ± 0.9% | not timed | not timed | 292.72 ± 0.6% | 12.57 ± 23.3% | not timed | not timed | 553.23 ± 2.0% | | 1.00 | 1.89 | 44.00 |
| slow/quadratic-regex-1x | 100 | 8.70 ± 0.4% | not timed | not timed | 6.78 ± 0.4% | 0.06 ± 0.5% | not timed | not timed | 8.70 ± 0.2% | | 1.00 | 1.28 | 134.49 |
| slow/quadratic-regex-2x | 199 | 3.87 ± 0.4% | not timed | not timed | 3.33 ± 0.3% | 0.02 ± 0.5% | not timed | not timed | 3.87 ± 0.5% | | 1.00 | 1.16 | 232.05 |
| slow/quadratic-haystack-1x | 100 | 31.10 ± 11.1% | not timed | not timed | 13.53 ± 0.2% | 1.31 ± 9.2% | not timed | not timed | 31.13 ± 3.5% | | 1.00 | 2.30 | 23.81 |
| slow/quadratic-haystack-2x | 200 | 28.40 ± 2.7% | not timed | not timed | 6.61 ± 0.2% | 0.71 ± 7.6% | not timed | not timed | 28.32 ± 0.7% | | 1.00 | 4.30 | 39.96 |
| unicode/codepoints/any-one | 1112064 | 383.48 ± 0.5% | not timed | not timed | 316.09 ± 1.0% | 19.09 ± 2.3% | not timed | not timed | 381.88 ± 4.8% | | 1.00 | 1.21 | 20.09 |
| unicode/codepoints/any-all | 4382592 | 290.97 ± 0.1% | not timed | not timed | 290.63 ± 0.3% | 144.83 ± 1.3% | not timed | not timed | 290.87 ± 0.2% | | 1.00 | 1.00 | 2.01 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.03 ± 0.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 639.17 ± 0.5% | not timed | not timed | 641.64 ± 0.0% | 181.51 ± 1.0% | not timed | not timed | 639.40 ± 0.2% | | 1.00 | 1.00 | 3.52 |
| unicode/overlapping-words/ascii | 6156 | 39.91 ± 0.7% | not timed | not timed | 52.86 ± 0.1% | 5.02 ± 2.5% | not timed | not timed | 40.99 ± 0.6% | | 0.97 | 0.75 | 7.95 |
| unicode/overlapping-words/english | 6156 | 20.43 ± 8.1% | not timed | not timed | 3.07 ± 0.2% | 2.95 ± 1.3% | not timed | not timed | 18.40 ± 0.7% | | 1.11 | 6.66 | 6.93 |
| unicode/overlapping-words/russian | 5710 | 8.42 ± 0.2% | not timed | not timed | 2.95 ± 0.2% | 7.28 ± 1.7% | not timed | not timed | 7.74 ± 0.4% | | 1.09 | 2.85 | 1.16 |
| unicode/word/boundary-any-english | 450561 | 136.57 ± 0.6% | not timed | not timed | 93.59 ± 0.4% | 12.45 ± 8.5% | not timed | not timed | 136.81 ± 1.0% | | 1.00 | 1.46 | 10.97 |
| unicode/word/boundary-long-english | 3466 | 645.97 ± 0.3% | not timed | not timed | 632.47 ± 0.1% | 38.43 ± 0.3% | not timed | not timed | 646.48 ± 0.2% | | 1.00 | 1.02 | 16.81 |
| unicode/word/around-holmes-english | 27 | 37452.19 ± 0.2% | not timed | not timed | 36103.50 ± 0.1% | 26.19 ± 0.5% | not timed | not timed | 37476.52 ± 0.4% | | 1.00 | 1.04 | 1430.20 |
| wild/bibleref/long | 874 | 606.29 ± 0.1% | not timed | not timed | 612.30 ± 0.3% | 9.54 ± 0.7% | not timed | not timed | 605.96 ± 0.4% | | 1.00 | 0.99 | 63.55 |
| wild/bibleref/short | 30 | 29.06 ± 11.5% | not timed | not timed | 38.21 ± 0.2% | 11.54 ± 40.4% | not timed | not timed | 26.26 ± 9.9% | | 1.11 | 0.76 | 2.52 |
| wild/bibleref/line | 874 | 532.92 ± 0.3% | not timed | not timed | 291.28 ± 0.3% | 10.89 ± 0.5% | not timed | not timed | 532.92 ± 0.5% | | 1.00 | 1.83 | 48.96 |
| wild/caddy/caddy | 6 | 471.51 ± 1.7% | not timed | not timed | 282.90 ± 0.1% | 92.84 ± 10.0% | not timed | not timed | 471.92 ± 7.9% | | 1.00 | 1.67 | 5.08 |
| wild/dot-star-capture/rust-src-tools | 6 | 1528.16 ± 0.6% | not timed | not timed | 353.06 ± 0.6% | 17.63 ± 1.6% | not timed | not timed | 1529.18 ± 1.0% | | 1.00 | 4.33 | 86.67 |
| wild/ruff/noqa | 84 | 570.14 ± 0.5% | not timed | not timed | 565.22 ± 0.7% | 25.70 ± 2.4% | not timed | not timed | 571.91 ± 0.4% | | 1.00 | 1.01 | 22.19 |
| wild/ruff/unnecessary-coding-comment | 16 | 1141.35 ± 1.9% | not timed | not timed | 747.13 ± 0.3% | 164.11 ± 4.8% | not timed | not timed | 1134.78 ± 3.9% | | 1.01 | 1.53 | 6.95 |
| wild/ruff/string-quote-prefix | 2972 | 1625.38 ± 1.5% | not timed | not timed | 534.30 ± 0.2% | 429.03 ± 13.0% | not timed | not timed | 1637.36 ± 19.6% | | 0.99 | 3.04 | 3.79 |
| wild/ruff/space-around-operator | 1224378 | 258.52 ± 2.1% | not timed | not timed | 247.05 ± 0.5% | 22.03 ± 2.1% | not timed | not timed | 260.84 ± 1.2% | | 0.99 | 1.05 | 11.73 |
| wild/ruff/shebang | 282 | 1014.78 ± 8.3% | not timed | not timed | 436.26 ± 0.3% | 148.33 ± 10.7% | not timed | not timed | 1047.54 ± 7.9% | | 0.97 | 2.33 | 6.84 |
| wild/rustsec-cargo-audit/original-unix | 471 | 16298.17 ± 4.0% | not timed | not timed | 18286.44 ± 0.2% | 7877.96 ± 1.0% | not timed | not timed | 16335.52 ± 0.5% | | 1.00 | 0.89 | 2.07 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15690.43 ± 0.7% | not timed | not timed | 17607.97 ± 0.3% | 7305.08 ± 0.5% | not timed | not timed | 15674.91 ± 0.4% | | 1.00 | 0.89 | 2.15 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16207.31 ± 2.1% | not timed | not timed | 18245.95 ± 0.4% | 7382.37 ± 39.4% | not timed | not timed | 16214.19 ± 2.1% | | 1.00 | 0.89 | 2.20 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14737.56 ± 4.5% | not timed | not timed | 18135.96 ± 0.2% | 7781.97 ± 1.8% | not timed | not timed | 14726.42 ± 0.4% | | 1.00 | 0.81 | 1.89 |
| wild/url/search | 234965 | 486.22 ± 0.6% | not timed | not timed | 76.22 ± 0.3% | 2.74 ± 0.8% | not timed | not timed | 486.69 ± 0.4% | | 1.00 | 6.38 | 177.42 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 5.6% | not timed | not timed | 0.01 ± 2.1% | 0.01 ± 17.0% | not timed | not timed | 0.03 ± 57.4% | | 1.00 | 3.50 | 4.10 |
| dictionary/compile/english-15 | 1 | 0.37 ± 0.9% | not timed | not timed | 0.09 ± 3.0% | 0.12 ± 18.4% | not timed | not timed | 0.37 ± 5.5% | | 1.00 | 4.34 | 3.14 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 15.6% | not timed | not timed | 0.02 ± 2.9% | 40.13 ± 12.2% | not timed | not timed | 0.24 ± 17.2% | | 0.99 | 9.74 | 0.0060 |
| reported/i1095-word-repetition/ascii-compile | 1 | 44.47 ± 15.1% | not timed | not timed | 16.37 ± 7.8% | 66.49 ± 14.9% | not timed | not timed | 44.78 ± 19.5% | | 0.99 | 2.72 | 0.67 |
| reported/i787-keywords/compile | 1 | 41.66 ± 19.1% | not timed | not timed | 2.32 ± 0.5% | 20.44 ± 26.8% | not timed | not timed | 42.01 ± 19.4% | | 0.99 | 17.96 | 2.04 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 444.17 ± 5.4% | not timed | not timed | 158.28 ± 2.8% | 719.06 ± 22.1% | not timed | not timed | 454.53 ± 9.6% | | 0.98 | 2.81 | 0.62 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 58.35 ± 4.0% | not timed | not timed | 5.05 ± 2.3% | 51.13 ± 4.4% | not timed | not timed | 59.63 ± 12.8% | | 0.98 | 11.54 | 1.14 |
| unicode/compile/one-letter | 53 | 7.72 ± 4.9% | not timed | not timed | 6.09 ± 0.5% | 70.20 ± 10.2% | not timed | not timed | 7.80 ± 17.3% | | 0.99 | 1.27 | 0.11 |
| unicode/compile/fifty-letters | 1 | 1.09 ± 4.5% | not timed | not timed | 0.13 ± 1.7% | 73.96 ± 15.3% | not timed | not timed | 1.11 ± 2.1% | | 0.98 | 8.36 | 0.0148 |
| unicode/compile/fifty-letters-ascii | 1 | 228.00 ± 3.2% | not timed | not timed | 70.41 ± 0.7% | 227.23 ± 18.2% | not timed | not timed | 227.92 ± 4.6% | | 1.00 | 3.24 | 1.00 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 477.21 ± 8.9% | not timed | not timed | 50.86 ± 7.5% | 855.82 ± 4.0% | not timed | not timed | 495.62 ± 5.4% | | 0.96 | 9.38 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 807.06 ± 3.9% | not timed | not timed | 193.02 ± 0.1% | 843.84 ± 16.3% | not timed | not timed | 803.17 ± 7.1% | | 1.00 | 4.18 | 0.96 |
| unicode/compile/negated-class-matches-codepoint | 1 | 415.25 ± 3.5% | not timed | not timed | 53.54 ± 0.6% | 1549.81 ± 2.6% | not timed | not timed | 418.36 ± 4.1% | | 0.99 | 7.76 | 0.27 |
| wild/bibleref/compile | 3 | 6.64 ± 15.3% | not timed | not timed | 2.39 ± 0.6% | 36.16 ± 14.4% | not timed | not timed | 6.68 ± 4.6% | | 0.99 | 2.78 | 0.18 |
| wild/url/compile | 1 | 0.72 ± 19.8% | not timed | not timed | 0.19 ± 1.2% | 0.48 ± 22.7% | not timed | not timed | 0.73 ± 0.4% | | 0.99 | 3.89 | 1.50 |

