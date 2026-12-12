# bench-regex

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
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
| literal: a word | 217 | 19528.04 ± 2.6% | 10645.00 ± 0.4% | 28.84 ± 0.3% | 18315.71 ± 1.1% | 9175.17 ± 7.1% | 17.33 ± 0.3% | 86.04 ± 0.3% | 19532.41 ± 1.0% | 1.83 | 1.00 | 1.07 | 2.13 |
| literal: a word that is not there | 0 | 21776.85 ± 2.2% | 9790.59 ± 0.8% | 28.66 ± 0.2% | 19893.46 ± 2.1% | 29011.99 ± 1.5% | 17.07 ± 0.3% | 82.08 ± 0.2% | 21704.51 ± 1.0% | 2.22 | 1.00 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6433.39 ± 0.3% | 1778.69 ± 0.3% | 15.49 ± 0.4% | 3952.88 ± 0.2% | 21.85 ± 0.2% | 5.45 ± 0.1% | 6.75 ± 0.3% | 6455.11 ± 0.9% | 3.62 | 1.00 | 1.63 | 294.49 |
| literal: a word in any case | 217 | 14225.43 ± 0.3% | 1906.61 ± 0.6% | 21.62 ± 0.4% | 3968.97 ± 0.5% | 38.00 ± 1.6% | refused | differs | 14268.29 ± 0.8% | 7.46 | 1.00 | 3.58 | 374.32 |
| literal: an href attribute | 33 | 15564.64 ± 1.0% | 611.08 ± 0.5% | 26.78 ± 0.1% | 16821.36 ± 2.1% | 2256.95 ± 0.1% | 13.08 ± 0.2% | 75.49 ± 0.2% | 15581.41 ± 1.8% | 25.47 | 1.00 | 0.93 | 6.90 |
| literal: a word, second text | 123 | 19824.03 ± 2.5% | 4531.89 ± 0.9% | 28.21 ± 0.2% | 18348.58 ± 1.9% | 7786.49 ± 5.3% | 20.07 ± 0.8% | 69.66 ± 0.3% | 19722.12 ± 1.6% | 4.37 | 1.01 | 1.08 | 2.55 |
| class: two capitalized words | 1331 | 1152.30 ± 0.5% | 601.79 ± 0.3% | 26.83 ± 0.5% | 585.36 ± 0.5% | 40.54 ± 5.4% | 14.76 ± 0.1% | 68.59 ± 0.4% | 1154.99 ± 0.9% | 1.91 | 1.00 | 1.97 | 28.42 |
| class: a word that ends in ing | 3399 | 575.49 ± 0.2% | 575.46 ± 0.6% | 18.48 ± 0.2% | 547.88 ± 0.1% | 29.60 ± 3.0% | 8.20 ± 0.2% | 18.23 ± 0.3% | 577.07 ± 0.2% | 1.00 | 1.00 | 1.05 | 19.44 |
| class: a word in capitals | 2332 | 1529.14 ± 0.2% | 607.06 ± 0.2% | 28.26 ± 0.3% | 572.50 ± 0.1% | 43.52 ± 16.5% | 17.22 ± 0.4% | 83.43 ± 0.5% | 1533.48 ± 0.3% | 2.52 | 1.00 | 2.67 | 35.13 |
| class: a number | 8288 | 2590.07 ± 0.4% | 849.59 ± 0.1% | 27.88 ± 0.3% | 1723.45 ± 0.2% | 41.41 ± 16.3% | 0.54 ± 0.7% | 56.92 ± 0.2% | 2597.21 ± 0.6% | 3.05 | 1.00 | 1.50 | 62.55 |
| class: two capitalized words, second text | 5359 | 522.52 ± 0.2% | 528.18 ± 0.1% | 24.31 ± 0.2% | 485.40 ± 0.1% | 34.28 ± 14.6% | 17.04 ± 0.2% | 63.74 ± 0.2% | 520.65 ± 0.2% | 0.99 | 1.00 | 1.08 | 15.24 |
| other: a word between two words | 6104 | 781.36 ± 0.2% | 599.82 ± 0.2% | 24.36 ± 0.2% | 733.47 ± 0.1% | 108.82 ± 20.5% | 11.19 ± 0.2% | 69.61 ± 0.3% | 784.93 ± 0.1% | 1.30 | 1.00 | 1.07 | 7.18 |
| other: a number before a unit, second text | 1481 | 6173.16 ± 0.5% | 1131.70 ± 0.3% | 27.09 ± 0.3% | 5675.06 ± 0.6% | 40.73 ± 16.5% | 18.11 ± 0.4% | 66.90 ± 0.1% | 6168.04 ± 0.9% | 5.45 | 1.00 | 1.09 | 151.57 |
| other: a heading's start tag | 110 | 13977.01 ± 1.9% | 744.82 ± 0.3% | 27.91 ± 0.2% | 1710.56 ± 0.5% | 1583.93 ± 3.7% | 16.15 ± 0.3% | 88.58 ± 0.1% | 14077.16 ± 1.2% | 18.77 | 0.99 | 8.17 | 8.82 |
| other: a whole word | 217 | 15992.60 ± 1.4% | 599.67 ± 0.5% | 28.90 ± 0.4% | 14609.43 ± 0.3% | 49.42 ± 0.3% | 13.18 ± 0.3% | 56.01 ± 0.5% | 16093.82 ± 1.6% | 26.67 | 0.99 | 1.09 | 323.58 |
| other: a line's first word, second text | 3716 | 2583.26 ± 0.6% | 592.28 ± 0.2% | 30.33 ± 0.2% | 1723.88 ± 0.4% | 62.29 ± 6.9% | refused | refused | 2587.65 ± 0.7% | 4.36 | 1.00 | 1.50 | 41.47 |
| other: fourteen octets before an x | 87 | 22036.07 ± 1.9% | 226.71 ± 0.4% | 7.56 ± 0.1% | 3971.03 ± 1.1% | 10.65 ± 0.1% | differs | 17.65 ± 0.2% | 21986.37 ± 7.2% | 97.20 | 1.00 | 5.55 | 2069.15 |
| other: a Greek word | 21815 | 530.66 ± 0.3% | 423.36 ± 0.2% | 38.60 ± 0.2% | 289.68 ± 0.2% | 47.25 ± 13.4% | differs | refused | 531.80 ± 0.4% | 1.25 | 1.00 | 1.83 | 11.23 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.74 ± 0.2% | 29.70 ± 0.3% | 1.00 ± 0.1% | 19.83 ± 0.2% | 2.74 ± 0.3% | differs | 4.01 ± 0.2% | 29.72 ± 0.3% | 1.00 | 1.00 | 1.50 | 10.86 |
| a UUID | 32895 | 24.46 ± 0.2% | 24.33 ± 0.2% | 0.83 ± 0.4% | 15.15 ± 0.4% | 3.10 ± 0.3% | 0.73 ± 0.2% | 3.62 ± 0.2% | 24.32 ± 0.5% | 1.01 | 1.01 | 1.61 | 7.90 |
| an IPv4 address | 33176 | 39.05 ± 0.6% | 39.03 ± 0.6% | 2.27 ± 0.2% | 29.28 ± 0.5% | 6.65 ± 0.1% | differs | 4.14 ± 0.1% | 39.03 ± 0.7% | 1.00 | 1.00 | 1.33 | 5.87 |
| a date and time | 32954 | 34.43 ± 0.3% | 34.25 ± 0.3% | 1.59 ± 0.2% | 21.55 ± 0.3% | 7.06 ± 0.1% | 1.25 ± 0.2% | 7.14 ± 0.2% | 34.28 ± 0.2% | 1.01 | 1.00 | 1.60 | 4.88 |
| a field path | 32606 | 33.03 ± 0.2% | 33.08 ± 0.1% | 1.14 ± 0.3% | 23.34 ± 0.3% | 3.48 ± 0.4% | differs | 2.90 ± 0.2% | 33.07 ± 0.2% | 1.00 | 1.00 | 1.41 | 9.49 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 10.98 ± 0.1% | 11.03 ± 0.1% | 11.05 ± 0.4% | 11.68 ± 0.1% | 4.91 ± 1.1% | 0.94 ± 0.6% | none | 11.03 ± 0.8% | 1.00 | 0.99 | 0.94 | 2.24 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 229.69 ± 0.1% | 229.73 ± 0.2% | 271.73 ± 0.2% | 87.03 ± 0.6% | 216.24 ± 11.9% | 481.22 ± 0.5% | 3788.77 ± 2.6% | 229.90 ± 0.3% | 1.00 | 1.00 | 2.64 | 1.06 |
| a UUID | 62 | 159.08 ± 0.1% | 158.99 ± 0.6% | 178.10 ± 0.1% | 46.16 ± 0.6% | 97.97 ± 3.0% | 188.77 ± 1.9% | 4499.67 ± 0.7% | 159.02 ± 0.1% | 1.00 | 1.00 | 3.45 | 1.62 |
| an IPv4 address | 29 | 415.51 ± 0.3% | 416.17 ± 0.3% | 578.17 ± 0.6% | 79.76 ± 0.6% | 129.44 ± 1.4% | 306.42 ± 1.0% | 7688.96 ± 0.1% | 416.18 ± 0.3% | 1.00 | 1.00 | 5.21 | 3.21 |
| a date and time | 56 | 284.25 ± 0.5% | 284.22 ± 0.3% | 350.75 ± 0.3% | 73.28 ± 0.2% | 135.31 ± 1.6% | 326.00 ± 2.8% | 4961.81 ± 0.6% | 284.65 ± 0.3% | 1.00 | 1.00 | 3.88 | 2.10 |
| a field path | 39 | 235.09 ± 0.4% | 235.40 ± 0.5% | 278.98 ± 0.5% | 79.58 ± 1.3% | 202.77 ± 0.3% | 491.83 ± 1.6% | 4860.77 ± 0.6% | 235.10 ± 0.4% | 1.00 | 1.00 | 2.95 | 1.16 |
| literal: a word | 7 | 570.03 ± 0.6% | 613.75 ± 0.5% | 1044.11 ± 0.5% | 499.28 ± 0.5% | 624.37 ± 1.2% | 941.89 ± 0.6% | 30957.68 ± 0.3% | 570.82 ± 0.2% | 0.93 | 1.00 | 1.14 | 0.91 |
| literal: a word that is not there | 8 | 541.89 ± 0.3% | 583.94 ± 0.2% | 972.32 ± 0.2% | 457.90 ± 0.5% | 600.20 ± 2.3% | 888.89 ± 0.6% | 29275.66 ± 0.1% | 541.73 ± 0.2% | 0.93 | 1.00 | 1.18 | 0.90 |
| literal: one of four words | 26 | 232.81 ± 0.6% | 352.66 ± 0.5% | 463.23 ± 1.0% | 51.00 ± 0.6% | 239.13 ± 3.4% | 366.55 ± 0.3% | 15714.60 ± 0.2% | 232.77 ± 0.8% | 0.66 | 1.00 | 4.57 | 0.97 |
| literal: a word in any case | 11 | 431.18 ± 0.3% | 460.29 ± 0.1% | 664.99 ± 0.1% | 15.75 ± 0.3% | 637.32 ± 6.7% | refused | 23663.47 ± 0.7% | 430.95 ± 0.3% | 0.94 | 1.00 | 27.38 | 0.68 |
| literal: an href attribute | 12 | 302.19 ± 0.3% | 311.34 ± 0.2% | 393.71 ± 0.3% | 45.75 ± 1.0% | 493.20 ± 1.9% | 781.30 ± 0.5% | 22011.16 ± 0.2% | 302.37 ± 0.2% | 0.97 | 1.00 | 6.60 | 0.61 |
| literal: a word, second text | 10 | 495.26 ± 0.3% | 541.36 ± 0.2% | 858.24 ± 0.6% | 414.39 ± 1.8% | 533.65 ± 1.8% | 809.03 ± 0.9% | 27469.14 ± 0.1% | 496.28 ± 0.3% | 0.91 | 1.00 | 1.20 | 0.93 |
| class: two capitalized words | 23 | 436.63 ± 0.4% | 462.37 ± 0.3% | 671.91 ± 0.3% | 102.12 ± 0.8% | 499.83 ± 1.0% | 745.29 ± 0.6% | 6375.73 ± 0.1% | 436.04 ± 0.2% | 0.94 | 1.00 | 4.28 | 0.87 |
| class: a word that ends in ing | 9 | 539.16 ± 0.2% | 597.77 ± 0.4% | 1022.82 ± 0.1% | 132.96 ± 0.5% | 752.46 ± 6.7% | 1114.93 ± 1.3% | 15931.08 ± 0.1% | 539.82 ± 0.7% | 0.90 | 1.00 | 4.05 | 0.72 |
| class: a word in capitals | 16 | 507.70 ± 0.4% | 545.33 ± 0.3% | 878.98 ± 0.2% | 135.36 ± 0.8% | 749.33 ± 1.2% | 1015.59 ± 2.5% | 8386.51 ± 0.1% | 507.84 ± 0.2% | 0.93 | 1.00 | 3.75 | 0.68 |
| class: a number | 6 | 642.55 ± 0.3% | 703.44 ± 0.2% | 1344.58 ± 0.1% | 41.96 ± 1.4% | 1382.70 ± 1.1% | 1845.34 ± 0.7% | 22889.72 ± 0.3% | 642.06 ± 0.2% | 0.91 | 1.00 | 15.31 | 0.46 |
| class: two capitalized words, second text | 23 | 435.92 ± 0.4% | 462.36 ± 0.5% | 671.64 ± 0.1% | 102.32 ± 1.5% | 496.25 ± 1.1% | 738.09 ± 0.3% | 6376.84 ± 0.1% | 436.43 ± 0.3% | 0.94 | 1.00 | 4.26 | 0.88 |
| other: a word between two words | 13 | 492.50 ± 0.4% | 510.65 ± 0.2% | 776.13 ± 0.3% | 132.98 ± 0.4% | 495.13 ± 1.2% | 807.97 ± 0.6% | 14787.25 ± 0.0% | 492.55 ± 0.5% | 0.96 | 1.00 | 3.70 | 0.99 |
| other: a number before a unit, second text | 15 | 400.94 ± 0.2% | 438.88 ± 0.3% | 632.77 ± 0.2% | 39.37 ± 0.7% | 625.65 ± 1.5% | 882.60 ± 0.4% | 15427.44 ± 0.1% | 400.66 ± 0.3% | 0.91 | 1.00 | 10.18 | 0.64 |
| other: a heading's start tag | 13 | 321.31 ± 0.7% | 326.96 ± 0.5% | 419.32 ± 0.8% | 44.04 ± 0.5% | 622.09 ± 1.2% | 868.14 ± 0.9% | 18462.66 ± 0.1% | 321.50 ± 0.4% | 0.98 | 1.00 | 7.30 | 0.52 |
| other: a whole word | 11 | 516.90 ± 0.1% | 548.66 ± 0.2% | 865.21 ± 0.2% | 118.28 ± 0.5% | 563.55 ± 1.9% | 832.87 ± 0.3% | 26843.26 ± 0.1% | 516.74 ± 0.2% | 0.94 | 1.00 | 4.37 | 0.92 |
| other: a line's first word, second text | 17 | 505.58 ± 0.4% | 537.91 ± 0.2% | 851.63 ± 0.5% | 129.84 ± 0.1% | 701.44 ± 1.4% | refused | refused | 507.14 ± 0.4% | 0.94 | 1.00 | 3.89 | 0.72 |
| other: fourteen octets before an x | 16 | 102.49 ± 0.6% | 145.94 ± 0.8% | 164.60 ± 0.8% | 15.06 ± 0.3% | 447.57 ± 1.5% | 416.90 ± 0.6% | 12851.58 ± 0.2% | 102.55 ± 0.6% | 0.70 | 1.00 | 6.81 | 0.23 |
| other: a Greek word | 8 | 458.84 ± 0.4% | 599.51 ± 0.4% | 1053.54 ± 0.6% | 59.20 ± 0.5% | 1370.45 ± 0.7% | 1828.12 ± 0.5% | refused | 459.09 ± 0.3% | 0.77 | 1.00 | 7.75 | 0.33 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17279.56 ± 1.0% | not timed | not timed | 16248.59 ± 1.7% | 2127.45 ± 17.2% | not timed | not timed | 17313.56 ± 0.6% | | 1.00 | 1.06 | 8.12 |
| 01-literal/sherlock-casei-en | 522 | 11892.51 ± 3.2% | not timed | not timed | 3591.88 ± 0.6% | 32.54 ± 0.2% | not timed | not timed | 11933.27 ± 1.3% | | 1.00 | 3.31 | 365.51 |
| 01-literal/sherlock-ru | 724 | 17952.39 ± 0.3% | not timed | not timed | 17322.05 ± 0.4% | 1601.91 ± 25.3% | not timed | not timed | 18007.04 ± 0.4% | | 1.00 | 1.04 | 11.21 |
| 01-literal/sherlock-casei-ru | 746 | 6160.51 ± 0.1% | not timed | not timed | 3334.59 ± 0.1% | 31.70 ± 0.1% | not timed | not timed | 6170.92 ± 0.4% | | 1.00 | 1.85 | 194.34 |
| 01-literal/sherlock-zh | 30 | 18310.05 ± 0.5% | not timed | not timed | 18468.07 ± 1.3% | 2631.97 ± 8.5% | not timed | not timed | 18385.06 ± 0.5% | | 1.00 | 0.99 | 6.96 |
| 02-literal-alternate/sherlock-en | 714 | 6119.68 ± 0.7% | not timed | not timed | 3935.78 ± 0.2% | 16.60 ± 0.3% | not timed | not timed | 6118.72 ± 0.8% | | 1.00 | 1.55 | 368.68 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1974.88 ± 1.2% | not timed | not timed | 698.22 ± 0.2% | 11.12 ± 0.2% | not timed | not timed | 1988.05 ± 0.9% | | 0.99 | 2.83 | 177.54 |
| 02-literal-alternate/sherlock-ru | 899 | 5554.16 ± 0.4% | not timed | not timed | 3253.20 ± 0.2% | 22.64 ± 0.2% | not timed | not timed | 5556.56 ± 0.2% | | 1.00 | 1.71 | 245.28 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2054.72 ± 0.8% | not timed | not timed | 1227.02 ± 0.5% | 9.14 ± 0.1% | not timed | not timed | 2059.26 ± 0.7% | | 1.00 | 1.67 | 224.78 |
| 02-literal-alternate/sherlock-zh | 207 | 7321.14 ± 0.4% | not timed | not timed | 4162.90 ± 0.2% | 31.48 ± 13.0% | not timed | not timed | 7301.59 ± 0.7% | | 1.00 | 1.76 | 232.58 |
| 03-date/ascii | 111817 | 132.53 ± 0.8% | not timed | not timed | 96.25 ± 0.4% | 0.20 ± 1.6% | not timed | not timed | 132.86 ± 0.8% | | 1.00 | 1.38 | 664.26 |
| 04-ruff-noqa/real | 84 | 441.82 ± 0.1% | not timed | not timed | 465.15 ± 0.1% | 19.57 ± 1.4% | not timed | not timed | 442.19 ± 0.1% | | 1.00 | 0.95 | 22.58 |
| 04-ruff-noqa/tweaked | 44 | 832.68 ± 0.2% | not timed | not timed | 460.05 ± 0.1% | 362.47 ± 0.5% | not timed | not timed | 830.95 ± 0.2% | | 1.00 | 1.81 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.19 ± 1.2% | not timed | not timed | 5.20 ± 0.1% | 0.20 ± 3.3% | not timed | not timed | 5.23 ± 1.8% | | 0.99 | 1.00 | 25.42 |
| 06-cloud-flare-redos/original | 107 | 444.66 ± 0.3% | not timed | not timed | 217.50 ± 0.1% | 24.99 ± 0.1% | not timed | not timed | 444.72 ± 0.3% | | 1.00 | 2.04 | 17.79 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.75 ± 0.1% | not timed | not timed | 227.29 ± 0.1% | 26.80 ± 0.1% | not timed | not timed | 446.36 ± 0.2% | | 1.00 | 1.97 | 16.71 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.97 ± 0.2% | not timed | not timed | 254.56 ± 0.1% | 28.84 ± 0.1% | not timed | not timed | 627.93 ± 0.1% | | 1.00 | 2.47 | 21.77 |
| 07-unicode-character-data/parse-line | 558784 | 231.28 ± 2.5% | not timed | not timed | 177.59 ± 0.1% | 42.23 ± 5.7% | not timed | not timed | 232.80 ± 2.6% | | 0.99 | 1.30 | 5.48 |
| 08-words/all-english | 56691 | 125.09 ± 1.0% | not timed | not timed | 82.74 ± 0.4% | 11.61 ± 4.8% | not timed | not timed | 125.22 ± 0.3% | | 1.00 | 1.51 | 10.78 |
| 08-words/long-english | 839 | 615.32 ± 0.2% | not timed | not timed | 596.14 ± 0.2% | 32.49 ± 0.5% | not timed | not timed | 616.21 ± 0.7% | | 1.00 | 1.03 | 18.94 |
| 09-aws-keys/full | 0 | 995.09 ± 0.2% | not timed | not timed | 475.29 ± 0.1% | 64.38 ± 3.7% | not timed | not timed | 995.37 ± 0.2% | | 1.00 | 2.09 | 15.46 |
| 09-aws-keys/quick | 0 | 959.76 ± 0.1% | not timed | not timed | 988.99 ± 0.3% | 416.74 ± 4.8% | not timed | not timed | 959.95 ± 0.2% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 582.59 ± 2.5% | not timed | not timed | 518.26 ± 0.5% | 19.50 ± 0.4% | not timed | not timed | 577.73 ± 1.3% | | 1.01 | 1.12 | 29.88 |
| 10-bounded-repeat/letters-ru | 3475 | 508.27 ± 1.8% | not timed | not timed | 478.79 ± 0.2% | 22.27 ± 16.5% | not timed | not timed | 506.47 ± 1.2% | | 1.00 | 1.06 | 22.82 |
| 10-bounded-repeat/context | 53 | 106.23 ± 1.8% | not timed | not timed | 65.27 ± 0.6% | 19.83 ± 0.1% | not timed | not timed | 107.04 ± 2.1% | | 0.99 | 1.63 | 5.36 |
| 10-bounded-repeat/capitals | 11 | 633.93 ± 8.0% | not timed | not timed | 616.69 ± 0.0% | 36.53 ± 0.1% | not timed | not timed | 636.96 ± 8.1% | | 1.00 | 1.03 | 17.36 |
| 11-unstructured-to-json/extract | 600 | 90.33 ± 0.8% | not timed | not timed | 76.71 ± 0.3% | 48.99 ± 0.1% | not timed | not timed | 90.16 ± 0.3% | | 1.00 | 1.18 | 1.84 |
| 12-dictionary/single | 1 | 559.61 ± 1.6% | not timed | not timed | 560.54 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 560.43 ± 1.4% | | 1.00 | 1.00 | 1387.32 |
| 14-quadratic/1x | 100 | 22.26 ± 2.1% | not timed | not timed | 10.08 ± 0.4% | 0.96 ± 2.9% | not timed | not timed | 22.16 ± 1.8% | | 1.00 | 2.21 | 23.14 |
| 14-quadratic/2x | 200 | 20.08 ± 1.4% | not timed | not timed | 5.57 ± 0.1% | 0.53 ± 2.1% | not timed | not timed | 19.96 ± 1.5% | | 1.01 | 3.60 | 37.86 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.5% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.41 ± 0.3% | | 1.00 | 10.24 | 107.20 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.08 ± 0.6% | not timed | not timed | 0.34 ± 0.7% | 0.54 ± 4.8% | not timed | not timed | 1.09 ± 2.0% | | 0.99 | 3.20 | 2.01 |
| 04-ruff-noqa/compile-real | 1 | 104.47 ± 0.4% | not timed | not timed | 13.92 ± 0.6% | 135.44 ± 3.0% | not timed | not timed | 103.99 ± 0.4% | | 1.00 | 7.50 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 14.37 ± 1.0% | not timed | not timed | 2.52 ± 0.7% | 6.19 ± 3.9% | not timed | not timed | 14.41 ± 0.7% | | 1.00 | 5.70 | 2.32 |
| 07-unicode-character-data/compile | 1 | 117.11 ± 0.9% | not timed | not timed | 26.08 ± 0.4% | 35.69 ± 4.7% | not timed | not timed | 117.08 ± 1.7% | | 1.00 | 4.49 | 3.28 |
| 09-aws-keys/compile-full | 1 | 53.70 ± 1.0% | not timed | not timed | 8.33 ± 0.7% | 23.02 ± 2.0% | not timed | not timed | 53.67 ± 0.7% | | 1.00 | 6.45 | 2.33 |
| 09-aws-keys/compile-quick | 1 | 186.65 ± 0.2% | not timed | not timed | 48.06 ± 0.2% | 131.58 ± 3.3% | not timed | not timed | 186.39 ± 0.3% | | 1.00 | 3.88 | 1.42 |
| 10-bounded-repeat/compile-context | 1 | 62.96 ± 0.9% | not timed | not timed | 11.18 ± 0.2% | 15.89 ± 1.7% | not timed | not timed | 62.73 ± 1.2% | | 1.00 | 5.63 | 3.96 |
| 10-bounded-repeat/compile-capitals | 1 | 77.52 ± 1.5% | not timed | not timed | 8.13 ± 0.2% | 23.74 ± 2.2% | not timed | not timed | 77.52 ± 0.5% | | 1.00 | 9.54 | 3.26 |
| 11-unstructured-to-json/compile | 1 | 179.65 ± 1.5% | not timed | not timed | 40.92 ± 0.4% | 67.23 ± 2.6% | not timed | not timed | 179.85 ± 0.4% | | 1.00 | 4.39 | 2.67 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.4% | not timed | not timed | 0.07 ± 0.9% | 0.10 ± 19.4% | not timed | not timed | 0.34 ± 0.9% | | 1.00 | 5.01 | 3.58 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.43 ± 5.0% | not timed | not timed | 6.58 ± 0.1% | 0.53 ± 14.7% | not timed | not timed | 7.47 ± 1.8% | | 0.99 | 1.13 | 13.98 |
| dictionary/search/english-10 | 690 | 425.80 ± 6.9% | not timed | not timed | 167.31 ± 0.5% | 0.00 ± 0.5% | not timed | not timed | 426.72 ± 6.6% | | 1.00 | 2.55 | 157661.10 |
| dictionary/search/english-15 | 15 | 559.32 ± 1.6% | not timed | not timed | 560.79 ± 0.2% | 0.37 ± 0.1% | not timed | not timed | 562.55 ± 2.1% | | 0.99 | 1.00 | 1522.57 |
| folly/awyer-inn-busted | 1 | 21172.56 ± 0.0% | not timed | not timed | 143.71 ± 0.1% | 43.69 ± 0.3% | not timed | not timed | 21144.54 ± 0.1% | | 1.00 | 147.33 | 484.59 |
| folly/literal-never-match-rare | 0 | 21096.55 ± 0.3% | not timed | not timed | 19897.51 ± 0.5% | 40843.83 ± 0.8% | not timed | not timed | 21095.98 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12776.22 ± 3.7% | not timed | not timed | 19847.65 ± 0.3% | 2182.62 ± 0.3% | not timed | not timed | 12792.90 ± 3.0% | | 1.00 | 0.64 | 5.85 |
| folly/literal-never-match-tricksy | 1 | 8928.62 ± 0.1% | not timed | not timed | 4411.57 ± 0.2% | 3048.16 ± 0.2% | not timed | not timed | 8929.49 ± 0.1% | | 1.00 | 2.02 | 2.93 |
| grep/every-line | 239963 | 1306.96 ± 0.4% | not timed | not timed | 961.23 ± 0.9% | 385.19 ± 19.7% | not timed | not timed | 1315.71 ± 0.5% | | 0.99 | 1.36 | 3.39 |
| grep/long-words-ascii | 5073 | 528.04 ± 0.1% | not timed | not timed | 470.05 ± 0.2% | 46.07 ± 8.1% | not timed | not timed | 528.38 ± 0.4% | | 1.00 | 1.12 | 11.46 |
| imported/leipzig/twain | 811 | 18858.51 ± 1.9% | not timed | not timed | 19540.95 ± 0.1% | 11822.99 ± 10.1% | not timed | not timed | 18864.42 ± 0.7% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9658.15 ± 2.2% | not timed | not timed | 4243.87 ± 0.3% | 37.71 ± 0.3% | not timed | not timed | 9666.48 ± 2.2% | | 1.00 | 2.28 | 256.13 |
| imported/leipzig/shing | 1540 | 14410.71 ± 2.9% | not timed | not timed | 13486.72 ± 17.8% | 34.09 ± 0.0% | not timed | not timed | 14566.44 ± 24.9% | | 0.99 | 1.07 | 422.78 |
| imported/leipzig/huck-saw | 262 | 8245.97 ± 3.2% | not timed | not timed | 5598.35 ± 0.5% | 31.85 ± 0.2% | not timed | not timed | 8422.98 ± 3.0% | | 0.98 | 1.47 | 258.87 |
| imported/leipzig/word-ending-nn | 262 | 602.77 ± 0.9% | not timed | not timed | 617.85 ± 0.1% | 24.90 ± 0.2% | not timed | not timed | 604.55 ± 0.3% | | 1.00 | 0.98 | 24.21 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10247.05 ± 0.6% | not timed | not timed | 4514.12 ± 0.5% | 11.37 ± 0.1% | not timed | not timed | 10275.18 ± 1.0% | | 1.00 | 2.27 | 901.49 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7757.36 ± 2.5% | not timed | not timed | 5483.41 ± 0.2% | 16.50 ± 0.0% | not timed | not timed | 7935.62 ± 1.8% | | 0.98 | 1.41 | 470.22 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4167.42 ± 6.6% | not timed | not timed | 417.57 ± 0.7% | 11.11 ± 0.2% | not timed | not timed | 4171.62 ± 9.6% | | 1.00 | 9.98 | 375.02 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7334.84 ± 2.0% | not timed | not timed | 614.80 ± 0.0% | 11.12 ± 0.1% | not timed | not timed | 7313.18 ± 3.1% | | 1.00 | 11.93 | 659.78 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7088.99 ± 1.3% | not timed | not timed | 615.21 ± 0.1% | 9.73 ± 0.1% | not timed | not timed | 7147.34 ± 3.7% | | 0.99 | 11.52 | 728.32 |
| imported/leipzig/tom-river | 2 | 6488.36 ± 2.0% | not timed | not timed | 5140.66 ± 0.5% | 30.92 ± 0.2% | not timed | not timed | 6566.59 ± 2.1% | | 0.99 | 1.26 | 209.86 |
| imported/leipzig/ing | 78424 | 603.11 ± 0.3% | not timed | not timed | 571.70 ± 0.3% | 28.07 ± 3.4% | not timed | not timed | 601.92 ± 0.6% | | 1.00 | 1.05 | 21.49 |
| imported/leipzig/ing-whitespace | 55248 | 1919.94 ± 1.0% | not timed | not timed | 2073.14 ± 0.6% | 20.54 ± 2.9% | not timed | not timed | 1915.66 ± 0.5% | | 1.00 | 0.93 | 93.50 |
| imported/leipzig/awyer-inn | 209 | 6311.69 ± 1.5% | not timed | not timed | 4272.60 ± 0.3% | 22.76 ± 0.1% | not timed | not timed | 6372.77 ± 1.4% | | 0.99 | 1.48 | 277.36 |
| imported/leipzig/quotes-bounded | 8886 | 2384.16 ± 0.9% | not timed | not timed | 2984.84 ± 0.7% | 38.19 ± 0.3% | not timed | not timed | 2384.44 ± 1.2% | | 1.00 | 0.80 | 62.44 |
| imported/leipzig/non-ascii-alternate | 2 | 12758.19 ± 2.6% | not timed | not timed | 5662.78 ± 0.2% | 50.51 ± 0.1% | not timed | not timed | 12988.71 ± 2.8% | | 0.98 | 2.25 | 252.60 |
| imported/leipzig/math-symbols | 69 | 1986.24 ± 0.5% | not timed | not timed | 618.83 ± 0.2% | 35.27 ± 0.2% | not timed | not timed | 1987.33 ± 0.8% | | 1.00 | 3.21 | 56.31 |
| imported/leipzig/bounded-strings-ending-z | 0 | 574.62 ± 0.2% | not timed | not timed | 617.71 ± 0.1% | 22.58 ± 0.1% | not timed | not timed | 574.27 ± 0.1% | | 1.00 | 0.93 | 25.45 |
| imported/lh3lh3-reb/uri | 17549 | 916.05 ± 0.1% | not timed | not timed | 1080.50 ± 0.1% | 28.03 ± 2.4% | not timed | not timed | 916.86 ± 0.3% | | 1.00 | 0.85 | 32.68 |
| imported/lh3lh3-reb/email | 15057 | 1327.72 ± 0.1% | not timed | not timed | 1170.79 ± 0.2% | 30.91 ± 0.8% | not timed | not timed | 1329.17 ± 0.1% | | 1.00 | 1.13 | 42.95 |
| imported/lh3lh3-reb/date | 668 | 1106.54 ± 0.3% | not timed | not timed | 1044.50 ± 0.2% | 51.23 ± 3.9% | not timed | not timed | 1107.14 ± 0.2% | | 1.00 | 1.06 | 21.60 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 661.03 ± 0.0% | not timed | not timed | 421.04 ± 0.3% | 15.78 ± 1.2% | not timed | not timed | 659.57 ± 0.2% | | 1.00 | 1.57 | 41.90 |
| imported/mariomka/email | 92 | 23668.44 ± 0.6% | not timed | not timed | 29595.83 ± 0.4% | 32.82 ± 0.1% | not timed | not timed | 23693.94 ± 1.0% | | 1.00 | 0.80 | 721.14 |
| imported/mariomka/uri | 5301 | 5576.30 ± 0.5% | not timed | not timed | 6111.23 ± 0.3% | 32.77 ± 0.7% | not timed | not timed | 5600.23 ± 0.8% | | 1.00 | 0.91 | 170.15 |
| imported/mariomka/ip | 5 | 2554.97 ± 2.7% | not timed | not timed | 2948.37 ± 0.2% | 21.14 ± 0.5% | not timed | not timed | 2560.95 ± 3.5% | | 1.00 | 0.87 | 120.89 |
| imported/rsc/no-exponential | 0 | 610.89 ± 0.1% | not timed | not timed | 319.57 ± 0.1% | 23.89 ± 0.1% | not timed | not timed | 609.60 ± 0.1% | | 1.00 | 1.91 | 25.58 |
| imported/rsc/literal | 1 | 2369.70 ± 1.7% | not timed | not timed | 1619.62 ± 3.7% | 190.98 ± 18.8% | not timed | not timed | 2370.94 ± 13.0% | | 1.00 | 1.46 | 12.41 |
| imported/rsc/not-literal | 2 | 880.86 ± 2.2% | not timed | not timed | 720.07 ± 0.3% | 45.85 ± 8.6% | not timed | not timed | 880.67 ± 2.7% | | 1.00 | 1.22 | 19.21 |
| imported/rsc/match-class | 1 | 1720.78 ± 0.1% | not timed | not timed | 1664.18 ± 0.4% | 58.92 ± 0.8% | not timed | not timed | 1721.42 ± 11.4% | | 1.00 | 1.03 | 29.21 |
| imported/rsc/match-class-in-range | 1 | 1724.82 ± 0.3% | not timed | not timed | 2267.07 ± 3.3% | 59.90 ± 16.1% | not timed | not timed | 1725.67 ± 3.6% | | 1.00 | 0.76 | 28.80 |
| imported/rsc/match-class-unicode | 1 | 552.75 ± 0.3% | not timed | not timed | 513.93 ± 0.2% | 72.47 ± 0.3% | not timed | not timed | 552.91 ± 0.5% | | 1.00 | 1.08 | 7.63 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1440.98 ± 0.1% | not timed | not timed | 928.26 ± 0.1% | 228.24 ± 0.4% | not timed | not timed | 1442.54 ± 0.1% | | 1.00 | 1.55 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21576.54 ± 0.1% | not timed | not timed | 14209.97 ± 0.2% | 3431.59 ± 0.6% | not timed | not timed | 21637.48 ± 0.2% | | 1.00 | 1.52 | 6.29 |
| imported/rsc/anchored-literal-short-match | 4 | 717.27 ± 1.6% | not timed | not timed | 482.05 ± 0.7% | 85.05 ± 5.5% | not timed | not timed | 717.69 ± 6.8% | | 1.00 | 1.49 | 8.43 |
| imported/rsc/anchored-literal-long-match | 4 | 10547.10 ± 2.5% | not timed | not timed | 7328.36 ± 0.5% | 1222.23 ± 9.1% | not timed | not timed | 10781.55 ± 2.4% | | 0.98 | 1.44 | 8.63 |
| imported/rsc/one-pass-short | 17 | 424.04 ± 7.4% | not timed | not timed | 215.08 ± 0.0% | 31.77 ± 13.3% | not timed | not timed | 430.37 ± 1.8% | | 0.99 | 1.97 | 13.35 |
| imported/rsc/one-pass-short-not | 17 | 275.82 ± 7.6% | not timed | not timed | 225.28 ± 0.1% | 31.09 ± 11.7% | not timed | not timed | 279.89 ± 0.1% | | 0.99 | 1.22 | 8.87 |
| imported/rsc/one-pass-long-prefix | 26 | 379.38 ± 9.2% | not timed | not timed | 276.94 ± 0.7% | 97.56 ± 12.9% | not timed | not timed | 387.96 ± 2.5% | | 0.98 | 1.37 | 3.89 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.09 ± 2.4% | not timed | not timed | 283.80 ± 0.0% | 65.32 ± 15.5% | not timed | not timed | 389.65 ± 0.5% | | 0.98 | 1.35 | 5.85 |
| imported/rsc/long-needle1 | 31 | 21899.03 ± 0.2% | not timed | not timed | 20096.98 ± 0.0% | 3.77 ± 0.1% | not timed | not timed | 21895.92 ± 0.1% | | 1.00 | 1.09 | 5813.82 |
| imported/rsc/long-needle2 | 31 | 22074.20 ± 0.1% | not timed | not timed | 216.18 ± 0.3% | 3.77 ± 0.3% | not timed | not timed | 22059.45 ± 0.2% | | 1.00 | 102.11 | 5858.58 |
| imported/rsc/easy0-32 | 26 | 1413.82 ± 1.9% | not timed | not timed | 1605.55 ± 0.5% | 146.35 ± 19.3% | not timed | not timed | 1407.12 ± 0.2% | | 1.00 | 0.88 | 9.66 |
| imported/rsc/easy0-1k | 26 | 12832.70 ± 2.3% | not timed | not timed | 12626.47 ± 0.7% | 2305.36 ± 14.2% | not timed | not timed | 12810.76 ± 0.3% | | 1.00 | 1.02 | 5.57 |
| imported/rsc/easy0-32k | 26 | 22676.60 ± 1.6% | not timed | not timed | 20413.15 ± 0.1% | 18781.76 ± 22.2% | not timed | not timed | 22689.41 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21472.06 ± 1.3% | not timed | not timed | 19701.66 ± 1.1% | 36022.64 ± 3.8% | not timed | not timed | 21432.28 ± 0.9% | | 1.00 | 1.09 | 0.60 |
| imported/rsc/easy1-32 | 19 | 805.47 ± 1.9% | not timed | not timed | 620.92 ± 0.2% | 131.42 ± 16.9% | not timed | not timed | 806.88 ± 2.5% | | 1.00 | 1.30 | 6.13 |
| imported/rsc/easy1-1k | 19 | 16516.57 ± 0.3% | not timed | not timed | 13003.06 ± 0.3% | 2472.91 ± 13.5% | not timed | not timed | 16535.96 ± 2.1% | | 1.00 | 1.27 | 6.68 |
| imported/rsc/easy1-32k | 19 | 516834.20 ± 2.5% | not timed | not timed | 405105.23 ± 0.3% | 20503.46 ± 32.0% | not timed | not timed | 518556.51 ± 0.1% | | 1.00 | 1.28 | 25.21 |
| imported/rsc/easy1-1mb | 19 | 16591147.51 ± 0.5% | not timed | not timed | 13086844.67 ± 0.3% | 39307.72 ± 1.1% | not timed | not timed | 16619978.63 ± 0.1% | | 1.00 | 1.27 | 422.08 |
| imported/rsc/medium-32 | 27 | 776.93 ± 0.3% | not timed | not timed | 636.07 ± 0.3% | 70.18 ± 13.4% | not timed | not timed | 773.79 ± 2.6% | | 1.00 | 1.22 | 11.07 |
| imported/rsc/medium-1k | 27 | 13863.23 ± 0.2% | not timed | not timed | 11284.12 ± 0.3% | 72.09 ± 0.1% | not timed | not timed | 13807.42 ± 0.5% | | 1.00 | 1.23 | 192.30 |
| imported/rsc/medium-32k | 27 | 430049.55 ± 0.1% | not timed | not timed | 350500.78 ± 0.5% | 48.66 ± 0.2% | not timed | not timed | 430832.93 ± 0.4% | | 1.00 | 1.23 | 8838.11 |
| imported/rsc/medium-1mb | 27 | 13904102.37 ± 0.6% | not timed | not timed | 11117166.46 ± 0.3% | 48.65 ± 0.1% | not timed | not timed | 13903635.23 ± 0.0% | | 1.00 | 1.25 | 285795.58 |
| imported/rsc/hard-32 | 58 | 421.65 ± 0.1% | not timed | not timed | 368.93 ± 0.1% | 49.57 ± 8.6% | not timed | not timed | 422.58 ± 2.4% | | 1.00 | 1.14 | 8.51 |
| imported/rsc/hard-1k | 27 | 13172.06 ± 0.2% | not timed | not timed | 11559.46 ± 0.2% | 40.84 ± 11.4% | not timed | not timed | 13585.88 ± 0.4% | | 0.97 | 1.14 | 322.53 |
| imported/rsc/hard-32k | 27 | 412902.77 ± 0.1% | not timed | not timed | 351288.80 ± 0.1% | 29.38 ± 0.1% | not timed | not timed | 423904.30 ± 0.1% | | 0.97 | 1.18 | 14056.18 |
| imported/rsc/hard-1mb | 51 | 8416379.26 ± 0.2% | not timed | not timed | 7312584.33 ± 0.1% | 29.38 ± 0.1% | not timed | not timed | 8417975.32 ± 0.5% | | 1.00 | 1.15 | 286465.34 |
| imported/rsc/reallyhard0-32 | 58 | 266.82 ± 0.2% | not timed | not timed | 224.49 ± 0.3% | 49.72 ± 7.8% | not timed | not timed | 268.08 ± 2.7% | | 1.00 | 1.19 | 5.37 |
| imported/rsc/reallyhard0-1k | 27 | 584.99 ± 0.6% | not timed | not timed | 586.02 ± 0.2% | 40.79 ± 0.0% | not timed | not timed | 583.44 ± 0.6% | | 1.00 | 1.00 | 14.34 |
| imported/rsc/reallyhard0-32k | 27 | 603.33 ± 0.2% | not timed | not timed | 615.84 ± 0.1% | 29.42 ± 0.1% | not timed | not timed | 601.05 ± 0.2% | | 1.00 | 0.98 | 20.51 |
| imported/rsc/reallyhard0-1mb | 51 | 567.39 ± 0.3% | not timed | not timed | 618.38 ± 0.1% | 29.38 ± 0.2% | not timed | not timed | 571.84 ± 0.3% | | 0.99 | 0.92 | 19.31 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.30 ± 2.0% | not timed | not timed | 196.05 ± 0.5% | 61.16 ± 2.0% | not timed | not timed | 291.77 ± 6.8% | | 1.00 | 1.49 | 4.78 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6917.96 ± 0.2% | not timed | not timed | 5918.05 ± 0.2% | 34.54 ± 0.4% | not timed | not timed | 6936.67 ± 0.1% | | 1.00 | 1.17 | 200.29 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21732.60 ± 0.1% | not timed | not timed | 19265.11 ± 0.1% | 24.08 ± 5.0% | not timed | not timed | 21743.30 ± 0.1% | | 1.00 | 1.13 | 902.58 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21316.56 ± 0.8% | not timed | not timed | 19746.76 ± 1.0% | 24.75 ± 0.5% | not timed | not timed | 21492.91 ± 1.2% | | 0.99 | 1.08 | 861.37 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.95 ± 1.8% | not timed | not timed | 212.58 ± 0.4% | 61.00 ± 9.8% | not timed | not timed | 284.69 ± 1.8% | | 1.00 | 1.34 | 4.67 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5879.60 ± 0.0% | not timed | not timed | 6166.55 ± 0.1% | 34.62 ± 0.2% | not timed | not timed | 5884.23 ± 0.1% | | 1.00 | 0.95 | 169.84 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 20997.80 ± 0.2% | not timed | not timed | 19245.14 ± 0.1% | 24.61 ± 2.7% | not timed | not timed | 21077.15 ± 0.1% | | 1.00 | 1.09 | 853.27 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21383.20 ± 2.6% | not timed | not timed | 19705.62 ± 1.9% | 24.96 ± 0.1% | not timed | not timed | 21392.95 ± 1.8% | | 1.00 | 1.09 | 856.69 |
| imported/sherlock/name-sherlock | 776 | 19326.81 ± 2.0% | not timed | not timed | 18510.75 ± 0.3% | 10003.48 ± 24.3% | not timed | not timed | 19350.37 ± 2.5% | | 1.00 | 1.04 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14302.18 ± 5.2% | not timed | not timed | 15487.79 ± 0.9% | 3173.36 ± 27.8% | not timed | not timed | 14535.93 ± 4.6% | | 0.98 | 0.92 | 4.51 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19308.55 ± 2.0% | not timed | not timed | 18438.71 ± 0.4% | 8040.35 ± 37.6% | not timed | not timed | 19307.27 ± 0.2% | | 1.00 | 1.05 | 2.40 |
| imported/sherlock/name-sherlock-casei | 816 | 15159.16 ± 0.4% | not timed | not timed | 4022.95 ± 0.1% | 32.63 ± 0.5% | not timed | not timed | 15152.94 ± 0.4% | | 1.00 | 3.77 | 464.61 |
| imported/sherlock/name-holmes-casei | 2802 | 9229.64 ± 4.3% | not timed | not timed | 3320.72 ± 0.2% | 37.54 ± 0.4% | not timed | not timed | 9159.45 ± 2.0% | | 1.01 | 2.78 | 245.87 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12082.62 ± 0.8% | not timed | not timed | 3952.63 ± 0.2% | 32.58 ± 0.2% | not timed | not timed | 12107.86 ± 0.7% | | 1.00 | 3.06 | 370.89 |
| imported/sherlock/name-whitespace | 1461 | 15145.03 ± 5.4% | not timed | not timed | 14524.92 ± 0.3% | 7370.87 ± 35.8% | not timed | not timed | 15185.52 ± 8.0% | | 1.00 | 1.04 | 2.05 |
| imported/sherlock/name-alt1 | 1142 | 11616.19 ± 2.5% | not timed | not timed | 16182.47 ± 1.1% | 4160.57 ± 25.6% | not timed | not timed | 11598.31 ± 0.7% | | 1.00 | 0.72 | 2.79 |
| imported/sherlock/name-alt2 | 3542 | 8881.14 ± 1.1% | not timed | not timed | 3828.51 ± 0.1% | 31.17 ± 0.3% | not timed | not timed | 8880.27 ± 0.3% | | 1.00 | 2.32 | 284.96 |
| imported/sherlock/name-alt3 | 4507 | 5554.72 ± 0.6% | not timed | not timed | 3630.20 ± 0.4% | 9.95 ± 0.3% | not timed | not timed | 5566.35 ± 0.3% | | 1.00 | 1.53 | 558.04 |
| imported/sherlock/name-alt3-casei | 4593 | 1528.81 ± 1.1% | not timed | not timed | 285.14 ± 0.3% | 6.47 ± 0.2% | not timed | not timed | 1533.23 ± 0.8% | | 1.00 | 5.36 | 236.20 |
| imported/sherlock/name-alt4 | 3686 | 6383.83 ± 0.2% | not timed | not timed | 3794.65 ± 0.1% | 31.18 ± 0.2% | not timed | not timed | 6378.61 ± 0.4% | | 1.00 | 1.68 | 204.77 |
| imported/sherlock/name-alt4-casei | 4254 | 2790.49 ± 2.9% | not timed | not timed | 2584.21 ± 0.2% | 19.77 ± 14.5% | not timed | not timed | 2809.26 ± 3.5% | | 0.99 | 1.08 | 141.12 |
| imported/sherlock/name-alt5 | 4028 | 6381.27 ± 0.3% | not timed | not timed | 3741.44 ± 0.1% | 21.65 ± 0.1% | not timed | not timed | 6389.32 ± 0.1% | | 1.00 | 1.71 | 294.76 |
| imported/sherlock/name-alt5-casei | 4104 | 3516.24 ± 2.4% | not timed | not timed | 2236.91 ± 0.1% | 14.41 ± 0.1% | not timed | not timed | 3535.17 ± 1.0% | | 0.99 | 1.57 | 244.04 |
| imported/sherlock/no-match-uncommon | 0 | 21420.80 ± 0.8% | not timed | not timed | 19475.38 ± 0.7% | 35499.29 ± 0.5% | not timed | not timed | 21470.99 ± 0.9% | | 1.00 | 1.10 | 0.60 |
| imported/sherlock/no-match-common | 0 | 19264.73 ± 0.4% | not timed | not timed | 19346.12 ± 1.6% | 1293.54 ± 0.5% | not timed | not timed | 19274.27 ± 0.5% | | 1.00 | 1.00 | 14.89 |
| imported/sherlock/no-match-really-common | 0 | 15161.36 ± 0.2% | not timed | not timed | 18536.16 ± 0.8% | 1282.04 ± 1.4% | not timed | not timed | 15185.07 ± 0.6% | | 1.00 | 0.82 | 11.83 |
| imported/sherlock/the-lower | 21654 | 2202.56 ± 1.0% | not timed | not timed | 2325.11 ± 0.4% | 234.14 ± 22.3% | not timed | not timed | 2198.49 ± 1.0% | | 1.00 | 0.95 | 9.41 |
| imported/sherlock/the-upper | 2223 | 11900.23 ± 2.1% | not timed | not timed | 13514.58 ± 1.1% | 2654.94 ± 18.1% | not timed | not timed | 12029.44 ± 1.4% | | 0.99 | 0.88 | 4.48 |
| imported/sherlock/the-casei | 23961 | 1905.11 ± 0.4% | not timed | not timed | 1315.35 ± 0.4% | 34.77 ± 11.4% | not timed | not timed | 1905.62 ± 6.9% | | 1.00 | 1.45 | 54.79 |
| imported/sherlock/everything-greedy | 581881 | 279.10 ± 0.9% | not timed | not timed | 165.00 ± 0.2% | 28.72 ± 35.7% | not timed | not timed | 280.52 ± 0.2% | | 0.99 | 1.69 | 9.72 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.16 ± 0.0% | not timed | not timed | 214.80 ± 0.2% | 32.98 ± 0.1% | not timed | not timed | 490.03 ± 0.1% | | 1.00 | 2.29 | 14.92 |
| imported/sherlock/letters | 447175 | 59.94 ± 1.2% | not timed | not timed | 33.05 ± 0.2% | 6.37 ± 18.4% | not timed | not timed | 60.21 ± 0.6% | | 1.00 | 1.81 | 9.41 |
| imported/sherlock/letters-upper | 14180 | 442.80 ± 1.2% | not timed | not timed | 368.71 ± 0.0% | 29.61 ± 23.7% | not timed | not timed | 445.70 ± 0.3% | | 0.99 | 1.20 | 14.96 |
| imported/sherlock/letters-lower | 432995 | 60.97 ± 1.1% | not timed | not timed | 33.60 ± 0.2% | 5.32 ± 30.7% | not timed | not timed | 61.43 ± 0.6% | | 0.99 | 1.81 | 11.45 |
| imported/sherlock/words | 447639 | 113.38 ± 1.2% | not timed | not timed | 82.77 ± 0.2% | 14.02 ± 13.3% | not timed | not timed | 113.21 ± 1.2% | | 1.00 | 1.37 | 8.09 |
| imported/sherlock/before-holmes | 4073 | 10326.83 ± 0.5% | not timed | not timed | 8474.92 ± 0.2% | 23.92 ± 1.0% | not timed | not timed | 10306.39 ± 0.5% | | 1.00 | 1.22 | 431.73 |
| imported/sherlock/before-after-holmes | 2593 | 9697.26 ± 0.5% | not timed | not timed | 9499.41 ± 0.6% | 23.91 ± 1.0% | not timed | not timed | 9723.70 ± 0.8% | | 1.00 | 1.02 | 405.54 |
| imported/sherlock/holmes-cochar-watson | 150 | 5231.46 ± 0.2% | not timed | not timed | 3432.17 ± 0.1% | 31.09 ± 0.2% | not timed | not timed | 5230.96 ± 0.3% | | 1.00 | 1.52 | 168.27 |
| imported/sherlock/holmes-coword-watson | 14309 | 1223.41 ± 6.5% | not timed | not timed | 1123.57 ± 0.1% | 6.70 ± 0.2% | not timed | not timed | 1235.14 ± 4.6% | | 0.99 | 1.09 | 182.50 |
| imported/sherlock/quotes | 14437 | 1474.89 ± 0.3% | not timed | not timed | 1755.46 ± 0.4% | 35.14 ± 0.4% | not timed | not timed | 1465.02 ± 0.4% | | 1.01 | 0.84 | 41.97 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17083.93 ± 0.3% | not timed | not timed | 16043.79 ± 0.5% | 36.86 ± 0.2% | not timed | not timed | 17123.11 ± 0.1% | | 1.00 | 1.06 | 463.44 |
| imported/sherlock/word-ending-n | 35297 | 475.29 ± 0.9% | not timed | not timed | 409.80 ± 0.1% | 23.52 ± 25.1% | not timed | not timed | 475.12 ± 0.1% | | 1.00 | 1.16 | 20.21 |
| imported/sherlock/repeated-class-negation | 2130 | 12356.79 ± 0.8% | not timed | not timed | 10937.76 ± 0.6% | 11.58 ± 0.2% | not timed | not timed | 12375.51 ± 0.7% | | 1.00 | 1.13 | 1066.64 |
| imported/sherlock/ing-suffix | 20547 | 559.97 ± 0.2% | not timed | not timed | 517.15 ± 0.2% | 28.84 ± 0.3% | not timed | not timed | 560.58 ± 0.3% | | 1.00 | 1.08 | 19.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1660.74 ± 0.2% | not timed | not timed | 2073.56 ± 0.9% | 20.53 ± 0.2% | not timed | not timed | 1663.48 ± 0.2% | | 1.00 | 0.80 | 80.91 |
| opt/accelerate/whole-line | 239963 | 458.31 ± 0.1% | not timed | not timed | 374.36 ± 0.6% | 91.94 ± 13.8% | not timed | not timed | 459.31 ± 0.4% | | 1.00 | 1.22 | 4.98 |
| opt/accelerate/non-dna | 16745 | 426.79 ± 0.9% | not timed | not timed | 400.13 ± 0.3% | 29.51 ± 23.0% | not timed | not timed | 430.70 ± 0.5% | | 0.99 | 1.07 | 14.46 |
| opt/backtrack/words-english | 40536 | 130.30 ± 1.4% | not timed | not timed | 94.50 ± 0.1% | 19.78 ± 8.4% | not timed | not timed | 130.15 ± 6.1% | | 1.00 | 1.38 | 6.59 |
| opt/fixed-length/too-small-ascii | 0 | 1349.42 ± 0.7% | not timed | not timed | 691.00 ± 1.8% | 79.74 ± 0.5% | not timed | not timed | 1352.98 ± 0.3% | | 1.00 | 1.95 | 16.92 |
| opt/fixed-length/too-big-ascii | 0 | 10555.02 ± 0.3% | not timed | not timed | 5793.32 ± 0.3% | 127.10 ± 0.6% | not timed | not timed | 10568.02 ± 0.2% | | 1.00 | 1.82 | 83.05 |
| opt/fixed-length/go33484-1 | 0 | 2035893.20 ± 0.5% | not timed | not timed | 1110574.21 ± 0.2% | 61689.85 ± 0.6% | not timed | not timed | 2018954.35 ± 0.4% | | 1.01 | 1.83 | 33.00 |
| opt/fixed-length/go33484-2 | 0 | 2029513.55 ± 0.5% | not timed | not timed | 1105613.63 ± 0.3% | 32295.49 ± 0.5% | not timed | not timed | 2014573.23 ± 1.0% | | 1.01 | 1.84 | 62.84 |
| opt/fixed-length/go33484-3 | 0 | 202473.68 ± 1.6% | not timed | not timed | 110495.68 ± 0.2% | 766.61 ± 0.5% | not timed | not timed | 201816.32 ± 0.7% | | 1.00 | 1.83 | 264.11 |
| opt/literal-alt/one-pattern | 1 | 558.11 ± 1.5% | not timed | not timed | 541.95 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 558.39 ± 1.7% | | 1.00 | 1.03 | 1387.20 |
| opt/onepass/fn-predicate | 916 | 373.31 ± 1.0% | not timed | not timed | 332.47 ± 0.3% | 199.62 ± 12.7% | not timed | not timed | 373.54 ± 0.3% | | 1.00 | 1.12 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 180.64 ± 5.5% | not timed | not timed | 197.96 ± 0.2% | 77.76 ± 11.9% | not timed | not timed | 181.22 ± 1.5% | | 1.00 | 0.91 | 2.32 |
| opt/prefilter/literal-english | 1 | 19521.68 ± 0.3% | not timed | not timed | 19791.74 ± 0.4% | 17459.64 ± 1.2% | not timed | not timed | 19526.92 ± 0.6% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13532.58 ± 0.4% | not timed | not timed | 4316.14 ± 0.2% | 32.63 ± 0.3% | not timed | not timed | 13515.91 ± 0.4% | | 1.00 | 3.14 | 414.69 |
| opt/prefilter/literal-russian | 1 | 20944.65 ± 0.4% | not timed | not timed | 19546.19 ± 0.6% | 3322.97 ± 0.2% | not timed | not timed | 20962.78 ± 0.9% | | 1.00 | 1.07 | 6.30 |
| opt/prefilter/literal-casei-russian | 1 | 8590.29 ± 0.3% | not timed | not timed | 3892.83 ± 0.2% | 31.69 ± 0.3% | not timed | not timed | 8585.75 ± 0.2% | | 1.00 | 2.21 | 271.03 |
| opt/prefilter/rust-functions | 948 | 6708.50 ± 5.8% | not timed | not timed | 8925.29 ± 7.0% | 1873.72 ± 0.3% | not timed | not timed | 6734.83 ± 0.7% | | 1.00 | 0.75 | 3.58 |
| opt/reverse-anchored/word-end | 1 | 29624361.80 ± 0.2% | not timed | not timed | 21172344.73 ± 0.4% | 50.00 ± 0.2% | not timed | not timed | 29654218.13 ± 0.1% | | 1.00 | 1.40 | 592497.48 |
| opt/reverse-inner/holmes | 2593 | 9700.17 ± 0.8% | not timed | not timed | 9469.75 ± 0.5% | 23.99 ± 0.9% | not timed | not timed | 9729.42 ± 0.6% | | 1.00 | 1.02 | 404.36 |
| opt/reverse-inner/email | 47 | 35616.75 ± 2.7% | not timed | not timed | 44816.05 ± 0.7% | 32.24 ± 0.6% | not timed | not timed | 35989.94 ± 1.8% | | 0.99 | 0.79 | 1104.69 |
| opt/reverse-inner/factored-prefix | 3542 | 594.50 ± 0.4% | not timed | not timed | 596.18 ± 0.2% | 12.56 ± 0.4% | not timed | not timed | 594.57 ± 0.8% | | 1.00 | 1.00 | 47.34 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20337.47 ± 0.3% | not timed | not timed | 617.96 ± 0.6% | 75.15 ± 0.2% | not timed | not timed | 20455.77 ± 0.2% | | 0.99 | 32.91 | 270.62 |
| opt/reverse-inner/no-quadratic-forward | 0 | 671.87 ± 4.8% | not timed | not timed | 287.97 ± 0.1% | 24.81 ± 0.1% | not timed | not timed | 671.28 ± 4.6% | | 1.00 | 2.33 | 27.08 |
| opt/reverse-suffix/holmes | 4073 | 10293.96 ± 0.5% | not timed | not timed | 8344.93 ± 0.4% | 24.04 ± 1.5% | not timed | not timed | 10290.43 ± 0.8% | | 1.00 | 1.23 | 428.27 |
| opt/reverse-suffix/no-quadratic | 0 | 20444.30 ± 0.2% | not timed | not timed | 612.46 ± 0.1% | 75.15 ± 0.1% | not timed | not timed | 20607.08 ± 0.2% | | 0.99 | 33.38 | 272.03 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.70 ± 3.5% | not timed | not timed | 135.11 ± 0.1% | 13.31 ± 15.5% | not timed | not timed | 160.18 ± 3.3% | | 1.01 | 1.20 | 12.15 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 158.94 ± 3.7% | not timed | not timed | 132.85 ± 0.2% | 13.18 ± 14.2% | not timed | not timed | 161.67 ± 0.2% | | 0.98 | 1.20 | 12.06 |
| reported/i1095-word-repetition/unicode-search | 512 | 198.15 ± 21.3% | not timed | not timed | 0.55 ± 0.3% | 112.79 ± 0.5% | not timed | not timed | 199.39 ± 22.2% | | 0.99 | 363.23 | 1.76 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.72 ± 0.4% | not timed | not timed | 293.27 ± 0.3% | 103.56 ± 7.2% | not timed | not timed | 321.85 ± 3.2% | | 1.00 | 1.10 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10181.65 ± 1.5% | not timed | not timed | 4471.61 ± 1.0% | 11.50 ± 0.1% | not timed | not timed | 10236.58 ± 0.9% | | 0.99 | 2.28 | 885.29 |
| reported/i13-subset-regex/original-unicode | 4094 | 10141.51 ± 1.7% | not timed | not timed | 250.39 ± 3.3% | 11.51 ± 0.2% | not timed | not timed | 10150.20 ± 2.0% | | 1.00 | 40.50 | 881.17 |
| reported/i13-subset-regex/big-ascii | 1955 | 9647.41 ± 2.9% | not timed | not timed | 67.86 ± 3.7% | 9.83 ± 0.1% | not timed | not timed | 9595.70 ± 3.1% | | 1.01 | 142.18 | 980.98 |
| reported/i13-subset-regex/big-unicode | 1955 | 9679.13 ± 2.7% | not timed | not timed | 12.23 ± 54.9% | 9.85 ± 0.2% | not timed | not timed | 9696.13 ± 3.0% | | 1.00 | 791.43 | 982.39 |
| reported/i13-subset-regex/huge-ascii | 55 | 9128.22 ± 4.3% | not timed | not timed | 11.03 ± 0.1% | 8.74 ± 0.1% | not timed | not timed | 9221.27 ± 2.8% | | 0.99 | 827.90 | 1043.82 |
| reported/i13-subset-regex/huge-unicode | 55 | 9144.91 ± 3.9% | not timed | not timed | 10.98 ± 0.3% | 8.74 ± 0.2% | not timed | not timed | 9172.73 ± 2.7% | | 1.00 | 832.60 | 1046.87 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.89 ± 0.1% | not timed | not timed | 11.05 ± 0.1% | 8.74 ± 1.0% | not timed | not timed | 5.88 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.01 ± 0.4% | 8.75 ± 0.3% | not timed | not timed | 5.87 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.06 ± 0.5% | not timed | not timed | 104.32 ± 0.1% | 6.66 ± 0.1% | not timed | not timed | 481.61 ± 0.2% | | 1.00 | 4.62 | 72.43 |
| reported/i787-keywords/opt-ascii | 5674 | 482.48 ± 0.4% | not timed | not timed | 274.62 ± 0.2% | 10.36 ± 0.2% | not timed | not timed | 481.97 ± 0.3% | | 1.00 | 1.76 | 46.57 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 5.01 ± 0.1% | 0.05 ± 0.1% | not timed | not timed | 7.19 ± 0.4% | | 1.00 | 1.43 | 145.24 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.4% | not timed | not timed | 3.44 ± 0.4% | | 1.00 | 1.25 | 269.77 |
| slow/quadratic-haystack-1x | 100 | 22.14 ± 6.4% | not timed | not timed | 10.07 ± 0.2% | 1.01 ± 13.6% | not timed | not timed | 22.20 ± 1.5% | | 1.00 | 2.20 | 21.83 |
| slow/quadratic-haystack-2x | 200 | 19.86 ± 1.2% | not timed | not timed | 5.56 ± 0.1% | 0.55 ± 0.9% | not timed | not timed | 19.87 ± 7.2% | | 1.00 | 3.57 | 36.28 |
| unicode/codepoints/any-one | 1112064 | 291.97 ± 0.3% | not timed | not timed | 176.64 ± 0.2% | 17.01 ± 26.3% | not timed | not timed | 292.90 ± 0.3% | | 1.00 | 1.65 | 17.17 |
| unicode/codepoints/any-all | 4382592 | 292.11 ± 0.3% | not timed | not timed | 246.74 ± 0.2% | 117.00 ± 0.1% | not timed | not timed | 292.02 ± 0.2% | | 1.00 | 1.18 | 2.50 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.74 ± 1.5% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.59 ± 0.3% | not timed | not timed | 615.56 ± 0.3% | 135.36 ± 0.2% | not timed | not timed | 603.68 ± 0.5% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.99 ± 0.3% | not timed | not timed | 39.02 ± 0.3% | 3.94 ± 1.6% | not timed | not timed | 45.06 ± 0.4% | | 1.00 | 1.15 | 11.43 |
| unicode/overlapping-words/english | 6156 | 20.05 ± 2.6% | not timed | not timed | 2.99 ± 0.2% | 2.36 ± 0.2% | not timed | not timed | 18.18 ± 0.2% | | 1.10 | 6.71 | 8.48 |
| unicode/overlapping-words/russian | 5710 | 9.83 ± 1.7% | not timed | not timed | 2.87 ± 0.2% | 6.18 ± 9.0% | not timed | not timed | 8.98 ± 17.5% | | 1.09 | 3.43 | 1.59 |
| unicode/word/boundary-any-english | 450561 | 124.60 ± 9.0% | not timed | not timed | 82.65 ± 0.3% | 11.67 ± 22.5% | not timed | not timed | 125.89 ± 0.5% | | 0.99 | 1.51 | 10.68 |
| unicode/word/boundary-long-english | 3466 | 608.97 ± 0.2% | not timed | not timed | 604.91 ± 0.4% | 32.52 ± 0.9% | not timed | not timed | 608.47 ± 0.5% | | 1.00 | 1.01 | 18.73 |
| unicode/word/around-holmes-english | 27 | 18137.44 ± 0.4% | not timed | not timed | 19550.07 ± 0.6% | 22.24 ± 0.9% | not timed | not timed | 18159.19 ± 0.3% | | 1.00 | 0.93 | 815.63 |
| wild/bibleref/long | 874 | 566.87 ± 0.2% | not timed | not timed | 584.84 ± 0.1% | 6.83 ± 0.2% | not timed | not timed | 566.98 ± 0.1% | | 1.00 | 0.97 | 82.94 |
| wild/bibleref/short | 30 | 27.90 ± 2.2% | not timed | not timed | 31.47 ± 0.6% | 13.94 ± 10.6% | not timed | not timed | 27.93 ± 4.7% | | 1.00 | 0.89 | 2.00 |
| wild/bibleref/line | 874 | 394.10 ± 1.7% | not timed | not timed | 215.31 ± 0.3% | 9.15 ± 8.0% | not timed | not timed | 393.05 ± 0.2% | | 1.00 | 1.83 | 43.08 |
| wild/caddy/caddy | 6 | 413.43 ± 5.7% | not timed | not timed | 244.14 ± 0.2% | 68.64 ± 15.6% | not timed | not timed | 413.61 ± 0.2% | | 1.00 | 1.69 | 6.02 |
| wild/dot-star-capture/rust-src-tools | 6 | 1059.41 ± 0.6% | not timed | not timed | 350.62 ± 0.1% | 13.51 ± 0.1% | not timed | not timed | 1061.76 ± 0.3% | | 1.00 | 3.02 | 78.41 |
| wild/ruff/noqa | 84 | 441.32 ± 0.1% | not timed | not timed | 474.20 ± 0.2% | 19.82 ± 1.6% | not timed | not timed | 440.71 ± 0.2% | | 1.00 | 0.93 | 22.26 |
| wild/ruff/unnecessary-coding-comment | 16 | 981.35 ± 0.5% | not timed | not timed | 686.96 ± 0.2% | 136.03 ± 11.0% | not timed | not timed | 981.79 ± 0.4% | | 1.00 | 1.43 | 7.21 |
| wild/ruff/string-quote-prefix | 2972 | 1415.46 ± 0.6% | not timed | not timed | 440.32 ± 0.2% | 314.96 ± 25.3% | not timed | not timed | 1415.31 ± 0.7% | | 1.00 | 3.21 | 4.49 |
| wild/ruff/space-around-operator | 1224378 | 223.22 ± 1.9% | not timed | not timed | 187.77 ± 0.1% | 18.37 ± 1.6% | not timed | not timed | 223.48 ± 1.9% | | 1.00 | 1.19 | 12.15 |
| wild/ruff/shebang | 282 | 1019.35 ± 0.6% | not timed | not timed | 322.38 ± 0.3% | 118.37 ± 10.8% | not timed | not timed | 1019.03 ± 0.4% | | 1.00 | 3.16 | 8.61 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13479.99 ± 0.2% | not timed | not timed | 13855.94 ± 0.3% | 6917.27 ± 0.9% | not timed | not timed | 13456.48 ± 0.5% | | 1.00 | 0.97 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12877.07 ± 0.5% | not timed | not timed | 13479.12 ± 0.2% | 6394.65 ± 0.6% | not timed | not timed | 12807.07 ± 1.1% | | 1.01 | 0.96 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12645.51 ± 0.4% | not timed | not timed | 13702.69 ± 0.2% | 6621.84 ± 0.8% | not timed | not timed | 12631.00 ± 0.4% | | 1.00 | 0.92 | 1.91 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9718.36 ± 0.4% | not timed | not timed | 13582.36 ± 0.3% | 6703.49 ± 1.1% | not timed | not timed | 9716.07 ± 0.4% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 461.96 ± 0.4% | not timed | not timed | 65.46 ± 0.5% | 2.21 ± 1.0% | not timed | not timed | 463.15 ± 1.0% | | 1.00 | 7.06 | 208.75 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 67.9% | not timed | not timed | 0.01 ± 0.4% | 0.01 ± 23.8% | not timed | not timed | 0.03 ± 3.3% | | 1.00 | 3.04 | 3.98 |
| dictionary/compile/english-15 | 1 | 0.34 ± 2.5% | not timed | not timed | 0.07 ± 0.6% | 0.10 ± 9.0% | not timed | not timed | 0.34 ± 21.4% | | 1.00 | 4.93 | 3.36 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 0.8% | not timed | not timed | 0.02 ± 1.7% | 34.90 ± 4.9% | not timed | not timed | 0.22 ± 1.9% | | 1.03 | 12.15 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.52 ± 2.1% | not timed | not timed | 11.56 ± 0.1% | 52.55 ± 18.9% | not timed | not timed | 46.44 ± 2.3% | | 1.00 | 4.03 | 0.89 |
| reported/i787-keywords/compile | 1 | 35.60 ± 4.9% | not timed | not timed | 2.13 ± 0.9% | 16.97 ± 36.9% | not timed | not timed | 35.81 ± 5.2% | | 0.99 | 16.72 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 365.66 ± 1.5% | not timed | not timed | 112.98 ± 0.1% | 558.02 ± 6.2% | not timed | not timed | 368.40 ± 1.4% | | 0.99 | 3.24 | 0.66 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.09 ± 1.5% | not timed | not timed | 4.13 ± 0.7% | 42.64 ± 6.0% | not timed | not timed | 45.30 ± 2.9% | | 1.00 | 10.93 | 1.06 |
| unicode/compile/one-letter | 53 | 6.46 ± 13.3% | not timed | not timed | 4.59 ± 0.2% | 63.95 ± 3.3% | not timed | not timed | 6.55 ± 14.2% | | 0.99 | 1.41 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.03 ± 3.7% | not timed | not timed | 0.10 ± 0.7% | 64.36 ± 8.2% | not timed | not timed | 1.02 ± 13.7% | | 1.01 | 10.48 | 0.0160 |
| unicode/compile/fifty-letters-ascii | 1 | 217.26 ± 11.2% | not timed | not timed | 52.91 ± 0.2% | 189.49 ± 29.2% | not timed | not timed | 225.16 ± 0.6% | | 0.96 | 4.11 | 1.15 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 353.85 ± 15.2% | not timed | not timed | 47.41 ± 0.7% | 677.19 ± 22.5% | not timed | not timed | 355.70 ± 2.9% | | 0.99 | 7.46 | 0.52 |
| unicode/compile/match-every-line-ascii | 4 | 615.83 ± 13.3% | not timed | not timed | 145.29 ± 0.3% | 658.16 ± 29.3% | not timed | not timed | 623.56 ± 7.8% | | 0.99 | 4.24 | 0.94 |
| unicode/compile/negated-class-matches-codepoint | 1 | 307.87 ± 2.3% | not timed | not timed | 51.58 ± 0.2% | 1225.09 ± 27.3% | not timed | not timed | 310.09 ± 11.9% | | 0.99 | 5.97 | 0.25 |
| wild/bibleref/compile | 3 | 5.78 ± 3.5% | not timed | not timed | 1.93 ± 0.6% | 30.66 ± 5.1% | not timed | not timed | 5.79 ± 1.8% | | 1.00 | 2.99 | 0.19 |
| wild/url/compile | 1 | 0.54 ± 5.9% | not timed | not timed | 0.14 ± 0.6% | 0.39 ± 21.7% | not timed | not timed | 0.55 ± 7.5% | | 0.99 | 3.81 | 1.39 |

