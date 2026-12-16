# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 19633.55 ± 2.8% | 10695.59 ± 0.5% | 29.16 ± 0.7% | 18201.50 ± 2.2% | 9188.22 ± 10.0% | 16.56 ± 0.2% | 85.92 ± 0.2% | 19451.46 ± 3.0% | 1.84 | 1.01 | 1.08 | 2.14 |
| literal: a word that is not there | 0 | 21762.18 ± 2.6% | 9759.36 ± 1.2% | 29.25 ± 0.4% | 19702.17 ± 3.7% | 28963.83 ± 1.1% | 16.17 ± 0.1% | 81.80 ± 0.4% | 21600.37 ± 1.2% | 2.23 | 1.01 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6423.81 ± 0.5% | 1773.99 ± 0.2% | 15.69 ± 0.3% | 3948.36 ± 0.3% | 21.83 ± 0.0% | 5.06 ± 0.1% | 6.64 ± 0.4% | 6437.20 ± 0.5% | 3.62 | 1.00 | 1.63 | 294.21 |
| literal: a word in any case | 217 | 14215.01 ± 0.4% | 1902.13 ± 0.2% | 21.91 ± 0.2% | 3965.11 ± 0.2% | 38.05 ± 1.4% | refused | differs | 14250.68 ± 1.1% | 7.47 | 1.00 | 3.59 | 373.62 |
| literal: an href attribute | 33 | 15601.29 ± 0.4% | 610.92 ± 0.6% | 27.26 ± 0.2% | 17064.13 ± 1.8% | 2251.53 ± 0.8% | 12.22 ± 0.1% | 75.07 ± 0.4% | 15602.04 ± 0.4% | 25.54 | 1.00 | 0.91 | 6.93 |
| literal: a word, second text | 123 | 19918.29 ± 2.9% | 4523.33 ± 0.4% | 28.84 ± 0.1% | 18482.36 ± 2.5% | 7816.51 ± 4.7% | 19.68 ± 0.6% | 68.87 ± 0.2% | 19855.51 ± 1.2% | 4.40 | 1.00 | 1.08 | 2.55 |
| class: two capitalized words | 1331 | 1151.71 ± 0.4% | 602.79 ± 0.3% | 27.22 ± 0.3% | 585.27 ± 0.1% | 40.66 ± 8.4% | 14.06 ± 0.1% | 68.31 ± 0.2% | 1149.34 ± 0.3% | 1.91 | 1.00 | 1.97 | 28.32 |
| class: a word that ends in ing | 3399 | 576.12 ± 0.4% | 575.80 ± 0.3% | 18.66 ± 0.1% | 547.78 ± 1.3% | 29.62 ± 10.5% | 8.02 ± 0.1% | 18.19 ± 0.3% | 575.24 ± 0.5% | 1.00 | 1.00 | 1.05 | 19.45 |
| class: a word in capitals | 2332 | 1535.53 ± 0.3% | 605.79 ± 0.6% | 28.72 ± 0.3% | 572.49 ± 0.1% | 43.55 ± 2.9% | 16.67 ± 0.3% | 83.14 ± 0.5% | 1534.63 ± 0.3% | 2.53 | 1.00 | 2.68 | 35.26 |
| class: a number | 8288 | 2578.70 ± 0.4% | 847.28 ± 0.1% | 28.30 ± 0.3% | 1716.14 ± 0.2% | 38.80 ± 15.4% | 0.50 ± 0.6% | 56.76 ± 0.2% | 2589.61 ± 0.6% | 3.04 | 1.00 | 1.50 | 66.46 |
| class: two capitalized words, second text | 5359 | 522.48 ± 0.2% | 528.21 ± 0.5% | 24.58 ± 0.1% | 485.44 ± 0.0% | 34.40 ± 14.4% | 16.69 ± 0.4% | 63.51 ± 0.3% | 520.21 ± 0.3% | 0.99 | 1.00 | 1.08 | 15.19 |
| other: a word between two words | 6104 | 781.58 ± 0.4% | 600.92 ± 0.1% | 24.61 ± 0.1% | 736.92 ± 0.2% | 108.63 ± 20.4% | 10.59 ± 0.1% | 69.16 ± 0.3% | 780.69 ± 0.3% | 1.30 | 1.00 | 1.06 | 7.19 |
| other: a number before a unit, second text | 1481 | 6172.10 ± 1.1% | 1132.48 ± 0.4% | 27.46 ± 0.4% | 5664.57 ± 1.0% | 40.60 ± 0.1% | 17.83 ± 0.2% | 66.76 ± 0.2% | 6130.08 ± 1.0% | 5.45 | 1.01 | 1.09 | 152.02 |
| other: a heading's start tag | 110 | 14026.29 ± 1.4% | 742.37 ± 0.3% | 28.41 ± 0.1% | 1709.75 ± 0.5% | 1564.93 ± 2.2% | 15.04 ± 0.6% | 88.35 ± 0.2% | 13974.42 ± 1.2% | 18.89 | 1.00 | 8.20 | 8.96 |
| other: a whole word | 217 | 16041.20 ± 2.9% | 596.14 ± 0.6% | 29.37 ± 0.2% | 14561.74 ± 1.6% | 49.41 ± 0.3% | 12.78 ± 0.2% | 55.37 ± 0.6% | 16117.62 ± 1.5% | 26.91 | 1.00 | 1.10 | 324.66 |
| other: a line's first word, second text | 3716 | 2597.95 ± 0.6% | 592.49 ± 0.4% | 31.35 ± 0.3% | 1718.31 ± 0.3% | 62.22 ± 11.1% | refused | refused | 2600.17 ± 1.4% | 4.38 | 1.00 | 1.51 | 41.75 |
| other: fourteen octets before an x | 87 | 21698.69 ± 1.0% | 232.09 ± 0.4% | 7.53 ± 0.2% | 4009.64 ± 1.8% | 10.64 ± 0.1% | differs | 17.69 ± 0.2% | 21539.93 ± 7.9% | 93.49 | 1.01 | 5.41 | 2039.90 |
| other: a Greek word | 21815 | 529.98 ± 0.3% | 424.82 ± 0.1% | 38.78 ± 0.1% | 289.85 ± 0.1% | 49.09 ± 11.4% | differs | refused | 529.73 ± 0.4% | 1.25 | 1.00 | 1.83 | 10.80 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.59 ± 0.4% | 29.60 ± 0.4% | 1.01 ± 0.2% | 19.69 ± 0.5% | 2.77 ± 1.4% | differs | 4.00 ± 0.4% | 29.58 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.70 |
| a UUID | 32895 | 24.82 ± 0.2% | 24.65 ± 0.2% | 0.83 ± 0.2% | 15.13 ± 0.6% | 3.11 ± 0.7% | 0.72 ± 0.4% | 3.59 ± 0.3% | 24.68 ± 0.2% | 1.01 | 1.01 | 1.64 | 7.99 |
| an IPv4 address | 33176 | 39.05 ± 0.1% | 39.07 ± 0.2% | 2.31 ± 0.1% | 29.00 ± 0.8% | 6.68 ± 0.4% | differs | 4.16 ± 0.3% | 39.00 ± 0.2% | 1.00 | 1.00 | 1.35 | 5.85 |
| a date and time | 32954 | 34.09 ± 0.1% | 34.31 ± 0.1% | 1.61 ± 0.1% | 21.15 ± 0.1% | 7.04 ± 0.2% | 1.20 ± 0.2% | 7.03 ± 0.3% | 34.11 ± 0.2% | 0.99 | 1.00 | 1.61 | 4.84 |
| a field path | 32606 | 33.01 ± 0.3% | 33.03 ± 0.2% | 1.14 ± 0.1% | 23.03 ± 0.4% | 3.50 ± 0.7% | differs | 2.89 ± 0.6% | 32.98 ± 0.5% | 1.00 | 1.00 | 1.43 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.11 ± 0.4% | 11.07 ± 0.2% | 11.12 ± 0.4% | 11.44 ± 0.1% | 4.97 ± 1.9% | 0.91 ± 0.2% | none | 11.16 ± 0.3% | 1.00 | 1.00 | 0.97 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 219.03 ± 1.2% | 217.79 ± 1.2% | 266.42 ± 1.0% | 86.77 ± 0.1% | 219.58 ± 1.7% | 469.35 ± 0.3% | 3727.52 ± 2.7% | 219.56 ± 1.3% | 1.01 | 1.00 | 2.52 | 1.00 |
| a UUID | 62 | 153.41 ± 0.4% | 153.39 ± 0.3% | 175.70 ± 0.3% | 45.99 ± 0.7% | 97.99 ± 1.8% | 174.59 ± 1.3% | 4462.71 ± 0.5% | 152.97 ± 1.0% | 1.00 | 1.00 | 3.34 | 1.57 |
| an IPv4 address | 29 | 397.87 ± 0.4% | 398.09 ± 0.3% | 578.38 ± 0.6% | 76.45 ± 0.7% | 128.99 ± 2.3% | 282.22 ± 1.2% | 7588.56 ± 0.3% | 397.95 ± 0.4% | 1.00 | 1.00 | 5.20 | 3.08 |
| a date and time | 56 | 272.93 ± 0.1% | 273.22 ± 0.1% | 347.75 ± 0.3% | 72.61 ± 1.1% | 135.19 ± 1.8% | 310.97 ± 1.1% | 4909.36 ± 0.7% | 273.20 ± 0.1% | 1.00 | 1.00 | 3.76 | 2.02 |
| a field path | 39 | 225.85 ± 0.3% | 226.34 ± 0.5% | 276.22 ± 0.4% | 79.50 ± 0.3% | 204.11 ± 2.4% | 475.78 ± 1.2% | 4803.04 ± 0.3% | 226.10 ± 0.6% | 1.00 | 1.00 | 2.84 | 1.11 |
| literal: a word | 7 | 535.07 ± 0.5% | 568.15 ± 0.7% | 1022.44 ± 0.7% | 503.90 ± 1.3% | 625.20 ± 2.9% | 903.17 ± 0.7% | 29527.69 ± 0.4% | 535.02 ± 0.4% | 0.94 | 1.00 | 1.06 | 0.86 |
| literal: a word that is not there | 8 | 509.87 ± 0.2% | 544.21 ± 0.2% | 949.66 ± 0.7% | 461.82 ± 0.1% | 603.30 ± 1.7% | 853.83 ± 0.4% | 28431.40 ± 0.2% | 509.73 ± 0.4% | 0.94 | 1.00 | 1.10 | 0.85 |
| literal: one of four words | 26 | 220.49 ± 0.5% | 336.49 ± 0.5% | 460.06 ± 1.0% | 49.43 ± 0.4% | 239.85 ± 3.7% | 346.78 ± 0.3% | 15439.06 ± 0.4% | 220.42 ± 0.2% | 0.66 | 1.00 | 4.46 | 0.92 |
| literal: a word in any case | 11 | 412.45 ± 0.3% | 437.11 ± 0.4% | 664.83 ± 0.5% | 15.39 ± 0.7% | 648.84 ± 3.9% | refused | 22994.55 ± 0.4% | 412.39 ± 0.5% | 0.94 | 1.00 | 26.80 | 0.64 |
| literal: an href attribute | 12 | 288.77 ± 0.5% | 297.05 ± 0.8% | 391.56 ± 1.0% | 45.07 ± 0.5% | 495.36 ± 1.5% | 737.65 ± 1.0% | 21509.20 ± 0.3% | 289.31 ± 0.8% | 0.97 | 1.00 | 6.41 | 0.58 |
| literal: a word, second text | 10 | 467.49 ± 0.3% | 505.11 ± 0.5% | 837.84 ± 0.2% | 420.68 ± 1.8% | 533.26 ± 1.8% | 764.94 ± 0.3% | 26449.40 ± 0.2% | 467.66 ± 0.3% | 0.93 | 1.00 | 1.11 | 0.88 |
| class: two capitalized words | 23 | 406.28 ± 0.1% | 436.41 ± 0.2% | 659.31 ± 0.1% | 100.01 ± 1.2% | 501.15 ± 1.2% | 752.27 ± 0.5% | 6327.38 ± 0.3% | 406.29 ± 0.1% | 0.93 | 1.00 | 4.06 | 0.81 |
| class: a word that ends in ing | 9 | 488.57 ± 0.2% | 551.39 ± 0.3% | 997.72 ± 0.1% | 132.59 ± 0.5% | 754.00 ± 1.6% | 1063.22 ± 0.9% | 15649.99 ± 0.1% | 487.91 ± 0.1% | 0.89 | 1.00 | 3.68 | 0.65 |
| class: a word in capitals | 16 | 460.94 ± 0.9% | 502.34 ± 0.3% | 867.82 ± 0.1% | 133.78 ± 0.5% | 755.53 ± 1.4% | 989.88 ± 0.9% | 8316.81 ± 0.2% | 460.88 ± 0.2% | 0.92 | 1.00 | 3.45 | 0.61 |
| class: a number | 6 | 575.84 ± 0.2% | 640.33 ± 0.3% | 1315.45 ± 0.1% | 42.10 ± 0.9% | 1401.02 ± 0.8% | 1859.19 ± 0.6% | 22371.44 ± 0.1% | 575.51 ± 0.2% | 0.90 | 1.00 | 13.68 | 0.41 |
| class: two capitalized words, second text | 23 | 406.00 ± 0.2% | 436.19 ± 0.3% | 658.47 ± 0.2% | 100.96 ± 3.3% | 501.37 ± 0.7% | 746.09 ± 0.4% | 6330.63 ± 0.1% | 406.18 ± 0.3% | 0.93 | 1.00 | 4.02 | 0.81 |
| other: a word between two words | 13 | 464.00 ± 0.3% | 479.78 ± 0.2% | 764.05 ± 0.2% | 134.74 ± 1.1% | 506.72 ± 1.3% | 803.25 ± 0.3% | 14513.57 ± 0.1% | 463.36 ± 0.3% | 0.97 | 1.00 | 3.44 | 0.92 |
| other: a number before a unit, second text | 15 | 371.11 ± 0.8% | 410.66 ± 1.1% | 618.55 ± 1.1% | 39.45 ± 0.2% | 636.59 ± 0.4% | 885.22 ± 0.3% | 15125.00 ± 0.1% | 369.46 ± 0.5% | 0.90 | 1.00 | 9.41 | 0.58 |
| other: a heading's start tag | 13 | 305.33 ± 0.3% | 310.59 ± 0.6% | 413.96 ± 0.3% | 43.03 ± 0.5% | 630.70 ± 0.9% | 857.16 ± 1.0% | 17914.85 ± 0.1% | 305.24 ± 0.4% | 0.98 | 1.00 | 7.10 | 0.48 |
| other: a whole word | 11 | 483.85 ± 0.3% | 510.98 ± 0.2% | 849.84 ± 0.2% | 120.58 ± 0.3% | 562.93 ± 1.0% | 812.65 ± 1.0% | 26316.87 ± 0.4% | 483.81 ± 0.1% | 0.95 | 1.00 | 4.01 | 0.86 |
| other: a line's first word, second text | 17 | 469.67 ± 0.5% | 499.57 ± 0.2% | 837.65 ± 0.3% | 129.07 ± 0.2% | 710.94 ± 1.4% | refused | refused | 470.38 ± 1.1% | 0.94 | 1.00 | 3.64 | 0.66 |
| other: fourteen octets before an x | 16 | 100.22 ± 0.4% | 142.37 ± 0.6% | 164.88 ± 0.4% | 15.13 ± 0.3% | 452.00 ± 8.2% | 399.21 ± 0.3% | 12710.66 ± 0.1% | 100.13 ± 0.9% | 0.70 | 1.00 | 6.62 | 0.22 |
| other: a Greek word | 8 | 405.44 ± 0.5% | 542.22 ± 1.1% | 1023.85 ± 1.5% | 58.77 ± 1.0% | 1387.19 ± 1.0% | 1793.16 ± 0.7% | refused | 405.47 ± 0.5% | 0.75 | 1.00 | 6.90 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 16987.55 ± 1.4% | not timed | not timed | 15806.83 ± 1.1% | 2119.10 ± 25.1% | not timed | not timed | 16890.95 ± 1.1% | | 1.01 | 1.07 | 8.02 |
| 01-literal/sherlock-casei-en | 522 | 11809.69 ± 3.2% | not timed | not timed | 3594.28 ± 0.5% | 32.47 ± 10.1% | not timed | not timed | 11817.17 ± 0.9% | | 1.00 | 3.29 | 363.66 |
| 01-literal/sherlock-ru | 724 | 17954.00 ± 1.8% | not timed | not timed | 17096.22 ± 1.3% | 1367.67 ± 15.7% | not timed | not timed | 17948.84 ± 0.7% | | 1.00 | 1.05 | 13.13 |
| 01-literal/sherlock-casei-ru | 746 | 6164.56 ± 0.1% | not timed | not timed | 3326.54 ± 0.1% | 31.41 ± 0.6% | not timed | not timed | 6164.77 ± 0.2% | | 1.00 | 1.85 | 196.26 |
| 01-literal/sherlock-zh | 30 | 17901.51 ± 2.0% | not timed | not timed | 18449.88 ± 2.0% | 2540.18 ± 15.3% | not timed | not timed | 17907.19 ± 1.4% | | 1.00 | 0.97 | 7.05 |
| 02-literal-alternate/sherlock-en | 714 | 6083.53 ± 0.3% | not timed | not timed | 3931.29 ± 0.3% | 16.63 ± 0.2% | not timed | not timed | 6078.85 ± 0.4% | | 1.00 | 1.55 | 365.72 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1971.53 ± 1.1% | not timed | not timed | 698.08 ± 0.4% | 10.93 ± 0.1% | not timed | not timed | 1979.81 ± 1.0% | | 1.00 | 2.82 | 180.43 |
| 02-literal-alternate/sherlock-ru | 899 | 5547.63 ± 0.0% | not timed | not timed | 3245.86 ± 0.1% | 22.68 ± 0.2% | not timed | not timed | 5557.10 ± 0.2% | | 1.00 | 1.71 | 244.65 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2053.89 ± 0.6% | not timed | not timed | 1232.19 ± 0.5% | 9.14 ± 0.2% | not timed | not timed | 2056.12 ± 0.5% | | 1.00 | 1.67 | 224.73 |
| 02-literal-alternate/sherlock-zh | 207 | 7298.07 ± 0.2% | not timed | not timed | 4162.58 ± 0.1% | 31.49 ± 0.1% | not timed | not timed | 7286.61 ± 0.2% | | 1.00 | 1.75 | 231.72 |
| 03-date/ascii | 111817 | 132.39 ± 1.3% | not timed | not timed | 96.70 ± 0.2% | 0.20 ± 3.9% | not timed | not timed | 133.12 ± 0.5% | | 0.99 | 1.37 | 652.05 |
| 04-ruff-noqa/real | 84 | 444.19 ± 0.1% | not timed | not timed | 460.19 ± 0.4% | 19.51 ± 1.5% | not timed | not timed | 443.94 ± 0.1% | | 1.00 | 0.97 | 22.77 |
| 04-ruff-noqa/tweaked | 44 | 842.91 ± 0.1% | not timed | not timed | 454.05 ± 0.1% | 367.64 ± 0.9% | not timed | not timed | 842.53 ± 0.2% | | 1.00 | 1.86 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.54 ± 2.0% | not timed | not timed | 4.92 ± 0.4% | 0.21 ± 2.7% | not timed | not timed | 5.55 ± 0.5% | | 1.00 | 1.13 | 26.97 |
| 06-cloud-flare-redos/original | 107 | 442.92 ± 0.1% | not timed | not timed | 215.50 ± 0.2% | 24.90 ± 0.2% | not timed | not timed | 443.13 ± 0.1% | | 1.00 | 2.06 | 17.78 |
| 06-cloud-flare-redos/simplified-short | 102 | 443.56 ± 0.1% | not timed | not timed | 227.69 ± 0.3% | 26.73 ± 0.3% | not timed | not timed | 443.25 ± 0.1% | | 1.00 | 1.95 | 16.59 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.66 ± 0.2% | not timed | not timed | 256.51 ± 0.1% | 28.95 ± 0.2% | not timed | not timed | 627.80 ± 0.1% | | 1.00 | 2.45 | 21.68 |
| 07-unicode-character-data/parse-line | 558784 | 236.21 ± 0.3% | not timed | not timed | 173.32 ± 0.1% | 43.44 ± 6.0% | not timed | not timed | 237.25 ± 2.5% | | 1.00 | 1.36 | 5.44 |
| 08-words/all-english | 56691 | 123.90 ± 0.7% | not timed | not timed | 82.83 ± 0.1% | 11.94 ± 1.5% | not timed | not timed | 124.63 ± 0.2% | | 0.99 | 1.50 | 10.37 |
| 08-words/long-english | 839 | 615.69 ± 0.8% | not timed | not timed | 596.16 ± 0.2% | 32.60 ± 9.7% | not timed | not timed | 616.98 ± 1.1% | | 1.00 | 1.03 | 18.88 |
| 09-aws-keys/full | 0 | 1001.91 ± 0.2% | not timed | not timed | 461.26 ± 0.3% | 64.87 ± 3.4% | not timed | not timed | 1000.92 ± 0.2% | | 1.00 | 2.17 | 15.44 |
| 09-aws-keys/quick | 0 | 960.48 ± 0.1% | not timed | not timed | 985.35 ± 0.4% | 425.35 ± 1.5% | not timed | not timed | 961.11 ± 0.2% | | 1.00 | 0.97 | 2.26 |
| 10-bounded-repeat/letters-en | 1833 | 583.49 ± 2.8% | not timed | not timed | 516.47 ± 0.7% | 19.50 ± 0.1% | not timed | not timed | 577.75 ± 1.6% | | 1.01 | 1.13 | 29.93 |
| 10-bounded-repeat/letters-ru | 3475 | 505.00 ± 1.1% | not timed | not timed | 480.46 ± 0.2% | 22.00 ± 11.3% | not timed | not timed | 504.98 ± 1.7% | | 1.00 | 1.05 | 22.95 |
| 10-bounded-repeat/context | 53 | 107.15 ± 2.2% | not timed | not timed | 65.80 ± 0.6% | 19.80 ± 0.1% | not timed | not timed | 107.93 ± 1.9% | | 0.99 | 1.63 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 637.30 ± 8.0% | not timed | not timed | 616.94 ± 0.1% | 36.63 ± 0.2% | not timed | not timed | 640.55 ± 8.5% | | 0.99 | 1.03 | 17.40 |
| 11-unstructured-to-json/extract | 600 | 89.43 ± 0.4% | not timed | not timed | 77.02 ± 0.5% | 48.79 ± 0.3% | not timed | not timed | 90.02 ± 0.4% | | 0.99 | 1.16 | 1.83 |
| 12-dictionary/single | 1 | 561.40 ± 1.8% | not timed | not timed | 559.08 ± 0.1% | 0.41 ± 0.1% | not timed | not timed | 560.51 ± 1.6% | | 1.00 | 1.00 | 1379.72 |
| 14-quadratic/1x | 100 | 22.47 ± 2.0% | not timed | not timed | 9.99 ± 0.6% | 0.97 ± 3.2% | not timed | not timed | 22.45 ± 1.6% | | 1.00 | 2.25 | 23.17 |
| 14-quadratic/2x | 200 | 20.05 ± 1.0% | not timed | not timed | 5.54 ± 0.4% | 0.53 ± 1.7% | not timed | not timed | 20.13 ± 0.5% | | 1.00 | 3.62 | 37.57 |
| 14-quadratic/10x | 1000 | 12.42 ± 0.3% | not timed | not timed | 1.21 ± 0.3% | 0.12 ± 1.6% | not timed | not timed | 12.41 ± 0.2% | | 1.00 | 10.25 | 107.54 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 1.8% | not timed | not timed | 0.34 ± 0.2% | 0.55 ± 1.8% | not timed | not timed | 1.11 ± 1.9% | | 1.00 | 3.23 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 104.65 ± 1.0% | not timed | not timed | 13.70 ± 0.3% | 139.94 ± 1.8% | not timed | not timed | 104.63 ± 1.3% | | 1.00 | 7.64 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 14.63 ± 0.6% | not timed | not timed | 2.50 ± 0.8% | 6.45 ± 2.4% | not timed | not timed | 14.58 ± 1.9% | | 1.00 | 5.84 | 2.27 |
| 07-unicode-character-data/compile | 1 | 117.15 ± 1.3% | not timed | not timed | 25.99 ± 0.3% | 35.68 ± 1.6% | not timed | not timed | 116.86 ± 0.5% | | 1.00 | 4.51 | 3.28 |
| 09-aws-keys/compile-full | 1 | 54.27 ± 1.6% | not timed | not timed | 8.26 ± 0.5% | 23.25 ± 2.6% | not timed | not timed | 54.09 ± 0.5% | | 1.00 | 6.57 | 2.33 |
| 09-aws-keys/compile-quick | 1 | 183.83 ± 1.1% | not timed | not timed | 46.87 ± 0.4% | 133.33 ± 2.2% | not timed | not timed | 183.80 ± 0.9% | | 1.00 | 3.92 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 63.95 ± 2.0% | not timed | not timed | 11.14 ± 0.3% | 15.72 ± 2.6% | not timed | not timed | 64.14 ± 0.5% | | 1.00 | 5.74 | 4.07 |
| 10-bounded-repeat/compile-capitals | 1 | 78.11 ± 1.8% | not timed | not timed | 8.06 ± 0.3% | 23.43 ± 5.1% | not timed | not timed | 78.84 ± 1.7% | | 0.99 | 9.69 | 3.33 |
| 11-unstructured-to-json/compile | 1 | 180.81 ± 1.4% | not timed | not timed | 40.67 ± 0.6% | 67.66 ± 2.1% | not timed | not timed | 181.43 ± 0.5% | | 1.00 | 4.45 | 2.67 |
| 12-dictionary/compile-single | 1 | 0.35 ± 2.4% | not timed | not timed | 0.07 ± 0.9% | 0.10 ± 12.5% | not timed | not timed | 0.35 ± 1.9% | | 1.00 | 4.98 | 3.63 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.65 ± 2.0% | not timed | not timed | 6.47 ± 0.1% | 0.56 ± 21.2% | not timed | not timed | 7.65 ± 4.9% | | 1.00 | 1.18 | 13.73 |
| dictionary/search/english-10 | 690 | 419.32 ± 7.6% | not timed | not timed | 164.63 ± 1.2% | 0.00 ± 0.9% | not timed | not timed | 426.64 ± 7.0% | | 0.98 | 2.55 | 161605.08 |
| dictionary/search/english-15 | 15 | 560.39 ± 1.3% | not timed | not timed | 555.44 ± 0.3% | 0.37 ± 0.6% | not timed | not timed | 561.67 ± 1.7% | | 1.00 | 1.01 | 1524.88 |
| folly/awyer-inn-busted | 1 | 21098.66 ± 0.1% | not timed | not timed | 141.97 ± 0.1% | 43.78 ± 0.2% | not timed | not timed | 21179.59 ± 0.1% | | 1.00 | 148.62 | 481.96 |
| folly/literal-never-match-rare | 0 | 21104.87 ± 0.4% | not timed | not timed | 19924.32 ± 0.1% | 40871.05 ± 0.8% | not timed | not timed | 21104.40 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12785.81 ± 2.2% | not timed | not timed | 19836.26 ± 0.6% | 2183.90 ± 0.9% | not timed | not timed | 12804.06 ± 1.9% | | 1.00 | 0.64 | 5.85 |
| folly/literal-never-match-tricksy | 1 | 8938.14 ± 0.2% | not timed | not timed | 4414.04 ± 0.2% | 3055.14 ± 1.3% | not timed | not timed | 8961.44 ± 0.1% | | 1.00 | 2.02 | 2.93 |
| grep/every-line | 239963 | 1299.96 ± 0.6% | not timed | not timed | 948.73 ± 0.2% | 386.28 ± 19.3% | not timed | not timed | 1301.47 ± 0.7% | | 1.00 | 1.37 | 3.37 |
| grep/long-words-ascii | 5073 | 525.09 ± 0.2% | not timed | not timed | 467.11 ± 0.1% | 46.29 ± 8.1% | not timed | not timed | 524.17 ± 0.5% | | 1.00 | 1.12 | 11.34 |
| imported/leipzig/twain | 811 | 19015.67 ± 3.4% | not timed | not timed | 19598.49 ± 0.6% | 11856.03 ± 11.6% | not timed | not timed | 19045.68 ± 1.0% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9666.66 ± 1.4% | not timed | not timed | 4251.91 ± 0.1% | 37.65 ± 0.3% | not timed | not timed | 9772.79 ± 2.0% | | 0.99 | 2.27 | 256.73 |
| imported/leipzig/shing | 1540 | 14264.94 ± 3.2% | not timed | not timed | 13468.57 ± 0.3% | 34.01 ± 0.1% | not timed | not timed | 14748.30 ± 4.1% | | 0.97 | 1.06 | 419.43 |
| imported/leipzig/huck-saw | 262 | 8217.94 ± 3.4% | not timed | not timed | 5605.01 ± 0.5% | 31.75 ± 0.1% | not timed | not timed | 8456.27 ± 4.8% | | 0.97 | 1.47 | 258.83 |
| imported/leipzig/word-ending-nn | 262 | 603.05 ± 0.6% | not timed | not timed | 616.13 ± 0.1% | 24.63 ± 0.2% | not timed | not timed | 605.95 ± 0.4% | | 1.00 | 0.98 | 24.49 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10146.25 ± 0.7% | not timed | not timed | 4495.67 ± 0.4% | 11.50 ± 0.1% | not timed | not timed | 10186.56 ± 1.5% | | 1.00 | 2.26 | 882.56 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7797.95 ± 2.3% | not timed | not timed | 5494.41 ± 0.1% | 16.84 ± 0.1% | not timed | not timed | 7918.69 ± 2.3% | | 0.98 | 1.42 | 462.98 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4176.23 ± 1.2% | not timed | not timed | 425.23 ± 0.5% | 11.08 ± 0.2% | not timed | not timed | 4215.18 ± 2.5% | | 0.99 | 9.82 | 376.84 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7324.97 ± 2.8% | not timed | not timed | 614.79 ± 0.1% | 11.10 ± 0.1% | not timed | not timed | 7493.76 ± 3.6% | | 0.98 | 11.91 | 660.01 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7118.16 ± 3.6% | not timed | not timed | 615.19 ± 0.1% | 9.74 ± 0.1% | not timed | not timed | 7175.29 ± 2.9% | | 0.99 | 11.57 | 731.04 |
| imported/leipzig/tom-river | 2 | 6500.13 ± 2.3% | not timed | not timed | 5150.59 ± 0.3% | 30.80 ± 0.2% | not timed | not timed | 6619.83 ± 2.3% | | 0.98 | 1.26 | 211.02 |
| imported/leipzig/ing | 78424 | 601.88 ± 1.0% | not timed | not timed | 570.70 ± 0.3% | 28.11 ± 3.2% | not timed | not timed | 601.56 ± 0.5% | | 1.00 | 1.05 | 21.41 |
| imported/leipzig/ing-whitespace | 55248 | 1905.03 ± 1.4% | not timed | not timed | 2068.79 ± 0.2% | 20.58 ± 2.9% | not timed | not timed | 1927.06 ± 1.1% | | 0.99 | 0.92 | 92.58 |
| imported/leipzig/awyer-inn | 209 | 6351.50 ± 2.6% | not timed | not timed | 4282.53 ± 0.0% | 22.60 ± 0.1% | not timed | not timed | 6396.01 ± 1.1% | | 0.99 | 1.48 | 281.00 |
| imported/leipzig/quotes-bounded | 8886 | 2389.86 ± 1.1% | not timed | not timed | 3023.98 ± 1.3% | 38.24 ± 0.1% | not timed | not timed | 2387.45 ± 1.3% | | 1.00 | 0.79 | 62.50 |
| imported/leipzig/non-ascii-alternate | 2 | 12804.56 ± 2.4% | not timed | not timed | 5669.45 ± 0.2% | 50.75 ± 0.1% | not timed | not timed | 13013.81 ± 2.7% | | 0.98 | 2.26 | 252.30 |
| imported/leipzig/math-symbols | 69 | 1983.58 ± 0.6% | not timed | not timed | 613.59 ± 0.1% | 36.52 ± 0.0% | not timed | not timed | 1979.86 ± 0.8% | | 1.00 | 3.23 | 54.31 |
| imported/leipzig/bounded-strings-ending-z | 0 | 572.83 ± 0.5% | not timed | not timed | 617.60 ± 0.0% | 22.48 ± 0.3% | not timed | not timed | 570.20 ± 0.1% | | 1.00 | 0.93 | 25.48 |
| imported/lh3lh3-reb/uri | 17549 | 912.01 ± 0.1% | not timed | not timed | 1062.48 ± 0.1% | 27.94 ± 2.1% | not timed | not timed | 913.06 ± 0.2% | | 1.00 | 0.86 | 32.65 |
| imported/lh3lh3-reb/email | 15057 | 1307.45 ± 0.1% | not timed | not timed | 1155.35 ± 0.2% | 30.97 ± 2.2% | not timed | not timed | 1312.46 ± 0.2% | | 1.00 | 1.13 | 42.21 |
| imported/lh3lh3-reb/date | 668 | 1089.59 ± 0.4% | not timed | not timed | 1032.26 ± 0.3% | 51.23 ± 3.9% | not timed | not timed | 1092.36 ± 0.3% | | 1.00 | 1.06 | 21.27 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 655.31 ± 0.1% | not timed | not timed | 423.64 ± 0.1% | 15.81 ± 1.3% | not timed | not timed | 654.94 ± 0.1% | | 1.00 | 1.55 | 41.45 |
| imported/mariomka/email | 92 | 23277.36 ± 1.8% | not timed | not timed | 29014.36 ± 4.1% | 32.85 ± 0.1% | not timed | not timed | 23401.00 ± 3.3% | | 0.99 | 0.80 | 708.52 |
| imported/mariomka/uri | 5301 | 5496.17 ± 0.9% | not timed | not timed | 6021.61 ± 0.8% | 32.62 ± 0.4% | not timed | not timed | 5528.14 ± 1.2% | | 0.99 | 0.91 | 168.49 |
| imported/mariomka/ip | 5 | 2566.15 ± 2.8% | not timed | not timed | 2955.45 ± 0.3% | 21.07 ± 0.4% | not timed | not timed | 2570.99 ± 3.7% | | 1.00 | 0.87 | 121.77 |
| imported/rsc/no-exponential | 0 | 600.94 ± 0.2% | not timed | not timed | 323.44 ± 0.3% | 23.86 ± 0.1% | not timed | not timed | 606.32 ± 0.3% | | 0.99 | 1.86 | 25.19 |
| imported/rsc/literal | 1 | 2390.33 ± 2.2% | not timed | not timed | 1654.23 ± 6.4% | 187.72 ± 16.6% | not timed | not timed | 2395.00 ± 6.0% | | 1.00 | 1.44 | 12.73 |
| imported/rsc/not-literal | 2 | 860.96 ± 0.2% | not timed | not timed | 725.82 ± 0.5% | 46.04 ± 3.6% | not timed | not timed | 862.18 ± 8.7% | | 1.00 | 1.19 | 18.70 |
| imported/rsc/match-class | 1 | 1690.14 ± 0.4% | not timed | not timed | 1615.84 ± 0.3% | 58.38 ± 13.8% | not timed | not timed | 1691.68 ± 3.0% | | 1.00 | 1.05 | 28.95 |
| imported/rsc/match-class-in-range | 1 | 1687.12 ± 0.3% | not timed | not timed | 2242.13 ± 6.8% | 59.76 ± 5.8% | not timed | not timed | 1687.45 ± 2.6% | | 1.00 | 0.75 | 28.23 |
| imported/rsc/match-class-unicode | 1 | 549.49 ± 0.2% | not timed | not timed | 513.09 ± 0.1% | 72.55 ± 0.5% | not timed | not timed | 547.38 ± 0.6% | | 1.00 | 1.07 | 7.57 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1409.91 ± 0.1% | not timed | not timed | 942.72 ± 0.1% | 229.55 ± 0.7% | not timed | not timed | 1411.55 ± 0.1% | | 1.00 | 1.50 | 6.14 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21050.58 ± 0.1% | not timed | not timed | 14302.29 ± 0.0% | 3435.45 ± 0.8% | not timed | not timed | 21140.83 ± 0.0% | | 1.00 | 1.47 | 6.13 |
| imported/rsc/anchored-literal-short-match | 4 | 707.41 ± 2.1% | not timed | not timed | 495.81 ± 0.3% | 81.57 ± 8.0% | not timed | not timed | 709.50 ± 5.6% | | 1.00 | 1.43 | 8.67 |
| imported/rsc/anchored-literal-long-match | 4 | 10589.79 ± 2.0% | not timed | not timed | 7395.09 ± 0.2% | 1241.82 ± 5.8% | not timed | not timed | 10657.19 ± 1.6% | | 0.99 | 1.43 | 8.53 |
| imported/rsc/one-pass-short | 17 | 425.68 ± 6.7% | not timed | not timed | 217.84 ± 0.1% | 31.03 ± 12.5% | not timed | not timed | 427.42 ± 1.4% | | 1.00 | 1.95 | 13.72 |
| imported/rsc/one-pass-short-not | 17 | 274.27 ± 2.5% | not timed | not timed | 226.70 ± 0.1% | 32.49 ± 10.3% | not timed | not timed | 273.12 ± 2.1% | | 1.00 | 1.21 | 8.44 |
| imported/rsc/one-pass-long-prefix | 26 | 373.48 ± 1.9% | not timed | not timed | 285.43 ± 0.3% | 96.95 ± 13.8% | not timed | not timed | 382.48 ± 0.5% | | 0.98 | 1.31 | 3.85 |
| imported/rsc/one-pass-long-prefix-not | 26 | 379.30 ± 1.9% | not timed | not timed | 284.83 ± 0.3% | 62.41 ± 13.8% | not timed | not timed | 374.58 ± 5.6% | | 1.01 | 1.33 | 6.08 |
| imported/rsc/long-needle1 | 31 | 21915.65 ± 0.1% | not timed | not timed | 20155.68 ± 0.1% | 3.71 ± 0.2% | not timed | not timed | 21905.59 ± 0.1% | | 1.00 | 1.09 | 5909.07 |
| imported/rsc/long-needle2 | 31 | 22065.32 ± 0.1% | not timed | not timed | 216.03 ± 0.3% | 3.70 ± 0.0% | not timed | not timed | 22080.06 ± 0.2% | | 1.00 | 102.14 | 5963.82 |
| imported/rsc/easy0-32 | 26 | 1401.44 ± 1.6% | not timed | not timed | 1568.62 ± 1.9% | 147.99 ± 16.1% | not timed | not timed | 1404.46 ± 0.4% | | 1.00 | 0.89 | 9.47 |
| imported/rsc/easy0-1k | 26 | 12834.19 ± 4.9% | not timed | not timed | 12642.58 ± 0.7% | 2297.12 ± 14.5% | not timed | not timed | 12908.44 ± 0.4% | | 0.99 | 1.02 | 5.59 |
| imported/rsc/easy0-32k | 26 | 22837.05 ± 0.1% | not timed | not timed | 20485.34 ± 0.1% | 18741.98 ± 0.2% | not timed | not timed | 22837.55 ± 0.1% | | 1.00 | 1.11 | 1.22 |
| imported/rsc/easy0-1mb | 26 | 21572.10 ± 2.3% | not timed | not timed | 19763.48 ± 3.3% | 37034.81 ± 4.0% | not timed | not timed | 21355.89 ± 2.2% | | 1.01 | 1.09 | 0.58 |
| imported/rsc/easy1-32 | 19 | 787.92 ± 2.6% | not timed | not timed | 632.73 ± 0.1% | 130.76 ± 16.9% | not timed | not timed | 791.25 ± 2.7% | | 1.00 | 1.25 | 6.03 |
| imported/rsc/easy1-1k | 19 | 16141.35 ± 2.7% | not timed | not timed | 13094.98 ± 0.1% | 2482.56 ± 16.7% | not timed | not timed | 16196.20 ± 2.0% | | 1.00 | 1.23 | 6.50 |
| imported/rsc/easy1-32k | 19 | 506235.89 ± 2.7% | not timed | not timed | 412626.22 ± 0.1% | 20555.10 ± 27.3% | not timed | not timed | 508064.65 ± 0.2% | | 1.00 | 1.23 | 24.63 |
| imported/rsc/easy1-1mb | 19 | 16222847.29 ± 0.1% | not timed | not timed | 13059536.03 ± 0.1% | 38601.38 ± 3.8% | not timed | not timed | 16265886.09 ± 0.2% | | 1.00 | 1.24 | 420.27 |
| imported/rsc/medium-32 | 27 | 768.78 ± 6.9% | not timed | not timed | 637.68 ± 0.1% | 69.42 ± 2.5% | not timed | not timed | 770.77 ± 0.1% | | 1.00 | 1.21 | 11.07 |
| imported/rsc/medium-1k | 27 | 13677.89 ± 0.1% | not timed | not timed | 11270.74 ± 0.0% | 72.28 ± 0.2% | not timed | not timed | 13735.50 ± 0.1% | | 1.00 | 1.21 | 189.24 |
| imported/rsc/medium-32k | 27 | 426934.83 ± 0.1% | not timed | not timed | 351022.71 ± 0.1% | 48.60 ± 0.2% | not timed | not timed | 428317.97 ± 0.1% | | 1.00 | 1.22 | 8784.91 |
| imported/rsc/medium-1mb | 27 | 13661970.24 ± 0.2% | not timed | not timed | 11327079.55 ± 0.1% | 48.68 ± 0.2% | not timed | not timed | 13692409.51 ± 0.1% | | 1.00 | 1.21 | 280622.68 |
| imported/rsc/hard-32 | 58 | 420.79 ± 1.7% | not timed | not timed | 371.71 ± 0.2% | 49.67 ± 7.4% | not timed | not timed | 420.48 ± 0.1% | | 1.00 | 1.13 | 8.47 |
| imported/rsc/hard-1k | 27 | 13339.60 ± 0.2% | not timed | not timed | 11607.50 ± 0.0% | 40.82 ± 0.1% | not timed | not timed | 13359.89 ± 0.2% | | 1.00 | 1.15 | 326.77 |
| imported/rsc/hard-32k | 27 | 416843.09 ± 0.1% | not timed | not timed | 362786.88 ± 0.0% | 29.34 ± 0.1% | not timed | not timed | 417296.07 ± 0.1% | | 1.00 | 1.15 | 14205.04 |
| imported/rsc/hard-1mb | 51 | 8374321.02 ± 0.1% | not timed | not timed | 7228388.24 ± 0.0% | 29.32 ± 0.2% | not timed | not timed | 8210342.19 ± 0.6% | | 1.02 | 1.16 | 285621.60 |
| imported/rsc/reallyhard0-32 | 58 | 267.82 ± 2.5% | not timed | not timed | 224.41 ± 0.1% | 49.47 ± 8.3% | not timed | not timed | 267.40 ± 0.1% | | 1.00 | 1.19 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 586.58 ± 0.6% | not timed | not timed | 584.75 ± 0.1% | 40.57 ± 0.5% | not timed | not timed | 582.31 ± 0.4% | | 1.01 | 1.00 | 14.46 |
| imported/rsc/reallyhard0-32k | 27 | 604.81 ± 0.6% | not timed | not timed | 617.00 ± 0.1% | 29.35 ± 0.1% | not timed | not timed | 599.20 ± 0.7% | | 1.01 | 0.98 | 20.61 |
| imported/rsc/reallyhard0-1mb | 51 | 573.64 ± 1.5% | not timed | not timed | 613.16 ± 0.1% | 29.35 ± 0.2% | not timed | not timed | 570.45 ± 0.4% | | 1.01 | 0.94 | 19.54 |
| imported/rsc/reallyreallyhard0-32 | 47 | 289.90 ± 6.7% | not timed | not timed | 196.32 ± 0.2% | 60.70 ± 2.7% | not timed | not timed | 290.08 ± 2.0% | | 1.00 | 1.48 | 4.78 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6913.65 ± 0.1% | not timed | not timed | 5935.26 ± 0.3% | 34.24 ± 0.4% | not timed | not timed | 6954.63 ± 0.1% | | 0.99 | 1.16 | 201.94 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21657.69 ± 0.0% | not timed | not timed | 19342.13 ± 0.2% | 24.65 ± 1.3% | not timed | not timed | 21876.74 ± 0.0% | | 0.99 | 1.12 | 878.64 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21443.87 ± 1.0% | not timed | not timed | 19639.26 ± 1.1% | 24.81 ± 0.1% | not timed | not timed | 21350.83 ± 1.0% | | 1.00 | 1.09 | 864.49 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 283.63 ± 1.9% | not timed | not timed | 214.16 ± 0.3% | 60.75 ± 23.9% | not timed | not timed | 284.03 ± 2.0% | | 1.00 | 1.32 | 4.67 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5848.98 ± 0.0% | not timed | not timed | 6198.29 ± 0.7% | 34.66 ± 0.7% | not timed | not timed | 5851.75 ± 0.1% | | 1.00 | 0.94 | 168.77 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21060.39 ± 0.2% | not timed | not timed | 19271.58 ± 0.1% | 25.01 ± 1.4% | not timed | not timed | 21223.67 ± 0.1% | | 0.99 | 1.09 | 842.00 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21012.19 ± 1.8% | not timed | not timed | 19242.15 ± 2.9% | 25.03 ± 0.5% | not timed | not timed | 20989.10 ± 2.2% | | 1.00 | 1.09 | 839.60 |
| imported/sherlock/name-sherlock | 776 | 19877.09 ± 0.1% | not timed | not timed | 18666.67 ± 0.1% | 10071.76 ± 16.8% | not timed | not timed | 19838.60 ± 5.4% | | 1.00 | 1.06 | 1.97 |
| imported/sherlock/name-holmes | 2766 | 14724.54 ± 1.2% | not timed | not timed | 15654.05 ± 0.6% | 3293.10 ± 10.2% | not timed | not timed | 14859.89 ± 1.1% | | 0.99 | 0.94 | 4.47 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19848.98 ± 1.7% | not timed | not timed | 18621.94 ± 0.4% | 8020.06 ± 39.0% | not timed | not timed | 19846.44 ± 3.4% | | 1.00 | 1.07 | 2.47 |
| imported/sherlock/name-sherlock-casei | 816 | 15485.92 ± 0.3% | not timed | not timed | 4017.16 ± 0.1% | 32.45 ± 0.5% | not timed | not timed | 15485.68 ± 0.1% | | 1.00 | 3.85 | 477.17 |
| imported/sherlock/name-holmes-casei | 2802 | 9376.08 ± 4.3% | not timed | not timed | 3315.40 ± 0.1% | 37.39 ± 0.3% | not timed | not timed | 9367.99 ± 1.7% | | 1.00 | 2.83 | 250.73 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12313.16 ± 0.5% | not timed | not timed | 3951.72 ± 0.1% | 32.40 ± 0.1% | not timed | not timed | 12310.03 ± 0.2% | | 1.00 | 3.12 | 379.98 |
| imported/sherlock/name-whitespace | 1461 | 15197.78 ± 0.4% | not timed | not timed | 14630.15 ± 0.3% | 7350.00 ± 23.6% | not timed | not timed | 15193.40 ± 2.1% | | 1.00 | 1.04 | 2.07 |
| imported/sherlock/name-alt1 | 1142 | 11542.05 ± 2.2% | not timed | not timed | 16629.17 ± 0.7% | 4088.66 ± 48.1% | not timed | not timed | 11556.29 ± 0.2% | | 1.00 | 0.69 | 2.82 |
| imported/sherlock/name-alt2 | 3542 | 8829.28 ± 0.5% | not timed | not timed | 3827.09 ± 0.1% | 31.19 ± 0.2% | not timed | not timed | 8835.55 ± 0.2% | | 1.00 | 2.31 | 283.09 |
| imported/sherlock/name-alt3 | 4507 | 5528.98 ± 0.6% | not timed | not timed | 3631.07 ± 0.2% | 9.72 ± 4.0% | not timed | not timed | 5535.07 ± 0.6% | | 1.00 | 1.52 | 568.69 |
| imported/sherlock/name-alt3-casei | 4593 | 1510.98 ± 2.1% | not timed | not timed | 285.12 ± 0.1% | 6.44 ± 0.1% | not timed | not timed | 1518.57 ± 0.7% | | 1.00 | 5.30 | 234.48 |
| imported/sherlock/name-alt4 | 3686 | 6336.09 ± 0.1% | not timed | not timed | 3779.49 ± 0.1% | 31.38 ± 0.2% | not timed | not timed | 6355.33 ± 0.1% | | 1.00 | 1.68 | 201.91 |
| imported/sherlock/name-alt4-casei | 4254 | 2776.18 ± 2.5% | not timed | not timed | 2585.76 ± 0.1% | 19.79 ± 20.6% | not timed | not timed | 2791.90 ± 3.6% | | 0.99 | 1.07 | 140.27 |
| imported/sherlock/name-alt5 | 4028 | 6332.38 ± 0.2% | not timed | not timed | 3723.50 ± 0.1% | 21.80 ± 0.1% | not timed | not timed | 6341.13 ± 0.5% | | 1.00 | 1.70 | 290.46 |
| imported/sherlock/name-alt5-casei | 4104 | 3484.97 ± 2.2% | not timed | not timed | 2232.31 ± 0.1% | 14.32 ± 0.2% | not timed | not timed | 3487.02 ± 1.2% | | 1.00 | 1.56 | 243.31 |
| imported/sherlock/no-match-uncommon | 0 | 21910.60 ± 0.2% | not timed | not timed | 19738.47 ± 0.3% | 37738.84 ± 0.2% | not timed | not timed | 21888.96 ± 0.4% | | 1.00 | 1.11 | 0.58 |
| imported/sherlock/no-match-common | 0 | 19772.20 ± 0.3% | not timed | not timed | 19562.86 ± 0.2% | 1235.11 ± 0.5% | not timed | not timed | 19755.91 ± 0.3% | | 1.00 | 1.01 | 16.01 |
| imported/sherlock/no-match-really-common | 0 | 15357.45 ± 0.2% | not timed | not timed | 18742.18 ± 0.7% | 1242.48 ± 0.9% | not timed | not timed | 15337.57 ± 0.3% | | 1.00 | 0.82 | 12.36 |
| imported/sherlock/the-lower | 21654 | 2208.30 ± 9.8% | not timed | not timed | 2329.28 ± 0.3% | 240.67 ± 14.1% | not timed | not timed | 2207.76 ± 0.7% | | 1.00 | 0.95 | 9.18 |
| imported/sherlock/the-upper | 2223 | 11963.79 ± 2.6% | not timed | not timed | 13636.56 ± 0.6% | 2498.42 ± 16.3% | not timed | not timed | 12159.52 ± 1.9% | | 0.98 | 0.88 | 4.79 |
| imported/sherlock/the-casei | 23961 | 1917.97 ± 0.3% | not timed | not timed | 1317.51 ± 0.3% | 34.74 ± 0.7% | not timed | not timed | 1916.98 ± 0.3% | | 1.00 | 1.46 | 55.20 |
| imported/sherlock/everything-greedy | 581881 | 278.53 ± 1.5% | not timed | not timed | 165.44 ± 0.2% | 29.03 ± 27.0% | not timed | not timed | 278.61 ± 1.3% | | 1.00 | 1.68 | 9.59 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.40 ± 0.1% | not timed | not timed | 213.70 ± 0.1% | 32.96 ± 0.2% | not timed | not timed | 490.81 ± 0.1% | | 1.00 | 2.30 | 14.94 |
| imported/sherlock/letters | 447175 | 60.03 ± 2.2% | not timed | not timed | 32.91 ± 0.1% | 6.32 ± 31.7% | not timed | not timed | 60.35 ± 0.8% | | 0.99 | 1.82 | 9.50 |
| imported/sherlock/letters-upper | 14180 | 441.11 ± 1.2% | not timed | not timed | 370.68 ± 0.2% | 29.53 ± 22.1% | not timed | not timed | 443.66 ± 0.3% | | 0.99 | 1.19 | 14.94 |
| imported/sherlock/letters-lower | 432995 | 60.99 ± 0.9% | not timed | not timed | 33.39 ± 0.1% | 5.27 ± 34.0% | not timed | not timed | 61.43 ± 1.0% | | 0.99 | 1.83 | 11.58 |
| imported/sherlock/words | 447639 | 112.78 ± 0.6% | not timed | not timed | 83.05 ± 0.2% | 15.73 ± 15.2% | not timed | not timed | 112.47 ± 0.3% | | 1.00 | 1.36 | 7.17 |
| imported/sherlock/before-holmes | 4073 | 10274.42 ± 0.4% | not timed | not timed | 8447.10 ± 0.3% | 24.11 ± 1.1% | not timed | not timed | 10282.71 ± 0.3% | | 1.00 | 1.22 | 426.15 |
| imported/sherlock/before-after-holmes | 2593 | 9680.48 ± 0.7% | not timed | not timed | 9547.74 ± 0.4% | 24.05 ± 0.8% | not timed | not timed | 9692.96 ± 0.3% | | 1.00 | 1.01 | 402.55 |
| imported/sherlock/holmes-cochar-watson | 150 | 5227.13 ± 0.2% | not timed | not timed | 3430.93 ± 0.1% | 30.96 ± 0.3% | not timed | not timed | 5222.83 ± 0.1% | | 1.00 | 1.52 | 168.82 |
| imported/sherlock/holmes-coword-watson | 14309 | 1267.52 ± 3.9% | not timed | not timed | 1125.02 ± 0.1% | 6.79 ± 0.1% | not timed | not timed | 1264.86 ± 4.6% | | 1.00 | 1.13 | 186.70 |
| imported/sherlock/quotes | 14437 | 1452.50 ± 0.3% | not timed | not timed | 1756.54 ± 1.2% | 35.11 ± 0.2% | not timed | not timed | 1448.14 ± 0.4% | | 1.00 | 0.83 | 41.38 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17339.32 ± 0.2% | not timed | not timed | 16105.19 ± 0.2% | 36.71 ± 0.3% | not timed | not timed | 17323.62 ± 0.2% | | 1.00 | 1.08 | 472.31 |
| imported/sherlock/word-ending-n | 35297 | 470.03 ± 0.3% | not timed | not timed | 409.47 ± 0.1% | 23.63 ± 16.3% | not timed | not timed | 471.40 ± 1.2% | | 1.00 | 1.15 | 19.89 |
| imported/sherlock/repeated-class-negation | 2130 | 12662.47 ± 0.4% | not timed | not timed | 10816.30 ± 0.7% | 11.57 ± 0.1% | not timed | not timed | 12674.01 ± 0.6% | | 1.00 | 1.17 | 1094.66 |
| imported/sherlock/ing-suffix | 20547 | 557.66 ± 0.4% | not timed | not timed | 516.44 ± 0.1% | 28.78 ± 33.4% | not timed | not timed | 558.31 ± 1.4% | | 1.00 | 1.08 | 19.37 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1639.06 ± 0.4% | not timed | not timed | 2087.12 ± 0.3% | 20.50 ± 0.3% | not timed | not timed | 1638.43 ± 0.4% | | 1.00 | 0.79 | 79.94 |
| opt/accelerate/whole-line | 239963 | 456.50 ± 0.2% | not timed | not timed | 371.65 ± 0.2% | 91.92 ± 16.9% | not timed | not timed | 456.12 ± 0.3% | | 1.00 | 1.23 | 4.97 |
| opt/accelerate/non-dna | 16745 | 425.27 ± 0.8% | not timed | not timed | 396.68 ± 0.0% | 29.35 ± 21.6% | not timed | not timed | 427.04 ± 0.3% | | 1.00 | 1.07 | 14.49 |
| opt/backtrack/words-english | 40536 | 130.84 ± 1.7% | not timed | not timed | 94.29 ± 0.1% | 19.68 ± 8.7% | not timed | not timed | 130.67 ± 2.3% | | 1.00 | 1.39 | 6.65 |
| opt/fixed-length/too-small-ascii | 0 | 1320.19 ± 0.5% | not timed | not timed | 685.11 ± 1.9% | 80.46 ± 0.4% | not timed | not timed | 1332.15 ± 0.3% | | 0.99 | 1.93 | 16.41 |
| opt/fixed-length/too-big-ascii | 0 | 10299.59 ± 0.4% | not timed | not timed | 5747.58 ± 0.3% | 124.55 ± 0.6% | not timed | not timed | 10338.22 ± 0.5% | | 1.00 | 1.79 | 82.70 |
| opt/fixed-length/go33484-1 | 0 | 1984167.47 ± 0.4% | not timed | not timed | 1101337.15 ± 0.5% | 61334.36 ± 0.5% | not timed | not timed | 1973374.04 ± 1.1% | | 1.01 | 1.80 | 32.35 |
| opt/fixed-length/go33484-2 | 0 | 1981556.77 ± 0.6% | not timed | not timed | 1097273.07 ± 0.6% | 32349.03 ± 1.3% | not timed | not timed | 1977511.07 ± 0.9% | | 1.00 | 1.81 | 61.26 |
| opt/fixed-length/go33484-3 | 0 | 198737.04 ± 1.0% | not timed | not timed | 109958.49 ± 0.3% | 762.02 ± 0.2% | not timed | not timed | 197219.34 ± 0.9% | | 1.01 | 1.81 | 260.80 |
| opt/literal-alt/one-pattern | 1 | 561.13 ± 1.7% | not timed | not timed | 541.32 ± 0.1% | 0.40 ± 0.6% | not timed | not timed | 557.53 ± 1.5% | | 1.01 | 1.04 | 1419.56 |
| opt/onepass/fn-predicate | 916 | 375.97 ± 0.8% | not timed | not timed | 332.13 ± 0.1% | 202.09 ± 14.2% | not timed | not timed | 378.11 ± 0.1% | | 0.99 | 1.13 | 1.86 |
| opt/onepass/first-three-words-english | 35128 | 181.48 ± 11.8% | not timed | not timed | 201.30 ± 0.1% | 81.49 ± 12.8% | not timed | not timed | 184.00 ± 1.4% | | 0.99 | 0.90 | 2.23 |
| opt/prefilter/literal-english | 1 | 19925.06 ± 0.1% | not timed | not timed | 20271.03 ± 0.5% | 17724.95 ± 0.5% | not timed | not timed | 19935.91 ± 0.3% | | 1.00 | 0.98 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13656.90 ± 0.3% | not timed | not timed | 4316.21 ± 0.4% | 32.56 ± 0.5% | not timed | not timed | 13654.87 ± 0.1% | | 1.00 | 3.16 | 419.49 |
| opt/prefilter/literal-russian | 1 | 21294.24 ± 0.6% | not timed | not timed | 19904.72 ± 0.8% | 3326.68 ± 0.5% | not timed | not timed | 21298.48 ± 0.3% | | 1.00 | 1.07 | 6.40 |
| opt/prefilter/literal-casei-russian | 1 | 8536.82 ± 0.7% | not timed | not timed | 3893.34 ± 0.1% | 31.71 ± 0.4% | not timed | not timed | 8560.94 ± 0.4% | | 1.00 | 2.19 | 269.22 |
| opt/prefilter/rust-functions | 948 | 6810.67 ± 0.3% | not timed | not timed | 8924.05 ± 0.5% | 1862.95 ± 0.5% | not timed | not timed | 6808.73 ± 0.2% | | 1.00 | 0.76 | 3.66 |
| opt/reverse-anchored/word-end | 1 | 28621797.78 ± 0.1% | not timed | not timed | 21778643.58 ± 0.5% | 50.10 ± 0.2% | not timed | not timed | 28449614.20 ± 0.1% | | 1.01 | 1.31 | 571287.83 |
| opt/reverse-inner/holmes | 2593 | 9704.99 ± 0.8% | not timed | not timed | 9484.81 ± 0.3% | 23.89 ± 1.1% | not timed | not timed | 9728.48 ± 0.9% | | 1.00 | 1.02 | 406.31 |
| opt/reverse-inner/email | 47 | 35738.73 ± 1.5% | not timed | not timed | 45024.91 ± 0.7% | 32.42 ± 0.1% | not timed | not timed | 36123.02 ± 3.1% | | 0.99 | 0.79 | 1102.46 |
| opt/reverse-inner/factored-prefix | 3542 | 591.14 ± 1.2% | not timed | not timed | 595.17 ± 0.1% | 11.95 ± 1.3% | not timed | not timed | 591.44 ± 0.8% | | 1.00 | 0.99 | 49.46 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20410.07 ± 0.3% | not timed | not timed | 615.94 ± 0.1% | 74.87 ± 0.1% | not timed | not timed | 20616.09 ± 0.1% | | 0.99 | 33.14 | 272.61 |
| opt/reverse-inner/no-quadratic-forward | 0 | 682.42 ± 4.7% | not timed | not timed | 288.03 ± 0.3% | 24.86 ± 0.1% | not timed | not timed | 676.27 ± 4.7% | | 1.01 | 2.37 | 27.45 |
| opt/reverse-suffix/holmes | 4073 | 10259.42 ± 0.5% | not timed | not timed | 8481.97 ± 0.2% | 23.89 ± 0.6% | not timed | not timed | 10278.12 ± 0.3% | | 1.00 | 1.21 | 429.38 |
| opt/reverse-suffix/no-quadratic | 0 | 20495.64 ± 0.2% | not timed | not timed | 616.64 ± 0.1% | 74.95 ± 0.0% | not timed | not timed | 20606.72 ± 0.2% | | 0.99 | 33.24 | 273.47 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.02 ± 6.8% | not timed | not timed | 130.76 ± 0.2% | 13.59 ± 16.7% | not timed | not timed | 157.33 ± 3.6% | | 1.01 | 1.22 | 11.70 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 155.73 ± 2.9% | not timed | not timed | 131.07 ± 0.2% | 13.19 ± 15.5% | not timed | not timed | 159.16 ± 1.0% | | 0.98 | 1.19 | 11.80 |
| reported/i1095-word-repetition/unicode-search | 512 | 204.72 ± 22.4% | not timed | not timed | 0.55 ± 0.1% | 113.19 ± 0.7% | not timed | not timed | 205.55 ± 21.0% | | 1.00 | 374.45 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.43 ± 0.3% | not timed | not timed | 290.60 ± 0.2% | 99.72 ± 9.5% | not timed | not timed | 321.46 ± 3.0% | | 1.00 | 1.11 | 3.22 |
| reported/i13-subset-regex/original-ascii | 4094 | 10151.43 ± 0.9% | not timed | not timed | 4488.24 ± 0.6% | 11.50 ± 0.2% | not timed | not timed | 10164.04 ± 1.1% | | 1.00 | 2.26 | 883.11 |
| reported/i13-subset-regex/original-unicode | 4094 | 9927.75 ± 2.6% | not timed | not timed | 251.92 ± 2.7% | 11.51 ± 0.1% | not timed | not timed | 10117.09 ± 2.8% | | 0.98 | 39.41 | 862.69 |
| reported/i13-subset-regex/big-ascii | 1955 | 9695.34 ± 2.3% | not timed | not timed | 68.14 ± 3.6% | 9.85 ± 0.0% | not timed | not timed | 9685.56 ± 2.8% | | 1.00 | 142.28 | 983.91 |
| reported/i13-subset-regex/big-unicode | 1955 | 9579.49 ± 2.5% | not timed | not timed | 12.17 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9661.99 ± 2.0% | | 0.99 | 786.92 | 973.03 |
| reported/i13-subset-regex/huge-ascii | 55 | 9223.48 ± 1.8% | not timed | not timed | 11.02 ± 0.0% | 8.77 ± 0.1% | not timed | not timed | 9179.01 ± 2.7% | | 1.00 | 836.82 | 1051.91 |
| reported/i13-subset-regex/huge-unicode | 55 | 9202.56 ± 2.0% | not timed | not timed | 10.93 ± 0.3% | 8.77 ± 0.1% | not timed | not timed | 9285.38 ± 2.5% | | 0.99 | 842.20 | 1049.61 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.04 ± 0.1% | 8.75 ± 1.0% | not timed | not timed | 5.85 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.89 ± 0.0% | not timed | not timed | 11.00 ± 0.3% | 8.77 ± 0.1% | not timed | not timed | 5.86 ± 0.1% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 479.30 ± 0.3% | not timed | not timed | 104.86 ± 0.2% | 6.55 ± 0.1% | not timed | not timed | 478.57 ± 0.2% | | 1.00 | 4.57 | 73.12 |
| reported/i787-keywords/opt-ascii | 5674 | 479.30 ± 0.4% | not timed | not timed | 269.49 ± 0.1% | 10.33 ± 0.2% | not timed | not timed | 479.68 ± 0.2% | | 1.00 | 1.78 | 46.40 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.2% | not timed | not timed | 4.95 ± 0.2% | 0.05 ± 0.1% | not timed | not timed | 7.10 ± 0.1% | | 1.01 | 1.45 | 145.26 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.74 ± 0.1% | 0.01 ± 0.3% | not timed | not timed | 3.41 ± 0.2% | | 1.01 | 1.25 | 269.46 |
| slow/quadratic-haystack-1x | 100 | 22.43 ± 7.2% | not timed | not timed | 10.00 ± 0.7% | 1.01 ± 14.0% | not timed | not timed | 22.41 ± 1.8% | | 1.00 | 2.24 | 22.13 |
| slow/quadratic-haystack-2x | 200 | 20.09 ± 2.0% | not timed | not timed | 5.52 ± 0.2% | 0.54 ± 12.8% | not timed | not timed | 20.02 ± 0.2% | | 1.00 | 3.64 | 36.98 |
| unicode/codepoints/any-one | 1112064 | 289.86 ± 0.2% | not timed | not timed | 175.60 ± 0.1% | 18.52 ± 4.5% | not timed | not timed | 290.08 ± 0.6% | | 1.00 | 1.65 | 15.65 |
| unicode/codepoints/any-all | 4382592 | 291.35 ± 0.6% | not timed | not timed | 246.52 ± 0.2% | 117.50 ± 0.1% | not timed | not timed | 291.75 ± 0.4% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.69 ± 1.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 605.18 ± 0.5% | not timed | not timed | 616.35 ± 0.5% | 135.60 ± 0.1% | not timed | not timed | 603.03 ± 0.6% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.64 ± 0.3% | not timed | not timed | 38.40 ± 0.2% | 3.93 ± 1.5% | not timed | not timed | 44.69 ± 0.3% | | 1.00 | 1.16 | 11.36 |
| unicode/overlapping-words/english | 6156 | 18.08 ± 0.2% | not timed | not timed | 4.12 ± 0.2% | 2.35 ± 0.1% | not timed | not timed | 17.21 ± 0.2% | | 1.05 | 4.39 | 7.68 |
| unicode/overlapping-words/russian | 5710 | 9.00 ± 10.8% | not timed | not timed | 3.87 ± 0.5% | 6.32 ± 8.9% | not timed | not timed | 6.86 ± 1.3% | | 1.31 | 2.33 | 1.42 |
| unicode/word/boundary-any-english | 450561 | 123.20 ± 3.0% | not timed | not timed | 83.01 ± 0.1% | 11.36 ± 18.0% | not timed | not timed | 125.41 ± 0.9% | | 0.98 | 1.48 | 10.84 |
| unicode/word/boundary-long-english | 3466 | 607.80 ± 0.5% | not timed | not timed | 604.65 ± 0.2% | 32.56 ± 0.3% | not timed | not timed | 606.67 ± 0.5% | | 1.00 | 1.01 | 18.67 |
| unicode/word/around-holmes-english | 27 | 18456.11 ± 0.6% | not timed | not timed | 20059.09 ± 0.2% | 22.20 ± 1.0% | not timed | not timed | 18440.91 ± 0.1% | | 1.00 | 0.92 | 831.34 |
| wild/bibleref/long | 874 | 566.69 ± 0.3% | not timed | not timed | 580.22 ± 0.1% | 6.49 ± 0.2% | not timed | not timed | 566.39 ± 0.1% | | 1.00 | 0.98 | 87.36 |
| wild/bibleref/short | 30 | 29.00 ± 1.6% | not timed | not timed | 30.83 ± 0.5% | 14.43 ± 9.2% | not timed | not timed | 28.69 ± 4.4% | | 1.01 | 0.94 | 2.01 |
| wild/bibleref/line | 874 | 396.31 ± 1.8% | not timed | not timed | 212.26 ± 0.1% | 9.22 ± 8.6% | not timed | not timed | 394.52 ± 0.2% | | 1.00 | 1.87 | 42.98 |
| wild/caddy/caddy | 6 | 414.03 ± 3.3% | not timed | not timed | 247.46 ± 0.3% | 68.24 ± 13.6% | not timed | not timed | 414.38 ± 0.0% | | 1.00 | 1.67 | 6.07 |
| wild/dot-star-capture/rust-src-tools | 6 | 1055.29 ± 0.1% | not timed | not timed | 350.18 ± 0.2% | 13.54 ± 0.2% | not timed | not timed | 1054.74 ± 0.7% | | 1.00 | 3.01 | 77.93 |
| wild/ruff/noqa | 84 | 443.50 ± 0.1% | not timed | not timed | 455.85 ± 0.1% | 19.74 ± 1.8% | not timed | not timed | 443.35 ± 0.2% | | 1.00 | 0.97 | 22.46 |
| wild/ruff/unnecessary-coding-comment | 16 | 974.12 ± 0.2% | not timed | not timed | 699.12 ± 0.1% | 136.45 ± 11.0% | not timed | not timed | 973.12 ± 0.2% | | 1.00 | 1.39 | 7.14 |
| wild/ruff/string-quote-prefix | 2972 | 1414.66 ± 0.6% | not timed | not timed | 425.18 ± 0.1% | 314.18 ± 25.4% | not timed | not timed | 1415.97 ± 0.6% | | 1.00 | 3.33 | 4.50 |
| wild/ruff/space-around-operator | 1224378 | 222.23 ± 1.9% | not timed | not timed | 185.14 ± 0.1% | 18.46 ± 1.6% | not timed | not timed | 222.72 ± 1.9% | | 1.00 | 1.20 | 12.04 |
| wild/ruff/shebang | 282 | 1021.38 ± 0.5% | not timed | not timed | 326.75 ± 0.3% | 118.44 ± 12.4% | not timed | not timed | 1022.46 ± 0.4% | | 1.00 | 3.13 | 8.62 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13536.58 ± 0.3% | not timed | not timed | 13804.59 ± 0.9% | 6876.23 ± 0.7% | not timed | not timed | 13518.27 ± 0.2% | | 1.00 | 0.98 | 1.97 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12844.56 ± 0.5% | not timed | not timed | 13406.04 ± 0.8% | 6364.20 ± 0.6% | not timed | not timed | 12823.56 ± 0.4% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12649.83 ± 0.4% | not timed | not timed | 13602.99 ± 0.9% | 6570.72 ± 0.3% | not timed | not timed | 12649.30 ± 0.5% | | 1.00 | 0.93 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9743.22 ± 0.3% | not timed | not timed | 13382.44 ± 0.7% | 6671.83 ± 1.0% | not timed | not timed | 9737.39 ± 0.3% | | 1.00 | 0.73 | 1.46 |
| wild/url/search | 234965 | 462.09 ± 1.2% | not timed | not timed | 65.61 ± 0.5% | 2.22 ± 0.6% | not timed | not timed | 449.17 ± 0.4% | | 1.03 | 7.04 | 208.28 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 49.1% | not timed | not timed | 0.01 ± 1.5% | 0.01 ± 17.0% | not timed | not timed | 0.03 ± 1.2% | | 1.00 | 3.04 | 4.20 |
| dictionary/compile/english-15 | 1 | 0.35 ± 20.4% | not timed | not timed | 0.07 ± 0.3% | 0.11 ± 11.2% | not timed | not timed | 0.35 ± 0.7% | | 1.00 | 4.99 | 3.30 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 15.5% | not timed | not timed | 0.02 ± 0.8% | 35.02 ± 12.5% | not timed | not timed | 0.22 ± 15.4% | | 1.02 | 12.13 | 0.0065 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.21 ± 2.7% | not timed | not timed | 11.49 ± 0.5% | 59.85 ± 24.3% | not timed | not timed | 46.29 ± 2.3% | | 1.00 | 4.02 | 0.77 |
| reported/i787-keywords/compile | 1 | 36.05 ± 18.9% | not timed | not timed | 2.11 ± 0.5% | 17.03 ± 14.5% | not timed | not timed | 36.25 ± 18.4% | | 0.99 | 17.05 | 2.12 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 347.16 ± 7.7% | not timed | not timed | 117.63 ± 0.2% | 569.49 ± 31.5% | not timed | not timed | 351.66 ± 1.7% | | 0.99 | 2.95 | 0.61 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.55 ± 2.5% | not timed | not timed | 4.11 ± 0.3% | 43.34 ± 14.8% | not timed | not timed | 45.95 ± 2.5% | | 0.99 | 11.07 | 1.05 |
| unicode/compile/one-letter | 53 | 6.57 ± 13.6% | not timed | not timed | 4.50 ± 0.4% | 65.24 ± 4.5% | not timed | not timed | 6.59 ± 13.8% | | 1.00 | 1.46 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 16.4% | not timed | not timed | 0.10 ± 0.7% | 67.33 ± 15.2% | not timed | not timed | 1.04 ± 17.6% | | 0.98 | 10.26 | 0.0150 |
| unicode/compile/fifty-letters-ascii | 1 | 208.91 ± 11.7% | not timed | not timed | 52.41 ± 0.2% | 194.36 ± 19.5% | not timed | not timed | 218.72 ± 3.6% | | 0.96 | 3.99 | 1.07 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 344.02 ± 14.9% | not timed | not timed | 47.46 ± 0.1% | 670.34 ± 21.6% | not timed | not timed | 345.93 ± 2.7% | | 0.99 | 7.25 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 605.10 ± 4.1% | not timed | not timed | 145.60 ± 0.2% | 670.81 ± 30.3% | not timed | not timed | 610.05 ± 7.6% | | 0.99 | 4.16 | 0.90 |
| unicode/compile/negated-class-matches-codepoint | 1 | 285.00 ± 3.7% | not timed | not timed | 51.24 ± 0.2% | 1245.95 ± 3.0% | not timed | not timed | 293.15 ± 3.5% | | 0.97 | 5.56 | 0.23 |
| wild/bibleref/compile | 3 | 5.80 ± 2.5% | not timed | not timed | 1.95 ± 0.7% | 31.22 ± 5.4% | not timed | not timed | 5.83 ± 2.7% | | 1.00 | 2.98 | 0.19 |
| wild/url/compile | 1 | 0.49 ± 17.2% | not timed | not timed | 0.14 ± 0.4% | 0.47 ± 39.1% | not timed | not timed | 0.56 ± 15.1% | | 0.87 | 3.38 | 1.04 |

