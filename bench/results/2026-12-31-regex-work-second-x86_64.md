# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04 |
| Image version | 20261220.41.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969248127 |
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
| literal: a word | 217 | 37922.69 ± 0.3% | 9488.91 ± 0.3% | 27.74 ± 1.5% | 31293.44 ± 0.4% | 9167.94 ± 8.5% | 10.81 ± 0.2% | 75.21 ± 1.7% | 38150.37 ± 4.4% | 4.00 | 0.99 | 1.21 | 4.14 |
| literal: a word that is not there | 0 | 53968.56 ± 1.1% | 8486.36 ± 0.8% | 27.75 ± 0.4% | 39748.47 ± 1.7% | 29999.73 ± 0.8% | 10.76 ± 0.2% | 71.22 ± 1.0% | 54270.92 ± 3.0% | 6.36 | 0.99 | 1.36 | 1.80 |
| literal: one of four words | 661 | 11796.53 ± 1.0% | 1376.10 ± 0.3% | 13.00 ± 0.5% | 9127.18 ± 0.5% | 18.98 ± 1.8% | 3.98 ± 0.1% | 6.36 ± 15.5% | 11638.79 ± 4.9% | 8.57 | 1.01 | 1.29 | 621.67 |
| literal: a word in any case | 217 | 32658.66 ± 2.7% | 1467.46 ± 0.6% | 19.14 ± 2.4% | 9231.68 ± 0.2% | 36.98 ± 18.7% | refused | differs | 32807.27 ± 1.1% | 22.26 | 1.00 | 3.54 | 883.21 |
| literal: an href attribute | 33 | 30330.38 ± 0.8% | 536.31 ± 0.4% | 24.11 ± 1.3% | 27203.62 ± 1.3% | 2055.96 ± 0.4% | 8.25 ± 0.4% | 59.92 ± 1.0% | 30380.92 ± 1.5% | 56.55 | 1.00 | 1.11 | 14.75 |
| literal: a word, second text | 123 | 38885.79 ± 1.8% | 3757.67 ± 0.5% | 27.42 ± 0.5% | 31696.00 ± 2.2% | 6464.66 ± 6.9% | 11.97 ± 1.3% | 64.30 ± 1.9% | 38640.18 ± 1.4% | 10.35 | 1.01 | 1.23 | 6.02 |
| class: two capitalized words | 1331 | 938.45 ± 4.9% | 527.99 ± 0.5% | 25.32 ± 4.8% | 505.29 ± 1.1% | 33.98 ± 2.5% | 9.52 ± 0.1% | 54.61 ± 2.9% | 934.58 ± 0.7% | 1.78 | 1.00 | 1.86 | 27.62 |
| class: a word that ends in ing | 3399 | 500.26 ± 1.8% | 499.88 ± 0.4% | 17.25 ± 0.7% | 471.82 ± 0.5% | 25.60 ± 10.7% | 5.34 ± 0.4% | 15.33 ± 8.9% | 500.49 ± 0.5% | 1.00 | 1.00 | 1.06 | 19.54 |
| class: a word in capitals | 2332 | 1287.60 ± 2.3% | 531.83 ± 1.2% | 26.76 ± 6.9% | 495.97 ± 1.3% | 35.79 ± 18.0% | 10.64 ± 1.1% | 75.35 ± 2.3% | 1279.72 ± 1.9% | 2.42 | 1.01 | 2.60 | 35.98 |
| class: a number | 8288 | 2244.75 ± 0.9% | 714.28 ± 1.8% | 26.26 ± 6.7% | 1483.86 ± 0.5% | 37.27 ± 5.6% | 0.33 ± 0.8% | 53.78 ± 1.6% | 2220.17 ± 1.8% | 3.14 | 1.01 | 1.51 | 60.23 |
| class: two capitalized words, second text | 5359 | 438.77 ± 0.7% | 444.78 ± 0.6% | 21.65 ± 0.5% | 412.49 ± 1.0% | 30.19 ± 10.9% | 10.98 ± 0.2% | 50.05 ± 1.1% | 440.75 ± 0.9% | 0.99 | 1.00 | 1.06 | 14.53 |
| other: a word between two words | 6104 | 717.27 ± 0.6% | 515.38 ± 0.2% | 22.41 ± 3.8% | 702.69 ± 0.2% | 102.08 ± 6.5% | 7.29 ± 0.2% | 54.66 ± 2.1% | 713.63 ± 0.5% | 1.39 | 1.01 | 1.02 | 7.03 |
| other: a number before a unit, second text | 1481 | 7252.72 ± 0.5% | 959.68 ± 3.0% | 25.42 ± 4.7% | 6424.56 ± 0.8% | 34.83 ± 7.1% | 11.37 ± 0.2% | 53.20 ± 1.2% | 7235.68 ± 0.9% | 7.56 | 1.00 | 1.13 | 208.23 |
| other: a heading's start tag | 110 | 18603.21 ± 1.9% | 650.84 ± 0.1% | 26.23 ± 2.4% | 2047.40 ± 0.5% | 1474.02 ± 1.3% | 10.08 ± 0.8% | 71.22 ± 21.4% | 18558.97 ± 8.2% | 28.58 | 1.00 | 9.09 | 12.62 |
| other: a whole word | 217 | 23604.16 ± 7.1% | 528.47 ± 0.7% | 25.79 ± 1.2% | 22342.36 ± 1.1% | 40.93 ± 1.2% | 9.54 ± 1.2% | 46.38 ± 1.3% | 23691.14 ± 6.0% | 44.66 | 1.00 | 1.06 | 576.73 |
| other: a line's first word, second text | 3716 | 2225.86 ± 0.5% | 514.57 ± 0.8% | 28.21 ± 2.4% | 1688.63 ± 3.2% | 51.40 ± 5.9% | refused | refused | 2203.26 ± 9.1% | 4.33 | 1.01 | 1.32 | 43.30 |
| other: fourteen octets before an x | 87 | 25164.44 ± 1.6% | 207.08 ± 2.1% | 7.00 ± 1.0% | 2770.89 ± 1.2% | 8.97 ± 6.2% | differs | 14.98 ± 3.4% | 25087.67 ± 1.4% | 121.52 | 1.00 | 9.08 | 2805.85 |
| other: a Greek word | 21815 | 434.63 ± 0.9% | 350.63 ± 0.6% | 34.52 ± 0.5% | 255.58 ± 0.6% | 41.32 ± 8.3% | differs | refused | 438.46 ± 0.2% | 1.24 | 0.99 | 1.70 | 10.52 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 26.59 ± 0.6% | 26.57 ± 0.2% | 0.86 ± 0.9% | 17.04 ± 1.5% | 1.71 ± 13.0% | differs | 3.25 ± 23.0% | 26.12 ± 3.2% | 1.00 | 1.02 | 1.56 | 15.52 |
| a UUID | 32895 | 23.24 ± 2.3% | 23.12 ± 2.0% | 0.68 ± 0.7% | 12.88 ± 2.2% | 2.49 ± 9.2% | 0.44 ± 0.2% | 2.61 ± 5.7% | 23.15 ± 1.4% | 1.01 | 1.00 | 1.80 | 9.35 |
| an IPv4 address | 33176 | 33.20 ± 6.7% | 33.24 ± 12.3% | 1.86 ± 11.1% | 24.27 ± 1.1% | 5.56 ± 13.0% | differs | 3.29 ± 0.7% | 33.05 ± 5.8% | 1.00 | 1.00 | 1.37 | 5.98 |
| a date and time | 32954 | 30.61 ± 4.0% | 30.72 ± 3.0% | 1.32 ± 19.5% | 18.08 ± 1.2% | 6.55 ± 1.6% | 0.77 ± 0.6% | 5.65 ± 4.4% | 30.23 ± 3.8% | 1.00 | 1.01 | 1.69 | 4.67 |
| a field path | 32606 | 27.91 ± 5.6% | 28.20 ± 9.9% | 0.94 ± 3.6% | 19.70 ± 0.7% | 2.90 ± 0.4% | differs | 2.34 ± 14.5% | 28.29 ± 2.2% | 0.99 | 0.99 | 1.42 | 9.62 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.74 ± 4.3% | 8.67 ± 1.5% | 8.70 ± 2.3% | 9.21 ± 0.2% | 4.79 ± 0.6% | 0.64 ± 0.5% | none | 8.81 ± 3.3% | 1.01 | 0.99 | 0.95 | 1.83 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 202.15 ± 5.6% | 202.95 ± 0.8% | 237.93 ± 0.4% | 80.00 ± 2.5% | 182.60 ± 1.1% | 573.17 ± 4.8% | 3807.39 ± 4.4% | 203.48 ± 1.1% | 1.00 | 0.99 | 2.53 | 1.11 |
| a UUID | 62 | 140.68 ± 0.9% | 141.00 ± 0.9% | 157.08 ± 0.4% | 46.70 ± 1.2% | 89.77 ± 1.9% | 214.65 ± 1.7% | 3929.28 ± 2.5% | 140.87 ± 0.5% | 1.00 | 1.00 | 3.01 | 1.57 |
| an IPv4 address | 29 | 364.85 ± 1.0% | 363.44 ± 11.3% | 485.86 ± 1.0% | 70.57 ± 18.4% | 113.26 ± 3.9% | 359.99 ± 0.7% | 6753.52 ± 4.0% | 363.99 ± 0.6% | 1.00 | 1.00 | 5.17 | 3.22 |
| a date and time | 56 | 261.21 ± 0.5% | 261.20 ± 1.0% | 316.66 ± 0.2% | 68.65 ± 0.5% | 123.06 ± 1.5% | 383.38 ± 8.5% | 4108.91 ± 2.6% | 260.91 ± 0.9% | 1.00 | 1.00 | 3.81 | 2.12 |
| a field path | 39 | 210.91 ± 0.2% | 210.91 ± 0.3% | 247.61 ± 1.4% | 74.70 ± 4.8% | 171.44 ± 2.3% | 604.48 ± 1.5% | 4503.80 ± 2.3% | 210.78 ± 2.1% | 1.00 | 1.00 | 2.82 | 1.23 |
| literal: a word | 7 | 549.00 ± 1.5% | 598.36 ± 0.9% | 1021.66 ± 0.7% | 482.96 ± 2.7% | 561.12 ± 2.5% | 1276.10 ± 0.3% | 21218.37 ± 0.5% | 505.55 ± 14.2% | 0.92 | 1.09 | 1.14 | 0.98 |
| literal: a word that is not there | 8 | 527.69 ± 1.3% | 578.57 ± 1.8% | 964.56 ± 2.9% | 451.12 ± 0.2% | 541.81 ± 1.8% | 1215.29 ± 0.2% | 20659.53 ± 0.3% | 529.82 ± 0.5% | 0.91 | 1.00 | 1.17 | 0.97 |
| literal: one of four words | 26 | 220.01 ± 0.8% | 347.31 ± 2.4% | 455.85 ± 1.0% | 41.50 ± 0.9% | 218.56 ± 3.2% | 469.12 ± 4.0% | 10450.63 ± 10.9% | 220.43 ± 0.4% | 0.63 | 1.00 | 5.30 | 1.01 |
| literal: a word in any case | 11 | 386.17 ± 1.3% | 411.59 ± 0.5% | 580.11 ± 1.0% | 14.77 ± 0.9% | 595.96 ± 1.5% | refused | 17039.58 ± 4.4% | 385.16 ± 7.5% | 0.94 | 1.00 | 26.15 | 0.65 |
| literal: an href attribute | 12 | 308.93 ± 0.3% | 323.79 ± 4.0% | 416.06 ± 0.3% | 37.00 ± 1.9% | 413.98 ± 3.2% | 997.96 ± 5.2% | 16925.99 ± 0.9% | 309.68 ± 1.3% | 0.95 | 1.00 | 8.35 | 0.75 |
| literal: a word, second text | 10 | 486.10 ± 0.4% | 540.88 ± 3.1% | 859.33 ± 12.9% | 403.93 ± 1.3% | 472.25 ± 2.6% | 864.46 ± 14.3% | 17787.38 ± 1.5% | 484.08 ± 0.9% | 0.90 | 1.00 | 1.20 | 1.03 |
| class: two capitalized words | 23 | 379.34 ± 2.9% | 403.60 ± 2.2% | 561.78 ± 3.3% | 94.80 ± 3.0% | 444.96 ± 0.9% | 969.21 ± 0.3% | 6062.60 ± 1.2% | 382.18 ± 11.3% | 0.94 | 0.99 | 4.00 | 0.85 |
| class: a word that ends in ing | 9 | 494.85 ± 0.5% | 569.84 ± 0.2% | 927.48 ± 0.2% | 114.48 ± 1.0% | 618.88 ± 3.9% | 1395.62 ± 1.4% | 13781.46 ± 0.3% | 497.31 ± 0.3% | 0.87 | 1.00 | 4.32 | 0.80 |
| class: a word in capitals | 16 | 451.71 ± 2.0% | 481.74 ± 0.6% | 722.23 ± 0.4% | 122.58 ± 1.7% | 641.33 ± 2.3% | 1309.02 ± 2.2% | 8186.88 ± 3.7% | 450.90 ± 0.7% | 0.94 | 1.00 | 3.69 | 0.70 |
| class: a number | 6 | 583.15 ± 0.4% | 636.75 ± 0.8% | 1120.34 ± 1.1% | 36.65 ± 1.7% | 1142.50 ± 1.2% | 2374.80 ± 5.9% | 19390.48 ± 0.2% | 581.85 ± 1.0% | 0.92 | 1.00 | 15.91 | 0.51 |
| class: two capitalized words, second text | 23 | 371.55 ± 6.4% | 404.99 ± 4.5% | 554.53 ± 4.8% | 93.48 ± 3.2% | 444.48 ± 4.2% | 970.75 ± 2.4% | 6057.14 ± 13.7% | 377.31 ± 3.1% | 0.92 | 0.98 | 3.97 | 0.84 |
| other: a word between two words | 13 | 463.09 ± 12.0% | 493.97 ± 1.1% | 745.95 ± 0.5% | 120.55 ± 1.0% | 418.84 ± 2.3% | 1054.60 ± 0.8% | 12630.74 ± 0.5% | 466.76 ± 0.3% | 0.94 | 0.99 | 3.84 | 1.11 |
| other: a number before a unit, second text | 15 | 370.11 ± 1.0% | 415.40 ± 1.1% | 585.84 ± 11.8% | 33.69 ± 4.7% | 530.19 ± 4.1% | 1174.27 ± 1.3% | 12729.96 ± 1.1% | 369.06 ± 21.3% | 0.89 | 1.00 | 10.99 | 0.70 |
| other: a heading's start tag | 13 | 318.33 ± 0.4% | 327.39 ± 0.4% | 423.17 ± 0.2% | 35.31 ± 0.7% | 507.87 ± 3.9% | 1121.75 ± 0.9% | 14856.86 ± 11.2% | 318.16 ± 2.2% | 0.97 | 1.00 | 9.02 | 0.63 |
| other: a whole word | 11 | 482.91 ± 0.7% | 516.38 ± 0.7% | 799.06 ± 0.8% | 109.30 ± 3.8% | 497.73 ± 3.0% | 1067.46 ± 0.7% | 18317.67 ± 4.3% | 482.31 ± 0.6% | 0.94 | 1.00 | 4.42 | 0.97 |
| other: a line's first word, second text | 17 | 464.99 ± 0.7% | 502.09 ± 0.9% | 764.45 ± 0.3% | 114.61 ± 0.4% | 587.38 ± 4.1% | refused | refused | 467.65 ± 1.7% | 0.93 | 0.99 | 4.06 | 0.79 |
| other: fourteen octets before an x | 16 | 79.33 ± 0.2% | 112.87 ± 0.4% | 125.94 ± 0.3% | 14.11 ± 0.5% | 393.04 ± 4.8% | 483.78 ± 14.8% | 11063.71 ± 7.3% | 79.40 ± 2.0% | 0.70 | 1.00 | 5.62 | 0.20 |
| other: a Greek word | 8 | 417.85 ± 1.0% | 559.35 ± 0.7% | 913.63 ± 2.6% | 46.55 ± 0.7% | 1123.18 ± 5.9% | 2185.73 ± 2.1% | refused | 417.98 ± 0.4% | 0.75 | 1.00 | 8.98 | 0.37 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 39835.68 ± 1.4% | not timed | not timed | 26722.47 ± 1.4% | 1874.18 ± 12.5% | not timed | not timed | 40050.31 ± 22.2% | | 0.99 | 1.49 | 21.26 |
| 01-literal/sherlock-casei-en | 522 | 35989.05 ± 13.5% | not timed | not timed | 7061.07 ± 0.3% | 28.75 ± 9.1% | not timed | not timed | 36093.32 ± 1.4% | | 1.00 | 5.10 | 1251.60 |
| 01-literal/sherlock-ru | 724 | 39610.12 ± 5.2% | not timed | not timed | 27445.91 ± 24.3% | 1086.24 ± 27.2% | not timed | not timed | 39887.30 ± 1.4% | | 0.99 | 1.44 | 36.47 |
| 01-literal/sherlock-casei-ru | 746 | 8071.18 ± 0.7% | not timed | not timed | 5507.13 ± 0.7% | 30.44 ± 3.1% | not timed | not timed | 9396.68 ± 0.7% | | 0.86 | 1.47 | 265.19 |
| 01-literal/sherlock-zh | 30 | 44362.69 ± 0.3% | not timed | not timed | 36520.99 ± 1.9% | 1264.57 ± 13.0% | not timed | not timed | 44419.01 ± 1.3% | | 1.00 | 1.21 | 35.08 |
| 02-literal-alternate/sherlock-en | 714 | 10230.38 ± 0.8% | not timed | not timed | 8909.39 ± 0.4% | 14.65 ± 4.7% | not timed | not timed | 10210.87 ± 0.9% | | 1.00 | 1.15 | 698.20 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2096.61 ± 2.3% | not timed | not timed | 1824.15 ± 0.3% | 9.55 ± 2.4% | not timed | not timed | 2099.35 ± 1.7% | | 1.00 | 1.15 | 219.62 |
| 02-literal-alternate/sherlock-ru | 899 | 7874.71 ± 0.7% | not timed | not timed | 4256.29 ± 0.7% | 19.56 ± 1.0% | not timed | not timed | 7925.05 ± 1.1% | | 0.99 | 1.85 | 402.65 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2080.49 ± 0.5% | not timed | not timed | 1044.95 ± 0.2% | 8.53 ± 8.9% | not timed | not timed | 2077.44 ± 0.2% | | 1.00 | 1.99 | 244.02 |
| 02-literal-alternate/sherlock-zh | 207 | 14554.02 ± 1.5% | not timed | not timed | 10396.12 ± 0.9% | 27.17 ± 2.4% | not timed | not timed | 14526.73 ± 0.4% | | 1.00 | 1.40 | 535.60 |
| 03-date/ascii | 111817 | 110.80 ± 0.9% | not timed | not timed | 85.36 ± 0.9% | 0.18 ± 4.7% | not timed | not timed | 110.72 ± 0.7% | | 1.00 | 1.30 | 629.69 |
| 04-ruff-noqa/real | 84 | 435.40 ± 1.9% | not timed | not timed | 439.44 ± 2.9% | 15.48 ± 2.7% | not timed | not timed | 432.40 ± 0.6% | | 1.01 | 0.99 | 28.12 |
| 04-ruff-noqa/tweaked | 44 | 741.56 ± 10.9% | not timed | not timed | 427.33 ± 0.6% | 288.73 ± 1.8% | not timed | not timed | 738.51 ± 1.1% | | 1.00 | 1.74 | 2.57 |
| 05-lexer-veryl/single | 124800 | 3.71 ± 3.6% | not timed | not timed | 4.35 ± 0.3% | 0.21 ± 7.7% | not timed | not timed | 3.70 ± 2.2% | | 1.00 | 0.85 | 18.00 |
| 06-cloud-flare-redos/original | 107 | 386.35 ± 0.5% | not timed | not timed | 188.96 ± 3.4% | 13.06 ± 0.7% | not timed | not timed | 384.40 ± 0.8% | | 1.01 | 2.04 | 29.59 |
| 06-cloud-flare-redos/simplified-short | 102 | 353.50 ± 1.2% | not timed | not timed | 192.39 ± 1.1% | 13.92 ± 1.4% | not timed | not timed | 358.43 ± 0.9% | | 0.99 | 1.84 | 25.39 |
| 06-cloud-flare-redos/simplified-long | 10000 | 510.66 ± 0.3% | not timed | not timed | 211.53 ± 1.7% | 14.80 ± 1.7% | not timed | not timed | 511.15 ± 0.2% | | 1.00 | 2.41 | 34.50 |
| 07-unicode-character-data/parse-line | 558784 | 211.58 ± 4.1% | not timed | not timed | 159.56 ± 1.9% | 36.69 ± 10.4% | not timed | not timed | 211.95 ± 1.9% | | 1.00 | 1.33 | 5.77 |
| 08-words/all-english | 56691 | 105.02 ± 0.6% | not timed | not timed | 73.85 ± 0.5% | 11.31 ± 7.8% | not timed | not timed | 99.15 ± 0.8% | | 1.06 | 1.42 | 9.28 |
| 08-words/long-english | 839 | 535.19 ± 0.8% | not timed | not timed | 515.19 ± 0.3% | 26.11 ± 1.1% | not timed | not timed | 535.70 ± 0.1% | | 1.00 | 1.04 | 20.50 |
| 09-aws-keys/full | 0 | 950.97 ± 0.8% | not timed | not timed | 469.01 ± 0.3% | 54.95 ± 1.7% | not timed | not timed | 949.70 ± 0.9% | | 1.00 | 2.03 | 17.31 |
| 09-aws-keys/quick | 0 | 987.25 ± 0.3% | not timed | not timed | 806.09 ± 0.5% | 301.10 ± 3.9% | not timed | not timed | 988.10 ± 0.3% | | 1.00 | 1.22 | 3.28 |
| 10-bounded-repeat/letters-en | 1833 | 486.07 ± 2.9% | not timed | not timed | 430.95 ± 0.3% | 16.80 ± 2.0% | not timed | not timed | 485.93 ± 0.4% | | 1.00 | 1.13 | 28.93 |
| 10-bounded-repeat/letters-ru | 3475 | 432.47 ± 0.9% | not timed | not timed | 408.82 ± 0.6% | 19.52 ± 14.0% | not timed | not timed | 433.17 ± 0.3% | | 1.00 | 1.06 | 22.15 |
| 10-bounded-repeat/context | 53 | 87.72 ± 3.7% | not timed | not timed | 56.33 ± 9.5% | 16.84 ± 0.3% | not timed | not timed | 87.95 ± 3.8% | | 1.00 | 1.56 | 5.21 |
| 10-bounded-repeat/capitals | 11 | 558.48 ± 7.9% | not timed | not timed | 532.95 ± 0.2% | 30.88 ± 0.4% | not timed | not timed | 557.84 ± 8.2% | | 1.00 | 1.05 | 18.08 |
| 11-unstructured-to-json/extract | 600 | 60.67 ± 0.8% | not timed | not timed | 62.05 ± 0.9% | 22.18 ± 4.5% | not timed | not timed | 60.41 ± 2.1% | | 1.00 | 0.98 | 2.74 |
| 12-dictionary/single | 1 | 463.91 ± 1.8% | not timed | not timed | 443.16 ± 0.2% | 0.32 ± 3.5% | not timed | not timed | 463.76 ± 1.7% | | 1.00 | 1.05 | 1445.87 |
| 14-quadratic/1x | 100 | 21.98 ± 0.6% | not timed | not timed | 9.08 ± 4.4% | 0.81 ± 6.2% | not timed | not timed | 21.95 ± 1.9% | | 1.00 | 2.42 | 27.25 |
| 14-quadratic/2x | 200 | 19.94 ± 1.0% | not timed | not timed | 4.91 ± 0.4% | 0.43 ± 2.3% | not timed | not timed | 19.90 ± 0.6% | | 1.00 | 4.06 | 46.28 |
| 14-quadratic/10x | 1000 | 11.64 ± 1.1% | not timed | not timed | 1.05 ± 0.5% | 0.09 ± 0.8% | not timed | not timed | 11.61 ± 0.8% | | 1.00 | 11.06 | 125.35 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.96 ± 2.2% | not timed | not timed | 0.39 ± 0.7% | 0.49 ± 4.6% | not timed | not timed | 0.97 ± 1.6% | | 1.00 | 2.47 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 101.40 ± 1.0% | not timed | not timed | 12.96 ± 0.9% | 126.23 ± 6.7% | not timed | not timed | 101.46 ± 0.2% | | 1.00 | 7.82 | 0.80 |
| 05-lexer-veryl/compile-single | 1 | 11.96 ± 1.9% | not timed | not timed | 2.38 ± 0.6% | 5.96 ± 2.4% | not timed | not timed | 11.96 ± 0.7% | | 1.00 | 5.03 | 2.01 |
| 07-unicode-character-data/compile | 1 | 102.63 ± 13.4% | not timed | not timed | 25.27 ± 2.8% | 33.40 ± 3.2% | not timed | not timed | 102.66 ± 0.9% | | 1.00 | 4.06 | 3.07 |
| 09-aws-keys/compile-full | 1 | 43.42 ± 3.0% | not timed | not timed | 7.36 ± 5.4% | 20.23 ± 31.3% | not timed | not timed | 43.33 ± 2.4% | | 1.00 | 5.90 | 2.15 |
| 09-aws-keys/compile-quick | 1 | 156.64 ± 3.5% | not timed | not timed | 44.81 ± 4.0% | 116.59 ± 5.4% | not timed | not timed | 157.52 ± 2.0% | | 0.99 | 3.50 | 1.34 |
| 10-bounded-repeat/compile-context | 1 | 49.37 ± 1.4% | not timed | not timed | 11.55 ± 1.4% | 15.30 ± 3.2% | not timed | not timed | 49.18 ± 9.0% | | 1.00 | 4.27 | 3.23 |
| 10-bounded-repeat/compile-capitals | 1 | 68.69 ± 4.9% | not timed | not timed | 8.74 ± 0.5% | 22.39 ± 3.8% | not timed | not timed | 69.53 ± 0.7% | | 0.99 | 7.86 | 3.07 |
| 11-unstructured-to-json/compile | 1 | 156.15 ± 0.8% | not timed | not timed | 37.49 ± 0.8% | 60.67 ± 5.2% | not timed | not timed | 155.85 ± 0.8% | | 1.00 | 4.16 | 2.57 |
| 12-dictionary/compile-single | 1 | 0.28 ± 3.2% | not timed | not timed | 0.07 ± 2.6% | 0.08 ± 6.0% | not timed | not timed | 0.28 ± 5.2% | | 1.01 | 4.11 | 3.44 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.48 ± 3.5% | not timed | not timed | 5.67 ± 1.1% | 0.51 ± 17.1% | not timed | not timed | 5.37 ± 3.6% | | 1.02 | 0.97 | 10.65 |
| dictionary/search/english-10 | 690 | 355.58 ± 15.9% | not timed | not timed | 106.95 ± 3.3% | 0.00 ± 0.4% | not timed | not timed | 364.28 ± 17.3% | | 0.98 | 3.32 | 72030.88 |
| dictionary/search/english-15 | 15 | 458.46 ± 1.5% | not timed | not timed | 442.85 ± 2.4% | 0.28 ± 1.0% | not timed | not timed | 459.67 ± 1.4% | | 1.00 | 1.04 | 1639.73 |
| folly/awyer-inn-busted | 1 | 18930.47 ± 0.7% | not timed | not timed | 106.94 ± 0.1% | 36.39 ± 4.1% | not timed | not timed | 18885.68 ± 1.9% | | 1.00 | 177.01 | 520.17 |
| folly/literal-never-match-rare | 0 | 54670.94 ± 4.5% | not timed | not timed | 40129.58 ± 21.9% | 54043.89 ± 0.6% | not timed | not timed | 54666.45 ± 0.7% | | 1.00 | 1.36 | 1.01 |
| folly/literal-never-match-frequent | 0 | 20392.60 ± 0.5% | not timed | not timed | 39918.47 ± 1.6% | 2087.48 ± 0.3% | not timed | not timed | 20409.83 ± 0.6% | | 1.00 | 0.51 | 9.77 |
| folly/literal-never-match-tricksy | 1 | 21967.08 ± 0.5% | not timed | not timed | 4786.24 ± 1.9% | 1502.69 ± 0.8% | not timed | not timed | 21935.08 ± 1.3% | | 1.00 | 4.59 | 14.62 |
| grep/every-line | 239963 | 1203.38 ± 2.2% | not timed | not timed | 753.94 ± 4.3% | 305.02 ± 37.7% | not timed | not timed | 1201.70 ± 3.3% | | 1.00 | 1.60 | 3.95 |
| grep/long-words-ascii | 5073 | 489.39 ± 0.5% | not timed | not timed | 407.82 ± 14.2% | 37.01 ± 7.8% | not timed | not timed | 488.71 ± 0.5% | | 1.00 | 1.20 | 13.22 |
| imported/leipzig/twain | 811 | 44972.67 ± 2.8% | not timed | not timed | 36394.18 ± 1.7% | 10220.25 ± 21.1% | not timed | not timed | 44842.16 ± 1.4% | | 1.00 | 1.24 | 4.40 |
| imported/leipzig/twain-insensitive | 965 | 15298.73 ± 1.8% | not timed | not timed | 11185.53 ± 0.5% | 33.21 ± 5.1% | not timed | not timed | 15384.79 ± 2.4% | | 0.99 | 1.37 | 460.67 |
| imported/leipzig/shing | 1540 | 22478.79 ± 5.2% | not timed | not timed | 18712.00 ± 1.2% | 28.25 ± 4.3% | not timed | not timed | 22495.59 ± 4.4% | | 1.00 | 1.20 | 795.70 |
| imported/leipzig/huck-saw | 262 | 20308.75 ± 5.0% | not timed | not timed | 15718.96 ± 1.3% | 27.48 ± 0.9% | not timed | not timed | 20740.78 ± 1.3% | | 0.98 | 1.29 | 738.92 |
| imported/leipzig/word-ending-nn | 262 | 534.29 ± 0.1% | not timed | not timed | 532.78 ± 0.2% | 21.48 ± 0.9% | not timed | not timed | 534.05 ± 0.2% | | 1.00 | 1.00 | 24.87 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9544.88 ± 12.4% | not timed | not timed | 3016.12 ± 2.1% | 9.60 ± 2.9% | not timed | not timed | 9550.63 ± 1.3% | | 1.00 | 3.16 | 994.33 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 17070.75 ± 2.0% | not timed | not timed | 14286.76 ± 2.0% | 15.03 ± 3.7% | not timed | not timed | 17158.28 ± 2.9% | | 0.99 | 1.19 | 1135.94 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4978.80 ± 14.8% | not timed | not timed | 705.38 ± 1.8% | 9.48 ± 0.8% | not timed | not timed | 4982.53 ± 13.1% | | 1.00 | 7.06 | 525.43 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14621.84 ± 1.5% | not timed | not timed | 530.93 ± 0.7% | 9.84 ± 3.9% | not timed | not timed | 14751.46 ± 1.7% | | 0.99 | 27.54 | 1485.48 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13965.45 ± 2.3% | not timed | not timed | 531.32 ± 0.2% | 8.37 ± 3.5% | not timed | not timed | 14027.10 ± 2.6% | | 1.00 | 26.28 | 1668.59 |
| imported/leipzig/tom-river | 2 | 10930.51 ± 2.0% | not timed | not timed | 11179.46 ± 0.4% | 26.47 ± 2.9% | not timed | not timed | 10889.61 ± 1.7% | | 1.00 | 0.98 | 412.91 |
| imported/leipzig/ing | 78424 | 520.58 ± 2.1% | not timed | not timed | 492.50 ± 0.1% | 23.21 ± 4.3% | not timed | not timed | 508.49 ± 1.4% | | 1.02 | 1.06 | 22.43 |
| imported/leipzig/ing-whitespace | 55248 | 1534.07 ± 0.7% | not timed | not timed | 1871.00 ± 0.7% | 16.87 ± 2.7% | not timed | not timed | 1534.99 ± 0.4% | | 1.00 | 0.82 | 90.93 |
| imported/leipzig/awyer-inn | 209 | 9019.62 ± 3.9% | not timed | not timed | 11493.02 ± 0.1% | 18.57 ± 1.5% | not timed | not timed | 9105.61 ± 1.7% | | 0.99 | 0.78 | 485.66 |
| imported/leipzig/quotes-bounded | 8886 | 2015.61 ± 0.5% | not timed | not timed | 2859.03 ± 0.4% | 30.38 ± 2.6% | not timed | not timed | 2014.03 ± 1.4% | | 1.00 | 0.70 | 66.35 |
| imported/leipzig/non-ascii-alternate | 2 | 30689.27 ± 3.1% | not timed | not timed | 16508.57 ± 0.6% | 40.00 ± 1.2% | not timed | not timed | 30600.24 ± 2.9% | | 1.00 | 1.86 | 767.18 |
| imported/leipzig/math-symbols | 69 | 2092.00 ± 1.8% | not timed | not timed | 529.35 ± 1.1% | 29.78 ± 4.1% | not timed | not timed | 2086.18 ± 2.5% | | 1.00 | 3.95 | 70.26 |
| imported/leipzig/bounded-strings-ending-z | 0 | 532.23 ± 1.7% | not timed | not timed | 533.12 ± 1.4% | 18.60 ± 6.4% | not timed | not timed | 533.77 ± 2.3% | | 1.00 | 1.00 | 28.61 |
| imported/lh3lh3-reb/uri | 17549 | 745.60 ± 4.5% | not timed | not timed | 848.66 ± 3.3% | 17.83 ± 1.9% | not timed | not timed | 743.40 ± 3.2% | | 1.00 | 0.88 | 41.81 |
| imported/lh3lh3-reb/email | 15057 | 1210.92 ± 2.0% | not timed | not timed | 890.28 ± 4.7% | 18.33 ± 2.6% | not timed | not timed | 1209.18 ± 1.3% | | 1.00 | 1.36 | 66.07 |
| imported/lh3lh3-reb/date | 668 | 973.94 ± 2.7% | not timed | not timed | 773.66 ± 4.2% | 41.82 ± 5.9% | not timed | not timed | 965.39 ± 3.7% | | 1.01 | 1.26 | 23.29 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 635.49 ± 1.1% | not timed | not timed | 370.16 ± 2.3% | 9.34 ± 1.4% | not timed | not timed | 628.36 ± 2.8% | | 1.01 | 1.72 | 68.00 |
| imported/mariomka/email | 92 | 27910.08 ± 7.2% | not timed | not timed | 38664.02 ± 0.7% | 28.29 ± 10.1% | not timed | not timed | 28550.34 ± 2.5% | | 0.98 | 0.72 | 986.62 |
| imported/mariomka/uri | 5301 | 5245.57 ± 2.4% | not timed | not timed | 6483.36 ± 0.6% | 28.17 ± 10.2% | not timed | not timed | 5205.38 ± 2.0% | | 1.01 | 0.81 | 186.23 |
| imported/mariomka/ip | 5 | 2138.27 ± 2.8% | not timed | not timed | 2042.98 ± 0.1% | 17.40 ± 7.7% | not timed | not timed | 2134.57 ± 4.0% | | 1.00 | 1.05 | 122.89 |
| imported/rsc/no-exponential | 0 | 667.31 ± 4.3% | not timed | not timed | 335.14 ± 7.2% | 13.32 ± 9.7% | not timed | not timed | 653.50 ± 16.8% | | 1.02 | 1.99 | 50.11 |
| imported/rsc/literal | 1 | 2039.23 ± 9.3% | not timed | not timed | 1678.12 ± 0.6% | 148.61 ± 23.9% | not timed | not timed | 1953.19 ± 34.0% | | 1.04 | 1.22 | 13.72 |
| imported/rsc/not-literal | 2 | 751.08 ± 5.9% | not timed | not timed | 724.76 ± 0.2% | 19.87 ± 8.0% | not timed | not timed | 770.27 ± 4.0% | | 0.98 | 1.04 | 37.80 |
| imported/rsc/match-class | 1 | 1561.15 ± 6.6% | not timed | not timed | 1470.98 ± 0.3% | 48.12 ± 3.1% | not timed | not timed | 1565.21 ± 6.7% | | 1.00 | 1.06 | 32.44 |
| imported/rsc/match-class-in-range | 1 | 1538.54 ± 3.3% | not timed | not timed | 2659.68 ± 2.2% | 49.48 ± 12.9% | not timed | not timed | 1566.00 ± 2.7% | | 0.98 | 0.58 | 31.09 |
| imported/rsc/match-class-unicode | 1 | 489.28 ± 0.9% | not timed | not timed | 456.67 ± 1.4% | 57.79 ± 1.2% | not timed | not timed | 489.16 ± 0.5% | | 1.00 | 1.07 | 8.47 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1148.94 ± 34.2% | not timed | not timed | 897.42 ± 1.7% | 265.51 ± 3.2% | not timed | not timed | 1152.46 ± 6.5% | | 1.00 | 1.28 | 4.33 |
| imported/rsc/anchored-literal-long-non-match | 0 | 18080.93 ± 2.6% | not timed | not timed | 13476.04 ± 0.2% | 3979.93 ± 1.5% | not timed | not timed | 17623.32 ± 46.7% | | 1.03 | 1.34 | 4.54 |
| imported/rsc/anchored-literal-short-match | 4 | 606.78 ± 12.7% | not timed | not timed | 516.55 ± 0.5% | 81.26 ± 5.2% | not timed | not timed | 589.69 ± 23.1% | | 1.03 | 1.17 | 7.47 |
| imported/rsc/anchored-literal-long-match | 4 | 8944.22 ± 5.9% | not timed | not timed | 7725.39 ± 1.1% | 1201.02 ± 23.9% | not timed | not timed | 9101.40 ± 31.3% | | 0.98 | 1.16 | 7.45 |
| imported/rsc/one-pass-short | 17 | 413.37 ± 20.3% | not timed | not timed | 222.54 ± 0.2% | 27.34 ± 12.5% | not timed | not timed | 409.96 ± 1.9% | | 1.01 | 1.86 | 15.12 |
| imported/rsc/one-pass-short-not | 17 | 262.13 ± 7.8% | not timed | not timed | 230.00 ± 8.3% | 21.48 ± 50.3% | not timed | not timed | 262.80 ± 1.5% | | 1.00 | 1.14 | 12.20 |
| imported/rsc/one-pass-long-prefix | 26 | 373.16 ± 0.9% | not timed | not timed | 284.48 ± 0.4% | 93.60 ± 14.9% | not timed | not timed | 318.49 ± 6.9% | | 1.17 | 1.31 | 3.99 |
| imported/rsc/one-pass-long-prefix-not | 26 | 381.29 ± 8.5% | not timed | not timed | 278.93 ± 14.6% | 65.81 ± 50.6% | not timed | not timed | 322.90 ± 4.3% | | 1.18 | 1.37 | 5.79 |
| imported/rsc/long-needle1 | 31 | 53043.95 ± 0.8% | not timed | not timed | 39640.19 ± 1.5% | 3.13 ± 2.9% | not timed | not timed | 52975.33 ± 1.4% | | 1.00 | 1.34 | 16937.40 |
| imported/rsc/long-needle2 | 31 | 56258.83 ± 0.3% | not timed | not timed | 166.88 ± 3.3% | 3.22 ± 3.5% | not timed | not timed | 56304.75 ± 1.8% | | 1.00 | 337.12 | 17477.32 |
| imported/rsc/easy0-32 | 26 | 1425.00 ± 2.7% | not timed | not timed | 1368.87 ± 3.2% | 59.80 ± 12.9% | not timed | not timed | 1418.88 ± 3.2% | | 1.00 | 1.04 | 23.83 |
| imported/rsc/easy0-1k | 26 | 16437.22 ± 1.3% | not timed | not timed | 15412.70 ± 1.3% | 997.28 ± 15.1% | not timed | not timed | 16520.37 ± 2.4% | | 0.99 | 1.07 | 16.48 |
| imported/rsc/easy0-32k | 26 | 53171.03 ± 1.4% | not timed | not timed | 38470.78 ± 0.3% | 20559.86 ± 36.0% | not timed | not timed | 53206.50 ± 0.3% | | 1.00 | 1.38 | 2.59 |
| imported/rsc/easy0-1mb | 26 | 56007.16 ± 3.5% | not timed | not timed | 39860.99 ± 1.0% | 54507.77 ± 0.8% | not timed | not timed | 55857.51 ± 1.4% | | 1.00 | 1.41 | 1.03 |
| imported/rsc/easy1-32 | 19 | 724.10 ± 4.2% | not timed | not timed | 646.39 ± 1.8% | 69.74 ± 25.8% | not timed | not timed | 719.95 ± 4.6% | | 1.01 | 1.12 | 10.38 |
| imported/rsc/easy1-1k | 19 | 14581.70 ± 5.7% | not timed | not timed | 13250.76 ± 0.6% | 1312.44 ± 9.9% | not timed | not timed | 14809.93 ± 0.4% | | 0.98 | 1.10 | 11.11 |
| imported/rsc/easy1-32k | 19 | 459146.36 ± 2.2% | not timed | not timed | 410022.90 ± 5.1% | 21886.69 ± 5.1% | not timed | not timed | 456246.39 ± 2.5% | | 1.01 | 1.12 | 20.98 |
| imported/rsc/easy1-1mb | 19 | 14859899.06 ± 1.4% | not timed | not timed | 13311643.63 ± 0.8% | 52879.12 ± 9.0% | not timed | not timed | 14845590.99 ± 0.7% | | 1.00 | 1.12 | 281.02 |
| imported/rsc/medium-32 | 27 | 688.50 ± 0.6% | not timed | not timed | 627.36 ± 0.5% | 34.30 ± 12.0% | not timed | not timed | 685.17 ± 1.7% | | 1.00 | 1.10 | 20.07 |
| imported/rsc/medium-1k | 27 | 12155.77 ± 1.1% | not timed | not timed | 11011.88 ± 0.4% | 52.31 ± 7.0% | not timed | not timed | 12273.63 ± 1.0% | | 0.99 | 1.10 | 232.39 |
| imported/rsc/medium-32k | 27 | 382290.02 ± 1.1% | not timed | not timed | 349147.68 ± 2.0% | 36.07 ± 13.2% | not timed | not timed | 379766.88 ± 0.8% | | 1.01 | 1.09 | 10598.75 |
| imported/rsc/medium-1mb | 27 | 12137440.09 ± 1.1% | not timed | not timed | 11228611.43 ± 0.9% | 37.08 ± 12.7% | not timed | not timed | 12036025.87 ± 4.8% | | 1.01 | 1.08 | 327347.81 |
| imported/rsc/hard-32 | 58 | 374.35 ± 4.2% | not timed | not timed | 339.83 ± 0.5% | 22.58 ± 2.3% | not timed | not timed | 374.46 ± 0.4% | | 1.00 | 1.10 | 16.58 |
| imported/rsc/hard-1k | 27 | 11730.93 ± 0.6% | not timed | not timed | 11116.44 ± 4.7% | 18.51 ± 3.4% | not timed | not timed | 11595.72 ± 0.2% | | 1.01 | 1.06 | 633.86 |
| imported/rsc/hard-32k | 27 | 367924.99 ± 0.4% | not timed | not timed | 348556.07 ± 8.7% | 24.42 ± 3.0% | not timed | not timed | 358791.55 ± 0.4% | | 1.03 | 1.06 | 15068.55 |
| imported/rsc/hard-1mb | 51 | 7465786.75 ± 0.3% | not timed | not timed | 6751512.65 ± 6.0% | 23.89 ± 3.1% | not timed | not timed | 7410726.17 ± 5.2% | | 1.01 | 1.11 | 312487.18 |
| imported/rsc/reallyhard0-32 | 58 | 257.43 ± 0.7% | not timed | not timed | 210.72 ± 4.8% | 22.84 ± 7.9% | not timed | not timed | 256.41 ± 2.4% | | 1.00 | 1.22 | 11.27 |
| imported/rsc/reallyhard0-1k | 27 | 517.49 ± 0.5% | not timed | not timed | 509.79 ± 0.4% | 18.89 ± 2.7% | not timed | not timed | 516.48 ± 0.4% | | 1.00 | 1.02 | 27.40 |
| imported/rsc/reallyhard0-32k | 27 | 524.08 ± 1.1% | not timed | not timed | 531.94 ± 0.3% | 24.24 ± 4.1% | not timed | not timed | 528.02 ± 2.3% | | 0.99 | 0.99 | 21.62 |
| imported/rsc/reallyhard0-1mb | 51 | 533.56 ± 0.2% | not timed | not timed | 530.90 ± 0.5% | 24.31 ± 18.8% | not timed | not timed | 533.65 ± 0.3% | | 1.00 | 1.01 | 21.95 |
| imported/rsc/reallyreallyhard0-32 | 47 | 273.70 ± 4.5% | not timed | not timed | 184.22 ± 2.3% | 41.73 ± 10.8% | not timed | not timed | 273.66 ± 2.9% | | 1.00 | 1.49 | 6.56 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6396.70 ± 0.8% | not timed | not timed | 6508.64 ± 0.4% | 25.58 ± 7.0% | not timed | not timed | 6354.61 ± 1.0% | | 1.01 | 0.98 | 250.10 |
| imported/rsc/reallyreallyhard0-32k | 16 | 45276.49 ± 0.2% | not timed | not timed | 31805.39 ± 1.1% | 19.74 ± 6.0% | not timed | not timed | 45234.33 ± 9.5% | | 1.00 | 1.42 | 2293.40 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 51853.50 ± 7.0% | not timed | not timed | 39244.17 ± 4.4% | 20.94 ± 0.1% | not timed | not timed | 52559.33 ± 0.7% | | 0.99 | 1.32 | 2476.67 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 261.61 ± 13.2% | not timed | not timed | 188.46 ± 1.6% | 42.08 ± 8.7% | not timed | not timed | 264.35 ± 3.8% | | 0.99 | 1.39 | 6.22 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5153.13 ± 0.4% | not timed | not timed | 6612.98 ± 0.8% | 26.73 ± 3.1% | not timed | not timed | 5142.00 ± 1.0% | | 1.00 | 0.78 | 192.80 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 42056.05 ± 1.2% | not timed | not timed | 32990.03 ± 2.1% | 20.91 ± 6.9% | not timed | not timed | 42303.92 ± 0.3% | | 0.99 | 1.27 | 2011.06 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 51777.50 ± 2.3% | not timed | not timed | 39571.92 ± 0.7% | 20.93 ± 0.5% | not timed | not timed | 52034.91 ± 2.4% | | 1.00 | 1.31 | 2473.37 |
| imported/sherlock/name-sherlock | 776 | 37000.01 ± 2.0% | not timed | not timed | 31664.40 ± 1.1% | 9194.10 ± 54.5% | not timed | not timed | 37135.98 ± 4.8% | | 1.00 | 1.17 | 4.02 |
| imported/sherlock/name-holmes | 2766 | 21506.30 ± 0.8% | not timed | not timed | 18712.67 ± 1.6% | 3007.97 ± 2.7% | not timed | not timed | 21521.04 ± 9.5% | | 1.00 | 1.15 | 7.15 |
| imported/sherlock/name-sherlock-holmes | 1365 | 37659.33 ± 11.0% | not timed | not timed | 31748.51 ± 8.3% | 7297.19 ± 4.6% | not timed | not timed | 37827.94 ± 9.2% | | 1.00 | 1.19 | 5.16 |
| imported/sherlock/name-sherlock-casei | 816 | 34729.82 ± 2.0% | not timed | not timed | 9459.82 ± 0.8% | 26.44 ± 3.4% | not timed | not timed | 35026.06 ± 1.4% | | 0.99 | 3.67 | 1313.72 |
| imported/sherlock/name-holmes-casei | 2802 | 18454.49 ± 3.5% | not timed | not timed | 5915.57 ± 5.6% | 32.27 ± 13.8% | not timed | not timed | 18447.85 ± 0.5% | | 1.00 | 3.12 | 571.94 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 29847.43 ± 0.4% | not timed | not timed | 9078.31 ± 0.6% | 26.57 ± 2.8% | not timed | not timed | 29868.69 ± 0.4% | | 1.00 | 3.29 | 1123.49 |
| imported/sherlock/name-whitespace | 1461 | 21430.20 ± 1.9% | not timed | not timed | 22372.27 ± 2.6% | 6372.79 ± 36.7% | not timed | not timed | 21318.62 ± 2.1% | | 1.01 | 0.96 | 3.36 |
| imported/sherlock/name-alt1 | 1142 | 20789.83 ± 13.3% | not timed | not timed | 22455.82 ± 3.0% | 3560.46 ± 50.6% | not timed | not timed | 20831.81 ± 0.3% | | 1.00 | 0.93 | 5.84 |
| imported/sherlock/name-alt2 | 3542 | 12342.36 ± 0.3% | not timed | not timed | 7766.48 ± 0.3% | 24.09 ± 6.3% | not timed | not timed | 12318.13 ± 0.6% | | 1.00 | 1.59 | 512.44 |
| imported/sherlock/name-alt3 | 4507 | 8522.15 ± 0.8% | not timed | not timed | 6988.53 ± 0.3% | 7.89 ± 1.4% | not timed | not timed | 8499.49 ± 0.9% | | 1.00 | 1.22 | 1079.50 |
| imported/sherlock/name-alt3-casei | 4593 | 1581.81 ± 0.2% | not timed | not timed | 1075.54 ± 2.6% | 5.43 ± 12.3% | not timed | not timed | 1585.55 ± 0.4% | | 1.00 | 1.47 | 291.57 |
| imported/sherlock/name-alt4 | 3686 | 7159.62 ± 1.2% | not timed | not timed | 6016.32 ± 2.2% | 24.02 ± 2.3% | not timed | not timed | 7077.38 ± 0.4% | | 1.01 | 1.19 | 298.05 |
| imported/sherlock/name-alt4-casei | 4254 | 3136.54 ± 17.5% | not timed | not timed | 3084.24 ± 1.3% | 15.79 ± 4.3% | not timed | not timed | 3143.28 ± 1.6% | | 1.00 | 1.02 | 198.59 |
| imported/sherlock/name-alt5 | 4028 | 10548.75 ± 0.9% | not timed | not timed | 7386.97 ± 0.4% | 17.47 ± 4.1% | not timed | not timed | 10509.08 ± 0.7% | | 1.00 | 1.43 | 603.90 |
| imported/sherlock/name-alt5-casei | 4104 | 4772.80 ± 2.4% | not timed | not timed | 2362.62 ± 2.3% | 11.10 ± 7.4% | not timed | not timed | 4789.93 ± 2.0% | | 1.00 | 2.02 | 429.85 |
| imported/sherlock/no-match-uncommon | 0 | 53953.40 ± 5.7% | not timed | not timed | 49207.58 ± 0.4% | 44937.14 ± 0.4% | not timed | not timed | 54300.14 ± 1.0% | | 0.99 | 1.10 | 1.20 |
| imported/sherlock/no-match-common | 0 | 51723.22 ± 3.1% | not timed | not timed | 47834.93 ± 3.6% | 1560.75 ± 2.1% | not timed | not timed | 51978.77 ± 1.8% | | 1.00 | 1.08 | 33.14 |
| imported/sherlock/no-match-really-common | 0 | 40678.25 ± 1.7% | not timed | not timed | 30844.07 ± 0.6% | 1573.98 ± 0.7% | not timed | not timed | 40757.08 ± 3.1% | | 1.00 | 1.32 | 25.84 |
| imported/sherlock/the-lower | 21654 | 2441.92 ± 1.8% | not timed | not timed | 2173.69 ± 0.8% | 224.09 ± 18.4% | not timed | not timed | 2444.70 ± 9.5% | | 1.00 | 1.12 | 10.90 |
| imported/sherlock/the-upper | 2223 | 16968.04 ± 2.4% | not timed | not timed | 18773.78 ± 2.9% | 2366.97 ± 14.2% | not timed | not timed | 17100.27 ± 1.3% | | 0.99 | 0.90 | 7.17 |
| imported/sherlock/the-casei | 23961 | 2303.89 ± 1.0% | not timed | not timed | 1127.61 ± 0.7% | 29.25 ± 3.2% | not timed | not timed | 2308.63 ± 0.9% | | 1.00 | 2.04 | 78.77 |
| imported/sherlock/everything-greedy | 581881 | 237.68 ± 1.8% | not timed | not timed | 145.08 ± 8.7% | 22.72 ± 24.8% | not timed | not timed | 237.84 ± 1.4% | | 1.00 | 1.64 | 10.46 |
| imported/sherlock/everything-greedy-nl | 594933 | 442.63 ± 0.8% | not timed | not timed | 178.09 ± 4.0% | 25.34 ± 7.3% | not timed | not timed | 443.03 ± 0.6% | | 1.00 | 2.49 | 17.47 |
| imported/sherlock/letters | 447175 | 48.78 ± 9.4% | not timed | not timed | 29.99 ± 0.5% | 5.05 ± 43.8% | not timed | not timed | 49.33 ± 6.5% | | 0.99 | 1.63 | 9.67 |
| imported/sherlock/letters-upper | 14180 | 375.67 ± 1.8% | not timed | not timed | 317.39 ± 0.8% | 23.83 ± 29.8% | not timed | not timed | 373.51 ± 6.9% | | 1.01 | 1.18 | 15.77 |
| imported/sherlock/letters-lower | 432995 | 49.51 ± 4.3% | not timed | not timed | 30.54 ± 0.3% | 4.84 ± 37.6% | not timed | not timed | 50.67 ± 8.5% | | 0.98 | 1.62 | 10.23 |
| imported/sherlock/words | 447639 | 90.96 ± 15.9% | not timed | not timed | 72.27 ± 0.6% | 11.29 ± 28.7% | not timed | not timed | 89.91 ± 2.8% | | 1.01 | 1.26 | 8.05 |
| imported/sherlock/before-holmes | 4073 | 9653.73 ± 1.0% | not timed | not timed | 9672.89 ± 1.8% | 18.69 ± 8.6% | not timed | not timed | 9526.10 ± 0.9% | | 1.01 | 1.00 | 516.55 |
| imported/sherlock/before-after-holmes | 2593 | 9113.76 ± 0.7% | not timed | not timed | 10978.33 ± 0.8% | 19.39 ± 7.3% | not timed | not timed | 9167.47 ± 0.4% | | 0.99 | 0.83 | 470.02 |
| imported/sherlock/holmes-cochar-watson | 150 | 7358.67 ± 0.7% | not timed | not timed | 5710.84 ± 0.4% | 26.75 ± 3.6% | not timed | not timed | 7390.29 ± 1.4% | | 1.00 | 1.29 | 275.11 |
| imported/sherlock/holmes-coword-watson | 14309 | 1117.65 ± 5.3% | not timed | not timed | 1072.83 ± 0.6% | 5.81 ± 0.4% | not timed | not timed | 1117.20 ± 0.4% | | 1.00 | 1.04 | 192.45 |
| imported/sherlock/quotes | 14437 | 1247.44 ± 0.7% | not timed | not timed | 1551.44 ± 0.8% | 28.99 ± 4.4% | not timed | not timed | 1247.38 ± 0.5% | | 1.00 | 0.80 | 43.03 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 25845.35 ± 1.3% | not timed | not timed | 24351.15 ± 1.8% | 31.82 ± 2.2% | not timed | not timed | 25902.25 ± 1.0% | | 1.00 | 1.06 | 812.13 |
| imported/sherlock/word-ending-n | 35297 | 401.26 ± 1.1% | not timed | not timed | 351.41 ± 0.5% | 20.11 ± 18.4% | not timed | not timed | 400.75 ± 0.5% | | 1.00 | 1.14 | 19.95 |
| imported/sherlock/repeated-class-negation | 2130 | 10842.84 ± 17.8% | not timed | not timed | 11735.43 ± 1.8% | 9.77 ± 3.0% | not timed | not timed | 10805.58 ± 2.4% | | 1.00 | 0.92 | 1109.58 |
| imported/sherlock/ing-suffix | 20547 | 482.59 ± 0.7% | not timed | not timed | 443.63 ± 0.4% | 24.40 ± 0.6% | not timed | not timed | 472.74 ± 1.7% | | 1.02 | 1.09 | 19.78 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1308.09 ± 0.3% | not timed | not timed | 1874.72 ± 7.6% | 17.70 ± 4.1% | not timed | not timed | 1309.34 ± 0.1% | | 1.00 | 0.70 | 73.90 |
| opt/accelerate/whole-line | 239963 | 423.79 ± 1.1% | not timed | not timed | 340.75 ± 0.2% | 75.56 ± 17.0% | not timed | not timed | 368.15 ± 0.7% | | 1.15 | 1.24 | 5.61 |
| opt/accelerate/non-dna | 16745 | 384.63 ± 1.2% | not timed | not timed | 369.27 ± 0.6% | 24.14 ± 21.6% | not timed | not timed | 367.01 ± 0.8% | | 1.05 | 1.04 | 15.93 |
| opt/backtrack/words-english | 40536 | 99.44 ± 1.3% | not timed | not timed | 89.25 ± 5.5% | 16.43 ± 9.7% | not timed | not timed | 99.11 ± 2.9% | | 1.00 | 1.11 | 6.05 |
| opt/fixed-length/too-small-ascii | 0 | 1005.69 ± 5.3% | not timed | not timed | 614.65 ± 3.2% | 98.73 ± 3.2% | not timed | not timed | 1008.54 ± 2.2% | | 1.00 | 1.64 | 10.19 |
| opt/fixed-length/too-big-ascii | 0 | 8119.78 ± 3.1% | not timed | not timed | 4879.48 ± 4.1% | 114.69 ± 20.3% | not timed | not timed | 8346.44 ± 7.1% | | 0.97 | 1.66 | 70.80 |
| opt/fixed-length/go33484-1 | 0 | 1577827.17 ± 6.6% | not timed | not timed | 931627.19 ± 1.7% | 66975.37 ± 2.0% | not timed | not timed | 1593083.06 ± 5.0% | | 0.99 | 1.69 | 23.56 |
| opt/fixed-length/go33484-2 | 0 | 1571108.46 ± 4.2% | not timed | not timed | 914524.78 ± 5.9% | 18750.03 ± 1.9% | not timed | not timed | 1569971.05 ± 8.1% | | 1.00 | 1.72 | 83.79 |
| opt/fixed-length/go33484-3 | 0 | 159120.47 ± 7.0% | not timed | not timed | 92811.07 ± 8.6% | 746.22 ± 0.7% | not timed | not timed | 158875.85 ± 2.6% | | 1.00 | 1.71 | 213.23 |
| opt/literal-alt/one-pattern | 1 | 507.71 ± 3.3% | not timed | not timed | 483.98 ± 0.2% | 0.29 ± 1.6% | not timed | not timed | 504.43 ± 1.9% | | 1.01 | 1.05 | 1722.79 |
| opt/onepass/fn-predicate | 916 | 332.11 ± 1.8% | not timed | not timed | 331.39 ± 0.5% | 163.62 ± 45.2% | not timed | not timed | 330.95 ± 8.2% | | 1.00 | 1.00 | 2.03 |
| opt/onepass/first-three-words-english | 35128 | 128.63 ± 1.9% | not timed | not timed | 190.51 ± 0.6% | 59.77 ± 18.8% | not timed | not timed | 128.76 ± 0.9% | | 1.00 | 0.68 | 2.15 |
| opt/prefilter/literal-english | 1 | 53462.40 ± 1.0% | not timed | not timed | 39016.99 ± 1.8% | 19194.41 ± 1.0% | not timed | not timed | 53624.63 ± 0.9% | | 1.00 | 1.37 | 2.79 |
| opt/prefilter/literal-casei-english | 1 | 36854.22 ± 1.8% | not timed | not timed | 11850.78 ± 0.7% | 28.72 ± 4.3% | not timed | not timed | 37013.36 ± 0.9% | | 1.00 | 3.11 | 1283.23 |
| opt/prefilter/literal-russian | 1 | 52994.56 ± 2.5% | not timed | not timed | 40152.87 ± 1.3% | 1585.05 ± 0.4% | not timed | not timed | 53283.20 ± 0.6% | | 0.99 | 1.32 | 33.43 |
| opt/prefilter/literal-casei-russian | 1 | 21758.45 ± 0.6% | not timed | not timed | 8239.76 ± 1.1% | 29.77 ± 5.5% | not timed | not timed | 21847.36 ± 0.3% | | 1.00 | 2.64 | 730.90 |
| opt/prefilter/rust-functions | 948 | 11799.32 ± 1.6% | not timed | not timed | 10527.09 ± 1.4% | 1555.40 ± 2.6% | not timed | not timed | 11811.48 ± 0.7% | | 1.00 | 1.12 | 7.59 |
| opt/reverse-anchored/word-end | 1 | 29731062.09 ± 5.3% | not timed | not timed | 22733190.46 ± 11.3% | 41.77 ± 8.6% | not timed | not timed | 29575814.04 ± 4.3% | | 1.01 | 1.31 | 711782.16 |
| opt/reverse-inner/holmes | 2593 | 9161.40 ± 1.1% | not timed | not timed | 10662.70 ± 1.2% | 20.29 ± 1.7% | not timed | not timed | 9172.30 ± 1.4% | | 1.00 | 0.86 | 451.45 |
| opt/reverse-inner/email | 47 | 52973.60 ± 8.3% | not timed | not timed | 57722.95 ± 7.2% | 27.61 ± 0.4% | not timed | not timed | 52909.42 ± 9.3% | | 1.00 | 0.92 | 1918.30 |
| opt/reverse-inner/factored-prefix | 3542 | 519.75 ± 0.4% | not timed | not timed | 514.35 ± 0.7% | 10.91 ± 1.7% | not timed | not timed | 519.04 ± 0.4% | | 1.00 | 1.01 | 47.66 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17802.81 ± 1.7% | not timed | not timed | 530.87 ± 0.4% | 62.90 ± 21.6% | not timed | not timed | 17843.05 ± 1.1% | | 1.00 | 33.54 | 283.05 |
| opt/reverse-inner/no-quadratic-forward | 0 | 622.81 ± 8.9% | not timed | not timed | 246.21 ± 9.1% | 11.26 ± 0.6% | not timed | not timed | 622.65 ± 4.8% | | 1.00 | 2.53 | 55.30 |
| opt/reverse-suffix/holmes | 4073 | 9678.55 ± 2.9% | not timed | not timed | 9753.68 ± 1.4% | 20.23 ± 0.4% | not timed | not timed | 9563.82 ± 0.7% | | 1.01 | 0.99 | 478.51 |
| opt/reverse-suffix/no-quadratic | 0 | 17542.27 ± 1.5% | not timed | not timed | 530.12 ± 3.7% | 63.50 ± 2.1% | not timed | not timed | 17551.95 ± 0.4% | | 1.00 | 33.09 | 276.26 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 139.63 ± 28.6% | not timed | not timed | 137.47 ± 4.6% | 9.94 ± 18.5% | not timed | not timed | 140.78 ± 6.3% | | 0.99 | 1.02 | 14.05 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 140.29 ± 1.0% | not timed | not timed | 135.77 ± 0.9% | 9.90 ± 19.7% | not timed | not timed | 137.72 ± 12.8% | | 1.02 | 1.03 | 14.17 |
| reported/i1095-word-repetition/unicode-search | 512 | 143.21 ± 98.5% | not timed | not timed | 0.39 ± 1.0% | 91.28 ± 3.6% | not timed | not timed | 148.86 ± 82.3% | | 0.96 | 363.24 | 1.57 |
| reported/i1095-word-repetition/ascii-search | 256 | 268.06 ± 0.4% | not timed | not timed | 244.66 ± 0.4% | 79.22 ± 1.3% | not timed | not timed | 266.91 ± 0.2% | | 1.00 | 1.10 | 3.38 |
| reported/i13-subset-regex/original-ascii | 4094 | 9479.16 ± 2.7% | not timed | not timed | 3089.21 ± 3.8% | 9.66 ± 0.8% | not timed | not timed | 9561.71 ± 4.8% | | 0.99 | 3.07 | 980.95 |
| reported/i13-subset-regex/original-unicode | 4094 | 9497.90 ± 2.2% | not timed | not timed | 170.77 ± 2.4% | 9.49 ± 3.0% | not timed | not timed | 9534.34 ± 1.3% | | 1.00 | 55.62 | 1000.58 |
| reported/i13-subset-regex/big-ascii | 1955 | 8980.61 ± 1.4% | not timed | not timed | 43.80 ± 1.8% | 8.21 ± 2.2% | not timed | not timed | 8944.46 ± 2.0% | | 1.00 | 205.03 | 1094.42 |
| reported/i13-subset-regex/big-unicode | 1955 | 8971.67 ± 1.4% | not timed | not timed | 7.86 ± 55.3% | 8.27 ± 0.9% | not timed | not timed | 8943.64 ± 1.4% | | 1.00 | 1142.13 | 1084.84 |
| reported/i13-subset-regex/huge-ascii | 55 | 8375.91 ± 7.2% | not timed | not timed | 7.28 ± 0.5% | 7.22 ± 4.5% | not timed | not timed | 8425.10 ± 1.9% | | 0.99 | 1151.09 | 1159.76 |
| reported/i13-subset-regex/huge-unicode | 55 | 8269.72 ± 1.4% | not timed | not timed | 7.19 ± 0.6% | 7.13 ± 2.9% | not timed | not timed | 8221.79 ± 3.3% | | 1.01 | 1149.68 | 1159.51 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.28 ± 2.7% | not timed | not timed | 7.15 ± 1.0% | 6.97 ± 4.4% | not timed | not timed | 5.24 ± 0.7% | | 1.01 | 0.74 | 0.76 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.16 ± 1.6% | not timed | not timed | 7.02 ± 1.5% | 6.96 ± 1.5% | not timed | not timed | 5.26 ± 1.4% | | 0.98 | 0.74 | 0.74 |
| reported/i787-keywords/ascii | 5674 | 407.99 ± 0.8% | not timed | not timed | 122.46 ± 0.7% | 5.24 ± 4.2% | not timed | not timed | 405.84 ± 1.3% | | 1.01 | 3.33 | 77.84 |
| reported/i787-keywords/opt-ascii | 5674 | 407.23 ± 0.3% | not timed | not timed | 211.52 ± 0.8% | 8.68 ± 3.0% | not timed | not timed | 408.53 ± 0.9% | | 1.00 | 1.93 | 46.91 |
| slow/quadratic-regex-1x | 100 | 6.22 ± 5.2% | not timed | not timed | 4.50 ± 0.6% | 0.02 ± 4.4% | not timed | not timed | 6.15 ± 9.5% | | 1.01 | 1.38 | 337.47 |
| slow/quadratic-regex-2x | 199 | 2.94 ± 1.2% | not timed | not timed | 2.46 ± 1.6% | 0.00 ± 3.1% | not timed | not timed | 2.91 ± 11.0% | | 1.01 | 1.20 | 632.74 |
| slow/quadratic-haystack-1x | 100 | 20.55 ± 6.8% | not timed | not timed | 8.90 ± 3.7% | 0.76 ± 15.0% | not timed | not timed | 20.51 ± 57.4% | | 1.00 | 2.31 | 27.09 |
| slow/quadratic-haystack-2x | 200 | 18.87 ± 7.8% | not timed | not timed | 4.89 ± 3.3% | 0.43 ± 15.3% | not timed | not timed | 18.75 ± 8.4% | | 1.01 | 3.86 | 44.01 |
| unicode/codepoints/any-one | 1112064 | 266.01 ± 7.6% | not timed | not timed | 185.34 ± 1.3% | 16.37 ± 18.9% | not timed | not timed | 262.84 ± 52.1% | | 1.01 | 1.44 | 16.25 |
| unicode/codepoints/any-all | 4382592 | 250.43 ± 7.2% | not timed | not timed | 233.94 ± 3.1% | 94.04 ± 4.2% | not timed | not timed | 250.70 ± 4.4% | | 1.00 | 1.07 | 2.66 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.33 ± 1.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 534.06 ± 0.6% | not timed | not timed | 532.49 ± 0.2% | 112.66 ± 1.6% | not timed | not timed | 534.82 ± 0.2% | | 1.00 | 1.00 | 4.74 |
| unicode/overlapping-words/ascii | 6156 | 29.97 ± 5.0% | not timed | not timed | 33.95 ± 1.9% | 3.48 ± 4.6% | not timed | not timed | 30.02 ± 6.5% | | 1.00 | 0.88 | 8.62 |
| unicode/overlapping-words/english | 6156 | 15.06 ± 2.5% | not timed | not timed | 2.94 ± 0.3% | 2.09 ± 83.0% | not timed | not timed | 14.66 ± 13.1% | | 1.03 | 5.12 | 7.22 |
| unicode/overlapping-words/russian | 5710 | 7.72 ± 10.2% | not timed | not timed | 2.92 ± 1.4% | 5.07 ± 12.7% | not timed | not timed | 7.15 ± 0.3% | | 1.08 | 2.64 | 1.52 |
| unicode/word/boundary-any-english | 450561 | 105.17 ± 26.0% | not timed | not timed | 69.51 ± 11.1% | 10.02 ± 18.5% | not timed | not timed | 104.70 ± 4.8% | | 1.00 | 1.51 | 10.49 |
| unicode/word/boundary-long-english | 3466 | 530.51 ± 0.9% | not timed | not timed | 522.63 ± 1.0% | 25.97 ± 1.4% | not timed | not timed | 530.48 ± 1.0% | | 1.00 | 1.02 | 20.43 |
| unicode/word/around-holmes-english | 27 | 41606.29 ± 2.2% | not timed | not timed | 38002.06 ± 2.4% | 18.30 ± 3.7% | not timed | not timed | 41732.67 ± 2.1% | | 1.00 | 1.09 | 2272.96 |
| wild/bibleref/long | 874 | 477.11 ± 1.5% | not timed | not timed | 489.31 ± 0.5% | 5.55 ± 5.5% | not timed | not timed | 475.22 ± 1.3% | | 1.00 | 0.98 | 85.94 |
| wild/bibleref/short | 30 | 19.67 ± 3.5% | not timed | not timed | 25.97 ± 0.8% | 9.50 ± 34.8% | not timed | not timed | 19.83 ± 4.4% | | 0.99 | 0.76 | 2.07 |
| wild/bibleref/line | 874 | 389.05 ± 2.2% | not timed | not timed | 217.08 ± 0.5% | 7.33 ± 20.0% | not timed | not timed | 392.92 ± 2.2% | | 0.99 | 1.79 | 53.10 |
| wild/caddy/caddy | 6 | 344.03 ± 8.4% | not timed | not timed | 241.93 ± 1.6% | 62.18 ± 17.8% | not timed | not timed | 346.60 ± 10.2% | | 0.99 | 1.42 | 5.53 |
| wild/dot-star-capture/rust-src-tools | 6 | 1193.58 ± 13.7% | not timed | not timed | 353.53 ± 2.5% | 11.37 ± 2.0% | not timed | not timed | 1181.50 ± 7.0% | | 1.01 | 3.38 | 104.97 |
| wild/ruff/noqa | 84 | 430.30 ± 1.2% | not timed | not timed | 436.63 ± 0.9% | 15.74 ± 3.1% | not timed | not timed | 428.97 ± 1.1% | | 1.00 | 0.99 | 27.34 |
| wild/ruff/unnecessary-coding-comment | 16 | 900.45 ± 8.3% | not timed | not timed | 574.78 ± 2.5% | 65.16 ± 8.4% | not timed | not timed | 888.52 ± 0.8% | | 1.01 | 1.57 | 13.82 |
| wild/ruff/string-quote-prefix | 2972 | 1339.74 ± 2.6% | not timed | not timed | 454.14 ± 1.3% | 301.12 ± 35.5% | not timed | not timed | 1341.32 ± 3.4% | | 1.00 | 2.95 | 4.45 |
| wild/ruff/space-around-operator | 1224378 | 186.40 ± 4.7% | not timed | not timed | 178.93 ± 0.5% | 14.37 ± 4.6% | not timed | not timed | 182.89 ± 4.8% | | 1.02 | 1.04 | 12.97 |
| wild/ruff/shebang | 282 | 904.58 ± 3.7% | not timed | not timed | 327.37 ± 1.4% | 82.92 ± 26.2% | not timed | not timed | 924.00 ± 2.4% | | 0.98 | 2.76 | 10.91 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17939.21 ± 8.7% | not timed | not timed | 19758.69 ± 0.9% | 6355.99 ± 1.0% | not timed | not timed | 17396.70 ± 0.7% | | 1.03 | 0.91 | 2.82 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16849.47 ± 1.3% | not timed | not timed | 18607.36 ± 0.9% | 5944.09 ± 1.1% | not timed | not timed | 16774.63 ± 3.0% | | 1.00 | 0.91 | 2.83 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 17168.24 ± 0.8% | not timed | not timed | 19372.41 ± 1.7% | 6083.91 ± 0.7% | not timed | not timed | 17189.62 ± 0.7% | | 1.00 | 0.89 | 2.82 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14719.62 ± 0.8% | not timed | not timed | 19313.13 ± 0.9% | 6081.91 ± 2.3% | not timed | not timed | 14424.61 ± 0.8% | | 1.02 | 0.76 | 2.42 |
| wild/url/search | 234965 | 382.69 ± 1.5% | not timed | not timed | 48.60 ± 0.6% | 1.84 ± 2.1% | not timed | not timed | 383.90 ± 3.5% | | 1.00 | 7.87 | 207.49 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 46.7% | not timed | not timed | 0.01 ± 8.9% | 0.01 ± 18.6% | not timed | not timed | 0.02 ± 7.2% | | 1.01 | 2.50 | 4.09 |
| dictionary/compile/english-15 | 1 | 0.27 ± 18.9% | not timed | not timed | 0.07 ± 2.0% | 0.09 ± 11.7% | not timed | not timed | 0.27 ± 3.6% | | 0.99 | 3.63 | 3.07 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 24.2% | not timed | not timed | 0.02 ± 1.3% | 28.30 ± 4.7% | not timed | not timed | 0.18 ± 10.6% | | 0.99 | 9.12 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 35.02 ± 14.7% | not timed | not timed | 13.31 ± 1.3% | 51.04 ± 18.7% | not timed | not timed | 35.46 ± 2.0% | | 0.99 | 2.63 | 0.69 |
| reported/i787-keywords/compile | 1 | 28.82 ± 7.3% | not timed | not timed | 1.89 ± 19.9% | 15.16 ± 26.9% | not timed | not timed | 28.75 ± 2.1% | | 1.00 | 15.22 | 1.90 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 319.03 ± 24.6% | not timed | not timed | 121.79 ± 28.5% | 482.44 ± 28.7% | not timed | not timed | 324.01 ± 6.1% | | 0.98 | 2.62 | 0.66 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 42.07 ± 5.0% | not timed | not timed | 4.23 ± 1.3% | 37.11 ± 39.1% | not timed | not timed | 42.26 ± 1.7% | | 1.00 | 9.94 | 1.13 |
| unicode/compile/one-letter | 53 | 5.43 ± 1.7% | not timed | not timed | 4.47 ± 15.0% | 54.00 ± 10.7% | not timed | not timed | 5.40 ± 19.7% | | 1.00 | 1.21 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.82 ± 42.3% | not timed | not timed | 0.10 ± 1.7% | 55.04 ± 16.4% | not timed | not timed | 0.82 ± 15.5% | | 1.01 | 8.13 | 0.0150 |
| unicode/compile/fifty-letters-ascii | 1 | 168.87 ± 23.7% | not timed | not timed | 54.90 ± 2.0% | 174.92 ± 33.0% | not timed | not timed | 168.79 ± 20.8% | | 1.00 | 3.08 | 0.97 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 363.23 ± 2.5% | not timed | not timed | 36.50 ± 8.2% | 545.48 ± 26.4% | not timed | not timed | 361.90 ± 4.1% | | 1.00 | 9.95 | 0.67 |
| unicode/compile/match-every-line-ascii | 4 | 593.79 ± 6.7% | not timed | not timed | 135.20 ± 1.2% | 576.49 ± 32.4% | not timed | not timed | 585.98 ± 6.4% | | 1.01 | 4.39 | 1.03 |
| unicode/compile/negated-class-matches-codepoint | 1 | 302.80 ± 2.2% | not timed | not timed | 40.89 ± 2.6% | 1043.90 ± 6.8% | not timed | not timed | 298.80 ± 2.9% | | 1.01 | 7.41 | 0.29 |
| wild/bibleref/compile | 3 | 4.65 ± 14.4% | not timed | not timed | 1.91 ± 1.7% | 27.42 ± 21.4% | not timed | not timed | 4.68 ± 17.4% | | 0.99 | 2.44 | 0.17 |
| wild/url/compile | 1 | 0.49 ± 10.4% | not timed | not timed | 0.16 ± 1.8% | 0.33 ± 27.0% | not timed | not timed | 0.49 ± 1.3% | | 1.00 | 2.98 | 1.48 |

