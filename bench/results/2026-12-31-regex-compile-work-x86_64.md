# bench-regex

| Field | Value |
|---|---|
| Commit | 2a522e6e |
| Version | v0.14.0+41 |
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
| literal: a word | 217 | 26944.12 ± 0.7% | 9541.79 ± 1.6% | 29.09 ± 2.3% | 24603.71 ± 1.6% | 9322.83 ± 6.0% | 12.23 ± 0.4% | 89.93 ± 4.1% | 26967.58 ± 3.3% | 2.82 | 1.00 | 1.10 | 2.89 |
| literal: a word that is not there | 0 | 30883.23 ± 2.2% | 8606.76 ± 2.6% | 29.44 ± 1.7% | 27056.28 ± 5.8% | 30191.80 ± 2.9% | 11.89 ± 1.3% | 85.43 ± 1.5% | 30897.41 ± 2.3% | 3.59 | 1.00 | 1.14 | 1.02 |
| literal: one of four words | 661 | 10712.73 ± 2.5% | 1408.10 ± 1.7% | 16.91 ± 1.6% | 7733.06 ± 1.3% | 23.17 ± 0.7% | 3.56 ± 1.9% | 7.68 ± 1.1% | 10630.66 ± 4.6% | 7.61 | 1.01 | 1.39 | 462.35 |
| literal: a word in any case | 217 | 23609.60 ± 5.6% | 1509.51 ± 3.2% | 21.81 ± 1.5% | 7887.35 ± 1.6% | 43.63 ± 1.9% | refused | differs | 23658.70 ± 4.6% | 15.64 | 1.00 | 2.99 | 541.12 |
| literal: an href attribute | 33 | 23290.07 ± 1.9% | 516.44 ± 0.6% | 26.49 ± 1.6% | 21962.88 ± 3.8% | 2060.99 ± 2.9% | 8.72 ± 0.8% | 74.55 ± 1.4% | 23272.41 ± 3.9% | 45.10 | 1.00 | 1.06 | 11.30 |
| literal: a word, second text | 123 | 28052.89 ± 6.6% | 3775.02 ± 4.0% | 28.68 ± 2.8% | 24388.90 ± 6.5% | 6926.49 ± 4.3% | 15.94 ± 3.3% | 67.60 ± 3.3% | 27854.83 ± 7.2% | 7.43 | 1.01 | 1.15 | 4.05 |
| class: two capitalized words | 1331 | 842.09 ± 2.4% | 498.78 ± 0.4% | 26.34 ± 2.3% | 472.61 ± 1.5% | 37.72 ± 9.0% | 10.07 ± 1.1% | 61.70 ± 0.4% | 846.49 ± 3.4% | 1.69 | 0.99 | 1.78 | 22.33 |
| class: a word that ends in ing | 3399 | 481.60 ± 2.2% | 488.13 ± 1.7% | 18.21 ± 1.1% | 456.71 ± 1.8% | 27.46 ± 5.4% | 5.79 ± 1.6% | 17.22 ± 1.0% | 489.26 ± 0.3% | 0.99 | 0.98 | 1.05 | 17.54 |
| class: a word in capitals | 2332 | 1257.85 ± 0.4% | 519.22 ± 1.5% | 28.71 ± 1.1% | 481.23 ± 1.4% | 42.02 ± 12.9% | 12.44 ± 0.6% | 82.64 ± 1.0% | 1255.94 ± 3.6% | 2.42 | 1.00 | 2.61 | 29.94 |
| class: a number | 8288 | 2420.27 ± 1.7% | 705.24 ± 1.9% | 27.82 ± 1.8% | 1673.86 ± 0.8% | 43.88 ± 4.8% | 0.34 ± 1.3% | 58.93 ± 3.0% | 2445.59 ± 1.0% | 3.43 | 0.99 | 1.45 | 55.16 |
| class: two capitalized words, second text | 5359 | 426.66 ± 3.1% | 438.36 ± 1.8% | 24.58 ± 1.3% | 405.08 ± 2.3% | 33.28 ± 5.9% | 13.68 ± 0.4% | 58.13 ± 0.8% | 435.41 ± 1.4% | 0.97 | 0.98 | 1.05 | 12.82 |
| other: a word between two words | 6104 | 719.30 ± 2.3% | 492.88 ± 1.3% | 24.22 ± 1.6% | 688.57 ± 0.9% | 106.71 ± 18.6% | 7.93 ± 0.4% | 65.66 ± 1.3% | 720.03 ± 1.6% | 1.46 | 1.00 | 1.04 | 6.74 |
| other: a number before a unit, second text | 1481 | 7620.49 ± 1.9% | 962.07 ± 3.2% | 27.72 ± 1.7% | 7272.99 ± 4.2% | 39.46 ± 1.7% | 14.26 ± 1.0% | 61.97 ± 1.0% | 7583.05 ± 2.9% | 7.92 | 1.00 | 1.05 | 193.10 |
| other: a heading's start tag | 110 | 16412.16 ± 0.4% | 626.33 ± 0.2% | 28.59 ± 1.0% | 2111.02 ± 0.3% | 1533.52 ± 4.4% | 10.66 ± 5.1% | 93.76 ± 0.4% | 16342.59 ± 6.6% | 26.20 | 1.00 | 7.77 | 10.70 |
| other: a whole word | 217 | 20686.14 ± 0.8% | 509.62 ± 1.5% | 27.35 ± 2.3% | 19814.79 ± 0.4% | 45.77 ± 0.7% | 10.34 ± 2.6% | 51.54 ± 0.5% | 20671.55 ± 0.2% | 40.59 | 1.00 | 1.04 | 451.96 |
| other: a line's first word, second text | 3716 | 2103.59 ± 1.8% | 501.17 ± 1.1% | 28.10 ± 1.9% | 1946.55 ± 0.8% | 64.01 ± 5.6% | refused | refused | 2108.79 ± 1.1% | 4.20 | 1.00 | 1.08 | 32.86 |
| other: fourteen octets before an x | 87 | 25239.75 ± 1.6% | 248.31 ± 2.2% | 7.46 ± 1.5% | 3390.04 ± 2.4% | 9.15 ± 3.0% | differs | 16.81 ± 0.8% | 25303.76 ± 3.7% | 101.65 | 1.00 | 7.45 | 2757.90 |
| other: a Greek word | 21815 | 490.40 ± 1.8% | 377.27 ± 1.5% | 37.67 ± 1.2% | 247.48 ± 2.4% | 44.06 ± 11.2% | differs | refused | 490.39 ± 2.3% | 1.30 | 1.00 | 1.98 | 11.13 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 24.82 ± 2.8% | 24.75 ± 2.2% | 0.94 ± 2.5% | 16.71 ± 2.9% | 2.47 ± 2.4% | differs | 3.82 ± 1.2% | 24.99 ± 2.4% | 1.00 | 0.99 | 1.49 | 10.03 |
| a UUID | 32895 | 23.26 ± 3.1% | 23.33 ± 3.1% | 0.69 ± 3.3% | 12.64 ± 3.4% | 2.48 ± 3.3% | 0.56 ± 3.6% | 3.17 ± 3.5% | 23.24 ± 2.8% | 1.00 | 1.00 | 1.84 | 9.39 |
| an IPv4 address | 33176 | 30.59 ± 3.9% | 30.97 ± 5.3% | 2.00 ± 4.4% | 24.78 ± 1.8% | 5.99 ± 3.3% | differs | 3.75 ± 1.5% | 30.99 ± 4.9% | 0.99 | 0.99 | 1.23 | 5.10 |
| a date and time | 32954 | 32.21 ± 0.8% | 32.24 ± 2.2% | 1.43 ± 2.0% | 18.88 ± 0.4% | 7.72 ± 2.0% | 1.08 ± 2.5% | 7.37 ± 2.8% | 31.91 ± 4.5% | 1.00 | 1.01 | 1.71 | 4.17 |
| a field path | 32606 | 26.71 ± 0.3% | 26.13 ± 3.0% | 1.08 ± 1.5% | 19.43 ± 0.6% | 2.81 ± 1.1% | differs | 2.49 ± 1.4% | 26.26 ± 2.4% | 1.02 | 1.02 | 1.37 | 9.50 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 9.78 ± 1.8% | 9.82 ± 10.0% | 9.84 ± 18.9% | 11.63 ± 4.5% | 5.15 ± 6.7% | 0.86 ± 3.4% | none | 9.76 ± 3.3% | 1.00 | 1.00 | 0.84 | 1.90 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 240.97 ± 3.6% | 243.11 ± 3.4% | 285.25 ± 1.9% | 87.80 ± 2.0% | 201.47 ± 9.7% | 553.76 ± 4.0% | 3298.86 ± 1.7% | 243.64 ± 3.4% | 0.99 | 0.99 | 2.74 | 1.20 |
| a UUID | 62 | 156.15 ± 3.0% | 157.88 ± 3.4% | 171.27 ± 2.3% | 46.79 ± 2.4% | 92.13 ± 2.3% | 201.95 ± 0.9% | 4219.47 ± 4.8% | 155.23 ± 4.4% | 0.99 | 1.01 | 3.34 | 1.69 |
| an IPv4 address | 29 | 438.37 ± 1.3% | 437.10 ± 2.5% | 578.31 ± 3.4% | 75.93 ± 3.0% | 120.77 ± 13.4% | 355.35 ± 3.5% | 6892.64 ± 3.2% | 443.86 ± 2.7% | 1.00 | 0.99 | 5.77 | 3.63 |
| a date and time | 56 | 315.12 ± 3.4% | 316.08 ± 8.4% | 379.55 ± 5.1% | 73.09 ± 4.2% | 128.37 ± 3.6% | 371.07 ± 3.8% | 4332.29 ± 2.3% | 316.77 ± 2.6% | 1.00 | 0.99 | 4.31 | 2.45 |
| a field path | 39 | 254.71 ± 1.6% | 255.84 ± 1.6% | 297.98 ± 3.0% | 80.68 ± 3.7% | 189.83 ± 3.4% | 578.12 ± 1.8% | 4173.77 ± 2.4% | 255.12 ± 3.2% | 1.00 | 1.00 | 3.16 | 1.34 |
| literal: a word | 7 | 681.79 ± 3.2% | 730.91 ± 3.2% | 1207.73 ± 3.0% | 531.08 ± 1.2% | 610.16 ± 2.1% | 1208.52 ± 0.8% | 27758.48 ± 3.3% | 681.39 ± 10.1% | 0.93 | 1.00 | 1.28 | 1.12 |
| literal: a word that is not there | 8 | 654.07 ± 5.4% | 708.12 ± 1.6% | 1119.07 ± 6.1% | 493.40 ± 2.3% | 592.43 ± 3.7% | 1130.88 ± 2.9% | 26553.64 ± 2.0% | 655.01 ± 4.8% | 0.92 | 1.00 | 1.33 | 1.10 |
| literal: one of four words | 26 | 270.81 ± 0.4% | 420.70 ± 3.4% | 538.19 ± 13.2% | 39.34 ± 6.5% | 234.35 ± 17.3% | 414.54 ± 1.0% | 14562.16 ± 1.7% | 270.99 ± 2.8% | 0.64 | 1.00 | 6.88 | 1.16 |
| literal: a word in any case | 11 | 475.91 ± 2.2% | 507.83 ± 1.8% | 692.37 ± 0.8% | 13.25 ± 1.5% | 640.53 ± 3.7% | refused | 21396.34 ± 8.8% | 475.83 ± 1.8% | 0.94 | 1.00 | 35.91 | 0.74 |
| literal: an href attribute | 12 | 343.57 ± 3.1% | 359.36 ± 6.3% | 457.30 ± 3.1% | 38.02 ± 4.0% | 464.26 ± 3.8% | 923.15 ± 3.2% | 19440.11 ± 2.4% | 345.57 ± 2.8% | 0.96 | 0.99 | 9.04 | 0.74 |
| literal: a word, second text | 10 | 577.18 ± 0.9% | 633.17 ± 2.2% | 980.69 ± 1.6% | 426.67 ± 9.1% | 492.07 ± 4.6% | 934.59 ± 1.4% | 23674.58 ± 3.0% | 577.66 ± 2.5% | 0.91 | 1.00 | 1.35 | 1.17 |
| class: two capitalized words | 23 | 484.28 ± 1.9% | 514.44 ± 2.0% | 709.50 ± 1.7% | 103.44 ± 3.4% | 473.99 ± 3.8% | 892.40 ± 2.0% | 5910.36 ± 2.4% | 484.09 ± 4.4% | 0.94 | 1.00 | 4.68 | 1.02 |
| class: a word that ends in ing | 9 | 613.18 ± 9.7% | 682.50 ± 2.1% | 1083.03 ± 2.4% | 136.38 ± 3.5% | 698.88 ± 16.4% | 1395.98 ± 1.3% | 15091.74 ± 2.3% | 612.74 ± 1.7% | 0.90 | 1.00 | 4.50 | 0.88 |
| class: a word in capitals | 16 | 558.57 ± 0.7% | 595.16 ± 1.4% | 884.83 ± 1.3% | 139.30 ± 3.1% | 700.35 ± 15.5% | 1290.83 ± 8.9% | 7908.82 ± 15.2% | 560.57 ± 0.1% | 0.94 | 1.00 | 4.01 | 0.80 |
| class: a number | 6 | 705.08 ± 1.3% | 772.66 ± 0.3% | 1303.59 ± 3.4% | 34.73 ± 2.0% | 1286.22 ± 3.1% | 2492.69 ± 1.4% | 21356.80 ± 4.2% | 705.53 ± 3.0% | 0.91 | 1.00 | 20.30 | 0.55 |
| class: two capitalized words, second text | 23 | 488.18 ± 1.3% | 515.18 ± 0.4% | 712.11 ± 1.3% | 103.97 ± 4.8% | 473.68 ± 11.1% | 920.32 ± 1.5% | 5979.13 ± 1.1% | 488.72 ± 0.5% | 0.95 | 1.00 | 4.70 | 1.03 |
| other: a word between two words | 13 | 571.02 ± 2.4% | 595.82 ± 2.9% | 886.92 ± 0.5% | 141.08 ± 2.2% | 472.46 ± 13.0% | 993.54 ± 11.2% | 13575.57 ± 12.7% | 573.67 ± 2.4% | 0.96 | 1.00 | 4.05 | 1.21 |
| other: a number before a unit, second text | 15 | 445.95 ± 0.7% | 499.01 ± 3.1% | 693.60 ± 3.1% | 32.86 ± 5.9% | 586.64 ± 1.6% | 1128.73 ± 10.2% | 13572.79 ± 0.4% | 448.92 ± 2.4% | 0.89 | 0.99 | 13.57 | 0.76 |
| other: a heading's start tag | 13 | 352.62 ± 12.1% | 369.81 ± 6.9% | 475.91 ± 2.6% | 37.82 ± 5.2% | 581.34 ± 7.0% | 1049.96 ± 5.6% | 16281.20 ± 2.4% | 363.37 ± 5.4% | 0.95 | 0.97 | 9.32 | 0.61 |
| other: a whole word | 11 | 617.67 ± 1.3% | 658.55 ± 0.5% | 1021.38 ± 0.6% | 119.39 ± 1.3% | 544.46 ± 0.5% | 1011.60 ± 1.5% | 24284.50 ± 2.9% | 616.83 ± 0.6% | 0.94 | 1.00 | 5.17 | 1.13 |
| other: a line's first word, second text | 17 | 568.83 ± 2.9% | 609.80 ± 2.7% | 911.92 ± 3.1% | 135.15 ± 3.0% | 642.36 ± 15.3% | refused | refused | 574.53 ± 1.2% | 0.93 | 0.99 | 4.21 | 0.89 |
| other: fourteen octets before an x | 16 | 94.93 ± 1.7% | 132.53 ± 1.9% | 150.94 ± 2.4% | 14.65 ± 1.7% | 422.31 ± 2.7% | 485.49 ± 2.8% | 11932.78 ± 2.6% | 93.50 ± 1.9% | 0.72 | 1.02 | 6.48 | 0.22 |
| other: a Greek word | 8 | 492.57 ± 2.8% | 632.13 ± 2.3% | 1031.80 ± 3.3% | 47.97 ± 2.5% | 1270.95 ± 1.5% | 2334.02 ± 11.4% | refused | 500.04 ± 8.2% | 0.78 | 0.99 | 10.27 | 0.39 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 27990.99 ± 6.3% | not timed | not timed | 21223.43 ± 6.0% | 1869.61 ± 16.8% | not timed | not timed | 28027.39 ± 5.6% | | 1.00 | 1.32 | 14.97 |
| 01-literal/sherlock-casei-en | 522 | 22019.37 ± 2.5% | not timed | not timed | 6515.10 ± 2.9% | 29.49 ± 3.5% | not timed | not timed | 22197.28 ± 5.4% | | 0.99 | 3.38 | 746.57 |
| 01-literal/sherlock-ru | 724 | 25349.61 ± 2.1% | not timed | not timed | 20227.40 ± 3.1% | 1106.93 ± 5.5% | not timed | not timed | 25494.29 ± 1.8% | | 0.99 | 1.25 | 22.90 |
| 01-literal/sherlock-casei-ru | 746 | 8420.87 ± 5.5% | not timed | not timed | 5204.02 ± 3.0% | 32.10 ± 1.1% | not timed | not timed | 8637.65 ± 5.6% | | 0.97 | 1.62 | 262.32 |
| 01-literal/sherlock-zh | 30 | 28807.05 ± 5.9% | not timed | not timed | 25729.93 ± 3.3% | 1248.39 ± 1.6% | not timed | not timed | 29503.05 ± 7.1% | | 0.98 | 1.12 | 23.08 |
| 02-literal-alternate/sherlock-en | 714 | 9885.33 ± 2.3% | not timed | not timed | 7420.29 ± 3.1% | 17.55 ± 4.3% | not timed | not timed | 9968.47 ± 6.5% | | 0.99 | 1.33 | 563.42 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1805.27 ± 3.3% | not timed | not timed | 1910.95 ± 2.1% | 10.41 ± 0.6% | not timed | not timed | 1805.00 ± 0.7% | | 1.00 | 0.94 | 173.46 |
| 02-literal-alternate/sherlock-ru | 899 | 7712.99 ± 1.3% | not timed | not timed | 4061.79 ± 1.8% | 22.99 ± 1.0% | not timed | not timed | 7917.39 ± 1.3% | | 0.97 | 1.90 | 335.54 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 1883.34 ± 3.7% | not timed | not timed | 984.56 ± 3.1% | 8.88 ± 3.1% | not timed | not timed | 1871.58 ± 4.2% | | 1.01 | 1.91 | 212.03 |
| 02-literal-alternate/sherlock-zh | 207 | 13488.15 ± 0.7% | not timed | not timed | 8535.41 ± 1.2% | 33.07 ± 1.2% | not timed | not timed | 13482.53 ± 1.7% | | 1.00 | 1.58 | 407.84 |
| 03-date/ascii | 111817 | 117.33 ± 3.6% | not timed | not timed | 87.75 ± 2.5% | 0.19 ± 2.8% | not timed | not timed | 117.25 ± 0.7% | | 1.00 | 1.34 | 605.92 |
| 04-ruff-noqa/real | 84 | 449.84 ± 1.4% | not timed | not timed | 454.21 ± 0.6% | 19.73 ± 1.4% | not timed | not timed | 449.98 ± 2.8% | | 1.00 | 0.99 | 22.80 |
| 04-ruff-noqa/tweaked | 44 | 773.77 ± 1.2% | not timed | not timed | 444.99 ± 2.8% | 310.41 ± 2.1% | not timed | not timed | 770.99 ± 1.7% | | 1.00 | 1.74 | 2.49 |
| 05-lexer-veryl/single | 124800 | 4.02 ± 4.8% | not timed | not timed | 4.70 ± 2.0% | 0.21 ± 4.5% | not timed | not timed | 3.93 ± 6.7% | | 1.02 | 0.85 | 19.43 |
| 06-cloud-flare-redos/original | 107 | 414.41 ± 1.9% | not timed | not timed | 196.82 ± 3.0% | 24.39 ± 1.8% | not timed | not timed | 414.90 ± 0.4% | | 1.00 | 2.11 | 16.99 |
| 06-cloud-flare-redos/simplified-short | 102 | 405.24 ± 0.3% | not timed | not timed | 178.52 ± 0.5% | 25.05 ± 2.9% | not timed | not timed | 404.55 ± 0.4% | | 1.00 | 2.27 | 16.18 |
| 06-cloud-flare-redos/simplified-long | 10000 | 487.94 ± 2.4% | not timed | not timed | 212.87 ± 1.1% | 28.96 ± 1.4% | not timed | not timed | 488.67 ± 0.7% | | 1.00 | 2.29 | 16.85 |
| 07-unicode-character-data/parse-line | 558784 | 222.47 ± 3.1% | not timed | not timed | 173.88 ± 0.4% | 40.02 ± 4.1% | not timed | not timed | 221.84 ± 1.3% | | 1.00 | 1.28 | 5.56 |
| 08-words/all-english | 56691 | 107.71 ± 0.9% | not timed | not timed | 74.29 ± 2.4% | 10.96 ± 10.5% | not timed | not timed | 108.17 ± 1.0% | | 1.00 | 1.45 | 9.83 |
| 08-words/long-english | 839 | 518.55 ± 2.4% | not timed | not timed | 496.25 ± 0.6% | 28.96 ± 3.2% | not timed | not timed | 514.82 ± 1.4% | | 1.01 | 1.04 | 17.91 |
| 09-aws-keys/full | 0 | 933.21 ± 2.9% | not timed | not timed | 464.76 ± 1.0% | 60.32 ± 1.9% | not timed | not timed | 935.55 ± 2.5% | | 1.00 | 2.01 | 15.47 |
| 09-aws-keys/quick | 0 | 1007.35 ± 2.1% | not timed | not timed | 735.13 ± 1.7% | 356.01 ± 2.7% | not timed | not timed | 1010.63 ± 5.9% | | 1.00 | 1.37 | 2.83 |
| 10-bounded-repeat/letters-en | 1833 | 525.53 ± 4.9% | not timed | not timed | 453.39 ± 1.0% | 19.09 ± 2.8% | not timed | not timed | 531.67 ± 5.2% | | 0.99 | 1.16 | 27.53 |
| 10-bounded-repeat/letters-ru | 3475 | 435.89 ± 2.4% | not timed | not timed | 404.73 ± 2.4% | 20.88 ± 7.5% | not timed | not timed | 431.32 ± 2.5% | | 1.01 | 1.08 | 20.87 |
| 10-bounded-repeat/context | 53 | 89.84 ± 3.2% | not timed | not timed | 59.68 ± 1.4% | 19.08 ± 1.3% | not timed | not timed | 94.60 ± 1.6% | | 0.95 | 1.51 | 4.71 |
| 10-bounded-repeat/capitals | 11 | 533.18 ± 10.1% | not timed | not timed | 507.95 ± 1.4% | 35.03 ± 0.7% | not timed | not timed | 534.58 ± 7.8% | | 1.00 | 1.05 | 15.22 |
| 11-unstructured-to-json/extract | 600 | 66.30 ± 1.8% | not timed | not timed | 63.89 ± 2.5% | 49.33 ± 3.3% | not timed | not timed | 66.11 ± 4.0% | | 1.00 | 1.04 | 1.34 |
| 12-dictionary/single | 1 | 446.39 ± 2.7% | not timed | not timed | 425.99 ± 1.4% | 0.37 ± 4.0% | not timed | not timed | 446.63 ± 1.7% | | 1.00 | 1.05 | 1207.99 |
| 14-quadratic/1x | 100 | 23.44 ± 3.3% | not timed | not timed | 10.69 ± 2.8% | 0.96 ± 2.8% | not timed | not timed | 23.40 ± 2.1% | | 1.00 | 2.19 | 24.42 |
| 14-quadratic/2x | 200 | 21.13 ± 3.5% | not timed | not timed | 5.20 ± 1.5% | 0.53 ± 13.5% | not timed | not timed | 21.35 ± 1.3% | | 0.99 | 4.06 | 39.66 |
| 14-quadratic/10x | 1000 | 11.11 ± 2.4% | not timed | not timed | 1.01 ± 1.2% | 0.11 ± 2.3% | not timed | not timed | 11.16 ± 11.8% | | 1.00 | 11.00 | 97.29 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.06 ± 3.4% | not timed | not timed | 0.33 ± 4.6% | 0.51 ± 5.8% | not timed | not timed | 1.07 ± 1.4% | | 0.99 | 3.21 | 2.07 |
| 04-ruff-noqa/compile-real | 1 | 121.24 ± 10.0% | not timed | not timed | 11.95 ± 1.4% | 132.35 ± 13.0% | not timed | not timed | 122.09 ± 2.6% | | 0.99 | 10.15 | 0.92 |
| 05-lexer-veryl/compile-single | 1 | 14.02 ± 2.9% | not timed | not timed | 2.29 ± 3.5% | 6.06 ± 9.5% | not timed | not timed | 14.20 ± 2.7% | | 0.99 | 6.12 | 2.32 |
| 07-unicode-character-data/compile | 1 | 121.18 ± 1.1% | not timed | not timed | 24.50 ± 3.1% | 34.10 ± 5.4% | not timed | not timed | 122.14 ± 3.2% | | 0.99 | 4.95 | 3.55 |
| 09-aws-keys/compile-full | 1 | 46.89 ± 0.7% | not timed | not timed | 6.95 ± 1.8% | 22.04 ± 2.7% | not timed | not timed | 46.86 ± 0.4% | | 1.00 | 6.74 | 2.13 |
| 09-aws-keys/compile-quick | 1 | 181.33 ± 1.8% | not timed | not timed | 46.71 ± 1.3% | 126.98 ± 3.7% | not timed | not timed | 183.95 ± 0.8% | | 0.99 | 3.88 | 1.43 |
| 10-bounded-repeat/compile-context | 1 | 50.24 ± 2.4% | not timed | not timed | 10.88 ± 2.1% | 16.01 ± 4.0% | not timed | not timed | 49.97 ± 3.4% | | 1.01 | 4.62 | 3.14 |
| 10-bounded-repeat/compile-capitals | 1 | 65.22 ± 3.0% | not timed | not timed | 8.07 ± 2.0% | 22.86 ± 3.7% | not timed | not timed | 64.93 ± 2.1% | | 1.00 | 8.08 | 2.85 |
| 11-unstructured-to-json/compile | 1 | 182.22 ± 2.0% | not timed | not timed | 38.76 ± 3.0% | 63.81 ± 3.3% | not timed | not timed | 182.71 ± 1.5% | | 1.00 | 4.70 | 2.86 |
| 12-dictionary/compile-single | 1 | 0.28 ± 1.7% | not timed | not timed | 0.06 ± 15.0% | 0.10 ± 20.0% | not timed | not timed | 0.28 ± 2.8% | | 1.00 | 4.47 | 2.81 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.71 ± 2.0% | not timed | not timed | 6.18 ± 5.7% | 0.63 ± 10.3% | not timed | not timed | 5.69 ± 3.2% | | 1.00 | 0.92 | 9.07 |
| dictionary/search/english-10 | 690 | 336.21 ± 14.1% | not timed | not timed | 98.29 ± 0.6% | 0.01 ± 2.7% | not timed | not timed | 337.40 ± 13.1% | | 1.00 | 3.42 | 55369.38 |
| dictionary/search/english-15 | 15 | 454.06 ± 1.6% | not timed | not timed | 435.79 ± 0.5% | 0.36 ± 2.5% | not timed | not timed | 455.29 ± 1.3% | | 1.00 | 1.04 | 1273.89 |
| folly/awyer-inn-busted | 1 | 18200.74 ± 3.2% | not timed | not timed | 107.26 ± 1.1% | 42.16 ± 2.4% | not timed | not timed | 17956.23 ± 2.5% | | 1.01 | 169.68 | 431.73 |
| folly/literal-never-match-rare | 0 | 24865.82 ± 3.7% | not timed | not timed | 22663.83 ± 2.1% | 28751.56 ± 0.4% | not timed | not timed | 24849.35 ± 2.5% | | 1.00 | 1.10 | 0.86 |
| folly/literal-never-match-frequent | 0 | 15972.17 ± 1.2% | not timed | not timed | 22779.90 ± 2.4% | 2081.78 ± 1.6% | not timed | not timed | 15980.09 ± 1.6% | | 1.00 | 0.70 | 7.67 |
| folly/literal-never-match-tricksy | 1 | 17572.01 ± 6.8% | not timed | not timed | 4215.11 ± 10.1% | 1296.06 ± 0.6% | not timed | not timed | 17618.64 ± 6.4% | | 1.00 | 4.17 | 13.56 |
| grep/every-line | 239963 | 1178.01 ± 1.3% | not timed | not timed | 749.23 ± 3.0% | 312.91 ± 29.7% | not timed | not timed | 1180.82 ± 1.0% | | 1.00 | 1.57 | 3.76 |
| grep/long-words-ascii | 5073 | 498.08 ± 0.4% | not timed | not timed | 413.96 ± 0.8% | 41.21 ± 6.6% | not timed | not timed | 498.50 ± 0.9% | | 1.00 | 1.20 | 12.09 |
| imported/leipzig/twain | 811 | 23584.92 ± 3.1% | not timed | not timed | 22196.56 ± 2.9% | 9371.84 ± 19.9% | not timed | not timed | 23812.55 ± 1.9% | | 0.99 | 1.06 | 2.52 |
| imported/leipzig/twain-insensitive | 965 | 11022.14 ± 4.0% | not timed | not timed | 8949.53 ± 1.4% | 39.37 ± 1.0% | not timed | not timed | 11029.94 ± 4.0% | | 1.00 | 1.23 | 279.97 |
| imported/leipzig/shing | 1540 | 16689.38 ± 2.6% | not timed | not timed | 13948.73 ± 1.3% | 32.18 ± 0.2% | not timed | not timed | 16770.90 ± 4.6% | | 1.00 | 1.20 | 518.58 |
| imported/leipzig/huck-saw | 262 | 15044.25 ± 14.6% | not timed | not timed | 13793.96 ± 0.7% | 33.20 ± 1.3% | not timed | not timed | 15142.04 ± 4.3% | | 0.99 | 1.09 | 453.14 |
| imported/leipzig/word-ending-nn | 262 | 509.47 ± 2.1% | not timed | not timed | 508.13 ± 1.2% | 22.72 ± 0.7% | not timed | not timed | 509.28 ± 3.4% | | 1.00 | 1.00 | 22.42 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 8103.17 ± 2.8% | not timed | not timed | 3524.01 ± 1.3% | 9.77 ± 1.1% | not timed | not timed | 8159.94 ± 5.1% | | 0.99 | 2.30 | 829.50 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 13124.23 ± 5.4% | not timed | not timed | 12686.83 ± 1.3% | 18.01 ± 1.9% | not timed | not timed | 13519.17 ± 3.5% | | 0.97 | 1.03 | 728.81 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4503.57 ± 2.0% | not timed | not timed | 773.09 ± 3.3% | 10.15 ± 1.1% | not timed | not timed | 4525.67 ± 5.0% | | 1.00 | 5.83 | 443.57 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 11902.55 ± 4.5% | not timed | not timed | 505.07 ± 2.8% | 11.22 ± 2.8% | not timed | not timed | 11842.72 ± 10.2% | | 1.01 | 23.57 | 1060.73 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 11376.61 ± 4.6% | not timed | not timed | 507.04 ± 1.3% | 9.39 ± 1.6% | not timed | not timed | 11568.86 ± 7.3% | | 0.98 | 22.44 | 1211.89 |
| imported/leipzig/tom-river | 2 | 9322.92 ± 3.3% | not timed | not timed | 10229.70 ± 1.9% | 32.36 ± 1.1% | not timed | not timed | 9486.49 ± 6.5% | | 0.98 | 0.91 | 288.12 |
| imported/leipzig/ing | 78424 | 497.10 ± 1.1% | not timed | not timed | 471.58 ± 2.2% | 26.21 ± 4.9% | not timed | not timed | 497.96 ± 2.2% | | 1.00 | 1.05 | 18.97 |
| imported/leipzig/ing-whitespace | 55248 | 1553.61 ± 4.6% | not timed | not timed | 1786.37 ± 3.5% | 18.97 ± 5.9% | not timed | not timed | 1555.98 ± 2.2% | | 1.00 | 0.87 | 81.88 |
| imported/leipzig/awyer-inn | 209 | 7341.40 ± 2.0% | not timed | not timed | 9106.58 ± 1.6% | 21.56 ± 3.6% | not timed | not timed | 7359.98 ± 3.2% | | 1.00 | 0.81 | 340.50 |
| imported/leipzig/quotes-bounded | 8886 | 2005.80 ± 4.8% | not timed | not timed | 2744.77 ± 1.0% | 35.37 ± 1.1% | not timed | not timed | 1993.51 ± 2.9% | | 1.01 | 0.73 | 56.70 |
| imported/leipzig/non-ascii-alternate | 2 | 18430.77 ± 3.5% | not timed | not timed | 14190.21 ± 0.7% | 47.70 ± 1.8% | not timed | not timed | 18780.78 ± 3.6% | | 0.98 | 1.30 | 386.37 |
| imported/leipzig/math-symbols | 69 | 1536.70 ± 3.4% | not timed | not timed | 506.88 ± 2.4% | 34.27 ± 4.0% | not timed | not timed | 1551.87 ± 3.4% | | 0.99 | 3.03 | 44.84 |
| imported/leipzig/bounded-strings-ending-z | 0 | 505.60 ± 1.2% | not timed | not timed | 507.95 ± 4.4% | 23.69 ± 0.4% | not timed | not timed | 510.64 ± 0.9% | | 0.99 | 1.00 | 21.34 |
| imported/lh3lh3-reb/uri | 17549 | 840.74 ± 2.8% | not timed | not timed | 850.27 ± 1.2% | 25.20 ± 3.7% | not timed | not timed | 845.33 ± 0.9% | | 0.99 | 0.99 | 33.36 |
| imported/lh3lh3-reb/email | 15057 | 1268.82 ± 0.3% | not timed | not timed | 850.57 ± 0.6% | 28.78 ± 3.1% | not timed | not timed | 1259.26 ± 2.0% | | 1.01 | 1.49 | 44.09 |
| imported/lh3lh3-reb/date | 668 | 987.39 ± 0.6% | not timed | not timed | 766.88 ± 1.3% | 44.20 ± 4.3% | not timed | not timed | 989.61 ± 1.7% | | 1.00 | 1.29 | 22.34 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.84 ± 3.2% | not timed | not timed | 378.33 ± 2.6% | 14.30 ± 1.6% | not timed | not timed | 661.11 ± 3.7% | | 1.00 | 1.75 | 46.21 |
| imported/mariomka/email | 92 | 20188.18 ± 1.5% | not timed | not timed | 24566.75 ± 3.3% | 30.58 ± 1.5% | not timed | not timed | 20167.36 ± 2.3% | | 1.00 | 0.82 | 660.09 |
| imported/mariomka/uri | 5301 | 5144.39 ± 4.1% | not timed | not timed | 5884.78 ± 1.5% | 31.08 ± 0.9% | not timed | not timed | 5113.74 ± 3.4% | | 1.01 | 0.87 | 165.50 |
| imported/mariomka/ip | 5 | 1939.11 ± 3.3% | not timed | not timed | 1943.84 ± 2.7% | 20.78 ± 2.8% | not timed | not timed | 1946.52 ± 5.4% | | 1.00 | 1.00 | 93.33 |
| imported/rsc/no-exponential | 0 | 747.47 ± 2.3% | not timed | not timed | 517.86 ± 0.6% | 23.06 ± 0.3% | not timed | not timed | 756.91 ± 2.1% | | 0.99 | 1.44 | 32.41 |
| imported/rsc/literal | 1 | 1896.37 ± 13.7% | not timed | not timed | 2185.29 ± 3.2% | 213.07 ± 17.1% | not timed | not timed | 2099.23 ± 16.1% | | 0.90 | 0.87 | 8.90 |
| imported/rsc/not-literal | 2 | 922.32 ± 1.9% | not timed | not timed | 1066.97 ± 2.7% | 45.65 ± 3.4% | not timed | not timed | 914.18 ± 9.8% | | 1.01 | 0.86 | 20.20 |
| imported/rsc/match-class | 1 | 1707.66 ± 2.1% | not timed | not timed | 2213.60 ± 0.9% | 52.61 ± 0.8% | not timed | not timed | 1701.92 ± 2.0% | | 1.00 | 0.77 | 32.46 |
| imported/rsc/match-class-in-range | 1 | 1688.57 ± 6.9% | not timed | not timed | 3480.84 ± 1.3% | 56.72 ± 15.3% | not timed | not timed | 1700.69 ± 3.5% | | 0.99 | 0.49 | 29.77 |
| imported/rsc/match-class-unicode | 1 | 503.09 ± 2.7% | not timed | not timed | 467.37 ± 1.6% | 62.79 ± 6.0% | not timed | not timed | 510.62 ± 3.6% | | 0.99 | 1.08 | 8.01 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1180.16 ± 3.6% | not timed | not timed | 1051.89 ± 4.2% | 283.98 ± 4.0% | not timed | not timed | 1192.39 ± 4.3% | | 0.99 | 1.12 | 4.16 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17817.69 ± 2.0% | not timed | not timed | 16117.04 ± 3.7% | 4249.55 ± 3.0% | not timed | not timed | 17878.71 ± 2.0% | | 1.00 | 1.11 | 4.19 |
| imported/rsc/anchored-literal-short-match | 4 | 595.24 ± 3.8% | not timed | not timed | 787.21 ± 2.4% | 83.75 ± 10.5% | not timed | not timed | 597.47 ± 5.3% | | 1.00 | 0.76 | 7.11 |
| imported/rsc/anchored-literal-long-match | 4 | 8772.04 ± 5.0% | not timed | not timed | 11838.94 ± 0.6% | 1263.22 ± 10.4% | not timed | not timed | 8829.78 ± 4.0% | | 0.99 | 0.74 | 6.94 |
| imported/rsc/one-pass-short | 17 | 548.73 ± 3.1% | not timed | not timed | 371.88 ± 12.8% | 30.63 ± 15.1% | not timed | not timed | 541.00 ± 4.1% | | 1.01 | 1.48 | 17.91 |
| imported/rsc/one-pass-short-not | 17 | 353.32 ± 3.1% | not timed | not timed | 358.31 ± 2.1% | 28.19 ± 13.6% | not timed | not timed | 353.87 ± 20.7% | | 1.00 | 0.99 | 12.53 |
| imported/rsc/one-pass-long-prefix | 26 | 532.38 ± 5.4% | not timed | not timed | 431.94 ± 5.5% | 100.92 ± 17.8% | not timed | not timed | 531.74 ± 2.7% | | 1.00 | 1.23 | 5.28 |
| imported/rsc/one-pass-long-prefix-not | 26 | 531.83 ± 3.1% | not timed | not timed | 429.04 ± 2.0% | 75.21 ± 9.7% | not timed | not timed | 533.47 ± 2.1% | | 1.00 | 1.24 | 7.07 |
| imported/rsc/long-needle1 | 31 | 30687.29 ± 1.6% | not timed | not timed | 27438.87 ± 3.0% | 3.92 ± 1.2% | not timed | not timed | 30799.22 ± 4.4% | | 1.00 | 1.12 | 7831.00 |
| imported/rsc/long-needle2 | 31 | 30558.81 ± 2.2% | not timed | not timed | 172.27 ± 1.9% | 3.91 ± 10.7% | not timed | not timed | 30548.31 ± 10.8% | | 1.00 | 177.39 | 7811.69 |
| imported/rsc/easy0-32 | 26 | 1681.31 ± 9.6% | not timed | not timed | 1930.19 ± 11.1% | 150.50 ± 22.9% | not timed | not timed | 1700.13 ± 5.1% | | 0.99 | 0.87 | 11.17 |
| imported/rsc/easy0-1k | 26 | 18448.35 ± 3.5% | not timed | not timed | 18190.49 ± 0.2% | 2572.48 ± 19.2% | not timed | not timed | 18461.69 ± 0.9% | | 1.00 | 1.01 | 7.17 |
| imported/rsc/easy0-32k | 26 | 38856.37 ± 2.0% | not timed | not timed | 31538.15 ± 0.5% | 20433.11 ± 6.4% | not timed | not timed | 38925.87 ± 1.2% | | 1.00 | 1.23 | 1.90 |
| imported/rsc/easy0-1mb | 26 | 35404.75 ± 1.1% | not timed | not timed | 27018.26 ± 0.8% | 41310.16 ± 1.1% | not timed | not timed | 35107.54 ± 2.4% | | 1.01 | 1.31 | 0.86 |
| imported/rsc/easy1-32 | 19 | 1041.45 ± 7.7% | not timed | not timed | 1061.23 ± 0.8% | 127.83 ± 19.6% | not timed | not timed | 1049.93 ± 0.8% | | 0.99 | 0.98 | 8.15 |
| imported/rsc/easy1-1k | 19 | 21390.29 ± 3.6% | not timed | not timed | 21780.22 ± 1.9% | 2577.48 ± 24.4% | not timed | not timed | 21482.75 ± 1.9% | | 1.00 | 0.98 | 8.30 |
| imported/rsc/easy1-32k | 19 | 674630.36 ± 14.7% | not timed | not timed | 680135.05 ± 1.9% | 22358.43 ± 40.4% | not timed | not timed | 672933.81 ± 5.2% | | 1.00 | 0.99 | 30.17 |
| imported/rsc/easy1-1mb | 19 | 21505848.01 ± 1.0% | not timed | not timed | 21820450.68 ± 3.3% | 43779.88 ± 1.0% | not timed | not timed | 21610127.02 ± 0.4% | | 1.00 | 0.99 | 491.23 |
| imported/rsc/medium-32 | 27 | 935.96 ± 8.0% | not timed | not timed | 989.33 ± 8.1% | 66.04 ± 15.0% | not timed | not timed | 932.33 ± 5.8% | | 1.00 | 0.95 | 14.17 |
| imported/rsc/medium-1k | 27 | 17240.94 ± 3.7% | not timed | not timed | 17699.66 ± 2.0% | 71.28 ± 3.9% | not timed | not timed | 17308.13 ± 3.3% | | 1.00 | 0.97 | 241.87 |
| imported/rsc/medium-32k | 27 | 539106.04 ± 1.4% | not timed | not timed | 545885.14 ± 3.8% | 51.00 ± 2.6% | not timed | not timed | 533186.53 ± 3.8% | | 1.01 | 0.99 | 10571.21 |
| imported/rsc/medium-1mb | 27 | 17118558.69 ± 3.5% | not timed | not timed | 17551673.78 ± 1.8% | 52.52 ± 2.5% | not timed | not timed | 16876262.44 ± 3.1% | | 1.01 | 0.98 | 325955.17 |
| imported/rsc/hard-32 | 58 | 457.45 ± 2.9% | not timed | not timed | 389.99 ± 3.5% | 48.82 ± 7.4% | not timed | not timed | 460.60 ± 3.4% | | 0.99 | 1.17 | 9.37 |
| imported/rsc/hard-1k | 27 | 16683.28 ± 13.3% | not timed | not timed | 15391.93 ± 11.6% | 41.08 ± 1.7% | not timed | not timed | 16750.77 ± 1.2% | | 1.00 | 1.08 | 406.12 |
| imported/rsc/hard-32k | 27 | 517727.69 ± 3.1% | not timed | not timed | 482497.75 ± 3.5% | 29.05 ± 6.5% | not timed | not timed | 512716.09 ± 3.5% | | 1.01 | 1.07 | 17824.15 |
| imported/rsc/hard-1mb | 51 | 9008521.42 ± 3.9% | not timed | not timed | 7855535.08 ± 3.4% | 28.87 ± 2.7% | not timed | not timed | 9010737.35 ± 3.1% | | 1.00 | 1.15 | 312008.69 |
| imported/rsc/reallyhard0-32 | 58 | 279.69 ± 5.6% | not timed | not timed | 238.51 ± 3.0% | 49.83 ± 11.6% | not timed | not timed | 278.54 ± 2.8% | | 1.00 | 1.17 | 5.61 |
| imported/rsc/reallyhard0-1k | 27 | 502.58 ± 3.4% | not timed | not timed | 498.79 ± 0.7% | 40.92 ± 2.7% | not timed | not timed | 502.20 ± 2.4% | | 1.00 | 1.01 | 12.28 |
| imported/rsc/reallyhard0-32k | 27 | 509.02 ± 2.1% | not timed | not timed | 510.69 ± 0.3% | 29.92 ± 1.7% | not timed | not timed | 510.55 ± 2.7% | | 1.00 | 1.00 | 17.01 |
| imported/rsc/reallyhard0-1mb | 51 | 508.86 ± 2.6% | not timed | not timed | 508.18 ± 0.8% | 29.66 ± 4.3% | not timed | not timed | 507.19 ± 2.8% | | 1.00 | 1.00 | 17.16 |
| imported/rsc/reallyreallyhard0-32 | 47 | 309.20 ± 3.9% | not timed | not timed | 212.18 ± 1.9% | 59.09 ± 15.0% | not timed | not timed | 307.40 ± 1.5% | | 1.01 | 1.46 | 5.23 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7256.63 ± 3.1% | not timed | not timed | 8305.15 ± 2.5% | 32.40 ± 9.9% | not timed | not timed | 7261.07 ± 1.6% | | 1.00 | 0.87 | 223.95 |
| imported/rsc/reallyreallyhard0-32k | 16 | 35344.18 ± 2.5% | not timed | not timed | 29250.68 ± 2.1% | 24.22 ± 1.2% | not timed | not timed | 35211.14 ± 9.4% | | 1.00 | 1.21 | 1459.36 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 30591.15 ± 1.4% | not timed | not timed | 26819.01 ± 3.0% | 24.26 ± 1.8% | not timed | not timed | 30612.19 ± 5.8% | | 1.00 | 1.14 | 1260.73 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 296.04 ± 3.4% | not timed | not timed | 218.24 ± 2.7% | 58.91 ± 11.8% | not timed | not timed | 299.30 ± 2.0% | | 0.99 | 1.36 | 5.03 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5810.79 ± 2.3% | not timed | not timed | 7944.18 ± 1.1% | 32.19 ± 2.0% | not timed | not timed | 5772.03 ± 2.4% | | 1.01 | 0.73 | 180.53 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 33744.12 ± 5.6% | not timed | not timed | 29384.61 ± 4.1% | 24.26 ± 11.3% | not timed | not timed | 33872.87 ± 7.9% | | 1.00 | 1.15 | 1391.04 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 30057.95 ± 6.9% | not timed | not timed | 26911.38 ± 7.3% | 24.39 ± 3.4% | not timed | not timed | 30681.98 ± 7.3% | | 0.98 | 1.12 | 1232.61 |
| imported/sherlock/name-sherlock | 776 | 27039.63 ± 2.8% | not timed | not timed | 24782.01 ± 4.5% | 9745.62 ± 18.6% | not timed | not timed | 26719.11 ± 22.8% | | 1.01 | 1.09 | 2.77 |
| imported/sherlock/name-holmes | 2766 | 18472.43 ± 5.6% | not timed | not timed | 19812.56 ± 10.6% | 3215.57 ± 32.3% | not timed | not timed | 18831.03 ± 7.3% | | 0.98 | 0.93 | 5.74 |
| imported/sherlock/name-sherlock-holmes | 1365 | 27150.37 ± 2.0% | not timed | not timed | 24014.35 ± 5.7% | 8027.25 ± 35.9% | not timed | not timed | 27193.28 ± 2.3% | | 1.00 | 1.13 | 3.38 |
| imported/sherlock/name-sherlock-casei | 816 | 24263.76 ± 6.6% | not timed | not timed | 8155.14 ± 1.8% | 29.56 ± 1.9% | not timed | not timed | 24077.16 ± 6.9% | | 1.01 | 2.98 | 820.93 |
| imported/sherlock/name-holmes-casei | 2802 | 15253.01 ± 4.6% | not timed | not timed | 5649.16 ± 1.1% | 40.65 ± 1.2% | not timed | not timed | 15336.58 ± 3.1% | | 0.99 | 2.70 | 375.23 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 21239.72 ± 7.2% | not timed | not timed | 7836.18 ± 2.7% | 29.18 ± 4.1% | not timed | not timed | 20429.80 ± 6.9% | | 1.04 | 2.71 | 727.92 |
| imported/sherlock/name-whitespace | 1461 | 19028.06 ± 1.6% | not timed | not timed | 19696.16 ± 1.5% | 7435.09 ± 48.5% | not timed | not timed | 19014.32 ± 8.9% | | 1.00 | 0.97 | 2.56 |
| imported/sherlock/name-alt1 | 1142 | 17487.07 ± 1.6% | not timed | not timed | 27757.18 ± 3.5% | 3907.59 ± 26.7% | not timed | not timed | 17608.15 ± 8.0% | | 0.99 | 0.63 | 4.48 |
| imported/sherlock/name-alt2 | 3542 | 11629.35 ± 1.7% | not timed | not timed | 7062.71 ± 2.3% | 32.45 ± 2.0% | not timed | not timed | 11544.10 ± 2.8% | | 1.01 | 1.65 | 358.39 |
| imported/sherlock/name-alt3 | 4507 | 8514.43 ± 3.6% | not timed | not timed | 6429.57 ± 2.1% | 10.13 ± 2.0% | not timed | not timed | 8501.46 ± 2.7% | | 1.00 | 1.32 | 840.55 |
| imported/sherlock/name-alt3-casei | 4593 | 1387.40 ± 3.4% | not timed | not timed | 1125.00 ± 3.4% | 6.12 ± 2.4% | not timed | not timed | 1402.82 ± 3.0% | | 0.99 | 1.23 | 226.68 |
| imported/sherlock/name-alt4 | 3686 | 7988.40 ± 1.0% | not timed | not timed | 6682.98 ± 2.9% | 32.39 ± 1.5% | not timed | not timed | 7979.89 ± 3.0% | | 1.00 | 1.20 | 246.60 |
| imported/sherlock/name-alt4-casei | 4254 | 3231.01 ± 4.3% | not timed | not timed | 3400.38 ± 1.8% | 17.83 ± 2.4% | not timed | not timed | 3248.69 ± 19.1% | | 0.99 | 0.95 | 181.23 |
| imported/sherlock/name-alt5 | 4028 | 10241.69 ± 3.0% | not timed | not timed | 6825.99 ± 2.6% | 22.58 ± 3.7% | not timed | not timed | 10236.84 ± 14.3% | | 1.00 | 1.50 | 453.49 |
| imported/sherlock/name-alt5-casei | 4104 | 4923.35 ± 10.5% | not timed | not timed | 2364.79 ± 10.6% | 12.82 ± 4.8% | not timed | not timed | 4914.26 ± 13.1% | | 1.00 | 2.08 | 383.93 |
| imported/sherlock/no-match-uncommon | 0 | 30932.51 ± 0.8% | not timed | not timed | 26070.86 ± 8.2% | 38870.13 ± 18.1% | not timed | not timed | 30455.84 ± 4.3% | | 1.02 | 1.19 | 0.80 |
| imported/sherlock/no-match-common | 0 | 30509.58 ± 1.0% | not timed | not timed | 25675.46 ± 12.1% | 1609.53 ± 0.8% | not timed | not timed | 30535.70 ± 14.5% | | 1.00 | 1.19 | 18.96 |
| imported/sherlock/no-match-really-common | 0 | 26577.05 ± 1.1% | not timed | not timed | 25968.83 ± 8.7% | 1600.95 ± 2.4% | not timed | not timed | 26607.21 ± 4.0% | | 1.00 | 1.02 | 16.60 |
| imported/sherlock/the-lower | 21654 | 2224.33 ± 3.1% | not timed | not timed | 1938.41 ± 5.1% | 229.46 ± 20.1% | not timed | not timed | 2224.51 ± 3.2% | | 1.00 | 1.15 | 9.69 |
| imported/sherlock/the-upper | 2223 | 14928.51 ± 4.6% | not timed | not timed | 16542.13 ± 3.8% | 2487.50 ± 13.5% | not timed | not timed | 15140.20 ± 4.9% | | 0.99 | 0.90 | 6.00 |
| imported/sherlock/the-casei | 23961 | 2051.84 ± 4.5% | not timed | not timed | 1153.70 ± 2.6% | 35.35 ± 13.2% | not timed | not timed | 2055.52 ± 2.7% | | 1.00 | 1.78 | 58.04 |
| imported/sherlock/everything-greedy | 581881 | 260.15 ± 2.4% | not timed | not timed | 149.24 ± 2.4% | 25.32 ± 25.4% | not timed | not timed | 261.74 ± 2.5% | | 0.99 | 1.74 | 10.28 |
| imported/sherlock/everything-greedy-nl | 594933 | 426.01 ± 1.3% | not timed | not timed | 192.05 ± 11.4% | 27.17 ± 6.2% | not timed | not timed | 428.61 ± 11.1% | | 0.99 | 2.22 | 15.68 |
| imported/sherlock/letters | 447175 | 59.39 ± 8.8% | not timed | not timed | 33.78 ± 0.6% | 4.61 ± 17.8% | not timed | not timed | 59.31 ± 1.7% | | 1.00 | 1.76 | 12.88 |
| imported/sherlock/letters-upper | 14180 | 380.76 ± 4.5% | not timed | not timed | 322.21 ± 3.7% | 25.94 ± 22.6% | not timed | not timed | 384.28 ± 1.5% | | 0.99 | 1.18 | 14.68 |
| imported/sherlock/letters-lower | 432995 | 60.12 ± 0.8% | not timed | not timed | 34.60 ± 1.9% | 5.18 ± 30.9% | not timed | not timed | 60.08 ± 3.0% | | 1.00 | 1.74 | 11.61 |
| imported/sherlock/words | 447639 | 105.87 ± 1.6% | not timed | not timed | 74.84 ± 1.0% | 12.40 ± 25.1% | not timed | not timed | 106.73 ± 2.6% | | 0.99 | 1.41 | 8.54 |
| imported/sherlock/before-holmes | 4073 | 9943.89 ± 2.9% | not timed | not timed | 11851.08 ± 3.3% | 22.42 ± 3.0% | not timed | not timed | 9975.08 ± 2.5% | | 1.00 | 0.84 | 443.58 |
| imported/sherlock/before-after-holmes | 2593 | 10223.65 ± 2.2% | not timed | not timed | 12299.14 ± 5.4% | 22.33 ± 6.9% | not timed | not timed | 10086.60 ± 4.5% | | 1.01 | 0.83 | 457.89 |
| imported/sherlock/holmes-cochar-watson | 150 | 7636.90 ± 3.9% | not timed | not timed | 5697.69 ± 3.2% | 32.75 ± 3.4% | not timed | not timed | 7734.42 ± 3.5% | | 0.99 | 1.34 | 233.16 |
| imported/sherlock/holmes-coword-watson | 14309 | 1050.86 ± 1.8% | not timed | not timed | 1039.79 ± 2.3% | 6.63 ± 2.7% | not timed | not timed | 1047.18 ± 1.6% | | 1.00 | 1.01 | 158.55 |
| imported/sherlock/quotes | 14437 | 1265.02 ± 1.8% | not timed | not timed | 1627.99 ± 5.4% | 32.55 ± 1.4% | not timed | not timed | 1257.61 ± 4.3% | | 1.01 | 0.78 | 38.86 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 22222.27 ± 0.9% | not timed | not timed | 21319.76 ± 3.1% | 38.22 ± 2.0% | not timed | not timed | 22230.90 ± 0.3% | | 1.00 | 1.04 | 581.43 |
| imported/sherlock/word-ending-n | 35297 | 390.04 ± 3.5% | not timed | not timed | 345.82 ± 1.7% | 21.38 ± 2.4% | not timed | not timed | 389.71 ± 2.8% | | 1.00 | 1.13 | 18.25 |
| imported/sherlock/repeated-class-negation | 2130 | 11791.62 ± 5.0% | not timed | not timed | 14670.19 ± 6.5% | 9.88 ± 0.6% | not timed | not timed | 11965.55 ± 2.1% | | 0.99 | 0.80 | 1193.44 |
| imported/sherlock/ing-suffix | 20547 | 471.62 ± 1.8% | not timed | not timed | 434.59 ± 1.9% | 26.63 ± 26.5% | not timed | not timed | 476.79 ± 3.3% | | 0.99 | 1.09 | 17.71 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1392.46 ± 2.1% | not timed | not timed | 2156.56 ± 5.5% | 19.39 ± 0.5% | not timed | not timed | 1377.18 ± 2.5% | | 1.01 | 0.65 | 71.83 |
| opt/accelerate/whole-line | 239963 | 439.48 ± 1.1% | not timed | not timed | 351.34 ± 0.4% | 88.46 ± 20.1% | not timed | not timed | 438.37 ± 3.9% | | 1.00 | 1.25 | 4.97 |
| opt/accelerate/non-dna | 16745 | 426.00 ± 2.8% | not timed | not timed | 401.26 ± 0.8% | 29.90 ± 68.0% | not timed | not timed | 423.05 ± 2.0% | | 1.01 | 1.06 | 14.25 |
| opt/backtrack/words-english | 40536 | 116.83 ± 0.8% | not timed | not timed | 101.26 ± 1.4% | 18.08 ± 7.4% | not timed | not timed | 116.78 ± 2.3% | | 1.00 | 1.15 | 6.46 |
| opt/fixed-length/too-small-ascii | 0 | 1069.97 ± 4.8% | not timed | not timed | 745.59 ± 0.9% | 107.92 ± 2.0% | not timed | not timed | 1088.48 ± 0.7% | | 0.98 | 1.44 | 9.91 |
| opt/fixed-length/too-big-ascii | 0 | 9869.75 ± 4.9% | not timed | not timed | 6190.76 ± 3.5% | 132.98 ± 1.8% | not timed | not timed | 9770.54 ± 4.1% | | 1.01 | 1.59 | 74.22 |
| opt/fixed-length/go33484-1 | 0 | 1882736.30 ± 5.2% | not timed | not timed | 1197149.78 ± 2.9% | 70665.48 ± 3.0% | not timed | not timed | 1862162.92 ± 16.2% | | 1.01 | 1.57 | 26.64 |
| opt/fixed-length/go33484-2 | 0 | 1876933.36 ± 10.0% | not timed | not timed | 1193969.68 ± 2.9% | 37420.71 ± 1.2% | not timed | not timed | 1919217.75 ± 1.5% | | 0.98 | 1.57 | 50.16 |
| opt/fixed-length/go33484-3 | 0 | 190894.69 ± 4.6% | not timed | not timed | 119089.28 ± 0.9% | 878.18 ± 1.4% | not timed | not timed | 190205.25 ± 4.9% | | 1.00 | 1.60 | 217.37 |
| opt/literal-alt/one-pattern | 1 | 525.60 ± 4.5% | not timed | not timed | 518.61 ± 4.0% | 0.36 ± 0.4% | not timed | not timed | 529.02 ± 2.8% | | 0.99 | 1.01 | 1454.21 |
| opt/onepass/fn-predicate | 916 | 357.28 ± 6.7% | not timed | not timed | 353.69 ± 3.6% | 183.19 ± 37.1% | not timed | not timed | 356.30 ± 1.1% | | 1.00 | 1.01 | 1.95 |
| opt/onepass/first-three-words-english | 35128 | 145.14 ± 3.7% | not timed | not timed | 193.98 ± 0.6% | 70.05 ± 18.3% | not timed | not timed | 145.61 ± 3.5% | | 1.00 | 0.75 | 2.07 |
| opt/prefilter/literal-english | 1 | 30333.53 ± 0.4% | not timed | not timed | 27046.23 ± 1.8% | 19158.41 ± 0.9% | not timed | not timed | 30357.84 ± 0.2% | | 1.00 | 1.12 | 1.58 |
| opt/prefilter/literal-casei-english | 1 | 24099.54 ± 6.7% | not timed | not timed | 9455.52 ± 3.1% | 30.11 ± 2.8% | not timed | not timed | 24087.84 ± 1.7% | | 1.00 | 2.55 | 800.26 |
| opt/prefilter/literal-russian | 1 | 31209.66 ± 3.2% | not timed | not timed | 27177.42 ± 1.4% | 1534.75 ± 2.1% | not timed | not timed | 31348.14 ± 3.2% | | 1.00 | 1.15 | 20.34 |
| opt/prefilter/literal-casei-russian | 1 | 17861.62 ± 0.7% | not timed | not timed | 7401.81 ± 1.2% | 33.21 ± 1.9% | not timed | not timed | 17703.85 ± 2.3% | | 1.01 | 2.41 | 537.87 |
| opt/prefilter/rust-functions | 948 | 10497.49 ± 1.2% | not timed | not timed | 9052.08 ± 1.2% | 1666.63 ± 0.7% | not timed | not timed | 10518.80 ± 2.4% | | 1.00 | 1.16 | 6.30 |
| opt/reverse-anchored/word-end | 1 | 31229167.70 ± 3.9% | not timed | not timed | 30312417.22 ± 2.1% | 48.53 ± 1.5% | not timed | not timed | 31299088.33 ± 1.5% | | 1.00 | 1.03 | 643534.18 |
| opt/reverse-inner/holmes | 2593 | 10180.27 ± 1.8% | not timed | not timed | 12378.90 ± 3.2% | 22.43 ± 7.9% | not timed | not timed | 10262.44 ± 9.0% | | 0.99 | 0.82 | 453.84 |
| opt/reverse-inner/email | 47 | 29518.43 ± 2.3% | not timed | not timed | 29298.38 ± 0.6% | 30.31 ± 4.7% | not timed | not timed | 29701.23 ± 0.9% | | 0.99 | 1.01 | 974.03 |
| opt/reverse-inner/factored-prefix | 3542 | 503.19 ± 1.0% | not timed | not timed | 498.75 ± 0.9% | 11.55 ± 1.9% | not timed | not timed | 504.02 ± 1.3% | | 1.00 | 1.01 | 43.57 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17257.90 ± 10.5% | not timed | not timed | 504.54 ± 5.3% | 66.82 ± 5.4% | not timed | not timed | 17229.48 ± 0.9% | | 1.00 | 34.21 | 258.27 |
| opt/reverse-inner/no-quadratic-forward | 0 | 593.65 ± 5.7% | not timed | not timed | 235.90 ± 1.0% | 26.06 ± 0.9% | not timed | not timed | 593.06 ± 5.9% | | 1.00 | 2.52 | 22.78 |
| opt/reverse-suffix/holmes | 4073 | 9969.38 ± 4.5% | not timed | not timed | 11728.16 ± 2.6% | 22.39 ± 1.7% | not timed | not timed | 9985.26 ± 5.3% | | 1.00 | 0.85 | 445.32 |
| opt/reverse-suffix/no-quadratic | 0 | 16898.36 ± 7.7% | not timed | not timed | 509.20 ± 1.1% | 66.42 ± 2.8% | not timed | not timed | 17060.19 ± 5.9% | | 0.99 | 33.19 | 254.42 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 153.75 ± 8.9% | not timed | not timed | 164.66 ± 3.1% | 14.57 ± 18.9% | not timed | not timed | 154.02 ± 10.6% | | 1.00 | 0.93 | 10.56 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 153.83 ± 7.4% | not timed | not timed | 164.69 ± 9.2% | 13.30 ± 17.3% | not timed | not timed | 151.60 ± 7.5% | | 1.01 | 0.93 | 11.56 |
| reported/i1095-word-repetition/unicode-search | 512 | 122.56 ± 67.6% | not timed | not timed | 0.49 ± 8.2% | 104.85 ± 0.8% | not timed | not timed | 121.16 ± 63.8% | | 1.01 | 249.54 | 1.17 |
| reported/i1095-word-repetition/ascii-search | 256 | 274.99 ± 1.3% | not timed | not timed | 255.45 ± 0.7% | 94.65 ± 0.9% | not timed | not timed | 274.03 ± 0.5% | | 1.00 | 1.08 | 2.91 |
| reported/i13-subset-regex/original-ascii | 4094 | 7860.78 ± 4.3% | not timed | not timed | 3483.62 ± 3.2% | 9.74 ± 1.2% | not timed | not timed | 8014.56 ± 4.6% | | 0.98 | 2.26 | 807.11 |
| reported/i13-subset-regex/original-unicode | 4094 | 8002.33 ± 4.9% | not timed | not timed | 194.62 ± 2.3% | 9.80 ± 0.7% | not timed | not timed | 8065.37 ± 3.0% | | 0.99 | 41.12 | 816.56 |
| reported/i13-subset-regex/big-ascii | 1955 | 7561.14 ± 3.4% | not timed | not timed | 52.17 ± 4.0% | 8.41 ± 2.2% | not timed | not timed | 7558.18 ± 4.4% | | 1.00 | 144.93 | 899.43 |
| reported/i13-subset-regex/big-unicode | 1955 | 7612.08 ± 1.6% | not timed | not timed | 9.06 ± 56.2% | 8.55 ± 1.7% | not timed | not timed | 7636.68 ± 1.8% | | 1.00 | 839.97 | 890.10 |
| reported/i13-subset-regex/huge-ascii | 55 | 7131.85 ± 11.8% | not timed | not timed | 8.84 ± 0.3% | 8.07 ± 0.8% | not timed | not timed | 7164.36 ± 3.9% | | 1.00 | 806.97 | 883.41 |
| reported/i13-subset-regex/huge-unicode | 55 | 7137.00 ± 1.3% | not timed | not timed | 8.71 ± 2.0% | 8.07 ± 0.9% | not timed | not timed | 7111.51 ± 3.5% | | 1.00 | 819.35 | 884.04 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.69 ± 0.4% | not timed | not timed | 8.20 ± 1.0% | 8.12 ± 1.3% | not timed | not timed | 5.97 ± 1.3% | | 0.95 | 0.69 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.81 ± 0.6% | not timed | not timed | 8.85 ± 2.6% | 8.10 ± 0.5% | not timed | not timed | 5.94 ± 1.1% | | 0.98 | 0.66 | 0.72 |
| reported/i787-keywords/ascii | 5674 | 458.32 ± 1.7% | not timed | not timed | 116.06 ± 1.0% | 6.11 ± 0.6% | not timed | not timed | 461.78 ± 1.7% | | 0.99 | 3.95 | 74.96 |
| reported/i787-keywords/opt-ascii | 5674 | 459.92 ± 2.4% | not timed | not timed | 240.21 ± 1.8% | 8.67 ± 5.7% | not timed | not timed | 460.45 ± 3.1% | | 1.00 | 1.91 | 53.06 |
| slow/quadratic-regex-1x | 100 | 7.20 ± 2.3% | not timed | not timed | 5.48 ± 0.9% | 0.05 ± 9.0% | not timed | not timed | 7.24 ± 0.5% | | 0.99 | 1.31 | 142.92 |
| slow/quadratic-regex-2x | 199 | 3.18 ± 1.0% | not timed | not timed | 2.68 ± 3.2% | 0.01 ± 1.2% | not timed | not timed | 3.15 ± 3.3% | | 1.01 | 1.19 | 250.05 |
| slow/quadratic-haystack-1x | 100 | 23.63 ± 1.9% | not timed | not timed | 10.82 ± 5.8% | 1.00 ± 18.6% | not timed | not timed | 23.88 ± 1.0% | | 0.99 | 2.18 | 23.58 |
| slow/quadratic-haystack-2x | 200 | 21.76 ± 1.9% | not timed | not timed | 5.32 ± 1.2% | 0.56 ± 15.6% | not timed | not timed | 21.71 ± 1.2% | | 1.00 | 4.09 | 38.74 |
| unicode/codepoints/any-one | 1112064 | 296.06 ± 7.0% | not timed | not timed | 245.08 ± 1.3% | 16.65 ± 24.0% | not timed | not timed | 295.09 ± 1.3% | | 1.00 | 1.21 | 17.79 |
| unicode/codepoints/any-all | 4382592 | 232.58 ± 1.1% | not timed | not timed | 232.47 ± 0.6% | 100.50 ± 2.2% | not timed | not timed | 232.97 ± 0.9% | | 1.00 | 1.00 | 2.31 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.68 ± 2.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 511.39 ± 1.0% | not timed | not timed | 511.49 ± 1.7% | 139.22 ± 0.8% | not timed | not timed | 510.53 ± 0.3% | | 1.00 | 1.00 | 3.67 |
| unicode/overlapping-words/ascii | 6156 | 35.49 ± 4.1% | not timed | not timed | 40.44 ± 3.5% | 4.02 ± 5.8% | not timed | not timed | 35.39 ± 3.5% | | 1.00 | 0.88 | 8.83 |
| unicode/overlapping-words/english | 6156 | 16.61 ± 4.1% | not timed | not timed | 2.93 ± 2.8% | 2.24 ± 3.6% | not timed | not timed | 16.27 ± 4.0% | | 1.02 | 5.68 | 7.41 |
| unicode/overlapping-words/russian | 5710 | 7.00 ± 14.2% | not timed | not timed | 2.85 ± 1.5% | 5.90 ± 14.1% | not timed | not timed | 4.77 ± 1.0% | | 1.47 | 2.45 | 1.19 |
| unicode/word/boundary-any-english | 450561 | 109.08 ± 6.9% | not timed | not timed | 74.54 ± 0.9% | 10.27 ± 19.7% | not timed | not timed | 108.70 ± 5.8% | | 1.00 | 1.46 | 10.62 |
| unicode/word/boundary-long-english | 3466 | 514.52 ± 0.8% | not timed | not timed | 504.26 ± 0.2% | 29.42 ± 0.3% | not timed | not timed | 514.09 ± 0.9% | | 1.00 | 1.02 | 17.49 |
| unicode/word/around-holmes-english | 27 | 29127.15 ± 1.0% | not timed | not timed | 26970.95 ± 2.2% | 19.81 ± 2.9% | not timed | not timed | 29200.21 ± 1.1% | | 1.00 | 1.08 | 1470.61 |
| wild/bibleref/long | 874 | 479.76 ± 1.5% | not timed | not timed | 487.86 ± 0.8% | 7.46 ± 0.8% | not timed | not timed | 481.56 ± 0.4% | | 1.00 | 0.98 | 64.28 |
| wild/bibleref/short | 30 | 22.49 ± 5.1% | not timed | not timed | 31.77 ± 19.0% | 13.46 ± 15.8% | not timed | not timed | 22.49 ± 3.3% | | 1.00 | 0.71 | 1.67 |
| wild/bibleref/line | 874 | 409.03 ± 0.5% | not timed | not timed | 231.63 ± 1.6% | 8.25 ± 0.5% | not timed | not timed | 407.58 ± 1.1% | | 1.00 | 1.77 | 49.58 |
| wild/caddy/caddy | 6 | 402.17 ± 2.9% | not timed | not timed | 237.84 ± 1.7% | 71.36 ± 18.2% | not timed | not timed | 400.53 ± 3.2% | | 1.00 | 1.69 | 5.64 |
| wild/dot-star-capture/rust-src-tools | 6 | 1089.16 ± 5.0% | not timed | not timed | 292.93 ± 0.9% | 13.07 ± 1.9% | not timed | not timed | 1061.67 ± 2.9% | | 1.03 | 3.72 | 83.36 |
| wild/ruff/noqa | 84 | 446.92 ± 0.8% | not timed | not timed | 449.90 ± 3.6% | 19.69 ± 3.4% | not timed | not timed | 446.37 ± 3.3% | | 1.00 | 0.99 | 22.70 |
| wild/ruff/unnecessary-coding-comment | 16 | 896.97 ± 2.7% | not timed | not timed | 585.38 ± 2.4% | 125.04 ± 3.8% | not timed | not timed | 895.45 ± 1.1% | | 1.00 | 1.53 | 7.17 |
| wild/ruff/string-quote-prefix | 2972 | 1308.44 ± 1.5% | not timed | not timed | 466.30 ± 2.3% | 332.63 ± 31.6% | not timed | not timed | 1321.18 ± 1.9% | | 0.99 | 2.81 | 3.93 |
| wild/ruff/space-around-operator | 1224378 | 199.17 ± 4.3% | not timed | not timed | 195.41 ± 1.7% | 16.62 ± 2.1% | not timed | not timed | 200.89 ± 3.1% | | 0.99 | 1.02 | 11.98 |
| wild/ruff/shebang | 282 | 910.93 ± 0.6% | not timed | not timed | 342.02 ± 5.9% | 104.68 ± 11.6% | not timed | not timed | 907.52 ± 3.7% | | 1.00 | 2.66 | 8.70 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13860.45 ± 6.5% | not timed | not timed | 15038.12 ± 17.7% | 6228.40 ± 7.2% | not timed | not timed | 13442.42 ± 10.3% | | 1.03 | 0.92 | 2.23 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12996.30 ± 5.7% | not timed | not timed | 14362.32 ± 2.2% | 5895.53 ± 8.6% | not timed | not timed | 13012.09 ± 3.3% | | 1.00 | 0.90 | 2.20 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 13120.66 ± 3.2% | not timed | not timed | 14524.35 ± 4.6% | 6010.20 ± 2.0% | not timed | not timed | 12751.55 ± 4.1% | | 1.03 | 0.90 | 2.18 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 11714.27 ± 2.1% | not timed | not timed | 14473.64 ± 0.7% | 6154.63 ± 1.8% | not timed | not timed | 11692.53 ± 3.1% | | 1.00 | 0.81 | 1.90 |
| wild/url/search | 234965 | 380.89 ± 2.6% | not timed | not timed | 58.69 ± 1.9% | 2.10 ± 0.5% | not timed | not timed | 385.55 ± 1.3% | | 0.99 | 6.49 | 181.47 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 4.8% | not timed | not timed | 0.01 ± 2.3% | 0.01 ± 23.2% | not timed | not timed | 0.02 ± 5.0% | | 0.99 | 3.14 | 3.49 |
| dictionary/compile/english-15 | 1 | 0.27 ± 20.6% | not timed | not timed | 0.07 ± 4.4% | 0.10 ± 25.0% | not timed | not timed | 0.28 ± 1.6% | | 0.99 | 4.22 | 2.82 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 3.0% | not timed | not timed | 0.02 ± 4.4% | 30.99 ± 5.4% | not timed | not timed | 0.18 ± 13.3% | | 1.00 | 10.15 | 0.0059 |
| reported/i1095-word-repetition/ascii-compile | 1 | 35.02 ± 18.1% | not timed | not timed | 12.13 ± 0.9% | 52.33 ± 11.0% | not timed | not timed | 35.03 ± 11.7% | | 1.00 | 2.89 | 0.67 |
| reported/i787-keywords/compile | 1 | 34.11 ± 11.0% | not timed | not timed | 1.77 ± 3.4% | 16.14 ± 32.7% | not timed | not timed | 33.71 ± 3.2% | | 1.01 | 19.24 | 2.11 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 387.70 ± 11.9% | not timed | not timed | 125.38 ± 3.1% | 539.23 ± 21.6% | not timed | not timed | 390.02 ± 7.3% | | 0.99 | 3.09 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.37 ± 23.4% | not timed | not timed | 3.74 ± 3.1% | 40.11 ± 16.6% | not timed | not timed | 50.48 ± 6.2% | | 0.98 | 13.20 | 1.23 |
| unicode/compile/one-letter | 53 | 5.74 ± 8.7% | not timed | not timed | 4.79 ± 1.9% | 51.85 ± 8.0% | not timed | not timed | 5.81 ± 19.6% | | 0.99 | 1.20 | 0.11 |
| unicode/compile/fifty-letters | 1 | 0.83 ± 8.0% | not timed | not timed | 0.10 ± 9.3% | 57.10 ± 20.1% | not timed | not timed | 0.86 ± 4.3% | | 0.98 | 8.11 | 0.0146 |
| unicode/compile/fifty-letters-ascii | 1 | 187.03 ± 25.3% | not timed | not timed | 54.31 ± 3.4% | 193.04 ± 38.6% | not timed | not timed | 189.48 ± 3.4% | | 0.99 | 3.44 | 0.97 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 406.11 ± 27.9% | not timed | not timed | 39.22 ± 7.4% | 642.41 ± 27.6% | not timed | not timed | 415.80 ± 31.9% | | 0.98 | 10.35 | 0.63 |
| unicode/compile/match-every-line-ascii | 4 | 713.53 ± 10.6% | not timed | not timed | 146.59 ± 16.5% | 647.49 ± 30.8% | not timed | not timed | 716.62 ± 3.5% | | 1.00 | 4.87 | 1.10 |
| unicode/compile/negated-class-matches-codepoint | 1 | 358.67 ± 13.0% | not timed | not timed | 42.41 ± 3.2% | 1148.60 ± 29.8% | not timed | not timed | 358.04 ± 14.0% | | 1.00 | 8.46 | 0.31 |
| wild/bibleref/compile | 3 | 5.08 ± 3.3% | not timed | not timed | 1.82 ± 2.7% | 27.93 ± 5.1% | not timed | not timed | 5.06 ± 11.2% | | 1.00 | 2.78 | 0.18 |
| wild/url/compile | 1 | 0.56 ± 14.6% | not timed | not timed | 0.14 ± 2.3% | 0.36 ± 53.4% | not timed | not timed | 0.56 ± 16.0% | | 0.99 | 4.00 | 1.55 |

