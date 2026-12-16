# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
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
| literal: a word | 217 | 65519.80 ± 4.9% | 14842.03 ± 35.0% | 47.02 ± 5.6% | 51176.62 ± 1.5% | 15432.97 ± 9.5% | 15.58 ± 1.3% | 156.91 ± 2.4% | 65337.07 ± 1.5% | 4.41 | 1.00 | 1.28 | 4.25 |
| literal: a word that is not there | 0 | 82632.60 ± 2.3% | 14442.35 ± 0.4% | 47.70 ± 1.5% | 63114.94 ± 2.2% | 54814.04 ± 1.7% | 14.96 ± 2.6% | 140.20 ± 1.1% | 82353.87 ± 1.3% | 5.72 | 1.00 | 1.31 | 1.51 |
| literal: one of four words | 661 | 19459.79 ± 2.8% | 2183.47 ± 4.6% | 26.36 ± 40.1% | 14043.46 ± 23.9% | 37.51 ± 91.8% | 4.94 ± 40.3% | 12.38 ± 10.0% | 19406.39 ± 17.8% | 8.91 | 1.00 | 1.39 | 518.80 |
| literal: a word in any case | 217 | 59739.85 ± 3.8% | 2407.08 ± 3.2% | 35.23 ± 6.4% | 13972.82 ± 1.2% | 70.26 ± 6.5% | refused | differs | 59637.06 ± 1.7% | 24.82 | 1.00 | 4.28 | 850.23 |
| literal: an href attribute | 33 | 51897.25 ± 3.0% | 713.26 ± 4.3% | 42.07 ± 4.0% | 45445.76 ± 6.7% | 3447.89 ± 2.8% | 10.87 ± 3.8% | 130.84 ± 4.8% | 51916.82 ± 3.1% | 72.76 | 1.00 | 1.14 | 15.05 |
| literal: a word, second text | 123 | 66120.42 ± 2.5% | 7796.60 ± 6.4% | 46.87 ± 3.0% | 48921.28 ± 2.5% | 14658.73 ± 4.1% | 21.07 ± 1.3% | 128.81 ± 2.6% | 66450.58 ± 1.6% | 8.48 | 1.00 | 1.35 | 4.51 |
| class: two capitalized words | 1331 | 1282.94 ± 2.0% | 707.62 ± 2.0% | 44.18 ± 1.9% | 665.73 ± 11.6% | 59.27 ± 34.1% | 13.41 ± 1.9% | 101.82 ± 3.7% | 1270.64 ± 3.2% | 1.81 | 1.01 | 1.93 | 21.65 |
| class: a word that ends in ing | 3399 | 675.05 ± 3.0% | 680.69 ± 5.8% | 30.83 ± 27.7% | 627.26 ± 3.0% | 44.48 ± 5.5% | 7.64 ± 0.9% | 29.29 ± 2.8% | 684.35 ± 4.0% | 0.99 | 0.99 | 1.08 | 15.18 |
| class: a word in capitals | 2332 | 1907.33 ± 2.8% | 716.67 ± 1.3% | 45.35 ± 83.5% | 660.89 ± 5.0% | 61.73 ± 17.9% | 15.89 ± 2.0% | 133.77 ± 4.3% | 1871.29 ± 2.0% | 2.66 | 1.02 | 2.89 | 30.90 |
| class: a number | 8288 | 3978.83 ± 16.6% | 997.15 ± 4.0% | 45.47 ± 4.5% | 2267.75 ± 3.6% | 55.88 ± 16.8% | 0.43 ± 4.8% | 96.18 ± 7.7% | 3991.61 ± 60.3% | 3.99 | 1.00 | 1.75 | 71.20 |
| class: two capitalized words, second text | 5359 | 602.80 ± 3.1% | 616.68 ± 4.0% | 40.76 ± 1.4% | 564.32 ± 0.6% | 48.71 ± 18.7% | 17.33 ± 3.0% | 94.45 ± 2.4% | 615.30 ± 2.4% | 0.98 | 0.98 | 1.07 | 12.37 |
| other: a word between two words | 6104 | 1103.77 ± 3.7% | 707.79 ± 3.9% | 40.04 ± 3.0% | 952.92 ± 3.7% | 166.07 ± 5.1% | 10.04 ± 2.8% | 109.14 ± 5.3% | 1096.07 ± 4.7% | 1.56 | 1.01 | 1.16 | 6.65 |
| other: a number before a unit, second text | 1481 | 12550.29 ± 4.4% | 1521.92 ± 4.2% | 44.53 ± 39.5% | 10632.69 ± 2.9% | 59.35 ± 1.2% | 18.04 ± 3.4% | 105.02 ± 2.2% | 12554.93 ± 2.0% | 8.25 | 1.00 | 1.18 | 211.48 |
| other: a heading's start tag | 110 | 29495.87 ± 1.4% | 863.01 ± 2.0% | 45.29 ± 4.7% | 3263.99 ± 3.2% | 2509.79 ± 6.7% | 13.52 ± 1.9% | 163.38 ± 1.7% | 29457.32 ± 7.9% | 34.18 | 1.00 | 9.04 | 11.75 |
| other: a whole word | 217 | 39555.37 ± 1.4% | 709.27 ± 1.1% | 45.49 ± 1.1% | 37209.89 ± 1.3% | 74.45 ± 10.0% | 12.98 ± 0.8% | 83.76 ± 2.7% | 39747.73 ± 1.3% | 55.77 | 1.00 | 1.06 | 531.28 |
| other: a line's first word, second text | 3716 | 4038.75 ± 6.5% | 706.97 ± 2.7% | 50.19 ± 2.2% | 3404.27 ± 1.8% | 100.14 ± 4.4% | refused | refused | 4047.87 ± 8.3% | 5.71 | 1.00 | 1.19 | 40.33 |
| other: fourteen octets before an x | 87 | 46883.95 ± 3.1% | 392.08 ± 1.5% | 12.85 ± 3.3% | 5000.68 ± 4.4% | 13.94 ± 1.9% | differs | 25.16 ± 2.2% | 46290.16 ± 8.1% | 119.58 | 1.01 | 9.38 | 3362.88 |
| other: a Greek word | 21815 | 661.46 ± 3.5% | 516.70 ± 3.5% | 60.99 ± 4.0% | 364.30 ± 3.8% | 76.48 ± 36.5% | differs | refused | 687.27 ± 2.8% | 1.28 | 0.96 | 1.82 | 8.65 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 36.95 ± 3.4% | 37.09 ± 2.3% | 1.59 ± 39.8% | 23.92 ± 3.1% | 3.28 ± 4.3% | differs | 5.86 ± 44.3% | 37.68 ± 1.9% | 1.00 | 0.98 | 1.54 | 11.25 |
| a UUID | 32895 | 34.04 ± 17.9% | 33.78 ± 1.7% | 1.22 ± 2.6% | 18.12 ± 2.2% | 3.54 ± 11.9% | 0.72 ± 2.3% | 4.70 ± 3.5% | 34.01 ± 1.9% | 1.01 | 1.00 | 1.88 | 9.61 |
| an IPv4 address | 33176 | 47.16 ± 1.0% | 47.09 ± 3.9% | 3.40 ± 2.0% | 34.60 ± 2.4% | 8.97 ± 5.0% | differs | 5.87 ± 3.1% | 46.83 ± 3.6% | 1.00 | 1.01 | 1.36 | 5.26 |
| a date and time | 32954 | 45.64 ± 1.7% | 46.06 ± 2.6% | 2.58 ± 1.8% | 25.84 ± 2.5% | 10.52 ± 8.2% | 1.25 ± 2.0% | 11.55 ± 2.4% | 46.13 ± 2.5% | 0.99 | 0.99 | 1.77 | 4.34 |
| a field path | 32606 | 40.05 ± 1.3% | 39.94 ± 3.7% | 1.78 ± 60.1% | 26.41 ± 2.6% | 4.64 ± 4.1% | differs | 4.03 ± 5.0% | 40.08 ± 15.4% | 1.00 | 1.00 | 1.52 | 8.64 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 14.98 ± 3.3% | 15.33 ± 0.7% | 14.66 ± 2.8% | 17.00 ± 11.7% | 7.47 ± 4.0% | 1.05 ± 2.1% | none | 15.65 ± 1.8% | 0.98 | 0.96 | 0.88 | 2.01 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 354.34 ± 4.0% | 355.78 ± 2.4% | 415.42 ± 4.8% | 131.06 ± 4.5% | 322.97 ± 4.2% | 872.12 ± 3.9% | 5682.64 ± 18.4% | 353.27 ± 4.9% | 1.00 | 1.00 | 2.70 | 1.10 |
| a UUID | 62 | 240.29 ± 15.8% | 239.18 ± 57.9% | 265.93 ± 9.3% | 72.51 ± 1.9% | 158.31 ± 4.6% | 305.82 ± 2.7% | 6989.22 ± 9.3% | 241.30 ± 2.5% | 1.00 | 1.00 | 3.31 | 1.52 |
| an IPv4 address | 29 | 669.82 ± 3.6% | 670.56 ± 3.3% | 919.48 ± 5.2% | 119.22 ± 1.7% | 203.43 ± 32.2% | 559.78 ± 11.5% | 12638.27 ± 1.0% | 668.02 ± 1.7% | 1.00 | 1.00 | 5.62 | 3.29 |
| a date and time | 56 | 484.13 ± 5.1% | 485.31 ± 7.3% | 605.31 ± 5.4% | 111.35 ± 9.5% | 220.40 ± 3.7% | 560.49 ± 2.1% | 7171.09 ± 6.1% | 482.22 ± 2.1% | 1.00 | 1.00 | 4.35 | 2.20 |
| a field path | 39 | 361.83 ± 2.5% | 364.42 ± 3.7% | 425.45 ± 3.2% | 126.69 ± 5.5% | 306.42 ± 9.6% | 898.87 ± 3.5% | 7361.97 ± 2.0% | 361.15 ± 5.6% | 0.99 | 1.00 | 2.86 | 1.18 |
| literal: a word | 7 | 1028.88 ± 2.4% | 1114.57 ± 2.8% | 1879.54 ± 3.9% | 850.23 ± 0.9% | 1017.44 ± 0.4% | 1804.19 ± 4.7% | 46781.43 ± 3.5% | 1044.60 ± 2.3% | 0.92 | 0.98 | 1.21 | 1.01 |
| literal: a word that is not there | 8 | 984.21 ± 2.5% | 1074.86 ± 3.8% | 1762.53 ± 3.3% | 776.53 ± 3.1% | 968.73 ± 4.9% | 1700.44 ± 3.6% | 45572.16 ± 3.3% | 983.70 ± 3.4% | 0.92 | 1.00 | 1.27 | 1.02 |
| literal: one of four words | 26 | 389.99 ± 4.2% | 601.23 ± 13.9% | 778.77 ± 7.7% | 66.34 ± 8.3% | 387.12 ± 14.0% | 653.16 ± 4.4% | 23922.97 ± 6.7% | 395.41 ± 9.7% | 0.65 | 0.99 | 5.88 | 1.01 |
| literal: a word in any case | 11 | 732.62 ± 9.2% | 785.53 ± 5.3% | 1090.81 ± 3.7% | 23.84 ± 7.5% | 1115.84 ± 3.4% | refused | 36623.30 ± 4.6% | 730.91 ± 3.7% | 0.93 | 1.00 | 30.73 | 0.66 |
| literal: an href attribute | 12 | 542.26 ± 4.3% | 566.19 ± 4.1% | 717.24 ± 10.9% | 60.34 ± 6.9% | 725.89 ± 10.3% | 1491.65 ± 4.6% | 33423.37 ± 4.6% | 548.22 ± 4.3% | 0.96 | 0.99 | 8.99 | 0.75 |
| literal: a word, second text | 10 | 914.91 ± 4.5% | 1006.84 ± 4.5% | 1541.59 ± 34.5% | 706.60 ± 3.4% | 837.07 ± 6.0% | 1512.46 ± 2.2% | 45429.94 ± 2.6% | 910.15 ± 1.7% | 0.91 | 1.01 | 1.29 | 1.09 |
| class: two capitalized words | 23 | 739.88 ± 1.8% | 800.30 ± 0.5% | 1145.17 ± 11.3% | 153.87 ± 2.0% | 782.42 ± 24.1% | 1386.33 ± 1.0% | 9547.81 ± 1.2% | 741.15 ± 0.9% | 0.92 | 1.00 | 4.81 | 0.95 |
| class: a word that ends in ing | 9 | 882.62 ± 2.8% | 1022.20 ± 7.7% | 1709.35 ± 0.5% | 198.35 ± 5.9% | 1103.20 ± 2.2% | 2135.87 ± 2.2% | 24690.19 ± 2.5% | 880.77 ± 56.5% | 0.86 | 1.00 | 4.45 | 0.80 |
| class: a word in capitals | 16 | 816.09 ± 3.1% | 889.71 ± 7.2% | 1394.70 ± 6.2% | 194.73 ± 5.5% | 1149.95 ± 3.8% | 1934.06 ± 2.3% | 12077.25 ± 2.3% | 807.42 ± 9.5% | 0.92 | 1.01 | 4.19 | 0.71 |
| class: a number | 6 | 1012.99 ± 8.1% | 1128.85 ± 3.8% | 1997.19 ± 3.5% | 56.13 ± 20.3% | 2066.89 ± 26.6% | 3599.47 ± 4.4% | 35280.53 ± 2.7% | 1022.95 ± 4.1% | 0.90 | 0.99 | 18.05 | 0.49 |
| class: two capitalized words, second text | 23 | 721.93 ± 2.7% | 777.14 ± 33.2% | 1113.07 ± 1.9% | 151.91 ± 2.1% | 769.88 ± 18.3% | 1375.23 ± 2.5% | 9368.45 ± 2.4% | 724.75 ± 25.1% | 0.93 | 1.00 | 4.75 | 0.94 |
| other: a word between two words | 13 | 850.46 ± 10.5% | 893.26 ± 2.5% | 1367.82 ± 0.6% | 205.40 ± 2.4% | 736.36 ± 16.9% | 1468.02 ± 7.2% | 23046.15 ± 1.9% | 856.90 ± 1.2% | 0.95 | 0.99 | 4.14 | 1.15 |
| other: a number before a unit, second text | 15 | 609.45 ± 2.6% | 703.32 ± 2.2% | 1014.90 ± 3.3% | 53.84 ± 3.6% | 915.23 ± 3.6% | 1686.55 ± 1.1% | 22871.16 ± 2.0% | 607.60 ± 3.5% | 0.87 | 1.00 | 11.32 | 0.67 |
| other: a heading's start tag | 13 | 547.49 ± 2.4% | 565.32 ± 1.9% | 735.02 ± 1.3% | 56.07 ± 4.3% | 872.88 ± 8.4% | 1633.73 ± 3.0% | 28038.59 ± 2.4% | 549.84 ± 1.3% | 0.97 | 1.00 | 9.77 | 0.63 |
| other: a whole word | 11 | 893.07 ± 5.4% | 961.88 ± 2.6% | 1512.70 ± 1.0% | 181.89 ± 1.4% | 855.57 ± 2.8% | 1533.24 ± 7.4% | 41108.39 ± 5.1% | 903.79 ± 4.9% | 0.93 | 0.99 | 4.91 | 1.04 |
| other: a line's first word, second text | 17 | 817.19 ± 2.3% | 888.63 ± 11.1% | 1441.46 ± 3.2% | 190.62 ± 3.8% | 1000.61 ± 4.0% | refused | refused | 805.92 ± 4.7% | 0.92 | 1.01 | 4.29 | 0.82 |
| other: fourteen octets before an x | 16 | 149.04 ± 2.9% | 213.27 ± 2.9% | 238.98 ± 5.2% | 20.75 ± 6.5% | 617.38 ± 4.8% | 686.83 ± 3.6% | 19203.49 ± 3.7% | 151.25 ± 4.0% | 0.70 | 0.99 | 7.18 | 0.24 |
| other: a Greek word | 8 | 700.74 ± 7.6% | 943.08 ± 6.6% | 1589.57 ± 7.1% | 71.43 ± 6.9% | 1989.28 ± 10.6% | 3379.07 ± 7.4% | refused | 699.67 ± 11.8% | 0.74 | 1.00 | 9.81 | 0.35 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 66634.36 ± 1.6% | not timed | not timed | 42466.88 ± 3.1% | 3534.73 ± 24.4% | not timed | not timed | 67073.49 ± 1.0% | | 0.99 | 1.57 | 18.85 |
| 01-literal/sherlock-casei-en | 522 | 64346.28 ± 2.1% | not timed | not timed | 10897.55 ± 2.9% | 49.70 ± 4.1% | not timed | not timed | 64236.05 ± 2.8% | | 1.00 | 5.90 | 1294.73 |
| 01-literal/sherlock-ru | 724 | 61565.24 ± 3.1% | not timed | not timed | 41173.71 ± 3.7% | 2270.82 ± 6.8% | not timed | not timed | 62586.99 ± 1.7% | | 0.98 | 1.50 | 27.11 |
| 01-literal/sherlock-casei-ru | 746 | 13401.23 ± 29.2% | not timed | not timed | 8393.77 ± 6.1% | 51.11 ± 6.6% | not timed | not timed | 13364.54 ± 15.3% | | 1.00 | 1.60 | 262.21 |
| 01-literal/sherlock-zh | 30 | 69863.67 ± 2.1% | not timed | not timed | 51932.45 ± 2.3% | 1831.96 ± 1.8% | not timed | not timed | 69637.93 ± 3.2% | | 1.00 | 1.35 | 38.14 |
| 02-literal-alternate/sherlock-en | 714 | 15060.09 ± 10.3% | not timed | not timed | 11905.62 ± 6.1% | 26.33 ± 7.5% | not timed | not timed | 15192.57 ± 8.7% | | 0.99 | 1.26 | 571.92 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2756.29 ± 8.1% | not timed | not timed | 2593.56 ± 2.8% | 16.24 ± 27.2% | not timed | not timed | 2787.02 ± 6.7% | | 0.99 | 1.06 | 169.76 |
| 02-literal-alternate/sherlock-ru | 899 | 11005.03 ± 5.9% | not timed | not timed | 6544.30 ± 4.2% | 33.44 ± 2.9% | not timed | not timed | 10980.49 ± 2.7% | | 1.00 | 1.68 | 329.10 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2354.08 ± 3.2% | not timed | not timed | 1245.48 ± 3.5% | 13.61 ± 10.7% | not timed | not timed | 2365.22 ± 2.7% | | 1.00 | 1.89 | 172.95 |
| 02-literal-alternate/sherlock-zh | 207 | 20233.83 ± 2.0% | not timed | not timed | 13613.54 ± 4.0% | 45.42 ± 2.4% | not timed | not timed | 20354.25 ± 3.5% | | 0.99 | 1.49 | 445.47 |
| 03-date/ascii | 111817 | 157.13 ± 3.8% | not timed | not timed | 112.34 ± 9.5% | 0.27 ± 2.0% | not timed | not timed | 156.24 ± 6.6% | | 1.01 | 1.40 | 583.85 |
| 04-ruff-noqa/real | 84 | 605.24 ± 5.1% | not timed | not timed | 609.10 ± 3.4% | 27.14 ± 4.8% | not timed | not timed | 597.83 ± 5.9% | | 1.01 | 0.99 | 22.30 |
| 04-ruff-noqa/tweaked | 44 | 1064.60 ± 3.2% | not timed | not timed | 607.69 ± 1.3% | 472.26 ± 1.7% | not timed | not timed | 1070.71 ± 3.8% | | 0.99 | 1.75 | 2.25 |
| 05-lexer-veryl/single | 124800 | 6.57 ± 4.5% | not timed | not timed | 6.90 ± 3.5% | 0.32 ± 10.1% | not timed | not timed | 6.46 ± 6.2% | | 1.02 | 0.95 | 20.78 |
| 06-cloud-flare-redos/original | 107 | 517.97 ± 4.8% | not timed | not timed | 256.09 ± 3.1% | 34.79 ± 1.5% | not timed | not timed | 529.82 ± 2.2% | | 0.98 | 2.02 | 14.89 |
| 06-cloud-flare-redos/simplified-short | 102 | 511.49 ± 5.0% | not timed | not timed | 265.46 ± 4.4% | 37.56 ± 4.7% | not timed | not timed | 517.21 ± 3.0% | | 0.99 | 1.93 | 13.62 |
| 06-cloud-flare-redos/simplified-long | 10000 | 612.88 ± 3.1% | not timed | not timed | 286.29 ± 3.6% | 40.72 ± 3.6% | not timed | not timed | 620.26 ± 3.8% | | 0.99 | 2.14 | 15.05 |
| 07-unicode-character-data/parse-line | 558784 | 305.13 ± 4.6% | not timed | not timed | 236.59 ± 2.0% | 59.49 ± 9.7% | not timed | not timed | 305.42 ± 6.8% | | 1.00 | 1.29 | 5.13 |
| 08-words/all-english | 56691 | 154.23 ± 1.9% | not timed | not timed | 94.78 ± 6.3% | 18.85 ± 10.0% | not timed | not timed | 154.85 ± 3.8% | | 1.00 | 1.63 | 8.18 |
| 08-words/long-english | 839 | 673.95 ± 2.2% | not timed | not timed | 640.55 ± 1.8% | 44.73 ± 4.3% | not timed | not timed | 673.70 ± 3.0% | | 1.00 | 1.05 | 15.07 |
| 09-aws-keys/full | 0 | 1259.41 ± 5.0% | not timed | not timed | 670.96 ± 4.7% | 90.20 ± 3.6% | not timed | not timed | 1227.71 ± 4.3% | | 1.03 | 1.88 | 13.96 |
| 09-aws-keys/quick | 0 | 1387.34 ± 4.2% | not timed | not timed | 1128.71 ± 1.5% | 574.06 ± 17.3% | not timed | not timed | 1385.48 ± 2.5% | | 1.00 | 1.23 | 2.42 |
| 10-bounded-repeat/letters-en | 1833 | 747.30 ± 3.5% | not timed | not timed | 668.17 ± 2.4% | 26.65 ± 4.3% | not timed | not timed | 755.15 ± 2.3% | | 0.99 | 1.12 | 28.04 |
| 10-bounded-repeat/letters-ru | 3475 | 645.85 ± 5.7% | not timed | not timed | 581.62 ± 6.8% | 27.14 ± 12.9% | not timed | not timed | 643.73 ± 3.4% | | 1.00 | 1.11 | 23.79 |
| 10-bounded-repeat/context | 53 | 112.82 ± 7.1% | not timed | not timed | 79.28 ± 3.3% | 25.59 ± 13.5% | not timed | not timed | 112.81 ± 4.1% | | 1.00 | 1.42 | 4.41 |
| 10-bounded-repeat/capitals | 11 | 705.45 ± 9.7% | not timed | not timed | 654.11 ± 8.6% | 48.80 ± 12.8% | not timed | not timed | 695.30 ± 27.1% | | 1.01 | 1.08 | 14.46 |
| 11-unstructured-to-json/extract | 600 | 97.70 ± 5.6% | not timed | not timed | 94.72 ± 2.5% | 68.08 ± 4.1% | not timed | not timed | 98.38 ± 2.4% | | 0.99 | 1.03 | 1.44 |
| 12-dictionary/single | 1 | 585.54 ± 8.1% | not timed | not timed | 563.35 ± 4.2% | 0.55 ± 2.8% | not timed | not timed | 575.45 ± 5.9% | | 1.02 | 1.04 | 1057.06 |
| 14-quadratic/1x | 100 | 36.81 ± 2.6% | not timed | not timed | 14.94 ± 3.6% | 1.26 ± 4.3% | not timed | not timed | 36.11 ± 2.2% | | 1.02 | 2.46 | 29.18 |
| 14-quadratic/2x | 200 | 32.85 ± 4.6% | not timed | not timed | 7.07 ± 3.3% | 0.69 ± 2.9% | not timed | not timed | 32.38 ± 2.8% | | 1.01 | 4.65 | 47.66 |
| 14-quadratic/10x | 1000 | 18.72 ± 7.6% | not timed | not timed | 1.26 ± 3.1% | 0.15 ± 7.7% | not timed | not timed | 18.58 ± 4.0% | | 1.01 | 14.88 | 126.21 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.45 ± 5.0% | not timed | not timed | 0.45 ± 2.2% | 0.69 ± 4.9% | not timed | not timed | 1.46 ± 3.2% | | 0.99 | 3.22 | 2.09 |
| 04-ruff-noqa/compile-real | 1 | 154.61 ± 10.5% | not timed | not timed | 17.98 ± 6.7% | 189.13 ± 11.2% | not timed | not timed | 155.32 ± 10.4% | | 1.00 | 8.60 | 0.82 |
| 05-lexer-veryl/compile-single | 1 | 18.14 ± 10.5% | not timed | not timed | 3.29 ± 11.7% | 8.47 ± 14.0% | not timed | not timed | 18.14 ± 9.9% | | 1.00 | 5.51 | 2.14 |
| 07-unicode-character-data/compile | 1 | 154.50 ± 4.5% | not timed | not timed | 33.78 ± 5.2% | 46.05 ± 8.1% | not timed | not timed | 154.70 ± 6.2% | | 1.00 | 4.57 | 3.36 |
| 09-aws-keys/compile-full | 1 | 64.26 ± 7.6% | not timed | not timed | 11.02 ± 6.2% | 29.73 ± 8.6% | not timed | not timed | 65.08 ± 5.0% | | 0.99 | 5.83 | 2.16 |
| 09-aws-keys/compile-quick | 1 | 247.02 ± 3.9% | not timed | not timed | 68.53 ± 2.7% | 174.50 ± 8.8% | not timed | not timed | 247.06 ± 9.6% | | 1.00 | 3.60 | 1.42 |
| 10-bounded-repeat/compile-context | 1 | 75.97 ± 2.1% | not timed | not timed | 16.09 ± 5.5% | 22.44 ± 3.4% | not timed | not timed | 76.36 ± 6.8% | | 0.99 | 4.72 | 3.39 |
| 10-bounded-repeat/compile-capitals | 1 | 110.38 ± 8.8% | not timed | not timed | 11.53 ± 1.4% | 31.61 ± 12.5% | not timed | not timed | 110.25 ± 13.1% | | 1.00 | 9.58 | 3.49 |
| 11-unstructured-to-json/compile | 1 | 260.78 ± 3.3% | not timed | not timed | 58.13 ± 1.7% | 81.56 ± 8.9% | not timed | not timed | 261.77 ± 4.3% | | 1.00 | 4.49 | 3.20 |
| 12-dictionary/compile-single | 1 | 0.41 ± 3.2% | not timed | not timed | 0.08 ± 3.1% | 0.11 ± 22.4% | not timed | not timed | 0.41 ± 4.1% | | 1.00 | 5.27 | 3.78 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 9.35 ± 5.6% | not timed | not timed | 9.14 ± 4.9% | 0.80 ± 10.2% | not timed | not timed | 9.46 ± 21.6% | | 0.99 | 1.02 | 11.69 |
| dictionary/search/english-10 | 690 | 460.41 ± 10.5% | not timed | not timed | 233.46 ± 7.6% | 0.01 ± 3.2% | not timed | not timed | 453.23 ± 14.0% | | 1.02 | 1.97 | 46955.11 |
| dictionary/search/english-15 | 15 | 607.62 ± 3.3% | not timed | not timed | 580.05 ± 1.2% | 0.54 ± 3.4% | not timed | not timed | 606.38 ± 3.0% | | 1.00 | 1.05 | 1131.39 |
| folly/awyer-inn-busted | 1 | 33540.46 ± 5.2% | not timed | not timed | 151.21 ± 10.9% | 64.58 ± 5.1% | not timed | not timed | 33351.24 ± 27.6% | | 1.01 | 221.81 | 519.36 |
| folly/literal-never-match-rare | 0 | 78357.42 ± 1.5% | not timed | not timed | 62502.31 ± 1.6% | 82255.77 ± 23.8% | not timed | not timed | 79063.02 ± 1.5% | | 0.99 | 1.25 | 0.95 |
| folly/literal-never-match-frequent | 0 | 65413.99 ± 11.3% | not timed | not timed | 60358.87 ± 14.5% | 2779.61 ± 3.6% | not timed | not timed | 65345.15 ± 4.4% | | 1.00 | 1.08 | 23.53 |
| folly/literal-never-match-tricksy | 1 | 37638.17 ± 27.9% | not timed | not timed | 8041.50 ± 4.4% | 3540.05 ± 5.5% | not timed | not timed | 37885.23 ± 1.7% | | 0.99 | 4.68 | 10.63 |
| grep/every-line | 239963 | 1661.05 ± 4.3% | not timed | not timed | 1199.51 ± 17.3% | 470.39 ± 21.1% | not timed | not timed | 1707.80 ± 1.6% | | 0.97 | 1.38 | 3.53 |
| grep/long-words-ascii | 5073 | 684.73 ± 22.4% | not timed | not timed | 569.64 ± 5.5% | 60.35 ± 7.9% | not timed | not timed | 688.60 ± 1.2% | | 0.99 | 1.20 | 11.35 |
| imported/leipzig/twain | 811 | 65012.81 ± 3.9% | not timed | not timed | 54011.43 ± 8.1% | 13871.30 ± 3.9% | not timed | not timed | 65456.22 ± 6.0% | | 0.99 | 1.20 | 4.69 |
| imported/leipzig/twain-insensitive | 965 | 20790.87 ± 1.8% | not timed | not timed | 16038.92 ± 1.5% | 60.93 ± 2.8% | not timed | not timed | 20890.42 ± 2.5% | | 1.00 | 1.30 | 341.25 |
| imported/leipzig/shing | 1540 | 37011.38 ± 4.6% | not timed | not timed | 25859.44 ± 2.4% | 46.76 ± 10.4% | not timed | not timed | 36759.93 ± 15.3% | | 1.01 | 1.43 | 791.49 |
| imported/leipzig/huck-saw | 262 | 31096.17 ± 1.7% | not timed | not timed | 21376.62 ± 10.5% | 49.17 ± 4.6% | not timed | not timed | 31025.04 ± 4.6% | | 1.00 | 1.45 | 632.48 |
| imported/leipzig/word-ending-nn | 262 | 680.69 ± 1.0% | not timed | not timed | 680.64 ± 3.1% | 37.40 ± 4.5% | not timed | not timed | 681.76 ± 2.5% | | 1.00 | 1.00 | 18.20 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 13151.34 ± 2.2% | not timed | not timed | 4770.29 ± 2.4% | 14.23 ± 1.1% | not timed | not timed | 13306.97 ± 2.5% | | 0.99 | 2.76 | 923.98 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 25305.49 ± 2.8% | not timed | not timed | 19767.72 ± 3.1% | 27.02 ± 2.2% | not timed | not timed | 25444.52 ± 5.4% | | 0.99 | 1.28 | 936.45 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 6002.33 ± 3.7% | not timed | not timed | 1054.59 ± 6.3% | 16.44 ± 5.7% | not timed | not timed | 6041.59 ± 4.5% | | 0.99 | 5.69 | 365.05 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 21259.53 ± 0.9% | not timed | not timed | 655.89 ± 2.2% | 16.78 ± 2.6% | not timed | not timed | 21233.17 ± 2.0% | | 1.00 | 32.41 | 1267.13 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 19508.15 ± 11.9% | not timed | not timed | 654.29 ± 8.8% | 14.58 ± 1.6% | not timed | not timed | 19897.62 ± 30.0% | | 0.98 | 29.82 | 1338.30 |
| imported/leipzig/tom-river | 2 | 15166.88 ± 7.7% | not timed | not timed | 15776.93 ± 2.5% | 48.51 ± 3.1% | not timed | not timed | 15253.73 ± 3.8% | | 0.99 | 0.96 | 312.65 |
| imported/leipzig/ing | 78424 | 662.50 ± 8.6% | not timed | not timed | 628.57 ± 1.8% | 39.79 ± 5.3% | not timed | not timed | 659.84 ± 28.0% | | 1.00 | 1.05 | 16.65 |
| imported/leipzig/ing-whitespace | 55248 | 2202.66 ± 3.4% | not timed | not timed | 2630.34 ± 2.0% | 30.04 ± 6.2% | not timed | not timed | 2227.31 ± 3.5% | | 0.99 | 0.84 | 73.32 |
| imported/leipzig/awyer-inn | 209 | 11930.60 ± 3.7% | not timed | not timed | 16320.52 ± 4.6% | 32.38 ± 5.6% | not timed | not timed | 11929.66 ± 8.6% | | 1.00 | 0.73 | 368.49 |
| imported/leipzig/quotes-bounded | 8886 | 2671.86 ± 2.4% | not timed | not timed | 3701.21 ± 2.4% | 54.25 ± 3.3% | not timed | not timed | 2676.75 ± 1.1% | | 1.00 | 0.72 | 49.25 |
| imported/leipzig/non-ascii-alternate | 2 | 53340.48 ± 3.2% | not timed | not timed | 22893.86 ± 1.9% | 77.65 ± 13.1% | not timed | not timed | 54573.93 ± 6.5% | | 0.98 | 2.33 | 686.93 |
| imported/leipzig/math-symbols | 69 | 3971.77 ± 8.1% | not timed | not timed | 680.12 ± 2.8% | 52.87 ± 2.8% | not timed | not timed | 3949.68 ± 3.4% | | 1.01 | 5.84 | 75.12 |
| imported/leipzig/bounded-strings-ending-z | 0 | 669.94 ± 2.2% | not timed | not timed | 670.33 ± 2.2% | 34.78 ± 2.1% | not timed | not timed | 670.17 ± 1.8% | | 1.00 | 1.00 | 19.26 |
| imported/lh3lh3-reb/uri | 17549 | 1205.82 ± 1.9% | not timed | not timed | 1408.56 ± 4.6% | 37.69 ± 5.9% | not timed | not timed | 1209.52 ± 4.5% | | 1.00 | 0.86 | 31.99 |
| imported/lh3lh3-reb/email | 15057 | 1824.79 ± 3.5% | not timed | not timed | 1386.78 ± 1.6% | 39.50 ± 2.2% | not timed | not timed | 1825.55 ± 23.4% | | 1.00 | 1.32 | 46.19 |
| imported/lh3lh3-reb/date | 668 | 1427.01 ± 2.2% | not timed | not timed | 1212.86 ± 2.1% | 67.18 ± 6.9% | not timed | not timed | 1419.78 ± 2.7% | | 1.01 | 1.18 | 21.24 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 875.65 ± 2.6% | not timed | not timed | 503.23 ± 7.0% | 20.70 ± 3.8% | not timed | not timed | 883.07 ± 2.2% | | 0.99 | 1.74 | 42.31 |
| imported/mariomka/email | 92 | 45889.22 ± 2.3% | not timed | not timed | 67144.32 ± 2.3% | 46.94 ± 0.9% | not timed | not timed | 45878.80 ± 3.6% | | 1.00 | 0.68 | 977.59 |
| imported/mariomka/uri | 5301 | 7913.55 ± 4.8% | not timed | not timed | 8658.48 ± 3.9% | 47.13 ± 2.4% | not timed | not timed | 7794.49 ± 3.9% | | 1.02 | 0.91 | 167.91 |
| imported/mariomka/ip | 5 | 2710.60 ± 3.8% | not timed | not timed | 2664.48 ± 2.3% | 30.79 ± 10.9% | not timed | not timed | 2717.24 ± 5.1% | | 1.00 | 1.02 | 88.02 |
| imported/rsc/no-exponential | 0 | 1021.11 ± 9.4% | not timed | not timed | 686.69 ± 34.8% | 32.47 ± 4.0% | not timed | not timed | 1019.53 ± 2.4% | | 1.00 | 1.49 | 31.45 |
| imported/rsc/literal | 1 | 3753.73 ± 12.7% | not timed | not timed | 2723.42 ± 29.8% | 309.66 ± 13.1% | not timed | not timed | 3837.24 ± 30.1% | | 0.98 | 1.38 | 12.12 |
| imported/rsc/not-literal | 2 | 1470.20 ± 5.0% | not timed | not timed | 1306.30 ± 33.3% | 66.97 ± 17.6% | not timed | not timed | 1483.76 ± 64.7% | | 0.99 | 1.13 | 21.95 |
| imported/rsc/match-class | 1 | 2857.11 ± 2.1% | not timed | not timed | 2803.35 ± 17.5% | 91.17 ± 15.5% | not timed | not timed | 2846.72 ± 3.9% | | 1.00 | 1.02 | 31.34 |
| imported/rsc/match-class-in-range | 1 | 2938.23 ± 4.5% | not timed | not timed | 4351.03 ± 1.5% | 91.87 ± 6.4% | not timed | not timed | 2931.81 ± 1.4% | | 1.00 | 0.68 | 31.98 |
| imported/rsc/match-class-unicode | 1 | 657.61 ± 4.9% | not timed | not timed | 617.66 ± 1.9% | 110.79 ± 11.4% | not timed | not timed | 656.59 ± 3.4% | | 1.00 | 1.06 | 5.94 |
| imported/rsc/anchored-literal-short-non-match | 0 | 2105.62 ± 17.5% | not timed | not timed | 1612.27 ± 1.2% | 418.51 ± 5.1% | not timed | not timed | 2111.57 ± 1.9% | | 1.00 | 1.31 | 5.03 |
| imported/rsc/anchored-literal-long-non-match | 0 | 32212.87 ± 1.6% | not timed | not timed | 24162.08 ± 2.1% | 6359.19 ± 4.4% | not timed | not timed | 31760.09 ± 3.7% | | 1.01 | 1.33 | 5.07 |
| imported/rsc/anchored-literal-short-match | 4 | 1072.83 ± 6.0% | not timed | not timed | 890.74 ± 1.8% | 133.78 ± 6.1% | not timed | not timed | 1087.22 ± 4.8% | | 0.99 | 1.20 | 8.02 |
| imported/rsc/anchored-literal-long-match | 4 | 16131.68 ± 10.3% | not timed | not timed | 13355.99 ± 0.9% | 2007.00 ± 9.9% | not timed | not timed | 16345.66 ± 3.4% | | 0.99 | 1.21 | 8.04 |
| imported/rsc/one-pass-short | 17 | 790.33 ± 27.2% | not timed | not timed | 425.59 ± 6.0% | 43.97 ± 33.8% | not timed | not timed | 778.14 ± 62.9% | | 1.02 | 1.86 | 17.98 |
| imported/rsc/one-pass-short-not | 17 | 429.40 ± 7.0% | not timed | not timed | 446.07 ± 2.3% | 43.26 ± 9.4% | not timed | not timed | 431.35 ± 2.4% | | 1.00 | 0.96 | 9.93 |
| imported/rsc/one-pass-long-prefix | 26 | 728.04 ± 1.9% | not timed | not timed | 485.92 ± 2.0% | 166.18 ± 13.6% | not timed | not timed | 695.93 ± 8.3% | | 1.05 | 1.50 | 4.38 |
| imported/rsc/one-pass-long-prefix-not | 26 | 711.99 ± 6.2% | not timed | not timed | 435.98 ± 2.7% | 100.87 ± 41.5% | not timed | not timed | 716.50 ± 3.4% | | 0.99 | 1.63 | 7.06 |
| imported/rsc/long-needle1 | 31 | 80668.60 ± 2.2% | not timed | not timed | 61615.34 ± 2.7% | 5.43 ± 6.7% | not timed | not timed | 80136.72 ± 23.8% | | 1.01 | 1.31 | 14863.46 |
| imported/rsc/long-needle2 | 31 | 80855.84 ± 1.5% | not timed | not timed | 325.34 ± 4.3% | 5.39 ± 5.6% | not timed | not timed | 80620.56 ± 4.8% | | 1.00 | 248.53 | 15007.31 |
| imported/rsc/easy0-32 | 26 | 2672.20 ± 9.3% | not timed | not timed | 2614.55 ± 1.4% | 200.36 ± 7.2% | not timed | not timed | 2658.87 ± 2.8% | | 1.01 | 1.02 | 13.34 |
| imported/rsc/easy0-1k | 26 | 30152.92 ± 2.3% | not timed | not timed | 28130.60 ± 1.6% | 3127.20 ± 8.1% | not timed | not timed | 29834.31 ± 3.5% | | 1.01 | 1.07 | 9.64 |
| imported/rsc/easy0-32k | 26 | 75912.26 ± 3.0% | not timed | not timed | 59861.01 ± 4.0% | 36109.79 ± 14.2% | not timed | not timed | 76126.40 ± 14.2% | | 1.00 | 1.27 | 2.10 |
| imported/rsc/easy0-1mb | 26 | 88177.42 ± 4.8% | not timed | not timed | 60120.36 ± 3.2% | 90177.17 ± 14.8% | not timed | not timed | 87638.13 ± 24.9% | | 1.01 | 1.47 | 0.98 |
| imported/rsc/easy1-32 | 19 | 1132.26 ± 30.0% | not timed | not timed | 1109.11 ± 3.1% | 193.46 ± 16.7% | not timed | not timed | 1174.06 ± 2.4% | | 0.96 | 1.02 | 5.85 |
| imported/rsc/easy1-1k | 19 | 23352.24 ± 1.8% | not timed | not timed | 23743.51 ± 5.2% | 3375.11 ± 12.8% | not timed | not timed | 24173.87 ± 6.2% | | 0.97 | 0.98 | 6.92 |
| imported/rsc/easy1-32k | 19 | 748284.76 ± 2.8% | not timed | not timed | 778760.03 ± 11.0% | 38780.31 ± 31.4% | not timed | not timed | 761397.47 ± 3.6% | | 0.98 | 0.96 | 19.30 |
| imported/rsc/easy1-1mb | 19 | 23776304.19 ± 3.0% | not timed | not timed | 24184410.14 ± 2.0% | 90057.08 ± 7.2% | not timed | not timed | 24498433.27 ± 1.4% | | 0.97 | 0.98 | 264.01 |
| imported/rsc/medium-32 | 27 | 1073.02 ± 2.9% | not timed | not timed | 999.69 ± 3.4% | 107.74 ± 8.7% | not timed | not timed | 1089.39 ± 2.8% | | 0.98 | 1.07 | 9.96 |
| imported/rsc/medium-1k | 27 | 19034.17 ± 3.8% | not timed | not timed | 19251.20 ± 4.6% | 99.90 ± 9.8% | not timed | not timed | 18933.09 ± 4.3% | | 1.01 | 0.99 | 190.53 |
| imported/rsc/medium-32k | 27 | 595597.54 ± 5.1% | not timed | not timed | 610258.83 ± 3.6% | 74.30 ± 4.9% | not timed | not timed | 595399.87 ± 2.8% | | 1.00 | 0.98 | 8016.13 |
| imported/rsc/medium-1mb | 27 | 19098771.88 ± 15.7% | not timed | not timed | 19408124.35 ± 18.5% | 74.09 ± 2.4% | not timed | not timed | 19100224.02 ± 1.8% | | 1.00 | 0.98 | 257794.35 |
| imported/rsc/hard-32 | 58 | 522.49 ± 4.9% | not timed | not timed | 481.03 ± 2.6% | 68.55 ± 12.5% | not timed | not timed | 512.56 ± 6.6% | | 1.02 | 1.09 | 7.62 |
| imported/rsc/hard-1k | 27 | 18229.23 ± 9.8% | not timed | not timed | 18408.11 ± 2.4% | 56.10 ± 0.7% | not timed | not timed | 17630.44 ± 5.9% | | 1.03 | 0.99 | 324.97 |
| imported/rsc/hard-32k | 27 | 571885.76 ± 15.6% | not timed | not timed | 600354.26 ± 1.0% | 45.19 ± 4.5% | not timed | not timed | 558373.61 ± 4.7% | | 1.02 | 0.95 | 12655.12 |
| imported/rsc/hard-1mb | 51 | 10464278.59 ± 1.3% | not timed | not timed | 10041269.23 ± 9.3% | 45.68 ± 2.3% | not timed | not timed | 10356209.80 ± 1.8% | | 1.01 | 1.04 | 229063.61 |
| imported/rsc/reallyhard0-32 | 58 | 373.35 ± 1.8% | not timed | not timed | 330.48 ± 10.8% | 73.57 ± 9.9% | not timed | not timed | 373.56 ± 1.2% | | 1.00 | 1.13 | 5.08 |
| imported/rsc/reallyhard0-1k | 27 | 681.19 ± 1.7% | not timed | not timed | 675.28 ± 0.5% | 58.47 ± 1.6% | not timed | not timed | 677.22 ± 9.7% | | 1.01 | 1.01 | 11.65 |
| imported/rsc/reallyhard0-32k | 27 | 697.21 ± 43.6% | not timed | not timed | 694.80 ± 1.5% | 47.31 ± 26.1% | not timed | not timed | 696.43 ± 21.7% | | 1.00 | 1.00 | 14.74 |
| imported/rsc/reallyhard0-1mb | 51 | 690.12 ± 3.0% | not timed | not timed | 691.99 ± 2.5% | 46.43 ± 8.8% | not timed | not timed | 689.01 ± 7.9% | | 1.00 | 1.00 | 14.86 |
| imported/rsc/reallyreallyhard0-32 | 47 | 423.45 ± 4.1% | not timed | not timed | 257.29 ± 1.6% | 89.32 ± 8.7% | not timed | not timed | 425.57 ± 2.5% | | 1.00 | 1.65 | 4.74 |
| imported/rsc/reallyreallyhard0-1k | 16 | 10991.72 ± 2.8% | not timed | not timed | 10622.00 ± 2.0% | 48.12 ± 3.9% | not timed | not timed | 10701.48 ± 4.5% | | 1.03 | 1.03 | 228.43 |
| imported/rsc/reallyreallyhard0-32k | 16 | 72263.23 ± 0.7% | not timed | not timed | 55831.50 ± 1.0% | 36.50 ± 1.0% | not timed | not timed | 72068.03 ± 2.3% | | 1.00 | 1.29 | 1979.65 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 81239.85 ± 1.8% | not timed | not timed | 65107.84 ± 0.7% | 38.37 ± 1.2% | not timed | not timed | 81292.33 ± 1.2% | | 1.00 | 1.25 | 2117.02 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 413.13 ± 3.2% | not timed | not timed | 273.72 ± 1.6% | 92.40 ± 18.6% | not timed | not timed | 418.63 ± 44.4% | | 0.99 | 1.51 | 4.47 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 8743.24 ± 1.8% | not timed | not timed | 10498.10 ± 1.7% | 48.01 ± 6.4% | not timed | not timed | 8756.27 ± 1.7% | | 1.00 | 0.83 | 182.12 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 66881.09 ± 17.0% | not timed | not timed | 55653.68 ± 19.3% | 34.19 ± 2.3% | not timed | not timed | 67037.25 ± 3.3% | | 1.00 | 1.20 | 1956.02 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 80290.61 ± 0.9% | not timed | not timed | 63555.19 ± 2.7% | 34.36 ± 2.9% | not timed | not timed | 80753.37 ± 2.4% | | 0.99 | 1.26 | 2336.63 |
| imported/sherlock/name-sherlock | 776 | 63319.68 ± 3.1% | not timed | not timed | 49519.60 ± 4.7% | 15259.73 ± 15.0% | not timed | not timed | 62711.91 ± 8.8% | | 1.01 | 1.28 | 4.15 |
| imported/sherlock/name-holmes | 2766 | 39505.11 ± 4.6% | not timed | not timed | 34576.00 ± 11.0% | 4986.36 ± 3.6% | not timed | not timed | 39015.76 ± 5.5% | | 1.01 | 1.14 | 7.92 |
| imported/sherlock/name-sherlock-holmes | 1365 | 63559.21 ± 4.7% | not timed | not timed | 50699.23 ± 4.6% | 12077.94 ± 30.4% | not timed | not timed | 64419.48 ± 3.6% | | 0.99 | 1.25 | 5.26 |
| imported/sherlock/name-sherlock-casei | 816 | 63953.89 ± 5.1% | not timed | not timed | 14127.70 ± 1.6% | 49.52 ± 3.6% | not timed | not timed | 63923.43 ± 0.8% | | 1.00 | 4.53 | 1291.46 |
| imported/sherlock/name-holmes-casei | 2802 | 31830.17 ± 2.7% | not timed | not timed | 8748.99 ± 1.8% | 61.07 ± 2.8% | not timed | not timed | 31917.39 ± 3.1% | | 1.00 | 3.64 | 521.22 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 51480.62 ± 3.2% | not timed | not timed | 13781.58 ± 1.4% | 49.62 ± 1.2% | not timed | not timed | 51496.21 ± 4.3% | | 1.00 | 3.74 | 1037.55 |
| imported/sherlock/name-whitespace | 1461 | 34587.73 ± 3.2% | not timed | not timed | 35993.57 ± 1.8% | 11740.01 ± 26.5% | not timed | not timed | 34740.53 ± 5.2% | | 1.00 | 0.96 | 2.95 |
| imported/sherlock/name-alt1 | 1142 | 40224.46 ± 3.3% | not timed | not timed | 41548.84 ± 1.3% | 5993.25 ± 22.2% | not timed | not timed | 39634.41 ± 4.2% | | 1.01 | 0.97 | 6.71 |
| imported/sherlock/name-alt2 | 3542 | 22686.05 ± 0.6% | not timed | not timed | 11747.50 ± 1.5% | 47.92 ± 3.8% | not timed | not timed | 22721.64 ± 1.8% | | 1.00 | 1.93 | 473.46 |
| imported/sherlock/name-alt3 | 4507 | 14710.42 ± 2.9% | not timed | not timed | 10990.62 ± 0.5% | 13.12 ± 3.9% | not timed | not timed | 14613.76 ± 2.6% | | 1.01 | 1.34 | 1121.20 |
| imported/sherlock/name-alt3-casei | 4593 | 2425.60 ± 39.5% | not timed | not timed | 1615.23 ± 2.2% | 8.05 ± 2.4% | not timed | not timed | 2368.81 ± 10.8% | | 1.02 | 1.50 | 301.25 |
| imported/sherlock/name-alt4 | 3686 | 12094.38 ± 2.7% | not timed | not timed | 9000.94 ± 40.1% | 52.01 ± 16.5% | not timed | not timed | 11948.73 ± 34.8% | | 1.01 | 1.34 | 232.55 |
| imported/sherlock/name-alt4-casei | 4254 | 6755.05 ± 0.4% | not timed | not timed | 4947.86 ± 2.2% | 30.20 ± 2.6% | not timed | not timed | 6610.73 ± 13.3% | | 1.02 | 1.37 | 223.68 |
| imported/sherlock/name-alt5 | 4028 | 18570.90 ± 8.1% | not timed | not timed | 11433.18 ± 2.2% | 33.10 ± 6.5% | not timed | not timed | 18665.59 ± 1.9% | | 0.99 | 1.62 | 561.12 |
| imported/sherlock/name-alt5-casei | 4104 | 9003.65 ± 1.5% | not timed | not timed | 3666.78 ± 0.9% | 20.46 ± 1.3% | not timed | not timed | 8877.09 ± 2.0% | | 1.01 | 2.46 | 440.09 |
| imported/sherlock/no-match-uncommon | 0 | 86773.83 ± 2.2% | not timed | not timed | 85896.80 ± 10.3% | 76485.17 ± 2.2% | not timed | not timed | 87141.73 ± 1.9% | | 1.00 | 1.01 | 1.13 |
| imported/sherlock/no-match-common | 0 | 83174.33 ± 1.9% | not timed | not timed | 82482.74 ± 7.2% | 2296.02 ± 0.6% | not timed | not timed | 83899.88 ± 1.5% | | 0.99 | 1.01 | 36.23 |
| imported/sherlock/no-match-really-common | 0 | 68461.52 ± 1.9% | not timed | not timed | 63914.91 ± 46.3% | 2292.37 ± 1.1% | not timed | not timed | 68954.39 ± 1.7% | | 0.99 | 1.07 | 29.87 |
| imported/sherlock/the-lower | 21654 | 3677.20 ± 29.2% | not timed | not timed | 3750.03 ± 1.6% | 361.01 ± 13.8% | not timed | not timed | 3831.09 ± 3.0% | | 0.96 | 0.98 | 10.19 |
| imported/sherlock/the-upper | 2223 | 29943.55 ± 4.6% | not timed | not timed | 32744.62 ± 22.8% | 3915.90 ± 75.1% | not timed | not timed | 29749.43 ± 31.0% | | 1.01 | 0.91 | 7.65 |
| imported/sherlock/the-casei | 23961 | 3452.64 ± 4.9% | not timed | not timed | 1445.12 ± 32.3% | 55.30 ± 24.0% | not timed | not timed | 3425.90 ± 3.9% | | 1.01 | 2.39 | 62.43 |
| imported/sherlock/everything-greedy | 581881 | 358.05 ± 6.3% | not timed | not timed | 212.97 ± 3.8% | 36.54 ± 39.2% | not timed | not timed | 362.72 ± 2.5% | | 0.99 | 1.68 | 9.80 |
| imported/sherlock/everything-greedy-nl | 594933 | 587.03 ± 9.9% | not timed | not timed | 287.80 ± 1.5% | 47.40 ± 2.1% | not timed | not timed | 589.00 ± 1.9% | | 1.00 | 2.04 | 12.39 |
| imported/sherlock/letters | 447175 | 86.79 ± 1.5% | not timed | not timed | 44.32 ± 1.3% | 9.63 ± 6.5% | not timed | not timed | 88.02 ± 1.9% | | 0.99 | 1.96 | 9.01 |
| imported/sherlock/letters-upper | 14180 | 527.28 ± 5.6% | not timed | not timed | 437.32 ± 1.4% | 40.12 ± 33.1% | not timed | not timed | 525.19 ± 2.1% | | 1.00 | 1.21 | 13.14 |
| imported/sherlock/letters-lower | 432995 | 86.18 ± 83.7% | not timed | not timed | 43.93 ± 70.1% | 7.82 ± 22.2% | not timed | not timed | 87.25 ± 29.3% | | 0.99 | 1.96 | 11.02 |
| imported/sherlock/words | 447639 | 150.22 ± 1.6% | not timed | not timed | 104.56 ± 2.3% | 19.52 ± 6.9% | not timed | not timed | 145.20 ± 3.0% | | 1.03 | 1.44 | 7.69 |
| imported/sherlock/before-holmes | 4073 | 16891.67 ± 2.0% | not timed | not timed | 15899.91 ± 2.4% | 32.25 ± 1.5% | not timed | not timed | 16889.98 ± 10.4% | | 1.00 | 1.06 | 523.80 |
| imported/sherlock/before-after-holmes | 2593 | 16478.49 ± 1.8% | not timed | not timed | 18442.08 ± 1.2% | 32.33 ± 1.6% | not timed | not timed | 16776.39 ± 1.8% | | 0.98 | 0.89 | 509.71 |
| imported/sherlock/holmes-cochar-watson | 150 | 11735.72 ± 1.5% | not timed | not timed | 9536.63 ± 1.6% | 52.01 ± 0.7% | not timed | not timed | 11736.77 ± 1.1% | | 1.00 | 1.23 | 225.65 |
| imported/sherlock/holmes-coword-watson | 14309 | 1491.12 ± 1.6% | not timed | not timed | 1464.54 ± 3.9% | 10.98 ± 2.3% | not timed | not timed | 1483.82 ± 2.3% | | 1.00 | 1.02 | 135.81 |
| imported/sherlock/quotes | 14437 | 1800.11 ± 1.1% | not timed | not timed | 2814.00 ± 1.2% | 51.77 ± 3.5% | not timed | not timed | 1799.04 ± 1.3% | | 1.00 | 0.64 | 34.77 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 43365.64 ± 13.1% | not timed | not timed | 39584.18 ± 2.1% | 58.63 ± 50.6% | not timed | not timed | 43660.37 ± 5.8% | | 0.99 | 1.10 | 739.65 |
| imported/sherlock/word-ending-n | 35297 | 550.10 ± 18.1% | not timed | not timed | 477.51 ± 1.2% | 34.99 ± 37.3% | not timed | not timed | 551.28 ± 53.7% | | 1.00 | 1.15 | 15.72 |
| imported/sherlock/repeated-class-negation | 2130 | 21034.56 ± 3.4% | not timed | not timed | 22166.43 ± 1.8% | 14.06 ± 28.3% | not timed | not timed | 21000.54 ± 5.6% | | 1.00 | 0.95 | 1496.39 |
| imported/sherlock/ing-suffix | 20547 | 675.44 ± 1.9% | not timed | not timed | 602.08 ± 0.8% | 40.08 ± 8.0% | not timed | not timed | 677.03 ± 1.1% | | 1.00 | 1.12 | 16.85 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 2068.70 ± 8.7% | not timed | not timed | 3482.25 ± 2.8% | 28.16 ± 2.7% | not timed | not timed | 2075.91 ± 25.8% | | 1.00 | 0.59 | 73.46 |
| opt/accelerate/whole-line | 239963 | 643.91 ± 13.5% | not timed | not timed | 496.28 ± 39.2% | 111.26 ± 16.0% | not timed | not timed | 649.54 ± 0.7% | | 0.99 | 1.30 | 5.79 |
| opt/accelerate/non-dna | 16745 | 580.35 ± 3.6% | not timed | not timed | 555.14 ± 2.8% | 47.53 ± 21.0% | not timed | not timed | 578.48 ± 12.0% | | 1.00 | 1.05 | 12.21 |
| opt/backtrack/words-english | 40536 | 176.24 ± 111.9% | not timed | not timed | 134.17 ± 9.9% | 28.43 ± 36.4% | not timed | not timed | 175.28 ± 7.0% | | 1.01 | 1.31 | 6.20 |
| opt/fixed-length/too-small-ascii | 0 | 2000.17 ± 20.2% | not timed | not timed | 979.03 ± 6.6% | 161.30 ± 35.9% | not timed | not timed | 1994.91 ± 50.1% | | 1.00 | 2.04 | 12.40 |
| opt/fixed-length/too-big-ascii | 0 | 18058.95 ± 2.6% | not timed | not timed | 8691.56 ± 1.0% | 204.90 ± 21.0% | not timed | not timed | 17986.69 ± 3.1% | | 1.00 | 2.08 | 88.13 |
| opt/fixed-length/go33484-1 | 0 | 3455575.54 ± 4.4% | not timed | not timed | 1644591.47 ± 3.2% | 118576.48 ± 4.3% | not timed | not timed | 3425658.34 ± 13.0% | | 1.01 | 2.10 | 29.14 |
| opt/fixed-length/go33484-2 | 0 | 3460815.04 ± 3.0% | not timed | not timed | 1666069.34 ± 1.6% | 44109.72 ± 2.0% | not timed | not timed | 3443770.79 ± 5.3% | | 1.00 | 2.08 | 78.46 |
| opt/fixed-length/go33484-3 | 0 | 345020.80 ± 72.1% | not timed | not timed | 160645.84 ± 1.7% | 1269.85 ± 1.4% | not timed | not timed | 344820.82 ± 3.1% | | 1.00 | 2.15 | 271.70 |
| opt/literal-alt/one-pattern | 1 | 728.68 ± 3.9% | not timed | not timed | 676.64 ± 2.3% | 0.61 ± 2.6% | not timed | not timed | 732.25 ± 3.4% | | 1.00 | 1.08 | 1188.40 |
| opt/onepass/fn-predicate | 916 | 585.80 ± 5.2% | not timed | not timed | 512.43 ± 2.8% | 275.30 ± 18.9% | not timed | not timed | 586.76 ± 1.3% | | 1.00 | 1.14 | 2.13 |
| opt/onepass/first-three-words-english | 35128 | 235.87 ± 3.7% | not timed | not timed | 304.87 ± 0.8% | 107.14 ± 7.9% | not timed | not timed | 232.16 ± 3.9% | | 1.02 | 0.77 | 2.20 |
| opt/prefilter/literal-english | 1 | 88325.08 ± 1.8% | not timed | not timed | 67123.85 ± 45.1% | 34615.93 ± 2.1% | not timed | not timed | 88627.05 ± 1.8% | | 1.00 | 1.32 | 2.55 |
| opt/prefilter/literal-casei-english | 1 | 68705.00 ± 12.8% | not timed | not timed | 18159.00 ± 4.8% | 52.06 ± 2.6% | not timed | not timed | 67851.06 ± 53.1% | | 1.01 | 3.78 | 1319.60 |
| opt/prefilter/literal-russian | 1 | 89347.03 ± 3.3% | not timed | not timed | 67531.30 ± 1.5% | 4114.34 ± 44.5% | not timed | not timed | 89362.47 ± 1.7% | | 1.00 | 1.32 | 21.72 |
| opt/prefilter/literal-casei-russian | 1 | 36028.16 ± 1.4% | not timed | not timed | 12788.11 ± 5.3% | 55.30 ± 4.6% | not timed | not timed | 35814.03 ± 1.2% | | 1.01 | 2.82 | 651.46 |
| opt/prefilter/rust-functions | 948 | 19406.38 ± 13.8% | not timed | not timed | 15990.03 ± 3.6% | 2390.77 ± 4.2% | not timed | not timed | 19005.64 ± 9.3% | | 1.02 | 1.21 | 8.12 |
| opt/reverse-anchored/word-end | 1 | 49912518.60 ± 17.9% | not timed | not timed | 36078154.56 ± 28.0% | 79.10 ± 2.3% | not timed | not timed | 51163655.77 ± 24.6% | | 0.98 | 1.38 | 631017.78 |
| opt/reverse-inner/holmes | 2593 | 16635.74 ± 5.5% | not timed | not timed | 18730.01 ± 26.9% | 35.16 ± 1.2% | not timed | not timed | 16854.58 ± 20.5% | | 0.99 | 0.89 | 473.19 |
| opt/reverse-inner/email | 47 | 89705.02 ± 6.2% | not timed | not timed | 95356.74 ± 1.1% | 46.48 ± 4.9% | not timed | not timed | 89046.11 ± 2.6% | | 1.01 | 0.94 | 1930.14 |
| opt/reverse-inner/factored-prefix | 3542 | 678.68 ± 5.9% | not timed | not timed | 674.98 ± 28.3% | 18.68 ± 16.9% | not timed | not timed | 687.37 ± 2.3% | | 0.99 | 1.01 | 36.34 |
| opt/reverse-inner/no-quadratic-backward | 0 | 33126.47 ± 3.8% | not timed | not timed | 708.02 ± 1.8% | 118.24 ± 2.6% | not timed | not timed | 32981.34 ± 8.3% | | 1.00 | 46.79 | 280.16 |
| opt/reverse-inner/no-quadratic-forward | 0 | 807.26 ± 6.5% | not timed | not timed | 319.50 ± 27.8% | 36.90 ± 3.5% | not timed | not timed | 818.94 ± 15.7% | | 0.99 | 2.53 | 21.88 |
| opt/reverse-suffix/holmes | 4073 | 17084.61 ± 1.1% | not timed | not timed | 16288.83 ± 2.0% | 34.97 ± 1.4% | not timed | not timed | 17004.54 ± 2.4% | | 1.00 | 1.05 | 488.55 |
| opt/reverse-suffix/no-quadratic | 0 | 32511.44 ± 5.0% | not timed | not timed | 708.28 ± 5.7% | 119.42 ± 12.1% | not timed | not timed | 32808.08 ± 16.3% | | 0.99 | 45.90 | 272.24 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 260.72 ± 3.0% | not timed | not timed | 258.33 ± 1.3% | 22.43 ± 16.0% | not timed | not timed | 261.72 ± 2.3% | | 1.00 | 1.01 | 11.62 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 254.02 ± 31.8% | not timed | not timed | 248.83 ± 23.5% | 22.44 ± 10.9% | not timed | not timed | 257.52 ± 28.5% | | 0.99 | 1.02 | 11.32 |
| reported/i1095-word-repetition/unicode-search | 512 | 340.12 ± 26.6% | not timed | not timed | 0.79 ± 0.3% | 167.28 ± 1.5% | not timed | not timed | 340.90 ± 13.1% | | 1.00 | 432.20 | 2.03 |
| reported/i1095-word-repetition/ascii-search | 256 | 374.33 ± 6.7% | not timed | not timed | 347.84 ± 10.4% | 154.95 ± 11.0% | not timed | not timed | 371.37 ± 2.6% | | 1.01 | 1.08 | 2.42 |
| reported/i13-subset-regex/original-ascii | 4094 | 14130.20 ± 5.0% | not timed | not timed | 5418.68 ± 6.9% | 15.27 ± 4.8% | not timed | not timed | 14174.25 ± 2.7% | | 1.00 | 2.61 | 925.16 |
| reported/i13-subset-regex/original-unicode | 4094 | 14199.03 ± 3.0% | not timed | not timed | 285.12 ± 7.3% | 15.04 ± 1.9% | not timed | not timed | 14152.15 ± 2.4% | | 1.00 | 49.80 | 943.92 |
| reported/i13-subset-regex/big-ascii | 1955 | 13262.75 ± 2.3% | not timed | not timed | 76.97 ± 5.5% | 12.96 ± 7.1% | not timed | not timed | 13156.65 ± 5.0% | | 1.01 | 172.30 | 1023.06 |
| reported/i13-subset-regex/big-unicode | 1955 | 13045.68 ± 2.6% | not timed | not timed | 13.25 ± 56.2% | 12.67 ± 7.7% | not timed | not timed | 13131.97 ± 0.9% | | 0.99 | 984.52 | 1029.58 |
| reported/i13-subset-regex/huge-ascii | 55 | 11688.75 ± 4.2% | not timed | not timed | 12.91 ± 6.0% | 11.85 ± 4.7% | not timed | not timed | 11821.72 ± 3.2% | | 0.99 | 905.08 | 986.56 |
| reported/i13-subset-regex/huge-unicode | 55 | 11326.86 ± 4.6% | not timed | not timed | 12.02 ± 6.5% | 11.52 ± 3.1% | not timed | not timed | 11428.11 ± 3.0% | | 0.99 | 942.53 | 983.05 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 9.27 ± 5.3% | not timed | not timed | 12.62 ± 7.2% | 11.23 ± 8.2% | not timed | not timed | 9.52 ± 6.2% | | 0.97 | 0.73 | 0.83 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 9.55 ± 5.4% | not timed | not timed | 12.49 ± 1.7% | 11.55 ± 3.7% | not timed | not timed | 9.42 ± 3.5% | | 1.01 | 0.76 | 0.83 |
| reported/i787-keywords/ascii | 5674 | 638.18 ± 5.2% | not timed | not timed | 202.14 ± 5.1% | 9.61 ± 10.3% | not timed | not timed | 631.89 ± 2.0% | | 1.01 | 3.16 | 66.44 |
| reported/i787-keywords/opt-ascii | 5674 | 640.82 ± 34.8% | not timed | not timed | 324.38 ± 0.6% | 16.33 ± 43.7% | not timed | not timed | 632.68 ± 13.4% | | 1.01 | 1.98 | 39.25 |
| slow/quadratic-regex-1x | 100 | 9.81 ± 1.7% | not timed | not timed | 7.96 ± 1.4% | 0.07 ± 2.0% | not timed | not timed | 9.96 ± 0.8% | | 0.98 | 1.23 | 132.80 |
| slow/quadratic-regex-2x | 199 | 4.27 ± 3.9% | not timed | not timed | 3.77 ± 19.4% | 0.02 ± 71.1% | not timed | not timed | 4.29 ± 16.9% | | 1.00 | 1.13 | 222.06 |
| slow/quadratic-haystack-1x | 100 | 38.46 ± 40.4% | not timed | not timed | 15.90 ± 15.9% | 1.38 ± 7.3% | not timed | not timed | 38.89 ± 35.5% | | 0.99 | 2.42 | 27.94 |
| slow/quadratic-haystack-2x | 200 | 34.75 ± 1.4% | not timed | not timed | 7.49 ± 18.5% | 0.76 ± 6.7% | not timed | not timed | 35.14 ± 2.4% | | 0.99 | 4.64 | 45.64 |
| unicode/codepoints/any-one | 1112064 | 464.06 ± 25.8% | not timed | not timed | 328.68 ± 4.3% | 25.26 ± 18.3% | not timed | not timed | 453.50 ± 8.3% | | 1.02 | 1.41 | 18.37 |
| unicode/codepoints/any-all | 4382592 | 320.55 ± 2.3% | not timed | not timed | 317.95 ± 4.0% | 183.83 ± 5.5% | not timed | not timed | 319.95 ± 4.0% | | 1.00 | 1.01 | 1.74 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.02 ± 11.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 680.50 ± 2.4% | not timed | not timed | 668.44 ± 20.5% | 214.35 ± 4.5% | not timed | not timed | 674.62 ± 2.0% | | 1.01 | 1.02 | 3.17 |
| unicode/overlapping-words/ascii | 6156 | 53.77 ± 10.4% | not timed | not timed | 53.77 ± 4.2% | 5.85 ± 6.6% | not timed | not timed | 55.16 ± 4.9% | | 0.97 | 1.00 | 9.20 |
| unicode/overlapping-words/english | 6156 | 23.93 ± 4.9% | not timed | not timed | 4.95 ± 1.0% | 3.63 ± 5.4% | not timed | not timed | 23.90 ± 2.4% | | 1.00 | 4.84 | 6.59 |
| unicode/overlapping-words/russian | 5710 | 10.72 ± 3.5% | not timed | not timed | 4.73 ± 44.6% | 8.47 ± 17.9% | not timed | not timed | 10.66 ± 2.0% | | 1.01 | 2.26 | 1.26 |
| unicode/word/boundary-any-english | 450561 | 160.75 ± 5.7% | not timed | not timed | 103.07 ± 0.9% | 17.51 ± 8.7% | not timed | not timed | 160.94 ± 18.3% | | 1.00 | 1.56 | 9.18 |
| unicode/word/boundary-long-english | 3466 | 688.60 ± 2.5% | not timed | not timed | 676.08 ± 1.3% | 47.20 ± 24.0% | not timed | not timed | 690.97 ± 2.2% | | 1.00 | 1.02 | 14.59 |
| unicode/word/around-holmes-english | 27 | 80019.57 ± 3.8% | not timed | not timed | 62704.39 ± 3.5% | 33.72 ± 2.1% | not timed | not timed | 79900.93 ± 3.4% | | 1.00 | 1.28 | 2373.13 |
| wild/bibleref/long | 874 | 651.07 ± 2.8% | not timed | not timed | 657.27 ± 1.8% | 10.64 ± 3.4% | not timed | not timed | 643.28 ± 2.6% | | 1.01 | 0.99 | 61.19 |
| wild/bibleref/short | 30 | 35.26 ± 2.5% | not timed | not timed | 43.42 ± 2.7% | 21.59 ± 13.3% | not timed | not timed | 35.11 ± 20.3% | | 1.00 | 0.81 | 1.63 |
| wild/bibleref/line | 874 | 668.11 ± 17.8% | not timed | not timed | 320.58 ± 2.3% | 12.73 ± 49.0% | not timed | not timed | 663.21 ± 5.7% | | 1.01 | 2.08 | 52.50 |
| wild/caddy/caddy | 6 | 578.28 ± 10.2% | not timed | not timed | 332.98 ± 4.0% | 100.72 ± 73.1% | not timed | not timed | 580.37 ± 11.6% | | 1.00 | 1.74 | 5.74 |
| wild/dot-star-capture/rust-src-tools | 6 | 1992.29 ± 1.2% | not timed | not timed | 451.73 ± 3.4% | 21.99 ± 8.1% | not timed | not timed | 1984.87 ± 3.1% | | 1.00 | 4.41 | 90.60 |
| wild/ruff/noqa | 84 | 648.52 ± 1.3% | not timed | not timed | 642.12 ± 4.4% | 29.67 ± 4.0% | not timed | not timed | 648.73 ± 3.0% | | 1.00 | 1.01 | 21.85 |
| wild/ruff/unnecessary-coding-comment | 16 | 1250.03 ± 3.2% | not timed | not timed | 848.37 ± 1.2% | 189.72 ± 13.7% | not timed | not timed | 1279.81 ± 1.6% | | 0.98 | 1.47 | 6.59 |
| wild/ruff/string-quote-prefix | 2972 | 1904.42 ± 68.2% | not timed | not timed | 643.24 ± 2.8% | 412.02 ± 47.2% | not timed | not timed | 1938.13 ± 0.9% | | 0.98 | 2.96 | 4.62 |
| wild/ruff/space-around-operator | 1224378 | 289.17 ± 3.4% | not timed | not timed | 264.80 ± 6.9% | 25.07 ± 2.7% | not timed | not timed | 287.69 ± 3.2% | | 1.01 | 1.09 | 11.53 |
| wild/ruff/shebang | 282 | 1344.60 ± 0.9% | not timed | not timed | 500.19 ± 1.9% | 164.93 ± 10.9% | not timed | not timed | 1342.95 ± 3.3% | | 1.00 | 2.69 | 8.15 |
| wild/rustsec-cargo-audit/original-unix | 471 | 28464.28 ± 3.1% | not timed | not timed | 30650.55 ± 7.4% | 11539.73 ± 1.3% | not timed | not timed | 28748.00 ± 4.3% | | 0.99 | 0.93 | 2.47 |
| wild/rustsec-cargo-audit/original-windows | 462 | 27281.68 ± 1.8% | not timed | not timed | 28845.76 ± 16.2% | 10736.32 ± 32.3% | not timed | not timed | 27182.92 ± 3.3% | | 1.00 | 0.95 | 2.54 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 27463.07 ± 16.0% | not timed | not timed | 30023.70 ± 3.1% | 11075.20 ± 32.9% | not timed | not timed | 27783.19 ± 7.3% | | 0.99 | 0.91 | 2.48 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 25126.99 ± 5.0% | not timed | not timed | 30716.83 ± 1.6% | 11176.62 ± 20.5% | not timed | not timed | 25446.85 ± 2.2% | | 0.99 | 0.82 | 2.25 |
| wild/url/search | 234965 | 526.67 ± 4.8% | not timed | not timed | 83.47 ± 8.4% | 3.38 ± 1.9% | not timed | not timed | 527.17 ± 1.6% | | 1.00 | 6.31 | 155.74 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 20.8% | not timed | not timed | 0.01 ± 6.4% | 0.01 ± 23.5% | not timed | not timed | 0.04 ± 2.2% | | 0.98 | 2.79 | 4.18 |
| dictionary/compile/english-15 | 1 | 0.42 ± 2.8% | not timed | not timed | 0.10 ± 2.4% | 0.14 ± 28.7% | not timed | not timed | 0.42 ± 3.8% | | 1.01 | 4.06 | 3.10 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.29 ± 24.8% | not timed | not timed | 0.03 ± 3.9% | 47.52 ± 8.3% | not timed | not timed | 0.34 ± 5.3% | | 0.86 | 9.60 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 53.50 ± 2.7% | not timed | not timed | 18.43 ± 9.2% | 81.35 ± 26.1% | not timed | not timed | 53.48 ± 2.8% | | 1.00 | 2.90 | 0.66 |
| reported/i787-keywords/compile | 1 | 46.14 ± 26.5% | not timed | not timed | 2.94 ± 80.0% | 23.08 ± 19.3% | not timed | not timed | 47.06 ± 11.6% | | 0.98 | 15.69 | 2.00 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 532.41 ± 11.5% | not timed | not timed | 173.95 ± 23.8% | 761.90 ± 4.6% | not timed | not timed | 554.67 ± 24.8% | | 0.96 | 3.06 | 0.70 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 68.53 ± 11.6% | not timed | not timed | 6.85 ± 1.5% | 62.24 ± 26.6% | not timed | not timed | 69.12 ± 5.3% | | 0.99 | 10.01 | 1.10 |
| unicode/compile/one-letter | 53 | 9.49 ± 21.2% | not timed | not timed | 7.30 ± 3.0% | 81.39 ± 8.7% | not timed | not timed | 9.57 ± 4.3% | | 0.99 | 1.30 | 0.12 |
| unicode/compile/fifty-letters | 1 | 1.52 ± 4.7% | not timed | not timed | 0.16 ± 3.2% | 77.11 ± 8.7% | not timed | not timed | 1.54 ± 9.1% | | 0.99 | 9.79 | 0.0197 |
| unicode/compile/fifty-letters-ascii | 1 | 277.43 ± 11.5% | not timed | not timed | 79.50 ± 3.5% | 254.49 ± 16.5% | not timed | not timed | 276.19 ± 9.1% | | 1.00 | 3.49 | 1.09 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 584.57 ± 6.6% | not timed | not timed | 57.64 ± 2.8% | 876.00 ± 25.9% | not timed | not timed | 595.36 ± 14.9% | | 0.98 | 10.14 | 0.67 |
| unicode/compile/match-every-line-ascii | 4 | 994.78 ± 22.2% | not timed | not timed | 207.68 ± 2.4% | 889.08 ± 12.0% | not timed | not timed | 989.47 ± 11.1% | | 1.01 | 4.79 | 1.12 |
| unicode/compile/negated-class-matches-codepoint | 1 | 493.87 ± 5.7% | not timed | not timed | 59.58 ± 2.4% | 1692.13 ± 10.6% | not timed | not timed | 502.41 ± 13.9% | | 0.98 | 8.29 | 0.29 |
| wild/bibleref/compile | 3 | 8.71 ± 3.7% | not timed | not timed | 3.10 ± 1.3% | 42.84 ± 40.2% | not timed | not timed | 8.56 ± 3.7% | | 1.02 | 2.81 | 0.20 |
| wild/url/compile | 1 | 0.85 ± 3.5% | not timed | not timed | 0.21 ± 2.3% | 0.53 ± 19.1% | not timed | not timed | 0.85 ± 2.6% | | 1.00 | 3.98 | 1.59 |

