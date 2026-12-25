# bench-regex

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 19136.74 ± 0.8% | 10659.85 ± 0.5% | 33.85 ± 0.2% | 17850.35 ± 2.7% | 9091.19 ± 9.3% | 17.85 ± 0.4% | 85.85 ± 0.3% | 19211.93 ± 2.8% | 1.80 | 1.00 | 1.07 | 2.10 |
| literal: a word that is not there | 0 | 21434.61 ± 2.2% | 9737.18 ± 0.2% | 33.92 ± 0.3% | 19464.04 ± 1.8% | 27963.98 ± 3.3% | 17.62 ± 0.2% | 81.71 ± 0.3% | 21423.51 ± 2.8% | 2.20 | 1.00 | 1.10 | 0.77 |
| literal: one of four words | 661 | 6416.07 ± 0.4% | 1770.62 ± 0.2% | 16.81 ± 0.7% | 3929.84 ± 0.4% | 21.84 ± 0.1% | 5.45 ± 0.3% | 6.74 ± 0.2% | 6420.86 ± 0.5% | 3.62 | 1.00 | 1.63 | 293.77 |
| literal: a word in any case | 217 | 14086.53 ± 0.6% | 1899.52 ± 0.6% | 24.25 ± 0.3% | 3951.66 ± 0.5% | 37.95 ± 1.3% | refused | differs | 14172.66 ± 0.8% | 7.42 | 0.99 | 3.56 | 371.18 |
| literal: an href attribute | 33 | 15548.80 ± 0.9% | 610.62 ± 0.3% | 31.08 ± 0.3% | 16939.21 ± 1.5% | 2247.61 ± 0.8% | 13.66 ± 0.2% | 74.89 ± 0.4% | 15549.22 ± 0.9% | 25.46 | 1.00 | 0.92 | 6.92 |
| literal: a word, second text | 123 | 19400.97 ± 1.3% | 4506.67 ± 0.3% | 33.21 ± 0.2% | 18397.61 ± 2.4% | 7583.31 ± 9.6% | 20.52 ± 0.5% | 68.74 ± 0.2% | 19601.51 ± 2.8% | 4.30 | 0.99 | 1.05 | 2.56 |
| class: two capitalized words | 1331 | 1149.77 ± 0.5% | 601.62 ± 0.4% | 31.25 ± 0.3% | 583.65 ± 0.2% | 40.59 ± 7.5% | 15.16 ± 0.3% | 68.23 ± 0.7% | 1148.45 ± 0.5% | 1.91 | 1.00 | 1.97 | 28.32 |
| class: a word that ends in ing | 3399 | 574.74 ± 0.8% | 574.00 ± 0.4% | 20.83 ± 0.4% | 547.17 ± 0.1% | 29.59 ± 3.1% | 8.35 ± 0.1% | 18.18 ± 0.6% | 575.70 ± 0.2% | 1.00 | 1.00 | 1.05 | 19.43 |
| class: a word in capitals | 2332 | 1533.19 ± 0.3% | 604.48 ± 0.4% | 33.27 ± 0.1% | 571.37 ± 0.2% | 43.40 ± 5.9% | 17.46 ± 0.2% | 82.93 ± 0.5% | 1529.48 ± 0.2% | 2.54 | 1.00 | 2.68 | 35.32 |
| class: a number | 8288 | 2583.24 ± 0.8% | 845.59 ± 0.2% | 32.75 ± 0.2% | 1722.46 ± 0.1% | 42.11 ± 16.4% | 0.58 ± 0.1% | 56.70 ± 0.3% | 2586.94 ± 0.5% | 3.05 | 1.00 | 1.50 | 61.34 |
| class: two capitalized words, second text | 5359 | 521.77 ± 0.3% | 527.12 ± 0.3% | 27.74 ± 0.1% | 483.84 ± 0.2% | 34.42 ± 10.1% | 17.44 ± 0.3% | 63.47 ± 0.1% | 520.78 ± 0.2% | 0.99 | 1.00 | 1.08 | 15.16 |
| other: a word between two words | 6104 | 777.96 ± 0.3% | 599.62 ± 0.2% | 28.04 ± 0.3% | 735.64 ± 0.3% | 110.12 ± 14.9% | 11.48 ± 0.1% | 69.25 ± 0.2% | 777.63 ± 0.5% | 1.30 | 1.00 | 1.06 | 7.06 |
| other: a number before a unit, second text | 1481 | 6121.16 ± 0.4% | 1129.90 ± 0.3% | 31.49 ± 0.3% | 5608.05 ± 0.5% | 40.70 ± 5.9% | 18.53 ± 0.3% | 66.81 ± 0.3% | 6113.88 ± 1.0% | 5.42 | 1.00 | 1.09 | 150.40 |
| other: a heading's start tag | 110 | 14096.71 ± 0.9% | 740.24 ± 0.2% | 32.70 ± 0.3% | 1704.96 ± 0.8% | 1579.08 ± 6.8% | 16.62 ± 0.3% | 88.24 ± 0.2% | 14089.80 ± 1.1% | 19.04 | 1.00 | 8.27 | 8.93 |
| other: a whole word | 217 | 16007.29 ± 2.0% | 600.09 ± 0.4% | 34.13 ± 2.8% | 14346.99 ± 0.9% | 49.21 ± 0.4% | 13.83 ± 0.5% | 55.38 ± 0.1% | 16016.22 ± 1.8% | 26.67 | 1.00 | 1.12 | 325.32 |
| other: a line's first word, second text | 3716 | 2593.81 ± 0.5% | 591.05 ± 0.4% | 36.41 ± 0.2% | 1709.75 ± 0.5% | 60.98 ± 8.2% | refused | refused | 2601.09 ± 1.0% | 4.39 | 1.00 | 1.52 | 42.54 |
| other: fourteen octets before an x | 87 | 21411.08 ± 2.1% | 233.33 ± 1.6% | 7.83 ± 0.1% | 3922.65 ± 0.8% | 10.64 ± 0.2% | differs | 17.66 ± 0.2% | 21332.34 ± 4.4% | 91.76 | 1.00 | 5.46 | 2012.92 |
| other: a Greek word | 21815 | 528.57 ± 0.5% | 424.47 ± 0.2% | 42.06 ± 0.2% | 289.16 ± 0.2% | 50.40 ± 11.9% | differs | refused | 528.49 ± 0.8% | 1.25 | 1.00 | 1.83 | 10.49 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.55 ± 0.1% | 29.60 ± 0.2% | 1.03 ± 0.2% | 19.65 ± 0.4% | 2.75 ± 0.4% | differs | 3.99 ± 0.1% | 29.58 ± 0.8% | 1.00 | 1.00 | 1.50 | 10.73 |
| a UUID | 32895 | 24.80 ± 0.2% | 24.59 ± 0.2% | 0.86 ± 0.1% | 15.11 ± 0.6% | 3.10 ± 0.4% | 0.76 ± 0.3% | 3.58 ± 0.3% | 24.63 ± 0.2% | 1.01 | 1.01 | 1.64 | 7.99 |
| an IPv4 address | 33176 | 38.90 ± 0.4% | 38.97 ± 0.6% | 2.36 ± 0.2% | 28.89 ± 0.3% | 6.65 ± 0.2% | differs | 4.15 ± 0.4% | 38.88 ± 0.4% | 1.00 | 1.00 | 1.35 | 5.85 |
| a date and time | 32954 | 34.03 ± 0.5% | 34.19 ± 0.2% | 1.66 ± 0.1% | 21.13 ± 0.2% | 7.01 ± 0.2% | 1.32 ± 0.1% | 7.03 ± 0.3% | 34.03 ± 0.4% | 1.00 | 1.00 | 1.61 | 4.85 |
| a field path | 32606 | 32.96 ± 0.1% | 32.94 ± 0.3% | 1.16 ± 0.2% | 22.95 ± 0.5% | 3.51 ± 0.6% | differs | 2.90 ± 0.1% | 32.97 ± 0.2% | 1.00 | 1.00 | 1.44 | 9.39 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.26 ± 1.1% | 11.32 ± 1.3% | 11.27 ± 1.7% | 12.19 ± 0.2% | 4.95 ± 2.0% | 0.99 ± 0.8% | none | 11.32 ± 0.2% | 0.99 | 1.00 | 0.92 | 2.28 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 272.57 ± 0.5% | 272.47 ± 0.4% | 325.77 ± 0.7% | 86.23 ± 0.5% | 217.70 ± 1.7% | 503.00 ± 0.9% | 3740.78 ± 3.3% | 273.09 ± 0.2% | 1.00 | 1.00 | 3.16 | 1.25 |
| a UUID | 62 | 189.19 ± 0.5% | 188.99 ± 0.2% | 214.10 ± 0.3% | 46.15 ± 1.0% | 97.92 ± 0.9% | 204.76 ± 2.6% | 4485.24 ± 0.9% | 189.15 ± 0.2% | 1.00 | 1.00 | 4.10 | 1.93 |
| an IPv4 address | 29 | 430.28 ± 0.6% | 431.10 ± 0.6% | 578.57 ± 0.3% | 78.11 ± 1.1% | 130.15 ± 1.3% | 312.60 ± 0.8% | 7628.65 ± 0.2% | 430.49 ± 0.7% | 1.00 | 1.00 | 5.51 | 3.31 |
| a date and time | 56 | 288.10 ± 0.7% | 288.35 ± 0.3% | 348.34 ± 0.3% | 72.79 ± 0.1% | 135.96 ± 0.9% | 349.95 ± 2.1% | 4937.82 ± 0.3% | 288.30 ± 0.2% | 1.00 | 1.00 | 3.96 | 2.12 |
| a field path | 39 | 294.42 ± 0.5% | 294.63 ± 0.5% | 357.82 ± 0.6% | 79.52 ± 1.1% | 201.62 ± 1.0% | 534.32 ± 3.8% | 4816.14 ± 1.7% | 294.82 ± 0.5% | 1.00 | 1.00 | 3.70 | 1.46 |
| literal: a word | 7 | 594.13 ± 0.4% | 638.01 ± 0.3% | 1033.64 ± 0.1% | 516.28 ± 0.3% | 618.74 ± 4.6% | 1003.91 ± 0.8% | 29522.46 ± 0.1% | 595.98 ± 0.1% | 0.93 | 1.00 | 1.15 | 0.96 |
| literal: a word that is not there | 8 | 564.95 ± 0.5% | 607.15 ± 0.4% | 960.82 ± 0.4% | 473.79 ± 0.3% | 597.09 ± 2.4% | 943.88 ± 0.7% | 28409.59 ± 0.1% | 565.17 ± 0.1% | 0.93 | 1.00 | 1.19 | 0.95 |
| literal: one of four words | 26 | 239.99 ± 0.4% | 357.86 ± 0.7% | 458.02 ± 0.4% | 49.97 ± 0.9% | 238.27 ± 2.0% | 383.27 ± 0.5% | 15405.00 ± 0.2% | 240.68 ± 0.4% | 0.67 | 1.00 | 4.80 | 1.01 |
| literal: a word in any case | 11 | 451.69 ± 0.4% | 483.46 ± 0.5% | 678.84 ± 0.3% | 15.62 ± 0.2% | 648.41 ± 2.9% | refused | 23309.36 ± 0.2% | 452.59 ± 0.2% | 0.93 | 1.00 | 28.92 | 0.70 |
| literal: an href attribute | 12 | 313.33 ± 0.3% | 323.56 ± 0.3% | 400.30 ± 0.5% | 45.46 ± 1.0% | 494.96 ± 2.0% | 788.14 ± 0.5% | 21481.58 ± 0.2% | 312.46 ± 0.5% | 0.97 | 1.00 | 6.89 | 0.63 |
| literal: a word, second text | 10 | 512.54 ± 0.7% | 559.61 ± 0.8% | 845.87 ± 0.9% | 401.94 ± 0.9% | 531.80 ± 1.7% | 813.19 ± 0.3% | 26422.98 ± 0.1% | 511.95 ± 0.6% | 0.92 | 1.00 | 1.28 | 0.96 |
| class: two capitalized words | 23 | 452.37 ± 0.4% | 475.84 ± 0.5% | 661.64 ± 0.7% | 101.06 ± 0.3% | 497.47 ± 0.8% | 776.25 ± 1.3% | 6330.37 ± 0.2% | 452.94 ± 0.4% | 0.95 | 1.00 | 4.48 | 0.91 |
| class: a word that ends in ing | 9 | 571.14 ± 0.7% | 628.28 ± 0.5% | 1005.71 ± 0.6% | 134.46 ± 2.2% | 752.96 ± 2.2% | 1175.49 ± 0.6% | 15668.06 ± 0.2% | 571.51 ± 0.5% | 0.91 | 1.00 | 4.25 | 0.76 |
| class: a word in capitals | 16 | 547.44 ± 1.0% | 579.75 ± 1.2% | 880.60 ± 0.3% | 137.28 ± 0.5% | 743.09 ± 1.0% | 1086.01 ± 1.3% | 8312.19 ± 0.1% | 547.20 ± 1.1% | 0.94 | 1.00 | 3.99 | 0.74 |
| class: a number | 6 | 699.04 ± 0.3% | 751.48 ± 0.8% | 1332.26 ± 1.2% | 42.37 ± 0.4% | 1385.11 ± 1.2% | 2005.67 ± 1.1% | 22369.72 ± 0.1% | 697.80 ± 1.0% | 0.93 | 1.00 | 16.50 | 0.50 |
| class: two capitalized words, second text | 23 | 452.55 ± 0.2% | 475.36 ± 0.2% | 662.41 ± 0.3% | 103.90 ± 0.3% | 499.30 ± 2.3% | 793.17 ± 0.6% | 6332.75 ± 0.1% | 452.81 ± 0.3% | 0.95 | 1.00 | 4.36 | 0.91 |
| other: a word between two words | 13 | 507.44 ± 0.3% | 526.54 ± 0.4% | 766.11 ± 0.4% | 133.11 ± 0.9% | 496.31 ± 0.5% | 851.47 ± 0.6% | 14545.22 ± 0.1% | 508.19 ± 0.3% | 0.96 | 1.00 | 3.81 | 1.02 |
| other: a number before a unit, second text | 15 | 461.25 ± 0.2% | 506.08 ± 0.6% | 722.32 ± 0.2% | 39.70 ± 0.4% | 628.30 ± 4.4% | 953.63 ± 1.1% | 15124.35 ± 0.1% | 460.63 ± 0.2% | 0.91 | 1.00 | 11.62 | 0.73 |
| other: a heading's start tag | 13 | 331.81 ± 0.5% | 336.94 ± 0.5% | 421.65 ± 0.3% | 43.85 ± 0.3% | 619.15 ± 2.9% | 907.54 ± 0.5% | 17890.93 ± 0.1% | 331.37 ± 0.4% | 0.98 | 1.00 | 7.57 | 0.54 |
| other: a whole word | 11 | 532.79 ± 0.2% | 568.51 ± 0.1% | 856.23 ± 0.1% | 120.40 ± 0.7% | 557.94 ± 1.2% | 850.37 ± 1.5% | 26437.38 ± 0.2% | 532.79 ± 0.3% | 0.94 | 1.00 | 4.43 | 0.95 |
| other: a line's first word, second text | 17 | 529.64 ± 0.7% | 568.10 ± 0.7% | 857.65 ± 1.0% | 128.95 ± 0.2% | 699.15 ± 0.6% | refused | refused | 530.94 ± 0.6% | 0.93 | 1.00 | 4.11 | 0.76 |
| other: fourteen octets before an x | 16 | 105.38 ± 0.4% | 151.03 ± 0.7% | 167.13 ± 0.8% | 15.01 ± 0.3% | 446.21 ± 6.8% | 444.54 ± 1.0% | 12742.64 ± 0.1% | 105.32 ± 0.5% | 0.70 | 1.00 | 7.02 | 0.24 |
| other: a Greek word | 8 | 523.33 ± 0.5% | 658.27 ± 0.6% | 1091.55 ± 0.9% | 59.05 ± 0.3% | 1365.01 ± 1.1% | 1886.25 ± 0.4% | refused | 524.11 ± 0.9% | 0.80 | 1.00 | 8.86 | 0.38 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17080.08 ± 1.4% | not timed | not timed | 16051.74 ± 1.8% | 2118.55 ± 17.2% | not timed | not timed | 17049.24 ± 0.6% | | 1.00 | 1.06 | 8.06 |
| 01-literal/sherlock-casei-en | 522 | 11700.74 ± 3.4% | not timed | not timed | 3576.00 ± 0.1% | 32.33 ± 0.3% | not timed | not timed | 11768.25 ± 1.9% | | 0.99 | 3.27 | 361.86 |
| 01-literal/sherlock-ru | 724 | 17897.76 ± 0.5% | not timed | not timed | 17210.65 ± 0.5% | 1535.04 ± 10.3% | not timed | not timed | 17929.91 ± 0.4% | | 1.00 | 1.04 | 11.66 |
| 01-literal/sherlock-casei-ru | 746 | 6149.52 ± 0.2% | not timed | not timed | 3321.43 ± 0.1% | 31.61 ± 0.3% | not timed | not timed | 6146.39 ± 0.1% | | 1.00 | 1.85 | 194.52 |
| 01-literal/sherlock-zh | 30 | 18246.69 ± 0.6% | not timed | not timed | 18200.05 ± 1.5% | 2772.21 ± 7.7% | not timed | not timed | 18186.73 ± 1.3% | | 1.00 | 1.00 | 6.58 |
| 02-literal-alternate/sherlock-en | 714 | 6098.35 ± 0.4% | not timed | not timed | 3918.40 ± 0.5% | 16.58 ± 0.1% | not timed | not timed | 6097.80 ± 0.5% | | 1.00 | 1.56 | 367.91 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1965.60 ± 1.5% | not timed | not timed | 695.59 ± 0.5% | 11.01 ± 12.6% | not timed | not timed | 1975.08 ± 1.6% | | 1.00 | 2.83 | 178.57 |
| 02-literal-alternate/sherlock-ru | 899 | 5539.74 ± 0.3% | not timed | not timed | 3237.98 ± 0.1% | 22.63 ± 0.1% | not timed | not timed | 5548.73 ± 0.2% | | 1.00 | 1.71 | 244.74 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2049.35 ± 0.6% | not timed | not timed | 1224.04 ± 0.3% | 9.13 ± 0.2% | not timed | not timed | 2052.85 ± 0.4% | | 1.00 | 1.67 | 224.49 |
| 02-literal-alternate/sherlock-zh | 207 | 7321.65 ± 0.2% | not timed | not timed | 4154.63 ± 0.3% | 31.43 ± 0.4% | not timed | not timed | 7331.99 ± 0.4% | | 1.00 | 1.76 | 232.98 |
| 03-date/ascii | 111817 | 132.66 ± 0.9% | not timed | not timed | 95.40 ± 0.3% | 0.20 ± 2.4% | not timed | not timed | 133.01 ± 0.8% | | 1.00 | 1.39 | 653.14 |
| 04-ruff-noqa/real | 84 | 443.77 ± 0.2% | not timed | not timed | 483.83 ± 0.2% | 19.62 ± 1.6% | not timed | not timed | 444.04 ± 0.3% | | 1.00 | 0.92 | 22.62 |
| 04-ruff-noqa/tweaked | 44 | 840.95 ± 0.3% | not timed | not timed | 468.53 ± 0.1% | 363.60 ± 1.7% | not timed | not timed | 840.25 ± 0.3% | | 1.00 | 1.79 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.88 ± 2.2% | not timed | not timed | 5.41 ± 0.1% | 0.20 ± 3.8% | not timed | not timed | 5.89 ± 0.3% | | 1.00 | 1.09 | 29.04 |
| 06-cloud-flare-redos/original | 107 | 444.87 ± 0.2% | not timed | not timed | 215.13 ± 0.1% | 24.75 ± 0.3% | not timed | not timed | 445.09 ± 0.1% | | 1.00 | 2.07 | 17.98 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.48 ± 0.4% | not timed | not timed | 227.79 ± 0.5% | 26.58 ± 0.1% | not timed | not timed | 444.88 ± 0.1% | | 1.00 | 1.96 | 16.76 |
| 06-cloud-flare-redos/simplified-long | 10000 | 626.45 ± 0.5% | not timed | not timed | 256.67 ± 0.3% | 28.83 ± 0.2% | not timed | not timed | 627.05 ± 0.3% | | 1.00 | 2.44 | 21.73 |
| 07-unicode-character-data/parse-line | 558784 | 236.25 ± 0.8% | not timed | not timed | 184.04 ± 0.2% | 42.55 ± 5.1% | not timed | not timed | 238.87 ± 2.9% | | 0.99 | 1.28 | 5.55 |
| 08-words/all-english | 56691 | 124.15 ± 1.2% | not timed | not timed | 82.58 ± 0.2% | 12.71 ± 13.6% | not timed | not timed | 125.51 ± 0.7% | | 0.99 | 1.50 | 9.76 |
| 08-words/long-english | 839 | 615.79 ± 0.3% | not timed | not timed | 592.91 ± 0.2% | 32.52 ± 0.4% | not timed | not timed | 616.13 ± 0.4% | | 1.00 | 1.04 | 18.93 |
| 09-aws-keys/full | 0 | 1000.37 ± 0.3% | not timed | not timed | 505.86 ± 0.0% | 64.25 ± 0.2% | not timed | not timed | 1000.99 ± 0.2% | | 1.00 | 1.98 | 15.57 |
| 09-aws-keys/quick | 0 | 958.28 ± 0.2% | not timed | not timed | 985.85 ± 0.4% | 416.36 ± 1.0% | not timed | not timed | 958.35 ± 0.4% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 576.68 ± 1.4% | not timed | not timed | 512.54 ± 0.5% | 19.47 ± 0.6% | not timed | not timed | 577.18 ± 0.9% | | 1.00 | 1.13 | 29.62 |
| 10-bounded-repeat/letters-ru | 3475 | 502.26 ± 1.6% | not timed | not timed | 477.13 ± 0.1% | 21.73 ± 10.3% | not timed | not timed | 506.66 ± 0.6% | | 0.99 | 1.05 | 23.11 |
| 10-bounded-repeat/context | 53 | 105.99 ± 2.0% | not timed | not timed | 64.79 ± 0.4% | 19.79 ± 0.4% | not timed | not timed | 106.17 ± 2.3% | | 1.00 | 1.64 | 5.35 |
| 10-bounded-repeat/capitals | 11 | 634.82 ± 7.8% | not timed | not timed | 614.65 ± 0.1% | 36.54 ± 0.1% | not timed | not timed | 635.53 ± 8.1% | | 1.00 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 90.58 ± 0.8% | not timed | not timed | 78.01 ± 0.3% | 48.66 ± 0.8% | not timed | not timed | 90.63 ± 0.2% | | 1.00 | 1.16 | 1.86 |
| 12-dictionary/single | 1 | 559.49 ± 1.7% | not timed | not timed | 559.04 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 559.54 ± 1.4% | | 1.00 | 1.00 | 1387.71 |
| 14-quadratic/1x | 100 | 22.43 ± 1.1% | not timed | not timed | 9.99 ± 0.1% | 0.96 ± 3.3% | not timed | not timed | 22.53 ± 1.5% | | 1.00 | 2.25 | 23.30 |
| 14-quadratic/2x | 200 | 20.10 ± 0.5% | not timed | not timed | 5.53 ± 0.3% | 0.53 ± 2.5% | not timed | not timed | 20.12 ± 0.5% | | 1.00 | 3.63 | 38.03 |
| 14-quadratic/10x | 1000 | 12.38 ± 0.6% | not timed | not timed | 1.21 ± 0.4% | 0.11 ± 1.6% | not timed | not timed | 12.42 ± 1.6% | | 1.00 | 10.22 | 107.95 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 3.5% | not timed | not timed | 0.34 ± 0.9% | 0.53 ± 4.7% | not timed | not timed | 1.13 ± 1.1% | | 1.00 | 3.31 | 2.11 |
| 04-ruff-noqa/compile-real | 1 | 118.63 ± 0.7% | not timed | not timed | 13.89 ± 0.4% | 135.57 ± 5.5% | not timed | not timed | 119.08 ± 0.7% | | 1.00 | 8.54 | 0.88 |
| 05-lexer-veryl/compile-single | 1 | 14.95 ± 1.7% | not timed | not timed | 2.52 ± 0.5% | 6.31 ± 0.6% | not timed | not timed | 14.94 ± 1.6% | | 1.00 | 5.93 | 2.37 |
| 07-unicode-character-data/compile | 1 | 123.91 ± 1.4% | not timed | not timed | 25.99 ± 0.3% | 35.06 ± 5.0% | not timed | not timed | 123.67 ± 1.8% | | 1.00 | 4.77 | 3.53 |
| 09-aws-keys/compile-full | 1 | 56.23 ± 0.3% | not timed | not timed | 8.31 ± 0.3% | 22.68 ± 3.1% | not timed | not timed | 56.12 ± 2.2% | | 1.00 | 6.77 | 2.48 |
| 09-aws-keys/compile-quick | 1 | 201.11 ± 1.5% | not timed | not timed | 47.49 ± 0.1% | 128.45 ± 2.4% | not timed | not timed | 200.70 ± 1.4% | | 1.00 | 4.23 | 1.57 |
| 10-bounded-repeat/compile-context | 1 | 69.12 ± 1.5% | not timed | not timed | 11.19 ± 0.4% | 15.77 ± 3.4% | not timed | not timed | 69.05 ± 2.1% | | 1.00 | 6.17 | 4.38 |
| 10-bounded-repeat/compile-capitals | 1 | 81.81 ± 2.7% | not timed | not timed | 8.11 ± 0.3% | 23.42 ± 4.5% | not timed | not timed | 82.34 ± 0.3% | | 0.99 | 10.09 | 3.49 |
| 11-unstructured-to-json/compile | 1 | 189.16 ± 0.2% | not timed | not timed | 40.61 ± 0.5% | 67.50 ± 2.4% | not timed | not timed | 189.40 ± 1.1% | | 1.00 | 4.66 | 2.80 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.0% | not timed | not timed | 0.07 ± 0.4% | 0.10 ± 16.2% | not timed | not timed | 0.35 ± 2.0% | | 1.00 | 5.07 | 3.65 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.77 ± 2.1% | not timed | not timed | 6.69 ± 0.2% | 0.59 ± 18.0% | not timed | not timed | 7.84 ± 2.8% | | 0.99 | 1.16 | 13.18 |
| dictionary/search/english-10 | 690 | 398.97 ± 4.2% | not timed | not timed | 163.80 ± 1.0% | 0.00 ± 0.4% | not timed | not timed | 390.56 ± 14.1% | | 1.02 | 2.44 | 149184.26 |
| dictionary/search/english-15 | 15 | 558.09 ± 1.7% | not timed | not timed | 557.91 ± 0.1% | 0.37 ± 1.7% | not timed | not timed | 559.78 ± 1.7% | | 1.00 | 1.00 | 1523.16 |
| folly/awyer-inn-busted | 1 | 21061.61 ± 0.1% | not timed | not timed | 141.38 ± 0.2% | 43.79 ± 0.3% | not timed | not timed | 21133.97 ± 0.2% | | 1.00 | 148.97 | 481.02 |
| folly/literal-never-match-rare | 0 | 21020.90 ± 0.2% | not timed | not timed | 19833.50 ± 0.4% | 40668.05 ± 0.6% | not timed | not timed | 21028.22 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12746.99 ± 2.6% | not timed | not timed | 19798.57 ± 0.3% | 2185.60 ± 1.2% | not timed | not timed | 12739.45 ± 2.1% | | 1.00 | 0.64 | 5.83 |
| folly/literal-never-match-tricksy | 1 | 8933.63 ± 0.2% | not timed | not timed | 4408.18 ± 0.2% | 3042.09 ± 0.4% | not timed | not timed | 8952.33 ± 0.2% | | 1.00 | 2.03 | 2.94 |
| grep/every-line | 239963 | 1307.30 ± 2.1% | not timed | not timed | 951.95 ± 0.4% | 377.09 ± 18.0% | not timed | not timed | 1310.41 ± 0.7% | | 1.00 | 1.37 | 3.47 |
| grep/long-words-ascii | 5073 | 525.49 ± 0.1% | not timed | not timed | 468.62 ± 0.1% | 46.31 ± 6.6% | not timed | not timed | 525.34 ± 0.4% | | 1.00 | 1.12 | 11.35 |
| imported/leipzig/twain | 811 | 18919.47 ± 1.9% | not timed | not timed | 19517.17 ± 0.4% | 11875.71 ± 10.5% | not timed | not timed | 18937.14 ± 0.8% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9626.35 ± 2.0% | not timed | not timed | 4243.44 ± 0.2% | 37.72 ± 0.6% | not timed | not timed | 9754.61 ± 1.7% | | 0.99 | 2.27 | 255.19 |
| imported/leipzig/shing | 1540 | 14311.59 ± 16.8% | not timed | not timed | 13464.75 ± 0.2% | 34.00 ± 0.1% | not timed | not timed | 14322.34 ± 13.3% | | 1.00 | 1.06 | 420.99 |
| imported/leipzig/huck-saw | 262 | 8197.91 ± 3.2% | not timed | not timed | 5587.16 ± 0.2% | 31.62 ± 0.2% | not timed | not timed | 8211.16 ± 4.1% | | 1.00 | 1.47 | 259.30 |
| imported/leipzig/word-ending-nn | 262 | 601.42 ± 0.4% | not timed | not timed | 615.92 ± 0.3% | 24.63 ± 0.4% | not timed | not timed | 603.06 ± 0.4% | | 1.00 | 0.98 | 24.42 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10168.30 ± 0.8% | not timed | not timed | 4442.39 ± 0.7% | 11.50 ± 0.1% | not timed | not timed | 10240.00 ± 1.5% | | 0.99 | 2.29 | 883.92 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7743.08 ± 22.7% | not timed | not timed | 5479.69 ± 0.2% | 16.82 ± 0.0% | not timed | not timed | 7726.45 ± 30.7% | | 1.00 | 1.41 | 460.37 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4152.80 ± 2.3% | not timed | not timed | 414.39 ± 1.9% | 11.05 ± 0.2% | not timed | not timed | 4159.15 ± 1.4% | | 1.00 | 10.02 | 375.71 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7304.33 ± 30.5% | not timed | not timed | 613.72 ± 0.1% | 11.11 ± 0.1% | not timed | not timed | 7336.92 ± 27.5% | | 1.00 | 11.90 | 657.17 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7101.37 ± 4.2% | not timed | not timed | 614.53 ± 0.1% | 9.71 ± 0.0% | not timed | not timed | 7164.83 ± 3.3% | | 0.99 | 11.56 | 731.04 |
| imported/leipzig/tom-river | 2 | 6459.94 ± 2.1% | not timed | not timed | 5126.69 ± 0.3% | 30.87 ± 0.1% | not timed | not timed | 6549.32 ± 2.2% | | 0.99 | 1.26 | 209.23 |
| imported/leipzig/ing | 78424 | 602.00 ± 0.7% | not timed | not timed | 570.79 ± 0.1% | 28.08 ± 3.4% | not timed | not timed | 601.17 ± 0.9% | | 1.00 | 1.05 | 21.44 |
| imported/leipzig/ing-whitespace | 55248 | 1935.67 ± 1.5% | not timed | not timed | 2065.76 ± 0.5% | 20.53 ± 2.9% | not timed | not timed | 1939.28 ± 0.8% | | 1.00 | 0.94 | 94.30 |
| imported/leipzig/awyer-inn | 209 | 6345.10 ± 1.8% | not timed | not timed | 4274.30 ± 0.2% | 22.65 ± 0.1% | not timed | not timed | 6384.88 ± 1.5% | | 0.99 | 1.48 | 280.09 |
| imported/leipzig/quotes-bounded | 8886 | 2381.14 ± 1.0% | not timed | not timed | 2986.10 ± 1.2% | 38.11 ± 0.1% | not timed | not timed | 2389.08 ± 1.1% | | 1.00 | 0.80 | 62.49 |
| imported/leipzig/non-ascii-alternate | 2 | 12787.02 ± 2.4% | not timed | not timed | 5658.31 ± 0.3% | 50.73 ± 0.1% | not timed | not timed | 13021.66 ± 2.2% | | 0.98 | 2.26 | 252.07 |
| imported/leipzig/math-symbols | 69 | 1976.86 ± 0.4% | not timed | not timed | 618.37 ± 0.1% | 36.51 ± 0.8% | not timed | not timed | 1976.30 ± 1.9% | | 1.00 | 3.20 | 54.14 |
| imported/leipzig/bounded-strings-ending-z | 0 | 572.70 ± 0.2% | not timed | not timed | 614.15 ± 0.0% | 22.40 ± 0.1% | not timed | not timed | 570.04 ± 0.2% | | 1.00 | 0.93 | 25.57 |
| imported/lh3lh3-reb/uri | 17549 | 914.51 ± 0.1% | not timed | not timed | 1059.40 ± 0.5% | 28.18 ± 3.7% | not timed | not timed | 915.98 ± 0.2% | | 1.00 | 0.86 | 32.45 |
| imported/lh3lh3-reb/email | 15057 | 1317.24 ± 0.1% | not timed | not timed | 1158.84 ± 0.4% | 30.64 ± 2.2% | not timed | not timed | 1321.08 ± 0.2% | | 1.00 | 1.14 | 43.00 |
| imported/lh3lh3-reb/date | 668 | 1097.64 ± 0.5% | not timed | not timed | 1035.27 ± 0.2% | 51.25 ± 3.9% | not timed | not timed | 1100.67 ± 0.4% | | 1.00 | 1.06 | 21.42 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 656.66 ± 0.2% | not timed | not timed | 422.17 ± 0.2% | 15.68 ± 0.7% | not timed | not timed | 656.58 ± 0.1% | | 1.00 | 1.56 | 41.88 |
| imported/mariomka/email | 92 | 23228.78 ± 0.2% | not timed | not timed | 29212.66 ± 1.0% | 32.76 ± 0.1% | not timed | not timed | 23431.16 ± 1.4% | | 0.99 | 0.80 | 709.12 |
| imported/mariomka/uri | 5301 | 5558.56 ± 0.8% | not timed | not timed | 6059.79 ± 0.3% | 32.64 ± 0.2% | not timed | not timed | 5602.06 ± 0.9% | | 0.99 | 0.92 | 170.31 |
| imported/mariomka/ip | 5 | 2562.02 ± 2.6% | not timed | not timed | 2959.61 ± 0.1% | 21.00 ± 0.1% | not timed | not timed | 2565.52 ± 3.6% | | 1.00 | 0.87 | 122.02 |
| imported/rsc/no-exponential | 0 | 601.85 ± 0.1% | not timed | not timed | 320.61 ± 0.0% | 23.72 ± 0.5% | not timed | not timed | 606.61 ± 0.2% | | 0.99 | 1.88 | 25.37 |
| imported/rsc/literal | 1 | 2408.67 ± 14.6% | not timed | not timed | 1623.32 ± 2.0% | 190.43 ± 16.5% | not timed | not timed | 2410.05 ± 13.6% | | 1.00 | 1.48 | 12.65 |
| imported/rsc/not-literal | 2 | 875.90 ± 2.1% | not timed | not timed | 729.80 ± 0.2% | 46.13 ± 8.2% | not timed | not timed | 878.66 ± 0.2% | | 1.00 | 1.20 | 18.99 |
| imported/rsc/match-class | 1 | 1722.74 ± 0.4% | not timed | not timed | 1586.72 ± 0.1% | 58.71 ± 14.4% | not timed | not timed | 1723.30 ± 2.7% | | 1.00 | 1.09 | 29.34 |
| imported/rsc/match-class-in-range | 1 | 1718.64 ± 7.5% | not timed | not timed | 2339.74 ± 3.0% | 59.70 ± 4.9% | not timed | not timed | 1717.33 ± 0.2% | | 1.00 | 0.73 | 28.79 |
| imported/rsc/match-class-unicode | 1 | 551.16 ± 0.5% | not timed | not timed | 510.57 ± 0.1% | 72.36 ± 0.5% | not timed | not timed | 550.12 ± 0.5% | | 1.00 | 1.08 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1448.60 ± 0.2% | not timed | not timed | 953.35 ± 0.1% | 228.68 ± 0.6% | not timed | not timed | 1449.42 ± 0.1% | | 1.00 | 1.52 | 6.33 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21608.27 ± 0.1% | not timed | not timed | 14275.01 ± 0.1% | 3430.38 ± 1.1% | not timed | not timed | 21692.40 ± 0.1% | | 1.00 | 1.51 | 6.30 |
| imported/rsc/anchored-literal-short-match | 4 | 715.49 ± 1.7% | not timed | not timed | 486.06 ± 0.4% | 84.04 ± 11.9% | not timed | not timed | 721.18 ± 5.5% | | 0.99 | 1.47 | 8.51 |
| imported/rsc/anchored-literal-long-match | 4 | 10769.40 ± 4.3% | not timed | not timed | 7274.04 ± 0.4% | 1204.98 ± 11.8% | not timed | not timed | 10822.77 ± 2.2% | | 1.00 | 1.48 | 8.94 |
| imported/rsc/one-pass-short | 17 | 429.09 ± 2.2% | not timed | not timed | 215.19 ± 0.1% | 30.98 ± 12.0% | not timed | not timed | 430.96 ± 6.5% | | 1.00 | 1.99 | 13.85 |
| imported/rsc/one-pass-short-not | 17 | 280.80 ± 1.8% | not timed | not timed | 225.08 ± 0.0% | 32.13 ± 8.2% | not timed | not timed | 279.40 ± 9.6% | | 1.01 | 1.25 | 8.74 |
| imported/rsc/one-pass-long-prefix | 26 | 377.35 ± 2.3% | not timed | not timed | 283.14 ± 0.3% | 96.31 ± 15.5% | not timed | not timed | 385.07 ± 1.7% | | 0.98 | 1.33 | 3.92 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.42 ± 2.4% | not timed | not timed | 280.38 ± 0.1% | 63.88 ± 19.5% | not timed | not timed | 381.90 ± 2.4% | | 1.00 | 1.36 | 5.99 |
| imported/rsc/long-needle1 | 31 | 21868.84 ± 0.2% | not timed | not timed | 20087.55 ± 0.1% | 3.75 ± 0.2% | not timed | not timed | 21886.80 ± 0.1% | | 1.00 | 1.09 | 5835.89 |
| imported/rsc/long-needle2 | 31 | 22031.16 ± 0.1% | not timed | not timed | 216.19 ± 0.3% | 3.74 ± 0.1% | not timed | not timed | 22038.83 ± 0.1% | | 1.00 | 101.91 | 5883.41 |
| imported/rsc/easy0-32 | 26 | 1402.47 ± 2.6% | not timed | not timed | 1610.59 ± 3.8% | 148.48 ± 18.8% | not timed | not timed | 1405.23 ± 0.7% | | 1.00 | 0.87 | 9.45 |
| imported/rsc/easy0-1k | 26 | 12921.42 ± 2.2% | not timed | not timed | 12714.34 ± 1.6% | 2314.56 ± 15.9% | not timed | not timed | 12907.95 ± 0.5% | | 1.00 | 1.02 | 5.58 |
| imported/rsc/easy0-32k | 26 | 22654.28 ± 1.9% | not timed | not timed | 20307.98 ± 0.1% | 18742.44 ± 31.2% | not timed | not timed | 22660.20 ± 0.0% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 20733.20 ± 1.5% | not timed | not timed | 19207.29 ± 1.9% | 32788.16 ± 4.0% | not timed | not timed | 20741.02 ± 1.9% | | 1.00 | 1.08 | 0.63 |
| imported/rsc/easy1-32 | 19 | 808.70 ± 9.0% | not timed | not timed | 628.38 ± 0.5% | 138.24 ± 18.2% | not timed | not timed | 812.15 ± 2.1% | | 1.00 | 1.29 | 5.85 |
| imported/rsc/easy1-1k | 19 | 16588.96 ± 2.8% | not timed | not timed | 12955.04 ± 0.3% | 2471.64 ± 17.3% | not timed | not timed | 16643.77 ± 2.1% | | 1.00 | 1.28 | 6.71 |
| imported/rsc/easy1-32k | 19 | 520481.48 ± 2.7% | not timed | not timed | 410703.72 ± 0.1% | 20461.16 ± 28.9% | not timed | not timed | 522207.95 ± 0.2% | | 1.00 | 1.27 | 25.44 |
| imported/rsc/easy1-1mb | 19 | 16661495.64 ± 0.2% | not timed | not timed | 12918048.55 ± 0.1% | 37240.58 ± 3.0% | not timed | not timed | 16727555.65 ± 0.2% | | 1.00 | 1.29 | 447.40 |
| imported/rsc/medium-32 | 27 | 777.58 ± 2.9% | not timed | not timed | 637.31 ± 0.2% | 69.62 ± 11.3% | not timed | not timed | 783.84 ± 0.1% | | 0.99 | 1.22 | 11.17 |
| imported/rsc/medium-1k | 27 | 13806.24 ± 0.7% | not timed | not timed | 11190.88 ± 0.1% | 71.97 ± 0.1% | not timed | not timed | 13983.21 ± 0.3% | | 0.99 | 1.23 | 191.82 |
| imported/rsc/medium-32k | 27 | 431439.77 ± 0.6% | not timed | not timed | 350902.98 ± 0.1% | 48.70 ± 0.1% | not timed | not timed | 436494.04 ± 0.2% | | 0.99 | 1.23 | 8858.76 |
| imported/rsc/medium-1mb | 27 | 13818176.68 ± 0.4% | not timed | not timed | 11296204.23 ± 0.3% | 48.73 ± 0.2% | not timed | not timed | 13950298.79 ± 0.2% | | 0.99 | 1.22 | 283576.52 |
| imported/rsc/hard-32 | 58 | 419.13 ± 2.0% | not timed | not timed | 367.63 ± 0.1% | 49.59 ± 7.9% | not timed | not timed | 422.19 ± 0.3% | | 0.99 | 1.14 | 8.45 |
| imported/rsc/hard-1k | 27 | 13481.48 ± 0.1% | not timed | not timed | 11652.90 ± 0.5% | 40.70 ± 1.4% | not timed | not timed | 13557.41 ± 0.3% | | 0.99 | 1.16 | 331.26 |
| imported/rsc/hard-32k | 27 | 420280.14 ± 0.3% | not timed | not timed | 360919.14 ± 0.1% | 29.24 ± 0.2% | not timed | not timed | 422794.87 ± 0.5% | | 0.99 | 1.16 | 14372.77 |
| imported/rsc/hard-1mb | 51 | 8408564.54 ± 0.1% | not timed | not timed | 7250089.94 ± 0.1% | 29.14 ± 0.2% | not timed | not timed | 8395662.85 ± 0.2% | | 1.00 | 1.16 | 288508.08 |
| imported/rsc/reallyhard0-32 | 58 | 268.73 ± 2.8% | not timed | not timed | 225.79 ± 0.1% | 49.50 ± 8.4% | not timed | not timed | 267.84 ± 0.3% | | 1.00 | 1.19 | 5.43 |
| imported/rsc/reallyhard0-1k | 27 | 584.63 ± 0.5% | not timed | not timed | 581.76 ± 0.2% | 40.69 ± 0.1% | not timed | not timed | 580.77 ± 0.4% | | 1.01 | 1.00 | 14.37 |
| imported/rsc/reallyhard0-32k | 27 | 602.78 ± 0.6% | not timed | not timed | 613.70 ± 0.4% | 29.23 ± 0.1% | not timed | not timed | 597.85 ± 0.4% | | 1.01 | 0.98 | 20.62 |
| imported/rsc/reallyhard0-1mb | 51 | 573.64 ± 0.3% | not timed | not timed | 616.85 ± 0.2% | 29.13 ± 0.2% | not timed | not timed | 569.76 ± 0.4% | | 1.01 | 0.93 | 19.69 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.59 ± 2.1% | not timed | not timed | 197.29 ± 0.1% | 61.30 ± 18.0% | not timed | not timed | 292.11 ± 2.0% | | 1.00 | 1.48 | 4.76 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6907.49 ± 0.1% | not timed | not timed | 5906.63 ± 1.2% | 34.22 ± 0.4% | not timed | not timed | 6949.65 ± 0.1% | | 0.99 | 1.17 | 201.85 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21545.65 ± 0.4% | not timed | not timed | 19200.07 ± 0.1% | 24.71 ± 1.6% | not timed | not timed | 21742.80 ± 0.1% | | 0.99 | 1.12 | 871.85 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21571.38 ± 2.0% | not timed | not timed | 19842.77 ± 1.6% | 24.84 ± 2.7% | not timed | not timed | 21596.04 ± 1.1% | | 1.00 | 1.09 | 868.47 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.84 ± 6.8% | not timed | not timed | 213.84 ± 0.2% | 59.95 ± 11.6% | not timed | not timed | 285.42 ± 1.8% | | 1.00 | 1.33 | 4.75 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5849.45 ± 0.2% | not timed | not timed | 6205.92 ± 0.1% | 34.18 ± 9.2% | not timed | not timed | 5860.85 ± 0.1% | | 1.00 | 0.94 | 171.15 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21076.58 ± 0.1% | not timed | not timed | 19282.51 ± 0.1% | 24.71 ± 2.6% | not timed | not timed | 21131.81 ± 0.1% | | 1.00 | 1.09 | 852.96 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20832.92 ± 2.8% | not timed | not timed | 19161.96 ± 2.0% | 24.59 ± 2.2% | not timed | not timed | 20978.83 ± 1.4% | | 0.99 | 1.09 | 847.35 |
| imported/sherlock/name-sherlock | 776 | 19729.96 ± 2.4% | not timed | not timed | 18654.53 ± 0.4% | 10043.58 ± 25.5% | not timed | not timed | 19787.74 ± 2.2% | | 1.00 | 1.06 | 1.96 |
| imported/sherlock/name-holmes | 2766 | 14582.32 ± 1.6% | not timed | not timed | 15591.00 ± 0.6% | 3143.52 ± 16.3% | not timed | not timed | 14785.77 ± 2.0% | | 0.99 | 0.94 | 4.64 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19721.13 ± 1.8% | not timed | not timed | 18585.80 ± 0.4% | 8031.20 ± 18.6% | not timed | not timed | 19746.62 ± 2.4% | | 1.00 | 1.06 | 2.46 |
| imported/sherlock/name-sherlock-casei | 816 | 15309.65 ± 0.2% | not timed | not timed | 3997.01 ± 0.1% | 32.38 ± 0.2% | not timed | not timed | 15322.72 ± 0.2% | | 1.00 | 3.83 | 472.76 |
| imported/sherlock/name-holmes-casei | 2802 | 9172.05 ± 4.0% | not timed | not timed | 3286.35 ± 0.3% | 37.40 ± 1.4% | not timed | not timed | 9234.88 ± 1.8% | | 0.99 | 2.79 | 245.25 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12162.30 ± 0.4% | not timed | not timed | 3932.66 ± 0.1% | 32.42 ± 0.2% | not timed | not timed | 12166.91 ± 0.3% | | 1.00 | 3.09 | 375.09 |
| imported/sherlock/name-whitespace | 1461 | 15308.23 ± 1.6% | not timed | not timed | 14469.20 ± 0.2% | 6510.29 ± 20.5% | not timed | not timed | 15446.58 ± 1.5% | | 0.99 | 1.06 | 2.35 |
| imported/sherlock/name-alt1 | 1142 | 11510.66 ± 0.4% | not timed | not timed | 16600.22 ± 0.7% | 4115.56 ± 15.2% | not timed | not timed | 11505.15 ± 2.7% | | 1.00 | 0.69 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8789.02 ± 0.5% | not timed | not timed | 3819.12 ± 0.1% | 31.16 ± 0.1% | not timed | not timed | 8797.28 ± 0.5% | | 1.00 | 2.30 | 282.03 |
| imported/sherlock/name-alt3 | 4507 | 5521.54 ± 0.8% | not timed | not timed | 3624.02 ± 0.1% | 9.94 ± 0.8% | not timed | not timed | 5538.08 ± 0.7% | | 1.00 | 1.52 | 555.45 |
| imported/sherlock/name-alt3-casei | 4593 | 1504.63 ± 2.2% | not timed | not timed | 284.87 ± 0.2% | 6.39 ± 0.3% | not timed | not timed | 1509.56 ± 1.3% | | 1.00 | 5.28 | 235.30 |
| imported/sherlock/name-alt4 | 3686 | 6376.22 ± 0.3% | not timed | not timed | 3781.19 ± 0.0% | 31.30 ± 0.3% | not timed | not timed | 6399.55 ± 0.2% | | 1.00 | 1.69 | 203.69 |
| imported/sherlock/name-alt4-casei | 4254 | 2772.32 ± 2.4% | not timed | not timed | 2575.91 ± 0.1% | 19.76 ± 0.4% | not timed | not timed | 2790.04 ± 1.7% | | 0.99 | 1.08 | 140.28 |
| imported/sherlock/name-alt5 | 4028 | 6311.00 ± 0.1% | not timed | not timed | 3739.20 ± 0.1% | 21.71 ± 0.1% | not timed | not timed | 6314.89 ± 0.2% | | 1.00 | 1.69 | 290.63 |
| imported/sherlock/name-alt5-casei | 4104 | 3477.84 ± 2.1% | not timed | not timed | 2217.23 ± 0.3% | 14.27 ± 0.2% | not timed | not timed | 3484.15 ± 0.7% | | 1.00 | 1.57 | 243.77 |
| imported/sherlock/no-match-uncommon | 0 | 21754.09 ± 0.2% | not timed | not timed | 19758.59 ± 0.1% | 37265.09 ± 0.5% | not timed | not timed | 21784.11 ± 0.1% | | 1.00 | 1.10 | 0.58 |
| imported/sherlock/no-match-common | 0 | 19455.39 ± 0.4% | not timed | not timed | 19748.04 ± 0.3% | 1276.81 ± 1.4% | not timed | not timed | 19486.21 ± 0.5% | | 1.00 | 0.99 | 15.24 |
| imported/sherlock/no-match-really-common | 0 | 15166.34 ± 0.7% | not timed | not timed | 18789.13 ± 0.6% | 1268.74 ± 1.6% | not timed | not timed | 15156.05 ± 0.2% | | 1.00 | 0.81 | 11.95 |
| imported/sherlock/the-lower | 21654 | 2212.78 ± 1.3% | not timed | not timed | 2317.61 ± 0.3% | 228.67 ± 15.2% | not timed | not timed | 2220.10 ± 1.8% | | 1.00 | 0.95 | 9.68 |
| imported/sherlock/the-upper | 2223 | 11222.74 ± 10.7% | not timed | not timed | 13598.54 ± 1.1% | 2958.92 ± 19.8% | not timed | not timed | 12268.38 ± 9.6% | | 0.91 | 0.83 | 3.79 |
| imported/sherlock/the-casei | 23961 | 1926.94 ± 0.6% | not timed | not timed | 1315.99 ± 0.2% | 34.71 ± 0.3% | not timed | not timed | 1927.73 ± 0.3% | | 1.00 | 1.46 | 55.52 |
| imported/sherlock/everything-greedy | 581881 | 278.25 ± 0.8% | not timed | not timed | 165.67 ± 0.2% | 28.62 ± 34.0% | not timed | not timed | 279.07 ± 0.4% | | 1.00 | 1.68 | 9.72 |
| imported/sherlock/everything-greedy-nl | 594933 | 489.76 ± 0.3% | not timed | not timed | 212.14 ± 0.2% | 32.67 ± 0.1% | not timed | not timed | 488.73 ± 0.3% | | 1.00 | 2.31 | 14.99 |
| imported/sherlock/letters | 447175 | 59.84 ± 0.8% | not timed | not timed | 32.82 ± 0.2% | 5.85 ± 35.6% | not timed | not timed | 60.23 ± 1.2% | | 0.99 | 1.82 | 10.24 |
| imported/sherlock/letters-upper | 14180 | 441.97 ± 1.2% | not timed | not timed | 370.02 ± 0.1% | 29.44 ± 15.5% | not timed | not timed | 445.05 ± 0.3% | | 0.99 | 1.19 | 15.01 |
| imported/sherlock/letters-lower | 432995 | 61.12 ± 0.6% | not timed | not timed | 33.86 ± 0.4% | 6.44 ± 41.6% | not timed | not timed | 61.32 ± 1.1% | | 1.00 | 1.80 | 9.50 |
| imported/sherlock/words | 447639 | 113.07 ± 0.6% | not timed | not timed | 82.42 ± 0.3% | 15.80 ± 35.0% | not timed | not timed | 112.99 ± 0.5% | | 1.00 | 1.37 | 7.16 |
| imported/sherlock/before-holmes | 4073 | 10288.22 ± 0.6% | not timed | not timed | 8434.87 ± 0.2% | 23.82 ± 0.9% | not timed | not timed | 10356.31 ± 0.3% | | 0.99 | 1.22 | 431.86 |
| imported/sherlock/before-after-holmes | 2593 | 9713.00 ± 1.1% | not timed | not timed | 9530.23 ± 0.3% | 23.92 ± 1.2% | not timed | not timed | 9775.83 ± 0.7% | | 0.99 | 1.02 | 406.09 |
| imported/sherlock/holmes-cochar-watson | 150 | 5207.09 ± 0.3% | not timed | not timed | 3421.84 ± 0.3% | 30.92 ± 0.2% | not timed | not timed | 5210.45 ± 0.4% | | 1.00 | 1.52 | 168.38 |
| imported/sherlock/holmes-coword-watson | 14309 | 1261.73 ± 4.6% | not timed | not timed | 1119.81 ± 0.1% | 6.75 ± 0.3% | not timed | not timed | 1261.34 ± 0.8% | | 1.00 | 1.13 | 187.03 |
| imported/sherlock/quotes | 14437 | 1452.87 ± 0.4% | not timed | not timed | 1756.18 ± 0.3% | 34.98 ± 0.5% | not timed | not timed | 1450.92 ± 0.4% | | 1.00 | 0.83 | 41.54 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17348.04 ± 2.3% | not timed | not timed | 16167.17 ± 0.2% | 36.60 ± 0.2% | not timed | not timed | 17407.01 ± 0.3% | | 1.00 | 1.07 | 473.96 |
| imported/sherlock/word-ending-n | 35297 | 471.63 ± 1.1% | not timed | not timed | 408.29 ± 0.1% | 23.29 ± 23.1% | not timed | not timed | 473.18 ± 0.3% | | 1.00 | 1.16 | 20.25 |
| imported/sherlock/repeated-class-negation | 2130 | 12608.66 ± 0.8% | not timed | not timed | 10621.59 ± 1.8% | 11.59 ± 0.2% | not timed | not timed | 12615.29 ± 0.5% | | 1.00 | 1.19 | 1088.22 |
| imported/sherlock/ing-suffix | 20547 | 559.64 ± 0.3% | not timed | not timed | 516.49 ± 0.1% | 28.78 ± 0.2% | not timed | not timed | 560.10 ± 0.2% | | 1.00 | 1.08 | 19.45 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1648.92 ± 0.4% | not timed | not timed | 2081.53 ± 0.3% | 20.46 ± 0.2% | not timed | not timed | 1651.44 ± 0.5% | | 1.00 | 0.79 | 80.58 |
| opt/accelerate/whole-line | 239963 | 456.66 ± 0.1% | not timed | not timed | 372.83 ± 0.4% | 92.60 ± 16.5% | not timed | not timed | 456.57 ± 0.4% | | 1.00 | 1.22 | 4.93 |
| opt/accelerate/non-dna | 16745 | 427.23 ± 0.8% | not timed | not timed | 399.48 ± 0.1% | 26.99 ± 20.4% | not timed | not timed | 430.04 ± 0.2% | | 0.99 | 1.07 | 15.83 |
| opt/backtrack/words-english | 40536 | 134.02 ± 0.1% | not timed | not timed | 97.53 ± 0.1% | 19.85 ± 8.3% | not timed | not timed | 133.78 ± 2.3% | | 1.00 | 1.37 | 6.75 |
| opt/fixed-length/too-small-ascii | 0 | 1320.58 ± 0.6% | not timed | not timed | 688.54 ± 1.4% | 79.92 ± 1.0% | not timed | not timed | 1331.89 ± 0.6% | | 0.99 | 1.92 | 16.52 |
| opt/fixed-length/too-big-ascii | 0 | 10282.01 ± 0.4% | not timed | not timed | 5763.75 ± 0.1% | 126.69 ± 0.5% | not timed | not timed | 10329.07 ± 0.5% | | 1.00 | 1.78 | 81.16 |
| opt/fixed-length/go33484-1 | 0 | 1982391.17 ± 0.5% | not timed | not timed | 1103364.15 ± 0.2% | 61524.73 ± 0.4% | not timed | not timed | 1979395.05 ± 0.3% | | 1.00 | 1.80 | 32.22 |
| opt/fixed-length/go33484-2 | 0 | 1983239.97 ± 0.4% | not timed | not timed | 1101519.39 ± 0.1% | 32431.64 ± 1.0% | not timed | not timed | 1975490.02 ± 0.6% | | 1.00 | 1.80 | 61.15 |
| opt/fixed-length/go33484-3 | 0 | 198199.82 ± 0.6% | not timed | not timed | 109940.90 ± 0.1% | 760.91 ± 0.1% | not timed | not timed | 197605.11 ± 1.0% | | 1.00 | 1.80 | 260.48 |
| opt/literal-alt/one-pattern | 1 | 559.75 ± 3.7% | not timed | not timed | 536.74 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 559.42 ± 1.7% | | 1.00 | 1.04 | 1409.64 |
| opt/onepass/fn-predicate | 916 | 382.13 ± 1.8% | not timed | not timed | 341.28 ± 0.3% | 201.68 ± 15.2% | not timed | not timed | 384.39 ± 0.9% | | 0.99 | 1.12 | 1.89 |
| opt/onepass/first-three-words-english | 35128 | 182.56 ± 2.2% | not timed | not timed | 201.30 ± 0.1% | 80.30 ± 6.8% | not timed | not timed | 185.07 ± 10.7% | | 0.99 | 0.91 | 2.27 |
| opt/prefilter/literal-english | 1 | 19498.29 ± 0.5% | not timed | not timed | 19867.25 ± 0.5% | 17500.02 ± 0.5% | not timed | not timed | 19573.32 ± 0.4% | | 1.00 | 0.98 | 1.11 |
| opt/prefilter/literal-casei-english | 1 | 13528.09 ± 0.5% | not timed | not timed | 4300.41 ± 0.2% | 32.61 ± 0.3% | not timed | not timed | 13519.41 ± 0.4% | | 1.00 | 3.15 | 414.79 |
| opt/prefilter/literal-russian | 1 | 21700.91 ± 0.5% | not timed | not timed | 20112.87 ± 0.4% | 3311.58 ± 0.5% | not timed | not timed | 21730.69 ± 0.2% | | 1.00 | 1.08 | 6.55 |
| opt/prefilter/literal-casei-russian | 1 | 8566.75 ± 0.4% | not timed | not timed | 3882.77 ± 0.4% | 31.74 ± 0.3% | not timed | not timed | 8556.86 ± 0.4% | | 1.00 | 2.21 | 269.88 |
| opt/prefilter/rust-functions | 948 | 6774.75 ± 0.2% | not timed | not timed | 8922.58 ± 0.2% | 1867.59 ± 0.5% | not timed | not timed | 6786.29 ± 0.5% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29640834.53 ± 0.1% | not timed | not timed | 21366565.65 ± 0.2% | 50.06 ± 0.2% | not timed | not timed | 29478069.73 ± 0.2% | | 1.01 | 1.39 | 592151.22 |
| opt/reverse-inner/holmes | 2593 | 9710.58 ± 0.7% | not timed | not timed | 9529.80 ± 0.3% | 23.97 ± 1.8% | not timed | not timed | 9767.47 ± 0.6% | | 0.99 | 1.02 | 405.14 |
| opt/reverse-inner/email | 47 | 35433.62 ± 1.5% | not timed | not timed | 44223.23 ± 2.0% | 32.35 ± 0.2% | not timed | not timed | 35800.32 ± 1.8% | | 0.99 | 0.80 | 1095.26 |
| opt/reverse-inner/factored-prefix | 3542 | 591.90 ± 0.7% | not timed | not timed | 595.74 ± 0.2% | 12.49 ± 0.2% | not timed | not timed | 592.46 ± 0.2% | | 1.00 | 0.99 | 47.38 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20333.28 ± 0.2% | not timed | not timed | 612.01 ± 0.3% | 74.78 ± 0.1% | not timed | not timed | 20569.31 ± 0.2% | | 0.99 | 33.22 | 271.92 |
| opt/reverse-inner/no-quadratic-forward | 0 | 672.78 ± 4.7% | not timed | not timed | 287.83 ± 0.1% | 24.81 ± 0.1% | not timed | not timed | 668.27 ± 4.7% | | 1.01 | 2.34 | 27.12 |
| opt/reverse-suffix/holmes | 4073 | 10290.03 ± 0.2% | not timed | not timed | 8439.99 ± 0.2% | 23.97 ± 0.8% | not timed | not timed | 10351.06 ± 0.4% | | 0.99 | 1.22 | 429.37 |
| opt/reverse-suffix/no-quadratic | 0 | 20444.13 ± 0.2% | not timed | not timed | 609.59 ± 0.1% | 74.89 ± 0.1% | not timed | not timed | 20555.97 ± 0.2% | | 0.99 | 33.54 | 272.98 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.59 ± 3.0% | not timed | not timed | 131.59 ± 0.0% | 13.43 ± 14.4% | not timed | not timed | 158.36 ± 1.4% | | 1.01 | 1.21 | 11.88 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.50 ± 10.7% | not timed | not timed | 132.49 ± 0.1% | 12.94 ± 15.4% | not timed | not timed | 160.60 ± 3.5% | | 0.99 | 1.20 | 12.33 |
| reported/i1095-word-repetition/unicode-search | 512 | 203.05 ± 23.4% | not timed | not timed | 0.55 ± 0.2% | 112.23 ± 3.6% | not timed | not timed | 207.68 ± 22.4% | | 0.98 | 371.47 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.08 ± 0.4% | not timed | not timed | 291.74 ± 0.2% | 103.24 ± 0.1% | not timed | not timed | 319.75 ± 0.2% | | 1.00 | 1.10 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10132.51 ± 1.3% | not timed | not timed | 4433.55 ± 0.8% | 11.51 ± 0.1% | not timed | not timed | 10209.07 ± 3.3% | | 0.99 | 2.29 | 880.56 |
| reported/i13-subset-regex/original-unicode | 4094 | 9880.78 ± 5.6% | not timed | not timed | 247.23 ± 3.3% | 11.52 ± 1.1% | not timed | not timed | 10054.56 ± 5.0% | | 0.98 | 39.97 | 858.04 |
| reported/i13-subset-regex/big-ascii | 1955 | 9597.00 ± 2.5% | not timed | not timed | 67.70 ± 3.8% | 9.86 ± 0.1% | not timed | not timed | 9576.51 ± 2.7% | | 1.00 | 141.76 | 973.68 |
| reported/i13-subset-regex/big-unicode | 1955 | 9630.32 ± 5.4% | not timed | not timed | 12.22 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9651.43 ± 3.2% | | 1.00 | 788.16 | 977.28 |
| reported/i13-subset-regex/huge-ascii | 55 | 9021.85 ± 4.2% | not timed | not timed | 10.97 ± 0.0% | 8.76 ± 0.1% | not timed | not timed | 9046.56 ± 4.0% | | 1.00 | 822.24 | 1029.55 |
| reported/i13-subset-regex/huge-unicode | 55 | 8985.85 ± 13.4% | not timed | not timed | 11.03 ± 0.3% | 8.78 ± 0.1% | not timed | not timed | 9081.41 ± 35.1% | | 0.99 | 814.44 | 1023.48 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 6.07 ± 0.1% | not timed | not timed | 11.03 ± 0.1% | 8.76 ± 1.3% | not timed | not timed | 6.05 ± 0.1% | | 1.00 | 0.55 | 0.69 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 6.05 ± 0.1% | not timed | not timed | 10.97 ± 0.4% | 8.77 ± 0.3% | not timed | not timed | 6.04 ± 0.1% | | 1.00 | 0.55 | 0.69 |
| reported/i787-keywords/ascii | 5674 | 480.05 ± 0.2% | not timed | not timed | 104.35 ± 0.2% | 6.50 ± 0.3% | not timed | not timed | 479.76 ± 0.4% | | 1.00 | 4.60 | 73.83 |
| reported/i787-keywords/opt-ascii | 5674 | 481.50 ± 0.5% | not timed | not timed | 272.99 ± 0.2% | 10.27 ± 0.3% | not timed | not timed | 481.97 ± 0.4% | | 1.00 | 1.76 | 46.88 |
| slow/quadratic-regex-1x | 100 | 7.13 ± 0.7% | not timed | not timed | 4.97 ± 0.1% | 0.05 ± 0.1% | not timed | not timed | 7.08 ± 0.5% | | 1.01 | 1.44 | 144.80 |
| slow/quadratic-regex-2x | 199 | 3.42 ± 0.3% | not timed | not timed | 2.74 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.40 ± 0.2% | | 1.01 | 1.25 | 270.24 |
| slow/quadratic-haystack-1x | 100 | 22.54 ± 6.4% | not timed | not timed | 10.07 ± 0.3% | 1.01 ± 15.2% | not timed | not timed | 22.61 ± 1.8% | | 1.00 | 2.24 | 22.38 |
| slow/quadratic-haystack-2x | 200 | 20.12 ± 2.0% | not timed | not timed | 5.54 ± 0.1% | 0.54 ± 13.2% | not timed | not timed | 20.13 ± 0.6% | | 1.00 | 3.63 | 36.98 |
| unicode/codepoints/any-one | 1112064 | 293.31 ± 0.5% | not timed | not timed | 173.64 ± 0.1% | 18.50 ± 1.5% | not timed | not timed | 293.01 ± 0.3% | | 1.00 | 1.69 | 15.85 |
| unicode/codepoints/any-all | 4382592 | 291.12 ± 0.4% | not timed | not timed | 246.35 ± 0.1% | 115.32 ± 0.1% | not timed | not timed | 291.18 ± 0.2% | | 1.00 | 1.18 | 2.52 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.72 ± 1.3% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 602.94 ± 0.5% | not timed | not timed | 615.36 ± 0.0% | 134.90 ± 0.2% | not timed | not timed | 603.10 ± 0.6% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 45.31 ± 0.3% | not timed | not timed | 38.70 ± 0.1% | 3.94 ± 1.3% | not timed | not timed | 45.30 ± 0.4% | | 1.00 | 1.17 | 11.50 |
| unicode/overlapping-words/english | 6156 | 26.42 ± 3.4% | not timed | not timed | 6.11 ± 0.3% | 2.35 ± 0.2% | not timed | not timed | 26.10 ± 3.7% | | 1.01 | 4.32 | 11.25 |
| unicode/overlapping-words/russian | 5710 | 12.97 ± 6.8% | not timed | not timed | 5.37 ± 0.2% | 6.23 ± 10.9% | not timed | not timed | 12.78 ± 0.7% | | 1.02 | 2.42 | 2.08 |
| unicode/word/boundary-any-english | 450561 | 124.79 ± 3.3% | not timed | not timed | 80.71 ± 0.2% | 11.75 ± 15.6% | not timed | not timed | 126.19 ± 1.2% | | 0.99 | 1.55 | 10.62 |
| unicode/word/boundary-long-english | 3466 | 605.93 ± 0.4% | not timed | not timed | 605.65 ± 0.2% | 31.41 ± 1.0% | not timed | not timed | 608.62 ± 1.7% | | 1.00 | 1.00 | 19.29 |
| unicode/word/around-holmes-english | 27 | 18130.14 ± 0.3% | not timed | not timed | 19593.38 ± 0.6% | 22.27 ± 0.5% | not timed | not timed | 18085.81 ± 0.4% | | 1.00 | 0.93 | 814.03 |
| wild/bibleref/long | 874 | 567.02 ± 0.3% | not timed | not timed | 583.63 ± 0.2% | 6.29 ± 1.5% | not timed | not timed | 566.02 ± 0.3% | | 1.00 | 0.97 | 90.14 |
| wild/bibleref/short | 30 | 29.40 ± 1.7% | not timed | not timed | 32.48 ± 0.2% | 14.40 ± 10.1% | not timed | not timed | 29.66 ± 2.3% | | 0.99 | 0.91 | 2.04 |
| wild/bibleref/line | 874 | 395.92 ± 0.2% | not timed | not timed | 222.35 ± 0.1% | 9.05 ± 8.3% | not timed | not timed | 395.07 ± 1.8% | | 1.00 | 1.78 | 43.73 |
| wild/caddy/caddy | 6 | 418.42 ± 6.0% | not timed | not timed | 249.47 ± 0.3% | 68.21 ± 17.7% | not timed | not timed | 418.36 ± 1.1% | | 1.00 | 1.68 | 6.13 |
| wild/dot-star-capture/rust-src-tools | 6 | 1052.64 ± 0.3% | not timed | not timed | 349.63 ± 0.1% | 12.97 ± 4.4% | not timed | not timed | 1054.54 ± 0.6% | | 1.00 | 3.01 | 81.17 |
| wild/ruff/noqa | 84 | 442.89 ± 0.2% | not timed | not timed | 475.69 ± 0.1% | 19.55 ± 2.8% | not timed | not timed | 443.23 ± 0.1% | | 1.00 | 0.93 | 22.66 |
| wild/ruff/unnecessary-coding-comment | 16 | 978.28 ± 0.5% | not timed | not timed | 698.88 ± 0.1% | 131.81 ± 10.5% | not timed | not timed | 976.98 ± 0.5% | | 1.00 | 1.40 | 7.42 |
| wild/ruff/string-quote-prefix | 2972 | 1410.44 ± 0.8% | not timed | not timed | 498.41 ± 0.1% | 312.26 ± 25.1% | not timed | not timed | 1415.13 ± 0.7% | | 1.00 | 2.83 | 4.52 |
| wild/ruff/space-around-operator | 1224378 | 225.81 ± 2.1% | not timed | not timed | 188.71 ± 0.1% | 18.20 ± 2.1% | not timed | not timed | 226.03 ± 1.6% | | 1.00 | 1.20 | 12.41 |
| wild/ruff/shebang | 282 | 1019.66 ± 0.5% | not timed | not timed | 325.80 ± 0.1% | 120.16 ± 9.7% | not timed | not timed | 1020.63 ± 0.4% | | 1.00 | 3.13 | 8.49 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13426.64 ± 0.9% | not timed | not timed | 13724.06 ± 0.5% | 6833.69 ± 1.0% | not timed | not timed | 13392.46 ± 0.5% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12767.40 ± 0.2% | not timed | not timed | 13303.15 ± 0.3% | 6315.26 ± 0.4% | not timed | not timed | 12744.41 ± 0.2% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12542.35 ± 8.0% | not timed | not timed | 13367.94 ± 13.8% | 6068.29 ± 32.8% | not timed | not timed | 12489.14 ± 13.4% | | 1.00 | 0.94 | 2.07 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9661.40 ± 0.4% | not timed | not timed | 13458.59 ± 0.3% | 6689.06 ± 0.5% | not timed | not timed | 9662.48 ± 0.4% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 455.45 ± 0.7% | not timed | not timed | 64.46 ± 0.2% | 2.21 ± 0.6% | not timed | not timed | 455.97 ± 0.7% | | 1.00 | 7.07 | 206.01 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.8% | not timed | not timed | 0.01 ± 0.4% | 0.01 ± 21.3% | not timed | not timed | 0.03 ± 2.3% | | 0.99 | 3.05 | 4.08 |
| dictionary/compile/english-15 | 1 | 0.35 ± 28.9% | not timed | not timed | 0.07 ± 0.7% | 0.10 ± 11.8% | not timed | not timed | 0.35 ± 0.6% | | 1.00 | 5.18 | 3.38 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 3.8% | not timed | not timed | 0.02 ± 1.2% | 34.39 ± 3.9% | not timed | not timed | 0.23 ± 16.4% | | 1.00 | 12.56 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.82 ± 2.8% | not timed | not timed | 11.45 ± 0.7% | 50.64 ± 20.4% | not timed | not timed | 47.70 ± 2.5% | | 1.00 | 4.18 | 0.94 |
| reported/i787-keywords/compile | 1 | 36.71 ± 5.0% | not timed | not timed | 2.12 ± 0.8% | 16.45 ± 35.2% | not timed | not timed | 36.74 ± 5.7% | | 1.00 | 17.30 | 2.23 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 423.03 ± 2.4% | not timed | not timed | 119.95 ± 0.2% | 566.22 ± 14.0% | not timed | not timed | 428.56 ± 14.2% | | 0.99 | 3.53 | 0.75 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 49.32 ± 2.1% | not timed | not timed | 4.11 ± 0.9% | 42.99 ± 19.8% | not timed | not timed | 49.73 ± 10.7% | | 0.99 | 12.01 | 1.15 |
| unicode/compile/one-letter | 53 | 6.59 ± 14.6% | not timed | not timed | 4.49 ± 0.7% | 63.23 ± 4.9% | not timed | not timed | 6.68 ± 14.8% | | 0.99 | 1.47 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.02 ± 14.9% | not timed | not timed | 0.10 ± 1.0% | 63.74 ± 10.0% | not timed | not timed | 1.05 ± 3.5% | | 0.97 | 10.50 | 0.0160 |
| unicode/compile/fifty-letters-ascii | 1 | 242.32 ± 5.8% | not timed | not timed | 52.29 ± 0.3% | 193.71 ± 25.6% | not timed | not timed | 246.59 ± 3.8% | | 0.98 | 4.63 | 1.25 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 365.26 ± 4.7% | not timed | not timed | 46.41 ± 0.4% | 663.53 ± 29.8% | not timed | not timed | 370.62 ± 28.4% | | 0.99 | 7.87 | 0.55 |
| unicode/compile/match-every-line-ascii | 4 | 671.93 ± 8.9% | not timed | not timed | 143.44 ± 0.2% | 652.65 ± 26.3% | not timed | not timed | 681.28 ± 15.8% | | 0.99 | 4.68 | 1.03 |
| unicode/compile/negated-class-matches-codepoint | 1 | 321.18 ± 5.0% | not timed | not timed | 50.37 ± 0.1% | 1241.09 ± 5.5% | not timed | not timed | 334.26 ± 6.9% | | 0.96 | 6.38 | 0.26 |
| wild/bibleref/compile | 3 | 5.91 ± 4.5% | not timed | not timed | 1.91 ± 1.0% | 30.57 ± 21.1% | not timed | not timed | 5.98 ± 26.4% | | 0.99 | 3.09 | 0.19 |
| wild/url/compile | 1 | 0.55 ± 15.3% | not timed | not timed | 0.14 ± 0.3% | 0.43 ± 26.1% | not timed | not timed | 0.56 ± 18.9% | | 0.99 | 3.88 | 1.27 |

