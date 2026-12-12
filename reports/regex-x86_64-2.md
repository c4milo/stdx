# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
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
| literal: a word | 217 | 44984.70 ± 8.2% | 10878.82 ± 8.0% | 30.45 ± 11.8% | 36208.60 ± 10.0% | 10415.13 ± 12.8% | 11.37 ± 7.3% | 94.54 ± 10.1% | 43936.29 ± 5.8% | 4.14 | 1.02 | 1.24 | 4.32 |
| literal: a word that is not there | 0 | 56884.17 ± 13.3% | 9952.82 ± 19.6% | 32.24 ± 13.9% | 40047.80 ± 13.2% | 40884.42 ± 10.6% | 12.18 ± 11.7% | 94.48 ± 11.2% | 59368.03 ± 9.9% | 5.72 | 0.96 | 1.42 | 1.39 |
| literal: one of four words | 661 | 14261.14 ± 5.4% | 1530.47 ± 8.9% | 16.73 ± 6.4% | 10187.16 ± 8.6% | 22.15 ± 9.9% | 4.14 ± 7.0% | 7.16 ± 11.2% | 14163.31 ± 10.4% | 9.32 | 1.01 | 1.40 | 643.79 |
| literal: a word in any case | 217 | 38960.00 ± 10.8% | 1550.15 ± 8.2% | 23.15 ± 7.4% | 10289.35 ± 6.7% | 43.99 ± 6.4% | refused | differs | 39233.14 ± 8.3% | 25.13 | 0.99 | 3.79 | 885.57 |
| literal: an href attribute | 33 | 38510.92 ± 6.3% | 576.56 ± 5.6% | 31.23 ± 5.0% | 33426.88 ± 9.8% | 2651.17 ± 9.6% | 9.01 ± 9.8% | 87.10 ± 15.6% | 38485.52 ± 14.9% | 66.79 | 1.00 | 1.15 | 14.53 |
| literal: a word, second text | 123 | 47294.24 ± 13.0% | 5871.89 ± 6.2% | 31.39 ± 10.1% | 36281.54 ± 6.0% | 10344.47 ± 5.4% | 13.73 ± 6.7% | 86.22 ± 10.3% | 48216.20 ± 5.3% | 8.05 | 0.98 | 1.30 | 4.57 |
| class: two capitalized words | 1331 | 1080.39 ± 11.3% | 594.79 ± 11.2% | 29.60 ± 10.4% | 542.85 ± 11.4% | 40.31 ± 7.1% | 10.27 ± 8.4% | 73.82 ± 16.7% | 1029.65 ± 11.7% | 1.82 | 1.05 | 1.99 | 26.80 |
| class: a word that ends in ing | 3399 | 533.91 ± 11.5% | 533.42 ± 12.1% | 20.93 ± 11.8% | 489.87 ± 5.0% | 28.96 ± 22.6% | 5.73 ± 10.7% | 18.87 ± 15.2% | 529.15 ± 7.5% | 1.00 | 1.01 | 1.09 | 18.44 |
| class: a word in capitals | 2332 | 1489.81 ± 10.9% | 558.10 ± 11.6% | 33.38 ± 19.3% | 535.33 ± 7.5% | 40.96 ± 15.2% | 11.97 ± 15.5% | 96.09 ± 13.4% | 1458.33 ± 10.7% | 2.67 | 1.02 | 2.78 | 36.37 |
| class: a number | 8288 | 2892.63 ± 9.3% | 796.44 ± 13.7% | 32.07 ± 8.8% | 1669.02 ± 12.0% | 45.96 ± 14.0% | 0.36 ± 2.9% | 73.70 ± 16.1% | 2785.46 ± 14.2% | 3.63 | 1.04 | 1.73 | 62.94 |
| class: two capitalized words, second text | 5359 | 495.79 ± 12.2% | 509.80 ± 12.8% | 26.89 ± 10.8% | 465.81 ± 15.0% | 33.64 ± 19.2% | 12.01 ± 12.5% | 68.97 ± 12.6% | 516.88 ± 12.9% | 0.97 | 0.96 | 1.06 | 14.74 |
| other: a word between two words | 6104 | 777.05 ± 8.5% | 555.24 ± 11.5% | 27.49 ± 11.3% | 762.02 ± 13.7% | 113.98 ± 20.4% | 7.79 ± 7.0% | 76.66 ± 8.1% | 808.02 ± 10.8% | 1.40 | 0.96 | 1.02 | 6.82 |
| other: a number before a unit, second text | 1481 | 9702.54 ± 10.5% | 1049.11 ± 15.2% | 30.12 ± 12.4% | 7520.05 ± 8.2% | 39.75 ± 10.5% | 13.06 ± 12.1% | 71.67 ± 34.0% | 10004.70 ± 11.3% | 9.25 | 0.97 | 1.29 | 244.10 |
| other: a heading's start tag | 110 | 23058.48 ± 13.2% | 660.84 ± 15.7% | 30.31 ± 13.5% | 2366.90 ± 21.3% | 1785.30 ± 13.5% | 10.52 ± 7.7% | 100.94 ± 11.0% | 22092.64 ± 14.6% | 34.89 | 1.04 | 9.74 | 12.92 |
| other: a whole word | 217 | 27706.18 ± 6.6% | 540.11 ± 10.0% | 30.37 ± 10.8% | 25267.26 ± 10.8% | 50.52 ± 12.8% | 10.60 ± 11.2% | 55.10 ± 12.6% | 29222.46 ± 10.3% | 51.30 | 0.95 | 1.10 | 548.45 |
| other: a line's first word, second text | 3716 | 2776.07 ± 12.7% | 565.02 ± 17.7% | 34.08 ± 12.6% | 2238.31 ± 8.1% | 63.04 ± 17.7% | refused | refused | 2662.06 ± 15.2% | 4.91 | 1.04 | 1.24 | 44.04 |
| other: fourteen octets before an x | 87 | 33025.47 ± 14.2% | 224.23 ± 15.5% | 8.86 ± 13.8% | 3205.42 ± 6.9% | 9.99 ± 7.1% | differs | 16.87 ± 21.2% | 31525.85 ± 7.7% | 147.29 | 1.05 | 10.30 | 3306.12 |
| other: a Greek word | 21815 | 547.87 ± 10.9% | 389.66 ± 13.9% | 39.30 ± 9.0% | 272.54 ± 8.2% | 51.82 ± 19.9% | differs | refused | 518.32 ± 9.0% | 1.41 | 1.06 | 2.01 | 10.57 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 27.88 ± 18.4% | 29.37 ± 8.3% | 1.04 ± 11.4% | 18.55 ± 10.2% | 2.42 ± 9.4% | differs | 3.74 ± 24.6% | 28.15 ± 8.4% | 0.95 | 0.99 | 1.50 | 11.54 |
| a UUID | 32895 | 25.12 ± 9.1% | 25.04 ± 19.8% | 0.86 ± 11.3% | 13.84 ± 5.5% | 2.91 ± 9.4% | 0.50 ± 7.4% | 3.26 ± 8.4% | 26.74 ± 6.0% | 1.00 | 0.94 | 1.82 | 8.62 |
| an IPv4 address | 33176 | 38.36 ± 8.0% | 38.79 ± 9.4% | 2.35 ± 10.4% | 26.12 ± 8.2% | 6.52 ± 9.8% | differs | 3.93 ± 7.5% | 37.64 ± 9.6% | 0.99 | 1.02 | 1.47 | 5.89 |
| a date and time | 32954 | 34.52 ± 9.8% | 32.71 ± 6.4% | 1.76 ± 9.7% | 19.57 ± 10.8% | 7.92 ± 11.7% | 0.90 ± 12.4% | 6.75 ± 3.1% | 35.21 ± 7.0% | 1.06 | 0.98 | 1.76 | 4.36 |
| a field path | 32606 | 31.87 ± 7.4% | 32.97 ± 7.4% | 1.20 ± 4.1% | 21.79 ± 4.7% | 3.30 ± 6.2% | differs | 2.83 ± 8.6% | 30.70 ± 9.6% | 0.97 | 1.04 | 1.46 | 9.67 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.22 ± 7.2% | 9.99 ± 8.5% | 10.21 ± 7.4% | 12.13 ± 3.1% | 5.42 ± 12.2% | 0.73 ± 11.5% | none | 10.42 ± 8.1% | 1.02 | 0.98 | 0.84 | 1.89 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 225.91 ± 8.6% | 221.44 ± 9.8% | 267.48 ± 8.3% | 92.28 ± 7.9% | 231.66 ± 9.5% | 646.80 ± 3.6% | 4295.17 ± 9.7% | 218.85 ± 10.7% | 1.02 | 1.03 | 2.45 | 0.98 |
| a UUID | 62 | 156.36 ± 9.9% | 150.02 ± 12.3% | 173.48 ± 7.2% | 53.46 ± 12.0% | 113.21 ± 11.0% | 223.09 ± 17.6% | 4629.72 ± 24.8% | 154.34 ± 8.4% | 1.04 | 1.01 | 2.92 | 1.38 |
| an IPv4 address | 29 | 410.58 ± 8.3% | 425.56 ± 11.3% | 599.08 ± 9.5% | 78.06 ± 5.9% | 137.73 ± 8.6% | 381.79 ± 11.3% | 7928.44 ± 12.4% | 421.41 ± 7.4% | 0.96 | 0.97 | 5.26 | 2.98 |
| a date and time | 56 | 305.26 ± 28.6% | 326.84 ± 27.2% | 404.78 ± 12.0% | 82.77 ± 12.8% | 146.40 ± 16.7% | 415.86 ± 8.2% | 4939.93 ± 6.6% | 323.70 ± 12.8% | 0.93 | 0.94 | 3.69 | 2.09 |
| a field path | 39 | 236.16 ± 11.7% | 236.52 ± 7.8% | 262.42 ± 11.4% | 89.85 ± 12.7% | 216.05 ± 8.1% | 710.07 ± 10.8% | 5477.10 ± 6.9% | 223.41 ± 13.1% | 1.00 | 1.06 | 2.63 | 1.09 |
| literal: a word | 7 | 660.72 ± 8.1% | 709.45 ± 6.7% | 1301.04 ± 8.3% | 622.77 ± 6.2% | 768.96 ± 10.1% | 1520.60 ± 7.3% | 25712.20 ± 7.8% | 646.19 ± 9.3% | 0.93 | 1.02 | 1.06 | 0.86 |
| literal: a word that is not there | 8 | 601.20 ± 11.0% | 681.35 ± 11.4% | 1153.11 ± 10.8% | 577.01 ± 13.0% | 705.37 ± 10.0% | 1391.85 ± 6.8% | 25064.12 ± 5.9% | 640.88 ± 11.2% | 0.88 | 0.94 | 1.04 | 0.85 |
| literal: one of four words | 26 | 255.77 ± 10.2% | 406.01 ± 8.0% | 585.60 ± 7.8% | 51.62 ± 8.2% | 271.54 ± 34.7% | 522.62 ± 12.9% | 14664.67 ± 12.4% | 251.40 ± 6.8% | 0.63 | 1.02 | 4.95 | 0.94 |
| literal: a word in any case | 11 | 459.22 ± 21.7% | 484.28 ± 7.4% | 714.07 ± 7.1% | 17.46 ± 7.8% | 816.34 ± 7.3% | refused | 20800.69 ± 7.9% | 451.96 ± 5.9% | 0.95 | 1.02 | 26.30 | 0.56 |
| literal: an href attribute | 12 | 350.78 ± 7.0% | 373.97 ± 5.8% | 493.15 ± 19.3% | 48.16 ± 11.9% | 550.57 ± 9.2% | 1160.00 ± 6.4% | 19924.05 ± 8.6% | 364.43 ± 12.6% | 0.94 | 0.96 | 7.28 | 0.64 |
| literal: a word, second text | 10 | 558.70 ± 11.2% | 613.98 ± 12.2% | 1024.89 ± 10.3% | 518.27 ± 16.1% | 603.84 ± 11.8% | 1176.18 ± 22.5% | 23730.27 ± 11.8% | 599.68 ± 14.6% | 0.91 | 0.93 | 1.08 | 0.93 |
| class: two capitalized words | 23 | 475.62 ± 12.7% | 492.14 ± 11.6% | 803.06 ± 5.9% | 114.43 ± 10.0% | 590.28 ± 5.2% | 1207.36 ± 8.8% | 7251.40 ± 7.4% | 466.69 ± 8.7% | 0.97 | 1.02 | 4.16 | 0.81 |
| class: a word that ends in ing | 9 | 547.81 ± 6.1% | 644.26 ± 5.9% | 1217.06 ± 7.5% | 147.11 ± 13.9% | 815.30 ± 16.5% | 1678.64 ± 18.1% | 16217.96 ± 5.7% | 544.77 ± 5.3% | 0.85 | 1.01 | 3.72 | 0.67 |
| class: a word in capitals | 16 | 500.19 ± 8.1% | 560.63 ± 18.4% | 899.78 ± 13.2% | 140.31 ± 14.2% | 806.91 ± 6.9% | 1542.52 ± 5.2% | 9353.38 ± 6.6% | 503.86 ± 10.6% | 0.89 | 0.99 | 3.56 | 0.62 |
| class: a number | 6 | 620.76 ± 9.3% | 659.89 ± 14.6% | 1386.15 ± 6.8% | 46.21 ± 7.6% | 1538.01 ± 5.8% | 2756.02 ± 13.6% | 19689.54 ± 9.3% | 588.78 ± 11.2% | 0.94 | 1.05 | 13.43 | 0.40 |
| class: two capitalized words, second text | 23 | 469.72 ± 9.6% | 495.59 ± 8.6% | 766.88 ± 6.5% | 114.93 ± 6.0% | 581.35 ± 9.1% | 1140.65 ± 10.9% | 7046.02 ± 10.4% | 449.62 ± 8.6% | 0.95 | 1.04 | 4.09 | 0.81 |
| other: a word between two words | 13 | 549.98 ± 7.9% | 588.31 ± 7.9% | 929.94 ± 7.9% | 149.94 ± 9.4% | 566.75 ± 11.1% | 1239.45 ± 8.7% | 15352.84 ± 7.6% | 550.67 ± 15.1% | 0.93 | 1.00 | 3.67 | 0.97 |
| other: a number before a unit, second text | 15 | 396.79 ± 11.7% | 434.92 ± 8.1% | 661.80 ± 7.1% | 43.38 ± 12.4% | 706.12 ± 8.8% | 1433.39 ± 9.0% | 15562.29 ± 7.7% | 398.35 ± 7.6% | 0.91 | 1.00 | 9.15 | 0.56 |
| other: a heading's start tag | 13 | 368.47 ± 9.8% | 373.80 ± 10.1% | 512.90 ± 7.2% | 43.97 ± 6.1% | 694.46 ± 8.4% | 1335.01 ± 5.7% | 17350.94 ± 5.9% | 368.69 ± 15.9% | 0.99 | 1.00 | 8.38 | 0.53 |
| other: a whole word | 11 | 569.33 ± 3.4% | 609.95 ± 9.7% | 1013.97 ± 13.5% | 126.43 ± 11.1% | 676.34 ± 12.3% | 1314.54 ± 8.2% | 24821.80 ± 7.2% | 574.74 ± 9.7% | 0.93 | 0.99 | 4.50 | 0.84 |
| other: a line's first word, second text | 17 | 502.18 ± 10.6% | 549.45 ± 13.0% | 945.89 ± 7.7% | 133.17 ± 10.7% | 769.72 ± 7.8% | refused | refused | 519.67 ± 7.1% | 0.91 | 0.97 | 3.77 | 0.65 |
| other: fourteen octets before an x | 16 | 99.51 ± 8.4% | 149.24 ± 7.5% | 172.09 ± 7.6% | 17.00 ± 8.0% | 503.10 ± 13.5% | 528.87 ± 5.5% | 13468.08 ± 3.9% | 100.10 ± 8.9% | 0.67 | 0.99 | 5.85 | 0.20 |
| other: a Greek word | 8 | 416.65 ± 10.9% | 587.57 ± 10.3% | 986.94 ± 16.8% | 60.19 ± 9.8% | 1546.81 ± 6.0% | 2639.51 ± 4.7% | refused | 407.67 ± 7.7% | 0.71 | 1.02 | 6.92 | 0.27 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 51458.22 ± 7.7% | not timed | not timed | 31820.07 ± 11.0% | 2636.98 ± 19.6% | not timed | not timed | 52580.22 ± 8.0% | | 0.98 | 1.62 | 19.51 |
| 01-literal/sherlock-casei-en | 522 | 42296.20 ± 10.5% | not timed | not timed | 8474.87 ± 5.8% | 32.72 ± 6.6% | not timed | not timed | 42391.72 ± 8.9% | | 1.00 | 4.99 | 1292.49 |
| 01-literal/sherlock-ru | 724 | 49064.50 ± 17.6% | not timed | not timed | 32714.02 ± 12.3% | 1195.83 ± 9.7% | not timed | not timed | 48551.28 ± 9.8% | | 1.01 | 1.50 | 41.03 |
| 01-literal/sherlock-casei-ru | 746 | 11237.44 ± 8.7% | not timed | not timed | 7252.66 ± 7.3% | 35.73 ± 6.7% | not timed | not timed | 11690.19 ± 10.6% | | 0.96 | 1.55 | 314.53 |
| 01-literal/sherlock-zh | 30 | 55814.56 ± 6.9% | not timed | not timed | 38390.88 ± 11.8% | 1436.55 ± 10.7% | not timed | not timed | 53851.93 ± 7.8% | | 1.04 | 1.45 | 38.85 |
| 02-literal-alternate/sherlock-en | 714 | 13002.18 ± 5.1% | not timed | not timed | 10519.44 ± 10.9% | 18.01 ± 9.6% | not timed | not timed | 12962.87 ± 11.5% | | 1.00 | 1.24 | 721.96 |
| 02-literal-alternate/sherlock-casei-en | 725 | 4765.31 ± 20.3% | not timed | not timed | 2198.66 ± 8.1% | 11.32 ± 11.7% | not timed | not timed | 4834.33 ± 13.5% | | 0.99 | 2.17 | 421.11 |
| 02-literal-alternate/sherlock-ru | 899 | 10075.90 ± 5.6% | not timed | not timed | 9048.13 ± 6.4% | 23.33 ± 6.6% | not timed | not timed | 10203.78 ± 8.3% | | 0.99 | 1.11 | 431.95 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2475.87 ± 9.1% | not timed | not timed | 1157.50 ± 11.8% | 9.99 ± 10.2% | not timed | not timed | 2292.18 ± 12.4% | | 1.08 | 2.14 | 247.76 |
| 02-literal-alternate/sherlock-zh | 207 | 19126.37 ± 7.6% | not timed | not timed | 11691.38 ± 9.9% | 32.50 ± 9.2% | not timed | not timed | 18923.93 ± 9.5% | | 1.01 | 1.64 | 588.49 |
| 03-date/ascii | 111817 | 135.72 ± 17.4% | not timed | not timed | 97.64 ± 6.6% | 0.22 ± 2.9% | not timed | not timed | 139.36 ± 4.6% | | 0.97 | 1.39 | 609.80 |
| 04-ruff-noqa/real | 84 | 460.45 ± 10.3% | not timed | not timed | 469.10 ± 9.0% | 19.54 ± 4.8% | not timed | not timed | 471.83 ± 12.7% | | 0.98 | 0.98 | 23.57 |
| 04-ruff-noqa/tweaked | 44 | 860.90 ± 17.4% | not timed | not timed | 438.29 ± 12.1% | 352.80 ± 15.9% | not timed | not timed | 866.37 ± 18.8% | | 0.99 | 1.96 | 2.44 |
| 05-lexer-veryl/single | 124800 | 3.77 ± 16.4% | not timed | not timed | 4.88 ± 11.3% | 0.23 ± 1.6% | not timed | not timed | 3.94 ± 3.0% | | 0.96 | 0.77 | 16.35 |
| 06-cloud-flare-redos/original | 107 | 402.38 ± 11.3% | not timed | not timed | 201.78 ± 10.7% | 23.49 ± 10.2% | not timed | not timed | 406.51 ± 15.2% | | 0.99 | 1.99 | 17.13 |
| 06-cloud-flare-redos/simplified-short | 102 | 421.79 ± 14.7% | not timed | not timed | 220.91 ± 15.5% | 24.14 ± 14.3% | not timed | not timed | 425.06 ± 11.8% | | 0.99 | 1.91 | 17.47 |
| 06-cloud-flare-redos/simplified-long | 10000 | 541.67 ± 11.3% | not timed | not timed | 232.88 ± 10.1% | 27.42 ± 10.9% | not timed | not timed | 539.97 ± 10.9% | | 1.00 | 2.33 | 19.76 |
| 07-unicode-character-data/parse-line | 558784 | 223.91 ± 14.3% | not timed | not timed | 176.79 ± 7.5% | 44.10 ± 10.1% | not timed | not timed | 233.44 ± 13.8% | | 0.96 | 1.27 | 5.08 |
| 08-words/all-english | 56691 | 115.99 ± 12.4% | not timed | not timed | 74.47 ± 14.2% | 12.21 ± 26.1% | not timed | not timed | 115.76 ± 17.0% | | 1.00 | 1.56 | 9.50 |
| 08-words/long-english | 839 | 593.53 ± 10.9% | not timed | not timed | 551.73 ± 7.6% | 33.48 ± 5.9% | not timed | not timed | 590.50 ± 9.3% | | 1.01 | 1.08 | 17.73 |
| 09-aws-keys/full | 0 | 1018.75 ± 20.0% | not timed | not timed | 512.90 ± 8.9% | 62.11 ± 9.3% | not timed | not timed | 1022.79 ± 17.0% | | 1.00 | 1.99 | 16.40 |
| 09-aws-keys/quick | 0 | 1117.25 ± 11.5% | not timed | not timed | 932.15 ± 12.2% | 387.18 ± 13.7% | not timed | not timed | 1155.35 ± 32.4% | | 0.97 | 1.20 | 2.89 |
| 10-bounded-repeat/letters-en | 1833 | 611.50 ± 13.0% | not timed | not timed | 517.48 ± 11.6% | 20.93 ± 35.5% | not timed | not timed | 645.44 ± 12.4% | | 0.95 | 1.18 | 29.21 |
| 10-bounded-repeat/letters-ru | 3475 | 453.95 ± 13.0% | not timed | not timed | 456.64 ± 10.9% | 23.15 ± 8.0% | not timed | not timed | 477.74 ± 14.2% | | 0.95 | 0.99 | 19.61 |
| 10-bounded-repeat/context | 53 | 98.83 ± 10.4% | not timed | not timed | 64.19 ± 10.5% | 21.51 ± 10.6% | not timed | not timed | 100.10 ± 15.0% | | 0.99 | 1.54 | 4.59 |
| 10-bounded-repeat/capitals | 11 | 592.31 ± 15.6% | not timed | not timed | 544.67 ± 11.3% | 35.03 ± 11.0% | not timed | not timed | 629.74 ± 9.8% | | 0.94 | 1.09 | 16.91 |
| 11-unstructured-to-json/extract | 600 | 66.39 ± 18.9% | not timed | not timed | 70.15 ± 13.9% | 50.02 ± 14.0% | not timed | not timed | 63.58 ± 31.1% | | 1.04 | 0.95 | 1.33 |
| 12-dictionary/single | 1 | 443.90 ± 13.3% | not timed | not timed | 465.23 ± 12.8% | 0.36 ± 14.9% | not timed | not timed | 470.06 ± 16.7% | | 0.94 | 0.95 | 1216.73 |
| 14-quadratic/1x | 100 | 25.35 ± 15.4% | not timed | not timed | 10.73 ± 10.6% | 0.89 ± 10.1% | not timed | not timed | 25.65 ± 15.2% | | 0.99 | 2.36 | 28.59 |
| 14-quadratic/2x | 200 | 21.52 ± 20.9% | not timed | not timed | 5.83 ± 13.0% | 0.50 ± 10.9% | not timed | not timed | 22.65 ± 16.2% | | 0.95 | 3.69 | 43.42 |
| 14-quadratic/10x | 1000 | 13.35 ± 12.5% | not timed | not timed | 1.07 ± 12.0% | 0.11 ± 6.9% | not timed | not timed | 13.03 ± 11.8% | | 1.02 | 12.43 | 124.05 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 9.0% | not timed | not timed | 0.42 ± 11.9% | 0.58 ± 16.9% | not timed | not timed | 1.19 ± 13.0% | | 0.93 | 2.64 | 1.90 |
| 04-ruff-noqa/compile-real | 1 | 106.45 ± 13.6% | not timed | not timed | 16.88 ± 12.4% | 161.99 ± 16.6% | not timed | not timed | 119.07 ± 16.5% | | 0.89 | 6.31 | 0.66 |
| 05-lexer-veryl/compile-single | 1 | 14.80 ± 16.1% | not timed | not timed | 2.60 ± 9.2% | 6.91 ± 15.8% | not timed | not timed | 13.49 ± 8.2% | | 1.10 | 5.68 | 2.14 |
| 07-unicode-character-data/compile | 1 | 117.42 ± 8.2% | not timed | not timed | 28.45 ± 8.4% | 39.88 ± 12.3% | not timed | not timed | 117.98 ± 16.4% | | 1.00 | 4.13 | 2.94 |
| 09-aws-keys/compile-full | 1 | 50.23 ± 13.5% | not timed | not timed | 9.29 ± 15.6% | 24.72 ± 18.3% | not timed | not timed | 47.90 ± 9.5% | | 1.05 | 5.41 | 2.03 |
| 09-aws-keys/compile-quick | 1 | 169.18 ± 16.2% | not timed | not timed | 52.49 ± 10.2% | 145.49 ± 15.3% | not timed | not timed | 177.63 ± 11.2% | | 0.95 | 3.22 | 1.16 |
| 10-bounded-repeat/compile-context | 1 | 55.16 ± 8.4% | not timed | not timed | 13.21 ± 11.9% | 19.20 ± 9.9% | not timed | not timed | 54.03 ± 5.3% | | 1.02 | 4.17 | 2.87 |
| 10-bounded-repeat/compile-capitals | 1 | 78.99 ± 5.8% | not timed | not timed | 9.39 ± 7.3% | 27.36 ± 15.0% | not timed | not timed | 82.45 ± 10.5% | | 0.96 | 8.41 | 2.89 |
| 11-unstructured-to-json/compile | 1 | 172.51 ± 8.0% | not timed | not timed | 43.50 ± 7.8% | 71.21 ± 6.5% | not timed | not timed | 186.29 ± 37.1% | | 0.93 | 3.97 | 2.42 |
| 12-dictionary/compile-single | 1 | 0.31 ± 13.0% | not timed | not timed | 0.08 ± 38.8% | 0.11 ± 27.7% | not timed | not timed | 0.31 ± 7.8% | | 1.01 | 3.88 | 2.79 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 6.36 ± 9.3% | not timed | not timed | 6.50 ± 4.1% | 0.59 ± 26.3% | not timed | not timed | 6.51 ± 11.3% | | 0.98 | 0.98 | 10.79 |
| dictionary/search/english-10 | 690 | 324.59 ± 14.4% | not timed | not timed | 134.61 ± 11.5% | 0.01 ± 2.1% | not timed | not timed | 315.55 ± 19.8% | | 1.03 | 2.41 | 53242.73 |
| dictionary/search/english-15 | 15 | 446.56 ± 8.7% | not timed | not timed | 410.99 ± 5.2% | 0.32 ± 4.2% | not timed | not timed | 442.01 ± 9.6% | | 1.01 | 1.09 | 1404.62 |
| folly/awyer-inn-busted | 1 | 20984.27 ± 10.8% | not timed | not timed | 113.77 ± 4.4% | 40.65 ± 10.8% | not timed | not timed | 20483.18 ± 9.3% | | 1.02 | 184.45 | 516.26 |
| folly/literal-never-match-rare | 0 | 59562.71 ± 6.0% | not timed | not timed | 39760.99 ± 7.2% | 60616.09 ± 7.0% | not timed | not timed | 59211.62 ± 8.0% | | 1.01 | 1.50 | 0.98 |
| folly/literal-never-match-frequent | 0 | 46860.59 ± 5.4% | not timed | not timed | 41110.32 ± 9.0% | 2237.82 ± 6.1% | not timed | not timed | 44836.38 ± 5.3% | | 1.05 | 1.14 | 20.94 |
| folly/literal-never-match-tricksy | 1 | 23055.93 ± 4.6% | not timed | not timed | 5482.57 ± 8.9% | 1574.52 ± 12.9% | not timed | not timed | 22814.28 ± 6.4% | | 1.01 | 4.21 | 14.64 |
| grep/every-line | 239963 | 1200.98 ± 8.3% | not timed | not timed | 847.18 ± 8.6% | 362.20 ± 36.8% | not timed | not timed | 1250.96 ± 9.2% | | 0.96 | 1.42 | 3.32 |
| grep/long-words-ascii | 5073 | 478.25 ± 10.5% | not timed | not timed | 428.23 ± 9.8% | 44.32 ± 15.9% | not timed | not timed | 492.54 ± 10.5% | | 0.97 | 1.12 | 10.79 |
| imported/leipzig/twain | 811 | 50352.88 ± 9.6% | not timed | not timed | 39118.89 ± 13.0% | 11982.52 ± 16.3% | not timed | not timed | 50228.75 ± 10.9% | | 1.00 | 1.29 | 4.20 |
| imported/leipzig/twain-insensitive | 965 | 15028.62 ± 12.1% | not timed | not timed | 12293.03 ± 30.5% | 38.44 ± 9.8% | not timed | not timed | 14582.66 ± 15.3% | | 1.03 | 1.22 | 390.92 |
| imported/leipzig/shing | 1540 | 25228.87 ± 10.5% | not timed | not timed | 19318.48 ± 9.3% | 32.04 ± 4.6% | not timed | not timed | 25272.92 ± 4.9% | | 1.00 | 1.31 | 787.44 |
| imported/leipzig/huck-saw | 262 | 21795.88 ± 15.7% | not timed | not timed | 16731.68 ± 15.3% | 31.61 ± 6.9% | not timed | not timed | 21070.90 ± 7.4% | | 1.03 | 1.30 | 689.43 |
| imported/leipzig/word-ending-nn | 262 | 525.12 ± 7.2% | not timed | not timed | 532.67 ± 7.7% | 23.41 ± 2.8% | not timed | not timed | 534.37 ± 3.4% | | 0.98 | 0.99 | 22.43 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9957.61 ± 7.4% | not timed | not timed | 3449.24 ± 10.1% | 10.42 ± 2.8% | not timed | not timed | 9619.06 ± 8.4% | | 1.04 | 2.89 | 955.53 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 17934.73 ± 3.5% | not timed | not timed | 14804.06 ± 3.6% | 16.30 ± 2.3% | not timed | not timed | 17986.92 ± 4.3% | | 1.00 | 1.21 | 1100.23 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4783.99 ± 8.5% | not timed | not timed | 689.55 ± 9.4% | 10.48 ± 2.6% | not timed | not timed | 4698.03 ± 8.0% | | 1.02 | 6.94 | 456.34 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14823.39 ± 19.2% | not timed | not timed | 504.42 ± 4.2% | 10.67 ± 2.7% | not timed | not timed | 15673.66 ± 10.9% | | 0.95 | 29.39 | 1388.85 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13932.51 ± 8.3% | not timed | not timed | 510.22 ± 6.2% | 9.05 ± 2.6% | not timed | not timed | 13829.08 ± 7.0% | | 1.01 | 27.31 | 1539.75 |
| imported/leipzig/tom-river | 2 | 11136.85 ± 8.0% | not timed | not timed | 11343.98 ± 19.6% | 29.98 ± 3.1% | not timed | not timed | 10852.83 ± 5.1% | | 1.03 | 0.98 | 371.46 |
| imported/leipzig/ing | 78424 | 522.87 ± 6.7% | not timed | not timed | 494.12 ± 8.1% | 25.77 ± 5.8% | not timed | not timed | 529.19 ± 5.7% | | 0.99 | 1.06 | 20.29 |
| imported/leipzig/ing-whitespace | 55248 | 1591.27 ± 3.7% | not timed | not timed | 1800.96 ± 2.0% | 19.49 ± 4.4% | not timed | not timed | 1574.31 ± 7.3% | | 1.01 | 0.88 | 81.65 |
| imported/leipzig/awyer-inn | 209 | 9264.27 ± 3.3% | not timed | not timed | 11641.42 ± 5.0% | 20.74 ± 1.4% | not timed | not timed | 9174.37 ± 3.5% | | 1.01 | 0.80 | 446.59 |
| imported/leipzig/quotes-bounded | 8886 | 1961.35 ± 7.2% | not timed | not timed | 2776.02 ± 5.6% | 33.65 ± 4.8% | not timed | not timed | 1885.18 ± 6.5% | | 1.04 | 0.71 | 58.29 |
| imported/leipzig/non-ascii-alternate | 2 | 33420.14 ± 6.1% | not timed | not timed | 16024.41 ± 5.0% | 46.52 ± 2.5% | not timed | not timed | 33523.58 ± 6.5% | | 1.00 | 2.09 | 718.42 |
| imported/leipzig/math-symbols | 69 | 1499.27 ± 4.5% | not timed | not timed | 500.90 ± 4.3% | 32.06 ± 3.0% | not timed | not timed | 1525.79 ± 4.4% | | 0.98 | 2.99 | 46.77 |
| imported/leipzig/bounded-strings-ending-z | 0 | 502.16 ± 6.1% | not timed | not timed | 494.18 ± 2.9% | 21.12 ± 4.5% | not timed | not timed | 497.89 ± 3.4% | | 1.01 | 1.02 | 23.77 |
| imported/lh3lh3-reb/uri | 17549 | 784.50 ± 23.0% | not timed | not timed | 913.88 ± 4.5% | 25.20 ± 4.5% | not timed | not timed | 788.80 ± 3.4% | | 0.99 | 0.86 | 31.13 |
| imported/lh3lh3-reb/email | 15057 | 1184.13 ± 5.0% | not timed | not timed | 922.94 ± 2.9% | 26.95 ± 3.8% | not timed | not timed | 1189.20 ± 2.7% | | 1.00 | 1.28 | 43.93 |
| imported/lh3lh3-reb/date | 668 | 943.51 ± 2.8% | not timed | not timed | 835.54 ± 1.8% | 44.61 ± 9.1% | not timed | not timed | 946.58 ± 3.4% | | 1.00 | 1.13 | 21.15 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 619.00 ± 5.9% | not timed | not timed | 366.18 ± 8.0% | 13.80 ± 3.6% | not timed | not timed | 620.21 ± 4.8% | | 1.00 | 1.69 | 44.85 |
| imported/mariomka/email | 92 | 34248.65 ± 11.5% | not timed | not timed | 49306.70 ± 8.6% | 29.36 ± 7.3% | not timed | not timed | 32678.00 ± 9.2% | | 1.05 | 0.69 | 1166.59 |
| imported/mariomka/uri | 5301 | 5785.98 ± 9.7% | not timed | not timed | 7201.76 ± 13.8% | 29.97 ± 9.9% | not timed | not timed | 6006.04 ± 13.7% | | 0.96 | 0.80 | 193.03 |
| imported/mariomka/ip | 5 | 2186.72 ± 8.8% | not timed | not timed | 1978.08 ± 12.8% | 20.31 ± 7.0% | not timed | not timed | 2190.62 ± 11.9% | | 1.00 | 1.11 | 107.65 |
| imported/rsc/no-exponential | 0 | 745.98 ± 8.4% | not timed | not timed | 364.07 ± 10.6% | 23.90 ± 11.2% | not timed | not timed | 740.77 ± 13.1% | | 1.01 | 2.05 | 31.21 |
| imported/rsc/literal | 1 | 2314.65 ± 11.8% | not timed | not timed | 1954.11 ± 10.0% | 205.76 ± 67.0% | not timed | not timed | 2295.57 ± 8.2% | | 1.01 | 1.18 | 11.25 |
| imported/rsc/not-literal | 2 | 927.78 ± 10.7% | not timed | not timed | 733.66 ± 9.1% | 47.49 ± 15.9% | not timed | not timed | 907.80 ± 10.7% | | 1.02 | 1.26 | 19.54 |
| imported/rsc/match-class | 1 | 1646.81 ± 9.3% | not timed | not timed | 1558.85 ± 6.6% | 58.24 ± 44.2% | not timed | not timed | 1795.05 ± 5.1% | | 0.92 | 1.06 | 28.28 |
| imported/rsc/match-class-in-range | 1 | 1770.07 ± 9.7% | not timed | not timed | 3060.09 ± 9.8% | 58.85 ± 20.3% | not timed | not timed | 1688.92 ± 9.2% | | 1.05 | 0.58 | 30.08 |
| imported/rsc/match-class-unicode | 1 | 485.02 ± 10.8% | not timed | not timed | 454.47 ± 10.1% | 74.94 ± 4.2% | not timed | not timed | 525.79 ± 9.2% | | 0.92 | 1.07 | 6.47 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1315.51 ± 7.7% | not timed | not timed | 973.03 ± 7.8% | 293.58 ± 11.5% | not timed | not timed | 1301.68 ± 6.2% | | 1.01 | 1.35 | 4.48 |
| imported/rsc/anchored-literal-long-non-match | 0 | 19388.88 ± 8.7% | not timed | not timed | 14563.26 ± 6.8% | 4491.11 ± 6.6% | not timed | not timed | 19370.59 ± 7.5% | | 1.00 | 1.33 | 4.32 |
| imported/rsc/anchored-literal-short-match | 4 | 669.08 ± 10.8% | not timed | not timed | 511.68 ± 8.4% | 95.16 ± 74.7% | not timed | not timed | 677.90 ± 29.4% | | 0.99 | 1.31 | 7.03 |
| imported/rsc/anchored-literal-long-match | 4 | 9911.59 ± 5.4% | not timed | not timed | 7195.26 ± 6.8% | 1431.91 ± 5.9% | not timed | not timed | 10051.56 ± 8.6% | | 0.99 | 1.38 | 6.92 |
| imported/rsc/one-pass-short | 17 | 443.01 ± 7.2% | not timed | not timed | 227.78 ± 3.5% | 31.72 ± 18.2% | not timed | not timed | 440.90 ± 9.3% | | 1.00 | 1.94 | 13.97 |
| imported/rsc/one-pass-short-not | 17 | 260.73 ± 6.0% | not timed | not timed | 226.19 ± 6.1% | 28.01 ± 18.2% | not timed | not timed | 271.99 ± 6.9% | | 0.96 | 1.15 | 9.31 |
| imported/rsc/one-pass-long-prefix | 26 | 384.66 ± 4.1% | not timed | not timed | 270.90 ± 2.7% | 108.72 ± 13.3% | not timed | not timed | 387.19 ± 9.5% | | 0.99 | 1.42 | 3.54 |
| imported/rsc/one-pass-long-prefix-not | 26 | 410.23 ± 13.9% | not timed | not timed | 268.09 ± 9.6% | 71.88 ± 22.1% | not timed | not timed | 382.67 ± 9.8% | | 1.07 | 1.53 | 5.71 |
| imported/rsc/long-needle1 | 31 | 57145.48 ± 10.3% | not timed | not timed | 37694.69 ± 7.5% | 3.51 ± 9.2% | not timed | not timed | 58911.04 ± 13.1% | | 0.97 | 1.52 | 16262.99 |
| imported/rsc/long-needle2 | 31 | 60400.68 ± 15.0% | not timed | not timed | 191.69 ± 8.7% | 3.52 ± 7.2% | not timed | not timed | 58504.14 ± 8.1% | | 1.03 | 315.09 | 17149.57 |
| imported/rsc/easy0-32 | 26 | 1532.59 ± 9.6% | not timed | not timed | 1555.19 ± 4.3% | 142.84 ± 46.0% | not timed | not timed | 1513.90 ± 8.6% | | 1.01 | 0.99 | 10.73 |
| imported/rsc/easy0-1k | 26 | 17103.72 ± 11.2% | not timed | not timed | 17561.28 ± 10.6% | 2179.82 ± 21.0% | not timed | not timed | 17657.84 ± 13.3% | | 0.97 | 0.97 | 7.85 |
| imported/rsc/easy0-32k | 26 | 53830.36 ± 10.6% | not timed | not timed | 36775.70 ± 10.4% | 21451.41 ± 25.9% | not timed | not timed | 53681.35 ± 7.9% | | 1.00 | 1.46 | 2.51 |
| imported/rsc/easy0-1mb | 26 | 59717.62 ± 14.1% | not timed | not timed | 38146.37 ± 6.5% | 56981.33 ± 10.2% | not timed | not timed | 61674.55 ± 16.6% | | 0.97 | 1.57 | 1.05 |
| imported/rsc/easy1-32 | 19 | 729.43 ± 11.4% | not timed | not timed | 651.70 ± 10.6% | 128.59 ± 23.2% | not timed | not timed | 743.77 ± 11.2% | | 0.98 | 1.12 | 5.67 |
| imported/rsc/easy1-1k | 19 | 16292.98 ± 10.6% | not timed | not timed | 13092.87 ± 8.9% | 2310.64 ± 12.1% | not timed | not timed | 15529.66 ± 11.3% | | 1.05 | 1.24 | 7.05 |
| imported/rsc/easy1-32k | 19 | 486005.35 ± 11.8% | not timed | not timed | 436282.00 ± 7.1% | 24178.03 ± 19.8% | not timed | not timed | 508014.59 ± 12.4% | | 0.96 | 1.11 | 20.10 |
| imported/rsc/easy1-1mb | 19 | 15588321.04 ± 6.6% | not timed | not timed | 13268861.55 ± 6.9% | 56896.21 ± 4.5% | not timed | not timed | 15207239.99 ± 9.8% | | 1.03 | 1.17 | 273.98 |
| imported/rsc/medium-32 | 27 | 720.08 ± 7.2% | not timed | not timed | 633.47 ± 4.5% | 68.99 ± 16.4% | not timed | not timed | 718.53 ± 5.1% | | 1.00 | 1.14 | 10.44 |
| imported/rsc/medium-1k | 27 | 12485.98 ± 7.8% | not timed | not timed | 10913.15 ± 5.3% | 69.31 ± 7.0% | not timed | not timed | 12537.91 ± 9.7% | | 1.00 | 1.14 | 180.16 |
| imported/rsc/medium-32k | 27 | 388748.24 ± 3.5% | not timed | not timed | 343119.35 ± 5.7% | 43.84 ± 18.3% | not timed | not timed | 383537.90 ± 3.6% | | 1.01 | 1.13 | 8866.61 |
| imported/rsc/medium-1mb | 27 | 12330844.80 ± 8.5% | not timed | not timed | 10758649.19 ± 5.7% | 44.64 ± 8.3% | not timed | not timed | 12183344.15 ± 9.3% | | 1.01 | 1.15 | 276209.71 |
| imported/rsc/hard-32 | 58 | 374.98 ± 9.0% | not timed | not timed | 298.68 ± 6.0% | 43.32 ± 7.8% | not timed | not timed | 368.32 ± 4.5% | | 1.02 | 1.26 | 8.66 |
| imported/rsc/hard-1k | 27 | 11938.36 ± 5.6% | not timed | not timed | 10834.75 ± 5.9% | 36.88 ± 7.8% | not timed | not timed | 12052.23 ± 5.9% | | 0.99 | 1.10 | 323.67 |
| imported/rsc/hard-32k | 27 | 372606.39 ± 6.8% | not timed | not timed | 335396.92 ± 27.8% | 26.37 ± 9.7% | not timed | not timed | 372238.59 ± 12.1% | | 1.00 | 1.11 | 14131.13 |
| imported/rsc/hard-1mb | 51 | 7391689.85 ± 13.2% | not timed | not timed | 6465937.94 ± 9.6% | 26.62 ± 32.5% | not timed | not timed | 7330632.84 ± 6.0% | | 1.01 | 1.14 | 277721.38 |
| imported/rsc/reallyhard0-32 | 58 | 241.68 ± 13.6% | not timed | not timed | 205.93 ± 4.4% | 44.77 ± 13.8% | not timed | not timed | 236.72 ± 7.3% | | 1.02 | 1.17 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 503.32 ± 7.6% | not timed | not timed | 488.82 ± 4.8% | 36.24 ± 3.8% | not timed | not timed | 498.92 ± 4.0% | | 1.01 | 1.03 | 13.89 |
| imported/rsc/reallyhard0-32k | 27 | 511.65 ± 3.6% | not timed | not timed | 503.25 ± 3.1% | 26.62 ± 34.5% | not timed | not timed | 500.75 ± 1.5% | | 1.02 | 1.02 | 19.22 |
| imported/rsc/reallyhard0-1mb | 51 | 499.66 ± 8.0% | not timed | not timed | 495.16 ± 2.0% | 27.13 ± 2.5% | not timed | not timed | 502.08 ± 2.7% | | 1.00 | 1.01 | 18.42 |
| imported/rsc/reallyreallyhard0-32 | 47 | 284.43 ± 4.6% | not timed | not timed | 175.42 ± 3.1% | 54.61 ± 29.1% | not timed | not timed | 279.74 ± 17.6% | | 1.02 | 1.62 | 5.21 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6564.45 ± 3.1% | not timed | not timed | 6415.41 ± 1.7% | 30.31 ± 3.6% | not timed | not timed | 6497.23 ± 3.2% | | 1.01 | 1.02 | 216.61 |
| imported/rsc/reallyreallyhard0-32k | 16 | 42893.93 ± 2.6% | not timed | not timed | 30364.01 ± 61.2% | 21.70 ± 10.2% | not timed | not timed | 42617.47 ± 3.8% | | 1.01 | 1.41 | 1976.73 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 52714.49 ± 2.4% | not timed | not timed | 36914.26 ± 1.7% | 21.82 ± 27.6% | not timed | not timed | 52522.77 ± 1.7% | | 1.00 | 1.43 | 2416.23 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 268.55 ± 6.0% | not timed | not timed | 178.12 ± 3.7% | 54.64 ± 10.7% | not timed | not timed | 267.89 ± 2.8% | | 1.00 | 1.51 | 4.91 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5194.56 ± 3.0% | not timed | not timed | 6212.32 ± 1.8% | 30.38 ± 2.4% | not timed | not timed | 5210.81 ± 6.1% | | 1.00 | 0.84 | 171.01 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 39883.19 ± 3.3% | not timed | not timed | 30587.65 ± 1.2% | 21.98 ± 1.4% | not timed | not timed | 39847.71 ± 1.6% | | 1.00 | 1.30 | 1814.53 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 52873.02 ± 6.0% | not timed | not timed | 37646.39 ± 18.6% | 22.34 ± 3.5% | not timed | not timed | 52528.48 ± 2.1% | | 1.01 | 1.40 | 2366.67 |
| imported/sherlock/name-sherlock | 776 | 42397.47 ± 5.9% | not timed | not timed | 32191.87 ± 2.9% | 11338.36 ± 23.5% | not timed | not timed | 41942.85 ± 9.2% | | 1.01 | 1.32 | 3.74 |
| imported/sherlock/name-holmes | 2766 | 24224.95 ± 3.4% | not timed | not timed | 24759.13 ± 2.1% | 3252.29 ± 1.8% | not timed | not timed | 24242.64 ± 4.3% | | 1.00 | 0.98 | 7.45 |
| imported/sherlock/name-sherlock-holmes | 1365 | 43094.22 ± 2.5% | not timed | not timed | 32179.56 ± 2.7% | 8770.75 ± 59.8% | not timed | not timed | 43545.67 ± 3.5% | | 0.99 | 1.34 | 4.91 |
| imported/sherlock/name-sherlock-casei | 816 | 37536.17 ± 17.7% | not timed | not timed | 9659.51 ± 3.9% | 28.14 ± 2.4% | not timed | not timed | 37755.59 ± 2.4% | | 0.99 | 3.89 | 1334.11 |
| imported/sherlock/name-holmes-casei | 2802 | 19278.19 ± 3.0% | not timed | not timed | 6383.20 ± 3.0% | 36.54 ± 3.4% | not timed | not timed | 19238.00 ± 2.2% | | 1.00 | 3.02 | 527.57 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 31172.85 ± 4.4% | not timed | not timed | 9286.43 ± 1.9% | 27.64 ± 1.9% | not timed | not timed | 30627.54 ± 2.3% | | 1.02 | 3.36 | 1127.71 |
| imported/sherlock/name-whitespace | 1461 | 22767.04 ± 3.1% | not timed | not timed | 22691.16 ± 3.4% | 6959.22 ± 18.6% | not timed | not timed | 22961.45 ± 4.6% | | 0.99 | 1.00 | 3.27 |
| imported/sherlock/name-alt1 | 1142 | 23673.63 ± 2.3% | not timed | not timed | 23923.38 ± 1.0% | 4615.76 ± 26.3% | not timed | not timed | 23663.67 ± 2.2% | | 1.00 | 0.99 | 5.13 |
| imported/sherlock/name-alt2 | 3542 | 14545.39 ± 3.5% | not timed | not timed | 8358.13 ± 2.3% | 29.39 ± 3.1% | not timed | not timed | 14679.90 ± 2.2% | | 0.99 | 1.74 | 494.91 |
| imported/sherlock/name-alt3 | 4507 | 9738.25 ± 2.1% | not timed | not timed | 7667.47 ± 3.8% | 8.71 ± 3.9% | not timed | not timed | 9772.17 ± 2.8% | | 1.00 | 1.27 | 1117.80 |
| imported/sherlock/name-alt3-casei | 4593 | 2882.32 ± 3.8% | not timed | not timed | 1086.05 ± 4.4% | 5.85 ± 1.6% | not timed | not timed | 2896.12 ± 4.5% | | 1.00 | 2.65 | 492.46 |
| imported/sherlock/name-alt4 | 3686 | 8144.42 ± 3.1% | not timed | not timed | 6833.29 ± 1.6% | 28.99 ± 3.8% | not timed | not timed | 8265.91 ± 2.8% | | 0.99 | 1.19 | 280.92 |
| imported/sherlock/name-alt4-casei | 4254 | 4433.16 ± 2.3% | not timed | not timed | 3686.09 ± 1.6% | 17.04 ± 5.1% | not timed | not timed | 4478.05 ± 3.4% | | 0.99 | 1.20 | 260.17 |
| imported/sherlock/name-alt5 | 4028 | 12018.35 ± 1.8% | not timed | not timed | 8126.91 ± 3.6% | 19.48 ± 3.2% | not timed | not timed | 12069.67 ± 3.3% | | 1.00 | 1.48 | 616.97 |
| imported/sherlock/name-alt5-casei | 4104 | 5650.39 ± 12.1% | not timed | not timed | 2484.21 ± 2.9% | 12.54 ± 2.8% | not timed | not timed | 5687.85 ± 15.9% | | 0.99 | 2.27 | 450.43 |
| imported/sherlock/no-match-uncommon | 0 | 54930.08 ± 2.9% | not timed | not timed | 47022.37 ± 1.7% | 46652.08 ± 4.0% | not timed | not timed | 55409.91 ± 1.5% | | 0.99 | 1.17 | 1.18 |
| imported/sherlock/no-match-common | 0 | 53705.91 ± 3.5% | not timed | not timed | 46885.41 ± 3.0% | 1761.22 ± 2.8% | not timed | not timed | 54316.69 ± 3.8% | | 0.99 | 1.15 | 30.49 |
| imported/sherlock/no-match-really-common | 0 | 42632.49 ± 2.2% | not timed | not timed | 40973.82 ± 4.1% | 1784.42 ± 1.7% | not timed | not timed | 42550.73 ± 2.1% | | 1.00 | 1.04 | 23.89 |
| imported/sherlock/the-lower | 21654 | 2688.24 ± 2.3% | not timed | not timed | 3774.39 ± 4.5% | 232.10 ± 38.4% | not timed | not timed | 2699.10 ± 2.9% | | 1.00 | 0.71 | 11.58 |
| imported/sherlock/the-upper | 2223 | 17890.32 ± 12.5% | not timed | not timed | 23481.29 ± 3.8% | 2775.32 ± 23.7% | not timed | not timed | 17974.04 ± 3.9% | | 1.00 | 0.76 | 6.45 |
| imported/sherlock/the-casei | 23961 | 2436.88 ± 1.8% | not timed | not timed | 1120.28 ± 3.6% | 33.78 ± 40.2% | not timed | not timed | 2443.08 ± 19.2% | | 1.00 | 2.18 | 72.13 |
| imported/sherlock/everything-greedy | 581881 | 243.21 ± 3.1% | not timed | not timed | 140.79 ± 1.4% | 25.56 ± 29.3% | not timed | not timed | 242.64 ± 3.4% | | 1.00 | 1.73 | 9.51 |
| imported/sherlock/everything-greedy-nl | 594933 | 428.60 ± 5.1% | not timed | not timed | 187.78 ± 1.8% | 29.26 ± 5.2% | not timed | not timed | 426.35 ± 2.2% | | 1.01 | 2.28 | 14.65 |
| imported/sherlock/letters | 447175 | 54.50 ± 2.0% | not timed | not timed | 27.38 ± 2.3% | 5.34 ± 32.7% | not timed | not timed | 52.78 ± 28.0% | | 1.03 | 1.99 | 10.22 |
| imported/sherlock/letters-upper | 14180 | 378.95 ± 5.6% | not timed | not timed | 314.15 ± 4.3% | 25.57 ± 22.1% | not timed | not timed | 372.39 ± 3.2% | | 1.02 | 1.21 | 14.82 |
| imported/sherlock/letters-lower | 432995 | 54.88 ± 7.3% | not timed | not timed | 28.35 ± 3.3% | 4.89 ± 36.4% | not timed | not timed | 54.30 ± 32.2% | | 1.01 | 1.94 | 11.22 |
| imported/sherlock/words | 447639 | 101.16 ± 2.2% | not timed | not timed | 68.81 ± 1.3% | 13.86 ± 20.4% | not timed | not timed | 100.02 ± 1.7% | | 1.01 | 1.47 | 7.30 |
| imported/sherlock/before-holmes | 4073 | 11155.32 ± 3.4% | not timed | not timed | 10798.76 ± 1.7% | 20.95 ± 3.7% | not timed | not timed | 11083.19 ± 2.7% | | 1.01 | 1.03 | 532.39 |
| imported/sherlock/before-after-holmes | 2593 | 10795.53 ± 3.5% | not timed | not timed | 12491.03 ± 2.7% | 21.46 ± 2.2% | not timed | not timed | 10772.63 ± 2.6% | | 1.00 | 0.86 | 503.16 |
| imported/sherlock/holmes-cochar-watson | 150 | 8331.56 ± 3.2% | not timed | not timed | 6535.23 ± 3.9% | 29.25 ± 4.7% | not timed | not timed | 8332.55 ± 1.0% | | 1.00 | 1.27 | 284.87 |
| imported/sherlock/holmes-coword-watson | 14309 | 1047.57 ± 4.8% | not timed | not timed | 1023.97 ± 2.2% | 6.34 ± 4.1% | not timed | not timed | 1055.82 ± 2.0% | | 0.99 | 1.02 | 165.17 |
| imported/sherlock/quotes | 14437 | 1253.34 ± 1.5% | not timed | not timed | 1862.67 ± 4.0% | 30.19 ± 2.2% | not timed | not timed | 1241.63 ± 5.1% | | 1.01 | 0.67 | 41.51 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 28025.35 ± 0.8% | not timed | not timed | 25280.70 ± 2.1% | 32.78 ± 1.4% | not timed | not timed | 27988.33 ± 5.6% | | 1.00 | 1.11 | 855.06 |
| imported/sherlock/word-ending-n | 35297 | 387.93 ± 3.5% | not timed | not timed | 331.34 ± 1.9% | 21.08 ± 18.9% | not timed | not timed | 386.45 ± 2.9% | | 1.00 | 1.17 | 18.40 |
| imported/sherlock/repeated-class-negation | 2130 | 13541.19 ± 1.4% | not timed | not timed | 13708.21 ± 2.9% | 10.15 ± 1.3% | not timed | not timed | 13672.22 ± 2.1% | | 0.99 | 0.99 | 1334.31 |
| imported/sherlock/ing-suffix | 20547 | 472.05 ± 3.0% | not timed | not timed | 427.03 ± 1.6% | 25.47 ± 3.2% | not timed | not timed | 476.85 ± 1.3% | | 0.99 | 1.11 | 18.53 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1412.14 ± 7.7% | not timed | not timed | 2420.98 ± 2.0% | 18.95 ± 4.6% | not timed | not timed | 1414.59 ± 3.8% | | 1.00 | 0.58 | 74.52 |
| opt/accelerate/whole-line | 239963 | 409.99 ± 2.5% | not timed | not timed | 341.81 ± 1.2% | 75.59 ± 17.3% | not timed | not timed | 412.84 ± 3.2% | | 0.99 | 1.20 | 5.42 |
| opt/accelerate/non-dna | 16745 | 367.90 ± 4.0% | not timed | not timed | 359.81 ± 3.3% | 26.93 ± 21.5% | not timed | not timed | 366.42 ± 1.7% | | 1.00 | 1.02 | 13.66 |
| opt/backtrack/words-english | 40536 | 106.99 ± 2.0% | not timed | not timed | 88.22 ± 5.0% | 18.23 ± 9.8% | not timed | not timed | 107.15 ± 4.8% | | 1.00 | 1.21 | 5.87 |
| opt/fixed-length/too-small-ascii | 0 | 1124.22 ± 1.4% | not timed | not timed | 582.22 ± 4.3% | 101.46 ± 3.2% | not timed | not timed | 1071.49 ± 2.3% | | 1.05 | 1.93 | 11.08 |
| opt/fixed-length/too-big-ascii | 0 | 9230.02 ± 3.8% | not timed | not timed | 5166.87 ± 39.9% | 124.13 ± 2.0% | not timed | not timed | 9205.40 ± 21.6% | | 1.00 | 1.79 | 74.36 |
| opt/fixed-length/go33484-1 | 0 | 1765182.73 ± 1.5% | not timed | not timed | 992765.09 ± 3.8% | 73399.09 ± 1.6% | not timed | not timed | 1770946.50 ± 4.8% | | 1.00 | 1.78 | 24.05 |
| opt/fixed-length/go33484-2 | 0 | 1762191.62 ± 2.4% | not timed | not timed | 993045.51 ± 67.7% | 24577.93 ± 5.6% | not timed | not timed | 1781989.04 ± 3.1% | | 0.99 | 1.77 | 71.70 |
| opt/fixed-length/go33484-3 | 0 | 176707.55 ± 7.2% | not timed | not timed | 98506.95 ± 68.0% | 762.46 ± 5.9% | not timed | not timed | 176767.12 ± 2.0% | | 1.00 | 1.79 | 231.76 |
| opt/literal-alt/one-pattern | 1 | 500.46 ± 11.2% | not timed | not timed | 474.95 ± 3.1% | 0.32 ± 7.0% | not timed | not timed | 503.93 ± 3.1% | | 0.99 | 1.05 | 1561.48 |
| opt/onepass/fn-predicate | 916 | 352.95 ± 3.5% | not timed | not timed | 327.80 ± 3.9% | 191.15 ± 35.3% | not timed | not timed | 353.68 ± 10.7% | | 1.00 | 1.08 | 1.85 |
| opt/onepass/first-three-words-english | 35128 | 140.98 ± 15.6% | not timed | not timed | 186.00 ± 2.7% | 68.37 ± 16.2% | not timed | not timed | 141.66 ± 0.7% | | 1.00 | 0.76 | 2.06 |
| opt/prefilter/literal-english | 1 | 54517.53 ± 6.7% | not timed | not timed | 38198.33 ± 3.3% | 21903.17 ± 11.8% | not timed | not timed | 54969.82 ± 3.3% | | 0.99 | 1.43 | 2.49 |
| opt/prefilter/literal-casei-english | 1 | 40509.21 ± 2.3% | not timed | not timed | 11818.95 ± 3.7% | 28.33 ± 3.9% | not timed | not timed | 40384.09 ± 2.7% | | 1.00 | 3.43 | 1429.81 |
| opt/prefilter/literal-russian | 1 | 57053.43 ± 0.9% | not timed | not timed | 38317.85 ± 3.3% | 1505.40 ± 4.1% | not timed | not timed | 57010.75 ± 3.9% | | 1.00 | 1.49 | 37.90 |
| opt/prefilter/literal-casei-russian | 1 | 21676.18 ± 4.8% | not timed | not timed | 8989.99 ± 3.7% | 31.28 ± 1.9% | not timed | not timed | 21481.13 ± 3.1% | | 1.01 | 2.41 | 693.03 |
| opt/prefilter/rust-functions | 948 | 11912.71 ± 2.4% | not timed | not timed | 10585.10 ± 1.6% | 1621.80 ± 2.3% | not timed | not timed | 11886.96 ± 1.6% | | 1.00 | 1.13 | 7.35 |
| opt/reverse-anchored/word-end | 1 | 28296882.46 ± 1.7% | not timed | not timed | 22661296.12 ± 1.2% | 46.94 ± 5.3% | not timed | not timed | 28502413.23 ± 2.9% | | 0.99 | 1.25 | 602774.21 |
| opt/reverse-inner/holmes | 2593 | 10728.75 ± 4.2% | not timed | not timed | 12357.39 ± 5.5% | 21.37 ± 1.9% | not timed | not timed | 10770.60 ± 4.6% | | 1.00 | 0.87 | 501.97 |
| opt/reverse-inner/email | 47 | 67510.91 ± 6.9% | not timed | not timed | 76011.40 ± 1.4% | 29.10 ± 2.0% | not timed | not timed | 67406.17 ± 1.7% | | 1.00 | 0.89 | 2319.84 |
| opt/reverse-inner/factored-prefix | 3542 | 498.46 ± 2.0% | not timed | not timed | 494.65 ± 3.7% | 11.51 ± 4.6% | not timed | not timed | 505.44 ± 3.3% | | 0.99 | 1.01 | 43.31 |
| opt/reverse-inner/no-quadratic-backward | 0 | 19342.98 ± 3.7% | not timed | not timed | 508.12 ± 2.8% | 70.68 ± 3.5% | not timed | not timed | 19338.13 ± 2.4% | | 1.00 | 38.07 | 273.65 |
| opt/reverse-inner/no-quadratic-forward | 0 | 580.97 ± 2.9% | not timed | not timed | 231.93 ± 3.8% | 22.26 ± 16.1% | not timed | not timed | 587.98 ± 1.6% | | 0.99 | 2.50 | 26.10 |
| opt/reverse-suffix/holmes | 4073 | 11039.22 ± 3.0% | not timed | not timed | 11001.91 ± 5.3% | 21.27 ± 3.5% | not timed | not timed | 11265.34 ± 4.2% | | 0.98 | 1.00 | 518.92 |
| opt/reverse-suffix/no-quadratic | 0 | 19263.29 ± 1.4% | not timed | not timed | 507.73 ± 3.0% | 63.81 ± 25.4% | not timed | not timed | 19412.38 ± 2.3% | | 0.99 | 37.94 | 301.87 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 147.89 ± 6.1% | not timed | not timed | 146.82 ± 8.8% | 14.26 ± 13.6% | not timed | not timed | 145.12 ± 41.4% | | 1.02 | 1.01 | 10.37 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 151.75 ± 4.3% | not timed | not timed | 151.49 ± 5.1% | 14.18 ± 24.8% | not timed | not timed | 153.04 ± 6.1% | | 0.99 | 1.00 | 10.70 |
| reported/i1095-word-repetition/unicode-search | 512 | 124.41 ± 85.7% | not timed | not timed | 0.42 ± 3.7% | 101.18 ± 1.7% | not timed | not timed | 123.79 ± 72.3% | | 1.00 | 294.42 | 1.23 |
| reported/i1095-word-repetition/ascii-search | 256 | 252.29 ± 2.1% | not timed | not timed | 234.47 ± 2.6% | 90.25 ± 6.5% | not timed | not timed | 250.01 ± 3.6% | | 1.01 | 1.08 | 2.80 |
| reported/i13-subset-regex/original-ascii | 4094 | 9492.47 ± 1.2% | not timed | not timed | 3265.38 ± 1.5% | 10.17 ± 2.4% | not timed | not timed | 9484.19 ± 4.7% | | 1.00 | 2.91 | 933.08 |
| reported/i13-subset-regex/original-unicode | 4094 | 9432.98 ± 1.5% | not timed | not timed | 174.89 ± 3.0% | 10.15 ± 1.4% | not timed | not timed | 9395.11 ± 0.9% | | 1.00 | 53.94 | 929.13 |
| reported/i13-subset-regex/big-ascii | 1955 | 8785.17 ± 4.1% | not timed | not timed | 45.05 ± 7.4% | 8.73 ± 1.7% | not timed | not timed | 8895.35 ± 3.9% | | 0.99 | 194.99 | 1006.15 |
| reported/i13-subset-regex/big-unicode | 1955 | 8803.44 ± 5.8% | not timed | not timed | 8.08 ± 56.7% | 8.67 ± 2.1% | not timed | not timed | 8875.21 ± 2.4% | | 0.99 | 1089.79 | 1015.05 |
| reported/i13-subset-regex/huge-ascii | 55 | 8209.50 ± 1.5% | not timed | not timed | 7.45 ± 0.9% | 7.80 ± 2.3% | not timed | not timed | 8293.24 ± 3.3% | | 0.99 | 1101.75 | 1051.87 |
| reported/i13-subset-regex/huge-unicode | 55 | 8069.96 ± 1.0% | not timed | not timed | 7.24 ± 1.1% | 7.66 ± 2.6% | not timed | not timed | 8145.57 ± 2.8% | | 0.99 | 1114.83 | 1053.95 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.85 ± 4.9% | not timed | not timed | 7.07 ± 1.5% | 7.72 ± 2.8% | not timed | not timed | 5.95 ± 1.0% | | 0.98 | 0.83 | 0.76 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.84 ± 1.9% | not timed | not timed | 7.39 ± 1.8% | 7.69 ± 2.4% | not timed | not timed | 5.97 ± 0.6% | | 0.98 | 0.79 | 0.76 |
| reported/i787-keywords/ascii | 5674 | 447.87 ± 1.2% | not timed | not timed | 138.04 ± 3.8% | 5.99 ± 2.8% | not timed | not timed | 453.14 ± 3.8% | | 0.99 | 3.24 | 74.73 |
| reported/i787-keywords/opt-ascii | 5674 | 450.54 ± 1.5% | not timed | not timed | 220.59 ± 2.6% | 9.78 ± 29.8% | not timed | not timed | 455.74 ± 2.3% | | 0.99 | 2.04 | 46.08 |
| slow/quadratic-regex-1x | 100 | 6.65 ± 5.2% | not timed | not timed | 4.95 ± 2.9% | 0.04 ± 32.4% | not timed | not timed | 6.52 ± 3.0% | | 1.02 | 1.34 | 158.87 |
| slow/quadratic-regex-2x | 199 | 2.98 ± 2.5% | not timed | not timed | 2.49 ± 2.3% | 0.01 ± 2.9% | not timed | not timed | 2.97 ± 1.4% | | 1.00 | 1.19 | 275.89 |
| slow/quadratic-haystack-1x | 100 | 23.28 ± 21.0% | not timed | not timed | 10.06 ± 1.1% | 0.85 ± 14.8% | not timed | not timed | 22.82 ± 15.7% | | 1.02 | 2.31 | 27.25 |
| slow/quadratic-haystack-2x | 200 | 20.40 ± 1.7% | not timed | not timed | 5.00 ± 3.9% | 0.46 ± 2.3% | not timed | not timed | 20.39 ± 2.3% | | 1.00 | 4.08 | 44.27 |
| unicode/codepoints/any-one | 1112064 | 262.37 ± 3.6% | not timed | not timed | 196.88 ± 2.3% | 17.22 ± 21.2% | not timed | not timed | 264.01 ± 3.8% | | 0.99 | 1.33 | 15.24 |
| unicode/codepoints/any-all | 4382592 | 235.39 ± 1.9% | not timed | not timed | 214.73 ± 5.2% | 102.85 ± 2.4% | not timed | not timed | 235.81 ± 1.9% | | 1.00 | 1.10 | 2.29 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.55 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 510.83 ± 2.3% | not timed | not timed | 504.09 ± 2.4% | 127.46 ± 3.1% | not timed | not timed | 510.14 ± 4.4% | | 1.00 | 1.01 | 4.01 |
| unicode/overlapping-words/ascii | 6156 | 31.99 ± 18.9% | not timed | not timed | 35.27 ± 1.5% | 3.56 ± 32.0% | not timed | not timed | 33.36 ± 7.5% | | 0.96 | 0.91 | 8.98 |
| unicode/overlapping-words/english | 6156 | 12.18 ± 17.9% | not timed | not timed | 2.55 ± 2.4% | 2.38 ± 26.6% | not timed | not timed | 10.58 ± 1.3% | | 1.15 | 4.78 | 5.11 |
| unicode/overlapping-words/russian | 5710 | 5.81 ± 8.0% | not timed | not timed | 2.54 ± 1.3% | 5.75 ± 8.8% | not timed | not timed | 5.12 ± 2.1% | | 1.13 | 2.29 | 1.01 |
| unicode/word/boundary-any-english | 450561 | 110.19 ± 10.1% | not timed | not timed | 70.91 ± 4.0% | 9.63 ± 24.7% | not timed | not timed | 109.39 ± 4.1% | | 1.01 | 1.55 | 11.45 |
| unicode/word/boundary-long-english | 3466 | 510.87 ± 2.0% | not timed | not timed | 491.20 ± 2.6% | 29.16 ± 4.1% | not timed | not timed | 507.73 ± 1.8% | | 1.01 | 1.04 | 17.52 |
| unicode/word/around-holmes-english | 27 | 51317.93 ± 1.3% | not timed | not timed | 36827.30 ± 4.2% | 19.40 ± 30.4% | not timed | not timed | 51443.68 ± 2.1% | | 1.00 | 1.39 | 2645.77 |
| wild/bibleref/long | 874 | 470.75 ± 2.3% | not timed | not timed | 472.09 ± 3.9% | 6.02 ± 1.0% | not timed | not timed | 472.49 ± 3.4% | | 1.00 | 1.00 | 78.14 |
| wild/bibleref/short | 30 | 20.07 ± 2.8% | not timed | not timed | 26.59 ± 18.8% | 12.80 ± 35.6% | not timed | not timed | 20.09 ± 12.0% | | 1.00 | 0.75 | 1.57 |
| wild/bibleref/line | 874 | 408.04 ± 2.8% | not timed | not timed | 231.30 ± 0.7% | 8.20 ± 2.1% | not timed | not timed | 402.93 ± 2.0% | | 1.01 | 1.76 | 49.77 |
| wild/caddy/caddy | 6 | 366.80 ± 2.9% | not timed | not timed | 241.74 ± 3.5% | 64.12 ± 15.1% | not timed | not timed | 372.25 ± 1.8% | | 0.99 | 1.52 | 5.72 |
| wild/dot-star-capture/rust-src-tools | 6 | 1195.64 ± 2.1% | not timed | not timed | 333.01 ± 1.8% | 12.60 ± 3.6% | not timed | not timed | 1210.06 ± 3.4% | | 0.99 | 3.59 | 94.89 |
| wild/ruff/noqa | 84 | 410.01 ± 2.0% | not timed | not timed | 424.93 ± 4.3% | 17.79 ± 3.3% | not timed | not timed | 419.37 ± 2.3% | | 0.98 | 0.96 | 23.05 |
| wild/ruff/unnecessary-coding-comment | 16 | 897.40 ± 4.4% | not timed | not timed | 602.14 ± 4.8% | 116.63 ± 14.2% | not timed | not timed | 894.93 ± 2.4% | | 1.00 | 1.49 | 7.69 |
| wild/ruff/string-quote-prefix | 2972 | 1279.77 ± 1.0% | not timed | not timed | 400.74 ± 5.1% | 269.68 ± 30.9% | not timed | not timed | 1282.97 ± 4.5% | | 1.00 | 3.19 | 4.75 |
| wild/ruff/space-around-operator | 1224378 | 190.42 ± 3.2% | not timed | not timed | 183.29 ± 2.5% | 14.30 ± 3.9% | not timed | not timed | 190.91 ± 2.3% | | 1.00 | 1.04 | 13.32 |
| wild/ruff/shebang | 282 | 885.96 ± 1.5% | not timed | not timed | 290.03 ± 12.9% | 95.01 ± 11.4% | not timed | not timed | 908.06 ± 1.9% | | 0.98 | 3.05 | 9.32 |
| wild/rustsec-cargo-audit/original-unix | 471 | 19235.78 ± 15.2% | not timed | not timed | 19571.11 ± 4.3% | 7362.29 ± 27.3% | not timed | not timed | 19089.82 ± 9.9% | | 1.01 | 0.98 | 2.61 |
| wild/rustsec-cargo-audit/original-windows | 462 | 17391.89 ± 21.2% | not timed | not timed | 18386.98 ± 3.1% | 6899.46 ± 31.3% | not timed | not timed | 17381.93 ± 3.3% | | 1.00 | 0.95 | 2.52 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 17859.40 ± 2.1% | not timed | not timed | 18897.25 ± 0.9% | 7096.96 ± 60.0% | not timed | not timed | 18015.08 ± 3.6% | | 0.99 | 0.95 | 2.52 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 15247.09 ± 3.1% | not timed | not timed | 19005.55 ± 11.2% | 7066.54 ± 40.9% | not timed | not timed | 14977.68 ± 2.6% | | 1.02 | 0.80 | 2.16 |
| wild/url/search | 234965 | 366.11 ± 3.7% | not timed | not timed | 50.84 ± 3.2% | 1.99 ± 1.9% | not timed | not timed | 365.65 ± 1.4% | | 1.00 | 7.20 | 183.81 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 57.8% | not timed | not timed | 0.01 ± 4.9% | 0.01 ± 23.4% | not timed | not timed | 0.02 ± 66.8% | | 0.85 | 2.25 | 3.40 |
| dictionary/compile/english-15 | 1 | 0.28 ± 19.9% | not timed | not timed | 0.08 ± 5.1% | 0.10 ± 13.5% | not timed | not timed | 0.28 ± 7.2% | | 0.98 | 3.50 | 2.82 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.21 ± 76.4% | not timed | not timed | 0.02 ± 2.2% | 30.29 ± 59.6% | not timed | not timed | 0.21 ± 20.1% | | 1.01 | 11.57 | 0.0071 |
| reported/i1095-word-repetition/ascii-compile | 1 | 35.13 ± 3.4% | not timed | not timed | 13.84 ± 11.5% | 48.47 ± 10.0% | not timed | not timed | 36.03 ± 13.1% | | 0.98 | 2.54 | 0.72 |
| reported/i787-keywords/compile | 1 | 30.90 ± 16.8% | not timed | not timed | 1.99 ± 10.7% | 15.79 ± 48.1% | not timed | not timed | 30.81 ± 2.3% | | 1.00 | 15.55 | 1.96 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 304.82 ± 9.5% | not timed | not timed | 123.19 ± 8.5% | 534.41 ± 32.0% | not timed | not timed | 306.28 ± 6.2% | | 1.00 | 2.47 | 0.57 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 40.74 ± 4.4% | not timed | not timed | 4.63 ± 4.6% | 39.21 ± 9.0% | not timed | not timed | 41.53 ± 4.6% | | 0.98 | 8.80 | 1.04 |
| unicode/compile/one-letter | 53 | 5.53 ± 26.7% | not timed | not timed | 4.68 ± 5.7% | 53.09 ± 5.9% | not timed | not timed | 5.69 ± 3.1% | | 0.97 | 1.18 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.94 ± 36.4% | not timed | not timed | 0.10 ± 3.4% | 53.84 ± 15.6% | not timed | not timed | 0.94 ± 5.1% | | 1.00 | 9.14 | 0.0175 |
| unicode/compile/fifty-letters-ascii | 1 | 166.45 ± 20.1% | not timed | not timed | 58.17 ± 3.5% | 180.14 ± 39.8% | not timed | not timed | 167.54 ± 6.9% | | 0.99 | 2.86 | 0.92 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 351.50 ± 6.2% | not timed | not timed | 41.99 ± 2.9% | 646.24 ± 26.3% | not timed | not timed | 359.73 ± 4.9% | | 0.98 | 8.37 | 0.54 |
| unicode/compile/match-every-line-ascii | 4 | 562.00 ± 5.0% | not timed | not timed | 136.36 ± 3.7% | 600.56 ± 7.2% | not timed | not timed | 583.65 ± 7.8% | | 0.96 | 4.12 | 0.94 |
| unicode/compile/negated-class-matches-codepoint | 1 | 291.56 ± 5.4% | not timed | not timed | 46.53 ± 1.5% | 1117.31 ± 6.8% | not timed | not timed | 293.08 ± 2.7% | | 0.99 | 6.27 | 0.26 |
| wild/bibleref/compile | 3 | 4.99 ± 23.4% | not timed | not timed | 2.00 ± 1.5% | 27.50 ± 23.6% | not timed | not timed | 5.05 ± 13.2% | | 0.99 | 2.49 | 0.18 |
| wild/url/compile | 1 | 0.53 ± 15.9% | not timed | not timed | 0.17 ± 3.7% | 0.35 ± 19.6% | not timed | not timed | 0.53 ± 11.4% | | 1.02 | 3.18 | 1.53 |

