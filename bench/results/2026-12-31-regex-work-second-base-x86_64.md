# bench-regex

| Field | Value |
|---|---|
| Commit | e80c806c |
| Version | v0.14.0+39 |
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
| literal: a word | 217 | 35949.20 ± 7.7% | 9399.15 ± 1.3% | 25.90 ± 5.2% | 31106.64 ± 2.2% | 8730.83 ± 20.7% | 10.82 ± 0.8% | 70.44 ± 6.0% | 37755.49 ± 4.5% | 3.82 | 0.95 | 1.16 | 4.12 |
| literal: a word that is not there | 0 | 52616.67 ± 4.5% | 8364.80 ± 1.5% | 25.47 ± 25.1% | 39603.34 ± 2.2% | 29822.45 ± 2.4% | 10.76 ± 4.1% | 62.76 ± 15.3% | 53339.60 ± 6.5% | 6.29 | 0.99 | 1.33 | 1.76 |
| literal: one of four words | 661 | 11528.57 ± 6.3% | 1344.78 ± 4.2% | 12.63 ± 9.3% | 9040.18 ± 3.1% | 16.26 ± 13.7% | 3.94 ± 2.7% | 5.76 ± 4.9% | 11244.65 ± 16.9% | 8.57 | 1.03 | 1.28 | 709.00 |
| literal: a word in any case | 217 | 31440.97 ± 10.8% | 1407.04 ± 2.4% | 17.66 ± 10.9% | 8992.12 ± 3.4% | 33.04 ± 12.5% | refused | differs | 31775.90 ± 4.4% | 22.35 | 0.99 | 3.50 | 951.46 |
| literal: an href attribute | 33 | 28577.58 ± 5.6% | 528.65 ± 3.5% | 23.14 ± 14.0% | 26814.09 ± 3.9% | 1964.51 ± 3.4% | 8.24 ± 3.9% | 59.76 ± 3.1% | 29115.84 ± 5.9% | 54.06 | 0.98 | 1.07 | 14.55 |
| literal: a word, second text | 123 | 37196.27 ± 9.3% | 3631.51 ± 5.3% | 25.39 ± 1.5% | 31447.97 ± 1.7% | 6855.92 ± 10.3% | 11.64 ± 3.0% | 59.11 ± 4.4% | 37642.68 ± 9.5% | 10.24 | 0.99 | 1.18 | 5.43 |
| class: two capitalized words | 1331 | 933.28 ± 4.3% | 516.91 ± 2.6% | 24.26 ± 5.0% | 491.03 ± 2.5% | 30.83 ± 10.9% | 9.08 ± 3.2% | 55.12 ± 5.4% | 927.98 ± 4.4% | 1.81 | 1.01 | 1.90 | 30.27 |
| class: a word that ends in ing | 3399 | 499.70 ± 1.6% | 499.49 ± 1.5% | 16.99 ± 9.7% | 470.34 ± 0.8% | 23.54 ± 43.9% | 5.33 ± 1.4% | 15.24 ± 8.4% | 498.71 ± 3.4% | 1.00 | 1.00 | 1.06 | 21.23 |
| class: a word in capitals | 2332 | 1289.42 ± 2.2% | 523.12 ± 0.9% | 25.58 ± 2.2% | 489.37 ± 3.7% | 33.08 ± 12.9% | 10.17 ± 3.9% | 71.25 ± 4.4% | 1274.16 ± 12.7% | 2.46 | 1.01 | 2.63 | 38.98 |
| class: a number | 8288 | 2184.81 ± 2.9% | 706.52 ± 7.3% | 25.94 ± 6.6% | 1447.18 ± 3.4% | 31.66 ± 13.0% | 0.33 ± 3.1% | 47.48 ± 12.3% | 2182.78 ± 10.9% | 3.09 | 1.00 | 1.51 | 69.01 |
| class: two capitalized words, second text | 5359 | 441.45 ± 3.7% | 445.34 ± 0.8% | 22.59 ± 3.6% | 417.02 ± 1.0% | 26.41 ± 18.2% | 10.43 ± 1.6% | 53.38 ± 4.3% | 439.34 ± 3.3% | 0.99 | 1.00 | 1.06 | 16.72 |
| other: a word between two words | 6104 | 709.14 ± 1.2% | 522.05 ± 0.3% | 20.25 ± 8.7% | 699.32 ± 0.3% | 89.53 ± 7.5% | 7.28 ± 0.8% | 58.93 ± 4.6% | 711.34 ± 1.2% | 1.36 | 1.00 | 1.01 | 7.92 |
| other: a number before a unit, second text | 1481 | 7265.57 ± 2.0% | 909.73 ± 2.9% | 24.38 ± 5.2% | 6262.38 ± 3.8% | 32.16 ± 4.1% | 10.71 ± 2.6% | 56.90 ± 4.5% | 7286.86 ± 2.7% | 7.99 | 1.00 | 1.16 | 225.89 |
| other: a heading's start tag | 110 | 17529.32 ± 1.4% | 653.76 ± 3.6% | 24.77 ± 25.5% | 1959.19 ± 3.9% | 1376.08 ± 8.1% | 9.98 ± 13.0% | 70.72 ± 9.3% | 17503.98 ± 1.6% | 26.81 | 1.00 | 8.95 | 12.74 |
| other: a whole word | 217 | 21446.25 ± 15.1% | 530.15 ± 2.1% | 24.64 ± 4.0% | 22049.14 ± 5.5% | 36.79 ± 18.2% | 9.50 ± 1.3% | 45.71 ± 2.6% | 22528.15 ± 15.2% | 40.45 | 0.95 | 0.97 | 582.86 |
| other: a line's first word, second text | 3716 | 2195.43 ± 1.9% | 506.76 ± 2.1% | 27.21 ± 2.2% | 1633.62 ± 10.8% | 45.94 ± 7.8% | refused | refused | 2178.16 ± 4.0% | 4.33 | 1.01 | 1.34 | 47.79 |
| other: fourteen octets before an x | 87 | 23066.30 ± 4.8% | 225.96 ± 3.4% | 6.60 ± 4.1% | 2756.29 ± 3.7% | 8.35 ± 2.1% | differs | 16.15 ± 4.2% | 23022.98 ± 2.8% | 102.08 | 1.00 | 8.37 | 2761.79 |
| other: a Greek word | 21815 | 429.79 ± 2.4% | 342.72 ± 1.0% | 33.83 ± 3.7% | 255.13 ± 3.8% | 38.67 ± 5.2% | differs | refused | 431.81 ± 1.9% | 1.25 | 1.00 | 1.68 | 11.12 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 24.90 ± 1.5% | 25.22 ± 1.2% | 0.84 ± 6.3% | 16.32 ± 4.2% | 2.17 ± 14.6% | differs | 3.26 ± 4.2% | 24.90 ± 2.5% | 0.99 | 1.00 | 1.53 | 11.45 |
| a UUID | 32895 | 22.16 ± 2.3% | 21.86 ± 2.4% | 0.67 ± 13.3% | 12.43 ± 2.8% | 2.38 ± 6.2% | 0.43 ± 2.3% | 2.98 ± 4.3% | 22.02 ± 4.0% | 1.01 | 1.01 | 1.78 | 9.31 |
| an IPv4 address | 33176 | 31.80 ± 1.4% | 32.06 ± 2.9% | 1.83 ± 1.8% | 23.10 ± 2.0% | 5.52 ± 2.3% | differs | 3.21 ± 1.4% | 31.41 ± 15.9% | 0.99 | 1.01 | 1.38 | 5.76 |
| a date and time | 32954 | 29.58 ± 3.2% | 30.10 ± 3.4% | 1.33 ± 3.5% | 17.47 ± 3.1% | 6.33 ± 3.9% | 0.77 ± 2.1% | 5.72 ± 1.5% | 29.48 ± 17.5% | 0.98 | 1.00 | 1.69 | 4.67 |
| a field path | 32606 | 27.16 ± 2.3% | 27.78 ± 9.3% | 0.96 ± 70.3% | 19.20 ± 14.2% | 2.85 ± 3.3% | differs | 2.25 ± 2.4% | 26.96 ± 4.8% | 0.98 | 1.01 | 1.41 | 9.51 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.21 ± 8.1% | 8.56 ± 7.3% | 8.61 ± 5.5% | 10.85 ± 5.9% | 4.47 ± 18.6% | 0.65 ± 3.8% | none | 8.41 ± 6.5% | 0.96 | 0.98 | 0.76 | 1.84 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 200.92 ± 5.1% | 204.85 ± 1.3% | 238.97 ± 1.7% | 77.67 ± 21.0% | 176.79 ± 3.7% | 558.31 ± 2.3% | 3842.12 ± 3.7% | 202.97 ± 1.7% | 0.98 | 0.99 | 2.59 | 1.14 |
| a UUID | 62 | 140.47 ± 1.2% | 141.57 ± 0.4% | 156.82 ± 0.5% | 45.78 ± 1.5% | 85.38 ± 6.7% | 208.49 ± 3.9% | 3832.36 ± 25.7% | 141.02 ± 1.4% | 0.99 | 1.00 | 3.07 | 1.65 |
| an IPv4 address | 29 | 362.44 ± 1.5% | 360.28 ± 3.4% | 482.73 ± 2.7% | 69.05 ± 4.8% | 110.08 ± 3.7% | 349.12 ± 2.4% | 6455.65 ± 5.4% | 359.54 ± 3.6% | 1.01 | 1.01 | 5.25 | 3.29 |
| a date and time | 56 | 259.05 ± 9.4% | 258.17 ± 7.1% | 313.25 ± 18.6% | 68.55 ± 1.1% | 116.53 ± 23.7% | 370.12 ± 2.7% | 4013.97 ± 2.8% | 257.22 ± 13.4% | 1.00 | 1.01 | 3.78 | 2.22 |
| a field path | 39 | 216.42 ± 0.8% | 216.15 ± 2.6% | 256.26 ± 0.2% | 74.09 ± 0.9% | 168.84 ± 7.4% | 586.97 ± 2.6% | 4775.53 ± 1.7% | 216.96 ± 6.3% | 1.00 | 1.00 | 2.92 | 1.28 |
| literal: a word | 7 | 547.75 ± 1.2% | 600.18 ± 20.3% | 1012.63 ± 1.9% | 480.00 ± 1.4% | 567.79 ± 1.5% | 1267.71 ± 2.4% | 24771.84 ± 1.1% | 554.04 ± 2.8% | 0.91 | 0.99 | 1.14 | 0.96 |
| literal: a word that is not there | 8 | 527.67 ± 2.0% | 581.10 ± 1.1% | 955.82 ± 1.3% | 442.15 ± 0.4% | 543.14 ± 2.1% | 1192.26 ± 18.3% | 23538.63 ± 12.2% | 530.93 ± 2.9% | 0.91 | 0.99 | 1.19 | 0.97 |
| literal: one of four words | 26 | 215.08 ± 0.9% | 347.08 ± 0.8% | 453.66 ± 1.6% | 41.41 ± 2.2% | 209.04 ± 3.1% | 471.13 ± 1.0% | 12815.76 ± 5.5% | 214.53 ± 1.1% | 0.62 | 1.00 | 5.19 | 1.03 |
| literal: a word in any case | 11 | 381.39 ± 3.9% | 406.99 ± 8.1% | 576.95 ± 0.9% | 14.41 ± 4.0% | 587.41 ± 23.8% | refused | 18867.14 ± 4.0% | 381.87 ± 2.5% | 0.94 | 1.00 | 26.47 | 0.65 |
| literal: an href attribute | 12 | 309.69 ± 0.7% | 324.06 ± 1.2% | 414.16 ± 10.2% | 35.23 ± 1.7% | 413.81 ± 15.3% | 966.68 ± 3.5% | 18152.75 ± 23.7% | 308.60 ± 1.0% | 0.96 | 1.00 | 8.79 | 0.75 |
| literal: a word, second text | 10 | 481.81 ± 0.7% | 540.47 ± 1.3% | 842.20 ± 0.4% | 394.75 ± 1.3% | 462.64 ± 19.6% | 1026.65 ± 2.6% | 21467.64 ± 3.5% | 485.12 ± 4.0% | 0.89 | 0.99 | 1.22 | 1.04 |
| class: two capitalized words | 23 | 387.87 ± 0.5% | 414.57 ± 1.8% | 579.57 ± 2.7% | 93.89 ± 1.4% | 438.02 ± 12.1% | 935.44 ± 2.5% | 6174.56 ± 3.8% | 391.51 ± 2.6% | 0.94 | 0.99 | 4.13 | 0.89 |
| class: a word that ends in ing | 9 | 492.35 ± 1.9% | 567.33 ± 1.1% | 933.72 ± 1.1% | 113.17 ± 1.5% | 617.12 ± 2.9% | 1374.31 ± 0.7% | 14417.46 ± 2.8% | 496.63 ± 3.1% | 0.87 | 0.99 | 4.35 | 0.80 |
| class: a word in capitals | 16 | 443.56 ± 1.8% | 481.85 ± 0.9% | 732.05 ± 1.0% | 121.83 ± 2.8% | 646.48 ± 37.9% | 1263.30 ± 7.7% | 8006.03 ± 8.6% | 450.17 ± 2.7% | 0.92 | 0.99 | 3.64 | 0.69 |
| class: a number | 6 | 581.97 ± 1.1% | 633.13 ± 1.4% | 1121.87 ± 0.3% | 35.88 ± 9.8% | 1154.43 ± 3.1% | 2262.70 ± 8.0% | 18818.81 ± 7.5% | 577.79 ± 4.1% | 0.92 | 1.01 | 16.22 | 0.50 |
| class: two capitalized words, second text | 23 | 385.95 ± 1.6% | 412.41 ± 5.4% | 572.38 ± 2.1% | 95.47 ± 0.5% | 447.94 ± 14.4% | 970.62 ± 7.3% | 6243.30 ± 7.3% | 388.57 ± 8.5% | 0.94 | 0.99 | 4.04 | 0.86 |
| other: a word between two words | 13 | 465.58 ± 0.9% | 494.74 ± 0.8% | 742.58 ± 0.5% | 121.46 ± 3.7% | 427.41 ± 3.9% | 1013.72 ± 2.5% | 13589.44 ± 3.4% | 468.61 ± 1.2% | 0.94 | 0.99 | 3.83 | 1.09 |
| other: a number before a unit, second text | 15 | 372.94 ± 5.9% | 419.99 ± 7.6% | 596.33 ± 0.6% | 32.86 ± 1.9% | 534.96 ± 0.6% | 1130.51 ± 2.9% | 13170.62 ± 4.9% | 373.71 ± 6.5% | 0.89 | 1.00 | 11.35 | 0.70 |
| other: a heading's start tag | 13 | 319.14 ± 0.8% | 329.03 ± 1.3% | 424.84 ± 3.3% | 34.45 ± 0.7% | 515.18 ± 1.7% | 1098.25 ± 1.2% | 14886.31 ± 21.4% | 317.55 ± 1.7% | 0.97 | 1.01 | 9.26 | 0.62 |
| other: a whole word | 11 | 482.00 ± 1.9% | 518.07 ± 1.0% | 797.97 ± 6.3% | 109.95 ± 0.7% | 501.09 ± 2.4% | 1071.92 ± 1.3% | 21607.08 ± 1.7% | 483.34 ± 2.0% | 0.93 | 1.00 | 4.38 | 0.96 |
| other: a line's first word, second text | 17 | 445.13 ± 4.3% | 492.78 ± 3.6% | 758.77 ± 2.3% | 110.49 ± 12.0% | 562.08 ± 14.2% | refused | refused | 451.47 ± 1.8% | 0.90 | 0.99 | 4.03 | 0.79 |
| other: fourteen octets before an x | 16 | 80.16 ± 1.7% | 110.16 ± 10.6% | 121.27 ± 12.0% | 13.83 ± 2.1% | 390.77 ± 33.0% | 466.42 ± 1.5% | 11612.03 ± 4.0% | 80.14 ± 0.9% | 0.73 | 1.00 | 5.80 | 0.21 |
| other: a Greek word | 8 | 405.84 ± 1.3% | 547.64 ± 16.8% | 906.15 ± 1.0% | 45.45 ± 16.9% | 1177.17 ± 2.2% | 2271.41 ± 6.7% | refused | 407.33 ± 1.0% | 0.74 | 1.00 | 8.93 | 0.34 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 38987.32 ± 15.4% | not timed | not timed | 25999.10 ± 7.5% | 1923.47 ± 29.7% | not timed | not timed | 38828.30 ± 1.6% | | 1.00 | 1.50 | 20.27 |
| 01-literal/sherlock-casei-en | 522 | 35103.40 ± 1.6% | not timed | not timed | 7047.13 ± 1.7% | 24.92 ± 14.9% | not timed | not timed | 35358.20 ± 1.8% | | 0.99 | 4.98 | 1408.41 |
| 01-literal/sherlock-ru | 724 | 38825.39 ± 3.9% | not timed | not timed | 27767.66 ± 3.2% | 1013.04 ± 30.4% | not timed | not timed | 38673.98 ± 1.9% | | 1.00 | 1.40 | 38.33 |
| 01-literal/sherlock-casei-ru | 746 | 9409.30 ± 3.1% | not timed | not timed | 5543.82 ± 0.5% | 26.00 ± 19.1% | not timed | not timed | 9387.81 ± 5.7% | | 1.00 | 1.70 | 361.95 |
| 01-literal/sherlock-zh | 30 | 44114.65 ± 3.1% | not timed | not timed | 37007.52 ± 1.8% | 1249.76 ± 0.6% | not timed | not timed | 44815.06 ± 2.1% | | 0.98 | 1.19 | 35.30 |
| 02-literal-alternate/sherlock-en | 714 | 10340.74 ± 1.3% | not timed | not timed | 8905.13 ± 2.0% | 12.22 ± 10.5% | not timed | not timed | 10319.68 ± 1.6% | | 1.00 | 1.16 | 846.42 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2096.19 ± 0.5% | not timed | not timed | 1805.03 ± 1.9% | 8.70 ± 3.6% | not timed | not timed | 2095.05 ± 0.6% | | 1.00 | 1.16 | 241.00 |
| 02-literal-alternate/sherlock-ru | 899 | 7892.98 ± 3.3% | not timed | not timed | 4270.53 ± 0.7% | 17.62 ± 5.2% | not timed | not timed | 7848.29 ± 1.6% | | 1.01 | 1.85 | 448.07 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2079.73 ± 0.5% | not timed | not timed | 1041.72 ± 0.7% | 8.13 ± 1.7% | not timed | not timed | 2075.17 ± 0.4% | | 1.00 | 2.00 | 255.75 |
| 02-literal-alternate/sherlock-zh | 207 | 14641.80 ± 1.5% | not timed | not timed | 10446.58 ± 0.4% | 24.34 ± 9.6% | not timed | not timed | 14680.84 ± 0.7% | | 1.00 | 1.40 | 601.64 |
| 03-date/ascii | 111817 | 110.31 ± 1.7% | not timed | not timed | 84.50 ± 0.3% | 0.18 ± 5.5% | not timed | not timed | 110.48 ± 10.3% | | 1.00 | 1.31 | 630.10 |
| 04-ruff-noqa/real | 84 | 419.39 ± 0.6% | not timed | not timed | 439.06 ± 2.5% | 15.45 ± 1.5% | not timed | not timed | 421.02 ± 2.1% | | 1.00 | 0.96 | 27.15 |
| 04-ruff-noqa/tweaked | 44 | 711.49 ± 10.1% | not timed | not timed | 424.24 ± 3.1% | 286.40 ± 2.9% | not timed | not timed | 727.90 ± 4.6% | | 0.98 | 1.68 | 2.48 |
| 05-lexer-veryl/single | 124800 | 3.44 ± 12.1% | not timed | not timed | 4.26 ± 15.6% | 0.21 ± 5.2% | not timed | not timed | 3.55 ± 16.5% | | 0.97 | 0.81 | 16.24 |
| 06-cloud-flare-redos/original | 107 | 380.76 ± 0.7% | not timed | not timed | 179.70 ± 4.9% | 20.01 ± 3.4% | not timed | not timed | 380.50 ± 0.3% | | 1.00 | 2.12 | 19.03 |
| 06-cloud-flare-redos/simplified-short | 102 | 348.73 ± 1.7% | not timed | not timed | 187.23 ± 4.1% | 21.02 ± 3.8% | not timed | not timed | 353.76 ± 0.8% | | 0.99 | 1.86 | 16.59 |
| 06-cloud-flare-redos/simplified-long | 10000 | 509.68 ± 1.4% | not timed | not timed | 180.21 ± 7.8% | 23.02 ± 11.0% | not timed | not timed | 508.59 ± 0.7% | | 1.00 | 2.83 | 22.14 |
| 07-unicode-character-data/parse-line | 558784 | 197.52 ± 5.4% | not timed | not timed | 164.24 ± 1.9% | 35.39 ± 9.0% | not timed | not timed | 199.72 ± 5.8% | | 0.99 | 1.20 | 5.58 |
| 08-words/all-english | 56691 | 103.89 ± 1.6% | not timed | not timed | 73.99 ± 0.7% | 10.09 ± 20.0% | not timed | not timed | 94.63 ± 10.3% | | 1.10 | 1.40 | 10.29 |
| 08-words/long-english | 839 | 536.99 ± 0.2% | not timed | not timed | 511.16 ± 0.7% | 22.01 ± 18.4% | not timed | not timed | 536.32 ± 0.1% | | 1.00 | 1.05 | 24.40 |
| 09-aws-keys/full | 0 | 934.14 ± 2.2% | not timed | not timed | 469.66 ± 4.7% | 45.51 ± 6.6% | not timed | not timed | 927.64 ± 1.7% | | 1.01 | 1.99 | 20.53 |
| 09-aws-keys/quick | 0 | 988.84 ± 16.1% | not timed | not timed | 744.43 ± 4.6% | 323.90 ± 6.3% | not timed | not timed | 973.65 ± 14.4% | | 1.02 | 1.33 | 3.05 |
| 10-bounded-repeat/letters-en | 1833 | 478.78 ± 1.5% | not timed | not timed | 428.44 ± 1.9% | 15.74 ± 18.3% | not timed | not timed | 478.55 ± 6.3% | | 1.00 | 1.12 | 30.41 |
| 10-bounded-repeat/letters-ru | 3475 | 427.01 ± 0.7% | not timed | not timed | 407.54 ± 4.2% | 17.82 ± 20.1% | not timed | not timed | 427.55 ± 3.8% | | 1.00 | 1.05 | 23.96 |
| 10-bounded-repeat/context | 53 | 82.66 ± 4.0% | not timed | not timed | 54.60 ± 10.8% | 15.97 ± 2.6% | not timed | not timed | 84.13 ± 3.7% | | 0.98 | 1.51 | 5.18 |
| 10-bounded-repeat/capitals | 11 | 556.27 ± 9.1% | not timed | not timed | 533.58 ± 0.3% | 28.18 ± 8.9% | not timed | not timed | 553.44 ± 9.3% | | 1.01 | 1.04 | 19.74 |
| 11-unstructured-to-json/extract | 600 | 54.52 ± 8.3% | not timed | not timed | 62.08 ± 1.9% | 39.91 ± 44.2% | not timed | not timed | 56.47 ± 3.8% | | 0.97 | 0.88 | 1.37 |
| 12-dictionary/single | 1 | 459.08 ± 4.8% | not timed | not timed | 443.76 ± 1.6% | 0.32 ± 2.3% | not timed | not timed | 461.61 ± 1.8% | | 0.99 | 1.03 | 1427.59 |
| 14-quadratic/1x | 100 | 19.39 ± 40.6% | not timed | not timed | 9.03 ± 0.5% | 0.76 ± 6.3% | not timed | not timed | 19.64 ± 22.0% | | 0.99 | 2.15 | 25.43 |
| 14-quadratic/2x | 200 | 18.16 ± 23.3% | not timed | not timed | 4.90 ± 0.7% | 0.41 ± 5.7% | not timed | not timed | 18.41 ± 4.5% | | 0.99 | 3.70 | 44.62 |
| 14-quadratic/10x | 1000 | 10.89 ± 33.5% | not timed | not timed | 1.05 ± 0.1% | 0.09 ± 19.6% | not timed | not timed | 11.14 ± 13.7% | | 0.98 | 10.35 | 126.21 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.94 ± 3.4% | not timed | not timed | 0.37 ± 2.2% | 0.45 ± 3.0% | not timed | not timed | 0.93 ± 3.5% | | 1.01 | 2.51 | 2.10 |
| 04-ruff-noqa/compile-real | 1 | 99.23 ± 1.9% | not timed | not timed | 12.55 ± 2.6% | 121.71 ± 5.0% | not timed | not timed | 97.65 ± 11.2% | | 1.02 | 7.91 | 0.82 |
| 05-lexer-veryl/compile-single | 1 | 11.49 ± 4.5% | not timed | not timed | 2.28 ± 6.2% | 5.63 ± 5.5% | not timed | not timed | 11.55 ± 5.0% | | 0.99 | 5.03 | 2.04 |
| 07-unicode-character-data/compile | 1 | 100.62 ± 3.3% | not timed | not timed | 24.22 ± 2.4% | 31.33 ± 6.8% | not timed | not timed | 98.44 ± 1.8% | | 1.02 | 4.16 | 3.21 |
| 09-aws-keys/compile-full | 1 | 42.22 ± 2.4% | not timed | not timed | 7.28 ± 2.2% | 19.82 ± 3.9% | not timed | not timed | 42.58 ± 3.0% | | 0.99 | 5.80 | 2.13 |
| 09-aws-keys/compile-quick | 1 | 155.81 ± 1.7% | not timed | not timed | 45.45 ± 1.7% | 111.82 ± 9.1% | not timed | not timed | 153.55 ± 18.7% | | 1.01 | 3.43 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 49.94 ± 1.6% | not timed | not timed | 11.29 ± 3.6% | 14.64 ± 3.0% | not timed | not timed | 49.73 ± 1.0% | | 1.00 | 4.42 | 3.41 |
| 10-bounded-repeat/compile-capitals | 1 | 65.45 ± 3.6% | not timed | not timed | 8.65 ± 1.9% | 21.21 ± 2.7% | not timed | not timed | 66.59 ± 5.3% | | 0.98 | 7.57 | 3.09 |
| 11-unstructured-to-json/compile | 1 | 156.10 ± 26.6% | not timed | not timed | 37.06 ± 4.2% | 57.65 ± 8.0% | not timed | not timed | 155.18 ± 1.8% | | 1.01 | 4.21 | 2.71 |
| 12-dictionary/compile-single | 1 | 0.27 ± 3.2% | not timed | not timed | 0.07 ± 1.3% | 0.08 ± 15.5% | not timed | not timed | 0.27 ± 21.4% | | 1.01 | 4.10 | 3.37 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.18 ± 21.0% | not timed | not timed | 5.66 ± 1.9% | 0.53 ± 24.4% | not timed | not timed | 5.18 ± 1.4% | | 1.00 | 0.92 | 9.75 |
| dictionary/search/english-10 | 690 | 329.52 ± 16.6% | not timed | not timed | 102.40 ± 3.0% | 0.00 ± 0.7% | not timed | not timed | 342.36 ± 18.1% | | 0.96 | 3.22 | 71973.79 |
| dictionary/search/english-15 | 15 | 461.18 ± 1.6% | not timed | not timed | 441.17 ± 1.4% | 0.28 ± 3.8% | not timed | not timed | 462.59 ± 2.0% | | 1.00 | 1.05 | 1621.88 |
| folly/awyer-inn-busted | 1 | 19815.18 ± 1.0% | not timed | not timed | 112.19 ± 3.0% | 31.79 ± 12.3% | not timed | not timed | 19818.14 ± 0.6% | | 1.00 | 176.62 | 623.34 |
| folly/literal-never-match-rare | 0 | 54234.56 ± 6.2% | not timed | not timed | 40353.08 ± 1.2% | 53448.45 ± 3.2% | not timed | not timed | 53837.01 ± 2.1% | | 1.01 | 1.34 | 1.01 |
| folly/literal-never-match-frequent | 0 | 20457.82 ± 0.7% | not timed | not timed | 39645.84 ± 2.2% | 2083.33 ± 0.7% | not timed | not timed | 20384.09 ± 0.8% | | 1.00 | 0.52 | 9.82 |
| folly/literal-never-match-tricksy | 1 | 22528.86 ± 0.8% | not timed | not timed | 4438.34 ± 19.7% | 1478.28 ± 1.6% | not timed | not timed | 22654.14 ± 0.3% | | 0.99 | 5.08 | 15.24 |
| grep/every-line | 239963 | 1182.77 ± 3.0% | not timed | not timed | 719.60 ± 2.6% | 271.93 ± 31.5% | not timed | not timed | 1169.61 ± 3.2% | | 1.01 | 1.64 | 4.35 |
| grep/long-words-ascii | 5073 | 486.55 ± 1.1% | not timed | not timed | 406.09 ± 1.0% | 36.20 ± 6.0% | not timed | not timed | 485.44 ± 0.9% | | 1.00 | 1.20 | 13.44 |
| imported/leipzig/twain | 811 | 39832.01 ± 5.4% | not timed | not timed | 34464.48 ± 2.5% | 9847.74 ± 19.0% | not timed | not timed | 40225.51 ± 9.1% | | 0.99 | 1.16 | 4.04 |
| imported/leipzig/twain-insensitive | 965 | 14945.33 ± 3.0% | not timed | not timed | 11159.32 ± 0.6% | 32.74 ± 6.5% | not timed | not timed | 14726.35 ± 3.4% | | 1.01 | 1.34 | 456.44 |
| imported/leipzig/shing | 1540 | 21899.82 ± 6.2% | not timed | not timed | 18368.08 ± 3.6% | 28.00 ± 2.5% | not timed | not timed | 21546.96 ± 8.7% | | 1.02 | 1.19 | 782.25 |
| imported/leipzig/huck-saw | 262 | 19502.21 ± 3.9% | not timed | not timed | 14968.78 ± 7.0% | 25.19 ± 4.4% | not timed | not timed | 19781.52 ± 7.7% | | 0.99 | 1.30 | 774.28 |
| imported/leipzig/word-ending-nn | 262 | 528.77 ± 2.3% | not timed | not timed | 532.26 ± 1.7% | 20.24 ± 1.6% | not timed | not timed | 530.15 ± 1.4% | | 1.00 | 0.99 | 26.13 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9179.20 ± 1.8% | not timed | not timed | 3034.15 ± 2.3% | 9.25 ± 2.2% | not timed | not timed | 9323.91 ± 2.3% | | 0.98 | 3.03 | 992.50 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16586.27 ± 6.2% | not timed | not timed | 13964.49 ± 4.5% | 13.78 ± 2.8% | not timed | not timed | 16440.10 ± 7.2% | | 1.01 | 1.19 | 1203.95 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4889.42 ± 1.3% | not timed | not timed | 664.30 ± 4.9% | 9.07 ± 2.8% | not timed | not timed | 4942.58 ± 1.1% | | 0.99 | 7.36 | 539.24 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14341.65 ± 6.5% | not timed | not timed | 530.18 ± 0.8% | 9.28 ± 2.7% | not timed | not timed | 14257.85 ± 3.1% | | 1.01 | 27.05 | 1545.33 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 13647.70 ± 1.8% | not timed | not timed | 530.56 ± 0.9% | 8.00 ± 3.4% | not timed | not timed | 13880.85 ± 3.5% | | 0.98 | 25.72 | 1706.09 |
| imported/leipzig/tom-river | 2 | 10869.74 ± 6.1% | not timed | not timed | 11035.72 ± 7.9% | 25.28 ± 2.9% | not timed | not timed | 10867.67 ± 16.8% | | 1.00 | 0.98 | 429.89 |
| imported/leipzig/ing | 78424 | 518.11 ± 5.1% | not timed | not timed | 492.51 ± 1.0% | 22.81 ± 8.3% | not timed | not timed | 501.59 ± 1.1% | | 1.03 | 1.05 | 22.71 |
| imported/leipzig/ing-whitespace | 55248 | 1522.87 ± 8.7% | not timed | not timed | 1809.26 ± 9.5% | 16.27 ± 8.6% | not timed | not timed | 1476.52 ± 9.0% | | 1.03 | 0.84 | 93.62 |
| imported/leipzig/awyer-inn | 209 | 8570.09 ± 6.1% | not timed | not timed | 10984.05 ± 5.5% | 17.34 ± 5.9% | not timed | not timed | 8544.61 ± 4.6% | | 1.00 | 0.78 | 494.11 |
| imported/leipzig/quotes-bounded | 8886 | 2017.52 ± 1.7% | not timed | not timed | 2823.09 ± 2.4% | 29.98 ± 3.8% | not timed | not timed | 2024.26 ± 3.8% | | 1.00 | 0.71 | 67.29 |
| imported/leipzig/non-ascii-alternate | 2 | 30513.36 ± 3.0% | not timed | not timed | 16540.54 ± 0.7% | 39.92 ± 6.6% | not timed | not timed | 30680.85 ± 1.5% | | 0.99 | 1.84 | 764.42 |
| imported/leipzig/math-symbols | 69 | 2085.32 ± 2.5% | not timed | not timed | 533.87 ± 0.1% | 29.78 ± 4.9% | not timed | not timed | 2089.43 ± 2.5% | | 1.00 | 3.91 | 70.03 |
| imported/leipzig/bounded-strings-ending-z | 0 | 534.48 ± 0.1% | not timed | not timed | 530.28 ± 0.5% | 19.34 ± 5.3% | not timed | not timed | 526.72 ± 8.5% | | 1.01 | 1.01 | 27.64 |
| imported/lh3lh3-reb/uri | 17549 | 716.43 ± 1.7% | not timed | not timed | 849.21 ± 1.4% | 21.77 ± 3.3% | not timed | not timed | 700.20 ± 5.1% | | 1.02 | 0.84 | 32.91 |
| imported/lh3lh3-reb/email | 15057 | 1152.14 ± 3.5% | not timed | not timed | 854.43 ± 13.8% | 24.67 ± 1.0% | not timed | not timed | 1168.21 ± 3.3% | | 0.99 | 1.35 | 46.70 |
| imported/lh3lh3-reb/date | 668 | 935.78 ± 1.1% | not timed | not timed | 769.64 ± 6.1% | 42.27 ± 1.9% | not timed | not timed | 940.52 ± 1.9% | | 0.99 | 1.22 | 22.14 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 626.30 ± 1.2% | not timed | not timed | 368.65 ± 0.7% | 12.32 ± 2.4% | not timed | not timed | 622.71 ± 0.9% | | 1.01 | 1.70 | 50.85 |
| imported/mariomka/email | 92 | 27994.80 ± 17.9% | not timed | not timed | 38381.68 ± 3.7% | 27.50 ± 4.8% | not timed | not timed | 28393.86 ± 4.4% | | 0.99 | 0.73 | 1018.08 |
| imported/mariomka/uri | 5301 | 4907.49 ± 3.3% | not timed | not timed | 6399.11 ± 1.6% | 26.32 ± 5.4% | not timed | not timed | 4954.36 ± 1.7% | | 0.99 | 0.77 | 186.45 |
| imported/mariomka/ip | 5 | 2145.04 ± 9.8% | not timed | not timed | 2034.69 ± 1.2% | 16.80 ± 2.5% | not timed | not timed | 2155.65 ± 7.9% | | 1.00 | 1.05 | 127.69 |
| imported/rsc/no-exponential | 0 | 626.82 ± 6.4% | not timed | not timed | 330.05 ± 0.6% | 17.98 ± 4.5% | not timed | not timed | 649.28 ± 14.6% | | 0.97 | 1.90 | 34.86 |
| imported/rsc/literal | 1 | 1840.95 ± 9.5% | not timed | not timed | 1614.83 ± 0.6% | 158.43 ± 18.0% | not timed | not timed | 1879.56 ± 7.9% | | 0.98 | 1.14 | 11.62 |
| imported/rsc/not-literal | 2 | 766.32 ± 7.3% | not timed | not timed | 723.82 ± 2.2% | 37.62 ± 9.9% | not timed | not timed | 755.55 ± 7.7% | | 1.01 | 1.06 | 20.37 |
| imported/rsc/match-class | 1 | 1504.49 ± 4.3% | not timed | not timed | 1499.12 ± 1.3% | 44.78 ± 8.7% | not timed | not timed | 1484.74 ± 9.2% | | 1.01 | 1.00 | 33.59 |
| imported/rsc/match-class-in-range | 1 | 1547.95 ± 8.1% | not timed | not timed | 2613.50 ± 1.5% | 47.30 ± 19.5% | not timed | not timed | 1513.05 ± 6.4% | | 1.02 | 0.59 | 32.72 |
| imported/rsc/match-class-unicode | 1 | 491.62 ± 0.4% | not timed | not timed | 455.02 ± 1.7% | 56.50 ± 14.1% | not timed | not timed | 490.33 ± 0.3% | | 1.00 | 1.08 | 8.70 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1065.74 ± 17.6% | not timed | not timed | 897.88 ± 0.3% | 205.52 ± 3.2% | not timed | not timed | 1131.60 ± 19.9% | | 0.94 | 1.19 | 5.19 |
| imported/rsc/anchored-literal-long-non-match | 0 | 17115.80 ± 11.3% | not timed | not timed | 13460.46 ± 1.3% | 3054.13 ± 1.8% | not timed | not timed | 16321.15 ± 10.3% | | 1.05 | 1.27 | 5.60 |
| imported/rsc/anchored-literal-short-match | 4 | 590.67 ± 6.1% | not timed | not timed | 505.46 ± 3.2% | 80.93 ± 11.4% | not timed | not timed | 588.69 ± 3.2% | | 1.00 | 1.17 | 7.30 |
| imported/rsc/anchored-literal-long-match | 4 | 8792.99 ± 14.7% | not timed | not timed | 7557.38 ± 23.8% | 1199.23 ± 22.2% | not timed | not timed | 8848.25 ± 12.2% | | 0.99 | 1.16 | 7.33 |
| imported/rsc/one-pass-short | 17 | 424.63 ± 7.1% | not timed | not timed | 219.06 ± 1.8% | 28.94 ± 7.9% | not timed | not timed | 414.94 ± 22.3% | | 1.02 | 1.94 | 14.67 |
| imported/rsc/one-pass-short-not | 17 | 241.26 ± 1.0% | not timed | not timed | 229.09 ± 0.2% | 24.06 ± 12.6% | not timed | not timed | 242.16 ± 1.9% | | 1.00 | 1.05 | 10.03 |
| imported/rsc/one-pass-long-prefix | 26 | 392.43 ± 4.3% | not timed | not timed | 280.18 ± 0.5% | 83.45 ± 14.1% | not timed | not timed | 378.96 ± 13.5% | | 1.04 | 1.40 | 4.70 |
| imported/rsc/one-pass-long-prefix-not | 26 | 372.24 ± 17.7% | not timed | not timed | 251.88 ± 1.4% | 66.88 ± 18.3% | not timed | not timed | 373.28 ± 0.8% | | 1.00 | 1.48 | 5.57 |
| imported/rsc/long-needle1 | 31 | 53589.61 ± 1.1% | not timed | not timed | 39929.81 ± 0.5% | 3.25 ± 2.6% | not timed | not timed | 53512.60 ± 2.4% | | 1.00 | 1.34 | 16509.67 |
| imported/rsc/long-needle2 | 31 | 56440.42 ± 0.7% | not timed | not timed | 171.19 ± 1.2% | 3.24 ± 3.5% | not timed | not timed | 56481.34 ± 1.6% | | 1.00 | 329.69 | 17408.56 |
| imported/rsc/easy0-32 | 26 | 1427.59 ± 3.3% | not timed | not timed | 1376.63 ± 0.8% | 121.97 ± 14.7% | not timed | not timed | 1421.95 ± 4.8% | | 1.00 | 1.04 | 11.70 |
| imported/rsc/easy0-1k | 26 | 16893.71 ± 1.8% | not timed | not timed | 15912.79 ± 1.8% | 1849.90 ± 10.8% | not timed | not timed | 17060.96 ± 1.6% | | 0.99 | 1.06 | 9.13 |
| imported/rsc/easy0-32k | 26 | 53559.51 ± 1.4% | not timed | not timed | 38403.11 ± 1.1% | 20020.26 ± 39.0% | not timed | not timed | 53570.66 ± 1.0% | | 1.00 | 1.39 | 2.68 |
| imported/rsc/easy0-1mb | 26 | 55280.68 ± 1.7% | not timed | not timed | 39964.02 ± 1.4% | 53881.04 ± 1.1% | not timed | not timed | 55254.90 ± 2.4% | | 1.00 | 1.38 | 1.03 |
| imported/rsc/easy1-32 | 19 | 680.53 ± 2.0% | not timed | not timed | 644.54 ± 1.1% | 114.97 ± 19.7% | not timed | not timed | 673.32 ± 0.4% | | 1.01 | 1.06 | 5.92 |
| imported/rsc/easy1-1k | 19 | 13857.62 ± 8.6% | not timed | not timed | 13041.81 ± 0.7% | 1877.72 ± 71.4% | not timed | not timed | 13753.36 ± 1.2% | | 1.01 | 1.06 | 7.38 |
| imported/rsc/easy1-32k | 19 | 434688.87 ± 7.8% | not timed | not timed | 409970.95 ± 1.6% | 22476.82 ± 19.5% | not timed | not timed | 433654.42 ± 0.4% | | 1.00 | 1.06 | 19.34 |
| imported/rsc/easy1-1mb | 19 | 13991000.38 ± 1.4% | not timed | not timed | 13113880.01 ± 0.4% | 54143.26 ± 4.0% | not timed | not timed | 13857846.69 ± 0.4% | | 1.01 | 1.07 | 258.41 |
| imported/rsc/medium-32 | 27 | 664.30 ± 1.2% | not timed | not timed | 625.81 ± 0.7% | 57.76 ± 6.2% | not timed | not timed | 661.00 ± 17.9% | | 1.00 | 1.06 | 11.50 |
| imported/rsc/medium-1k | 27 | 11812.79 ± 1.5% | not timed | not timed | 11179.68 ± 0.6% | 57.17 ± 2.8% | not timed | not timed | 11816.78 ± 9.4% | | 1.00 | 1.06 | 206.61 |
| imported/rsc/medium-32k | 27 | 370251.13 ± 0.4% | not timed | not timed | 348101.21 ± 0.5% | 37.90 ± 5.6% | not timed | not timed | 368140.19 ± 0.8% | | 1.01 | 1.06 | 9769.58 |
| imported/rsc/medium-1mb | 27 | 11814563.23 ± 1.1% | not timed | not timed | 11168401.41 ± 0.2% | 38.95 ± 3.3% | not timed | not timed | 11807081.86 ± 0.6% | | 1.00 | 1.06 | 303311.22 |
| imported/rsc/hard-32 | 58 | 358.72 ± 3.0% | not timed | not timed | 334.37 ± 2.8% | 39.56 ± 17.7% | not timed | not timed | 358.93 ± 1.9% | | 1.00 | 1.07 | 9.07 |
| imported/rsc/hard-1k | 27 | 11324.36 ± 1.5% | not timed | not timed | 11002.31 ± 7.2% | 30.89 ± 8.4% | not timed | not timed | 11418.66 ± 0.8% | | 0.99 | 1.03 | 366.60 |
| imported/rsc/hard-32k | 27 | 354365.33 ± 0.3% | not timed | not timed | 347764.02 ± 7.4% | 23.94 ± 24.5% | not timed | not timed | 357200.05 ± 0.6% | | 0.99 | 1.02 | 14803.23 |
| imported/rsc/hard-1mb | 51 | 7234234.17 ± 1.2% | not timed | not timed | 6794062.08 ± 2.1% | 24.28 ± 1.2% | not timed | not timed | 7259744.17 ± 4.8% | | 1.00 | 1.06 | 297920.84 |
| imported/rsc/reallyhard0-32 | 58 | 252.16 ± 2.8% | not timed | not timed | 214.07 ± 2.3% | 38.36 ± 6.4% | not timed | not timed | 252.99 ± 0.3% | | 1.00 | 1.18 | 6.57 |
| imported/rsc/reallyhard0-1k | 27 | 515.70 ± 1.9% | not timed | not timed | 505.72 ± 1.0% | 29.57 ± 9.0% | not timed | not timed | 513.95 ± 1.0% | | 1.00 | 1.02 | 17.44 |
| imported/rsc/reallyhard0-32k | 27 | 529.05 ± 0.5% | not timed | not timed | 531.83 ± 0.4% | 23.76 ± 3.5% | not timed | not timed | 530.10 ± 0.3% | | 1.00 | 0.99 | 22.27 |
| imported/rsc/reallyhard0-1mb | 51 | 530.00 ± 2.4% | not timed | not timed | 532.42 ± 0.5% | 23.67 ± 15.8% | not timed | not timed | 528.71 ± 1.8% | | 1.00 | 1.00 | 22.39 |
| imported/rsc/reallyreallyhard0-32 | 47 | 273.60 ± 3.2% | not timed | not timed | 182.70 ± 0.4% | 48.80 ± 2.7% | not timed | not timed | 271.03 ± 9.6% | | 1.01 | 1.50 | 5.61 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6343.18 ± 6.8% | not timed | not timed | 6457.81 ± 0.8% | 25.52 ± 12.1% | not timed | not timed | 6322.47 ± 1.3% | | 1.00 | 0.98 | 248.59 |
| imported/rsc/reallyreallyhard0-32k | 16 | 44914.72 ± 5.6% | not timed | not timed | 32377.25 ± 9.4% | 18.18 ± 20.1% | not timed | not timed | 45161.82 ± 3.0% | | 0.99 | 1.39 | 2470.56 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 52726.46 ± 1.9% | not timed | not timed | 39235.43 ± 2.2% | 20.89 ± 7.2% | not timed | not timed | 53043.05 ± 8.5% | | 0.99 | 1.34 | 2523.81 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 259.93 ± 6.0% | not timed | not timed | 186.00 ± 9.7% | 47.40 ± 9.2% | not timed | not timed | 260.59 ± 8.9% | | 1.00 | 1.40 | 5.48 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5056.24 ± 5.0% | not timed | not timed | 6484.52 ± 38.7% | 24.77 ± 4.4% | not timed | not timed | 5010.47 ± 4.0% | | 1.01 | 0.78 | 204.14 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 41381.97 ± 1.5% | not timed | not timed | 31967.25 ± 3.4% | 17.46 ± 6.4% | not timed | not timed | 41648.23 ± 1.5% | | 0.99 | 1.29 | 2370.56 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 53020.41 ± 5.9% | not timed | not timed | 39346.57 ± 2.7% | 20.68 ± 22.6% | not timed | not timed | 52753.12 ± 3.0% | | 1.01 | 1.35 | 2563.87 |
| imported/sherlock/name-sherlock | 776 | 37594.31 ± 0.9% | not timed | not timed | 31550.93 ± 1.0% | 8935.80 ± 58.2% | not timed | not timed | 37800.51 ± 0.7% | | 0.99 | 1.19 | 4.21 |
| imported/sherlock/name-holmes | 2766 | 21387.38 ± 2.3% | not timed | not timed | 18334.85 ± 0.7% | 2949.91 ± 25.2% | not timed | not timed | 21584.38 ± 3.5% | | 0.99 | 1.17 | 7.25 |
| imported/sherlock/name-sherlock-holmes | 1365 | 38542.48 ± 9.1% | not timed | not timed | 31735.40 ± 0.6% | 7370.91 ± 19.8% | not timed | not timed | 38683.98 ± 8.4% | | 1.00 | 1.21 | 5.23 |
| imported/sherlock/name-sherlock-casei | 816 | 35551.84 ± 9.0% | not timed | not timed | 9373.12 ± 0.4% | 28.29 ± 3.7% | not timed | not timed | 35507.59 ± 0.7% | | 1.00 | 3.79 | 1256.56 |
| imported/sherlock/name-holmes-casei | 2802 | 18447.94 ± 1.3% | not timed | not timed | 5864.64 ± 0.3% | 33.30 ± 3.3% | not timed | not timed | 18456.17 ± 0.3% | | 1.00 | 3.15 | 553.94 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 30212.78 ± 1.4% | not timed | not timed | 9072.72 ± 1.0% | 27.43 ± 2.6% | not timed | not timed | 30040.39 ± 10.3% | | 1.01 | 3.33 | 1101.25 |
| imported/sherlock/name-whitespace | 1461 | 21741.48 ± 3.5% | not timed | not timed | 22307.78 ± 16.9% | 5702.08 ± 16.9% | not timed | not timed | 21942.60 ± 2.1% | | 0.99 | 0.97 | 3.81 |
| imported/sherlock/name-alt1 | 1142 | 20781.56 ± 1.2% | not timed | not timed | 23376.18 ± 3.3% | 3732.47 ± 24.2% | not timed | not timed | 20810.75 ± 1.8% | | 1.00 | 0.89 | 5.57 |
| imported/sherlock/name-alt2 | 3542 | 12304.80 ± 5.3% | not timed | not timed | 7751.33 ± 0.4% | 25.30 ± 5.4% | not timed | not timed | 12319.47 ± 0.7% | | 1.00 | 1.59 | 486.36 |
| imported/sherlock/name-alt3 | 4507 | 8597.86 ± 0.3% | not timed | not timed | 6930.66 ± 17.6% | 8.22 ± 2.5% | not timed | not timed | 8549.86 ± 4.3% | | 1.01 | 1.24 | 1046.42 |
| imported/sherlock/name-alt3-casei | 4593 | 1585.04 ± 9.4% | not timed | not timed | 1071.49 ± 23.9% | 5.40 ± 2.5% | not timed | not timed | 1583.86 ± 1.5% | | 1.00 | 1.48 | 293.75 |
| imported/sherlock/name-alt4 | 3686 | 7173.17 ± 2.4% | not timed | not timed | 6032.04 ± 1.8% | 23.69 ± 4.1% | not timed | not timed | 7165.77 ± 3.7% | | 1.00 | 1.19 | 302.81 |
| imported/sherlock/name-alt4-casei | 4254 | 3138.21 ± 3.9% | not timed | not timed | 3155.88 ± 0.4% | 15.72 ± 12.2% | not timed | not timed | 3030.51 ± 9.2% | | 1.04 | 0.99 | 199.67 |
| imported/sherlock/name-alt5 | 4028 | 10549.60 ± 5.9% | not timed | not timed | 7370.93 ± 6.2% | 17.87 ± 3.5% | not timed | not timed | 10532.79 ± 0.3% | | 1.00 | 1.43 | 590.41 |
| imported/sherlock/name-alt5-casei | 4104 | 4784.72 ± 0.8% | not timed | not timed | 2380.50 ± 9.2% | 11.43 ± 9.0% | not timed | not timed | 4807.86 ± 4.3% | | 1.00 | 2.01 | 418.62 |
| imported/sherlock/no-match-uncommon | 0 | 55000.17 ± 3.9% | not timed | not timed | 47279.22 ± 5.6% | 44006.93 ± 0.4% | not timed | not timed | 55358.79 ± 0.8% | | 0.99 | 1.16 | 1.25 |
| imported/sherlock/no-match-common | 0 | 52733.59 ± 1.8% | not timed | not timed | 47007.31 ± 1.8% | 1572.19 ± 0.4% | not timed | not timed | 52668.24 ± 0.8% | | 1.00 | 1.12 | 33.54 |
| imported/sherlock/no-match-really-common | 0 | 41244.43 ± 19.0% | not timed | not timed | 29155.10 ± 6.8% | 1573.01 ± 1.0% | not timed | not timed | 41161.16 ± 1.6% | | 1.00 | 1.41 | 26.22 |
| imported/sherlock/the-lower | 21654 | 2451.27 ± 8.4% | not timed | not timed | 2186.53 ± 0.4% | 229.45 ± 9.3% | not timed | not timed | 2452.76 ± 0.9% | | 1.00 | 1.12 | 10.68 |
| imported/sherlock/the-upper | 2223 | 17198.58 ± 1.4% | not timed | not timed | 18357.02 ± 1.5% | 2370.64 ± 15.2% | not timed | not timed | 17195.22 ± 1.9% | | 1.00 | 0.94 | 7.25 |
| imported/sherlock/the-casei | 23961 | 2310.69 ± 1.1% | not timed | not timed | 1097.37 ± 0.5% | 30.04 ± 38.3% | not timed | not timed | 2312.74 ± 1.1% | | 1.00 | 2.11 | 76.91 |
| imported/sherlock/everything-greedy | 581881 | 234.51 ± 1.8% | not timed | not timed | 144.20 ± 8.9% | 23.19 ± 117.5% | not timed | not timed | 236.49 ± 5.7% | | 0.99 | 1.63 | 10.11 |
| imported/sherlock/everything-greedy-nl | 594933 | 444.18 ± 0.7% | not timed | not timed | 185.93 ± 1.4% | 26.18 ± 5.4% | not timed | not timed | 444.45 ± 0.2% | | 1.00 | 2.39 | 16.97 |
| imported/sherlock/letters | 447175 | 50.16 ± 17.0% | not timed | not timed | 28.32 ± 19.4% | 4.50 ± 18.7% | not timed | not timed | 49.86 ± 17.0% | | 1.01 | 1.77 | 11.15 |
| imported/sherlock/letters-upper | 14180 | 381.39 ± 3.8% | not timed | not timed | 317.93 ± 0.7% | 24.00 ± 19.6% | not timed | not timed | 382.24 ± 0.5% | | 1.00 | 1.20 | 15.89 |
| imported/sherlock/letters-lower | 432995 | 51.82 ± 4.1% | not timed | not timed | 29.87 ± 0.4% | 5.41 ± 37.9% | not timed | not timed | 51.70 ± 4.9% | | 1.00 | 1.74 | 9.58 |
| imported/sherlock/words | 447639 | 87.88 ± 16.1% | not timed | not timed | 72.99 ± 2.6% | 12.45 ± 42.0% | not timed | not timed | 90.21 ± 2.0% | | 0.97 | 1.20 | 7.06 |
| imported/sherlock/before-holmes | 4073 | 9563.80 ± 8.5% | not timed | not timed | 9754.13 ± 0.4% | 19.33 ± 2.3% | not timed | not timed | 9527.71 ± 0.7% | | 1.00 | 0.98 | 494.84 |
| imported/sherlock/before-after-holmes | 2593 | 9181.05 ± 1.0% | not timed | not timed | 11015.63 ± 1.1% | 18.59 ± 6.3% | not timed | not timed | 9194.25 ± 0.8% | | 1.00 | 0.83 | 493.90 |
| imported/sherlock/holmes-cochar-watson | 150 | 7339.76 ± 0.8% | not timed | not timed | 5919.69 ± 0.3% | 24.49 ± 31.7% | not timed | not timed | 7362.07 ± 0.9% | | 1.00 | 1.24 | 299.70 |
| imported/sherlock/holmes-coword-watson | 14309 | 1115.64 ± 0.3% | not timed | not timed | 1064.50 ± 2.3% | 5.37 ± 11.9% | not timed | not timed | 1116.21 ± 1.3% | | 1.00 | 1.05 | 207.63 |
| imported/sherlock/quotes | 14437 | 1259.64 ± 0.6% | not timed | not timed | 1551.22 ± 0.9% | 26.02 ± 6.5% | not timed | not timed | 1257.01 ± 13.8% | | 1.00 | 0.81 | 48.42 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 25905.58 ± 1.3% | not timed | not timed | 24826.99 ± 18.0% | 26.12 ± 5.6% | not timed | not timed | 25511.23 ± 1.3% | | 1.02 | 1.04 | 991.82 |
| imported/sherlock/word-ending-n | 35297 | 402.44 ± 0.9% | not timed | not timed | 349.83 ± 1.5% | 19.75 ± 3.3% | not timed | not timed | 402.79 ± 0.7% | | 1.00 | 1.15 | 20.37 |
| imported/sherlock/repeated-class-negation | 2130 | 10818.28 ± 0.7% | not timed | not timed | 11796.58 ± 2.6% | 8.87 ± 2.9% | not timed | not timed | 10801.29 ± 0.2% | | 1.00 | 0.92 | 1219.60 |
| imported/sherlock/ing-suffix | 20547 | 485.08 ± 1.8% | not timed | not timed | 443.42 ± 1.2% | 23.39 ± 4.1% | not timed | not timed | 466.79 ± 1.1% | | 1.04 | 1.09 | 20.74 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1338.50 ± 0.8% | not timed | not timed | 1930.31 ± 0.3% | 16.31 ± 20.8% | not timed | not timed | 1313.27 ± 15.6% | | 1.02 | 0.69 | 82.07 |
| opt/accelerate/whole-line | 239963 | 421.30 ± 20.9% | not timed | not timed | 337.50 ± 16.1% | 67.92 ± 15.6% | not timed | not timed | 369.16 ± 2.0% | | 1.14 | 1.25 | 6.20 |
| opt/accelerate/non-dna | 16745 | 385.04 ± 0.5% | not timed | not timed | 369.04 ± 2.7% | 23.47 ± 42.6% | not timed | not timed | 364.93 ± 0.7% | | 1.06 | 1.04 | 16.41 |
| opt/backtrack/words-english | 40536 | 96.56 ± 11.6% | not timed | not timed | 87.28 ± 4.1% | 16.15 ± 23.4% | not timed | not timed | 96.00 ± 14.7% | | 1.01 | 1.11 | 5.98 |
| opt/fixed-length/too-small-ascii | 0 | 951.16 ± 13.2% | not timed | not timed | 590.36 ± 2.2% | 94.41 ± 56.7% | not timed | not timed | 952.70 ± 4.4% | | 1.00 | 1.61 | 10.07 |
| opt/fixed-length/too-big-ascii | 0 | 7987.33 ± 9.7% | not timed | not timed | 4646.71 ± 2.9% | 112.50 ± 3.0% | not timed | not timed | 7819.91 ± 7.3% | | 1.02 | 1.72 | 71.00 |
| opt/fixed-length/go33484-1 | 0 | 1550072.75 ± 8.8% | not timed | not timed | 893802.92 ± 2.8% | 57408.12 ± 3.0% | not timed | not timed | 1498408.32 ± 5.5% | | 1.03 | 1.73 | 27.00 |
| opt/fixed-length/go33484-2 | 0 | 1525278.95 ± 4.6% | not timed | not timed | 893879.40 ± 3.3% | 21929.14 ± 1.9% | not timed | not timed | 1501200.70 ± 4.5% | | 1.02 | 1.71 | 69.55 |
| opt/fixed-length/go33484-3 | 0 | 148565.05 ± 7.5% | not timed | not timed | 90248.39 ± 7.5% | 709.04 ± 2.7% | not timed | not timed | 148917.96 ± 5.0% | | 1.00 | 1.65 | 209.53 |
| opt/literal-alt/one-pattern | 1 | 503.11 ± 3.7% | not timed | not timed | 484.54 ± 0.4% | 0.29 ± 3.0% | not timed | not timed | 502.44 ± 7.6% | | 1.00 | 1.04 | 1714.49 |
| opt/onepass/fn-predicate | 916 | 309.98 ± 1.2% | not timed | not timed | 333.33 ± 0.6% | 168.72 ± 47.1% | not timed | not timed | 311.41 ± 1.6% | | 1.00 | 0.93 | 1.84 |
| opt/onepass/first-three-words-english | 35128 | 124.18 ± 4.4% | not timed | not timed | 194.34 ± 0.4% | 62.51 ± 15.9% | not timed | not timed | 125.69 ± 3.2% | | 0.99 | 0.64 | 1.99 |
| opt/prefilter/literal-english | 1 | 52314.09 ± 5.5% | not timed | not timed | 39595.39 ± 1.2% | 19260.10 ± 2.0% | not timed | not timed | 52415.43 ± 1.5% | | 1.00 | 1.32 | 2.72 |
| opt/prefilter/literal-casei-english | 1 | 35975.92 ± 10.7% | not timed | not timed | 11883.02 ± 0.9% | 24.98 ± 32.1% | not timed | not timed | 36529.99 ± 10.5% | | 0.98 | 3.03 | 1439.93 |
| opt/prefilter/literal-russian | 1 | 52678.94 ± 1.4% | not timed | not timed | 39450.49 ± 1.0% | 1582.67 ± 0.6% | not timed | not timed | 53167.00 ± 1.5% | | 0.99 | 1.34 | 33.28 |
| opt/prefilter/literal-casei-russian | 1 | 21849.83 ± 1.1% | not timed | not timed | 8189.84 ± 1.2% | 28.12 ± 5.2% | not timed | not timed | 21795.20 ± 1.1% | | 1.00 | 2.67 | 776.93 |
| opt/prefilter/rust-functions | 948 | 11747.02 ± 2.5% | not timed | not timed | 10247.63 ± 19.8% | 1472.89 ± 1.2% | not timed | not timed | 11756.47 ± 0.5% | | 1.00 | 1.15 | 7.98 |
| opt/reverse-anchored/word-end | 1 | 27408814.12 ± 5.7% | not timed | not timed | 22284022.22 ± 0.8% | 39.50 ± 2.2% | not timed | not timed | 27064030.77 ± 5.0% | | 1.01 | 1.23 | 693909.44 |
| opt/reverse-inner/holmes | 2593 | 9247.26 ± 0.7% | not timed | not timed | 11015.68 ± 2.5% | 18.47 ± 2.2% | not timed | not timed | 9225.55 ± 1.7% | | 1.00 | 0.84 | 500.58 |
| opt/reverse-inner/email | 47 | 50668.96 ± 5.3% | not timed | not timed | 56619.97 ± 4.3% | 26.39 ± 9.4% | not timed | not timed | 52475.94 ± 8.7% | | 0.97 | 0.89 | 1920.13 |
| opt/reverse-inner/factored-prefix | 3542 | 522.48 ± 0.9% | not timed | not timed | 515.16 ± 0.8% | 9.29 ± 28.0% | not timed | not timed | 520.96 ± 0.4% | | 1.00 | 1.01 | 56.24 |
| opt/reverse-inner/no-quadratic-backward | 0 | 18594.93 ± 3.6% | not timed | not timed | 533.52 ± 1.4% | 55.94 ± 5.7% | not timed | not timed | 18649.66 ± 1.5% | | 1.00 | 34.85 | 332.43 |
| opt/reverse-inner/no-quadratic-forward | 0 | 620.48 ± 5.4% | not timed | not timed | 244.74 ± 0.6% | 19.31 ± 6.1% | not timed | not timed | 617.28 ± 5.0% | | 1.01 | 2.54 | 32.13 |
| opt/reverse-suffix/holmes | 4073 | 9530.25 ± 2.9% | not timed | not timed | 9663.95 ± 0.5% | 18.38 ± 3.3% | not timed | not timed | 9534.72 ± 2.1% | | 1.00 | 0.99 | 518.49 |
| opt/reverse-suffix/no-quadratic | 0 | 18668.01 ± 1.2% | not timed | not timed | 532.91 ± 0.9% | 55.47 ± 5.2% | not timed | not timed | 18676.82 ± 0.9% | | 1.00 | 35.03 | 336.53 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 117.35 ± 20.1% | not timed | not timed | 132.46 ± 2.5% | 12.38 ± 29.9% | not timed | not timed | 120.76 ± 9.1% | | 0.97 | 0.89 | 9.48 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 122.13 ± 15.8% | not timed | not timed | 135.50 ± 1.3% | 11.94 ± 19.5% | not timed | not timed | 127.76 ± 11.2% | | 0.96 | 0.90 | 10.23 |
| reported/i1095-word-repetition/unicode-search | 512 | 141.09 ± 81.0% | not timed | not timed | 0.40 ± 18.0% | 79.57 ± 8.6% | not timed | not timed | 142.20 ± 79.3% | | 0.99 | 353.51 | 1.77 |
| reported/i1095-word-repetition/ascii-search | 256 | 267.00 ± 2.5% | not timed | not timed | 244.89 ± 0.4% | 73.45 ± 5.5% | not timed | not timed | 266.58 ± 2.4% | | 1.00 | 1.09 | 3.64 |
| reported/i13-subset-regex/original-ascii | 4094 | 9203.21 ± 4.5% | not timed | not timed | 3146.31 ± 0.9% | 9.23 ± 2.3% | not timed | not timed | 9392.32 ± 2.7% | | 0.98 | 2.93 | 996.77 |
| reported/i13-subset-regex/original-unicode | 4094 | 9380.75 ± 2.7% | not timed | not timed | 170.49 ± 5.2% | 9.29 ± 1.9% | not timed | not timed | 9317.42 ± 7.2% | | 1.01 | 55.02 | 1009.82 |
| reported/i13-subset-regex/big-ascii | 1955 | 8871.04 ± 1.2% | not timed | not timed | 42.59 ± 1.8% | 7.92 ± 0.7% | not timed | not timed | 8892.74 ± 1.6% | | 1.00 | 208.27 | 1120.38 |
| reported/i13-subset-regex/big-unicode | 1955 | 8836.09 ± 1.7% | not timed | not timed | 7.61 ± 56.2% | 7.82 ± 1.8% | not timed | not timed | 8870.26 ± 2.0% | | 1.00 | 1161.28 | 1130.39 |
| reported/i13-subset-regex/huge-ascii | 55 | 8333.21 ± 1.3% | not timed | not timed | 7.22 ± 0.8% | 6.93 ± 1.4% | not timed | not timed | 8318.54 ± 1.5% | | 1.00 | 1154.35 | 1202.22 |
| reported/i13-subset-regex/huge-unicode | 55 | 8299.24 ± 3.4% | not timed | not timed | 7.18 ± 0.7% | 6.96 ± 1.4% | not timed | not timed | 8305.11 ± 1.2% | | 1.00 | 1156.16 | 1193.16 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.33 ± 0.9% | not timed | not timed | 7.15 ± 0.9% | 6.87 ± 1.6% | not timed | not timed | 5.00 ± 0.8% | | 1.07 | 0.75 | 0.78 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.26 ± 1.8% | not timed | not timed | 7.17 ± 1.5% | 6.90 ± 1.3% | not timed | not timed | 5.34 ± 1.9% | | 0.98 | 0.73 | 0.76 |
| reported/i787-keywords/ascii | 5674 | 411.02 ± 0.8% | not timed | not timed | 121.21 ± 0.6% | 5.29 ± 4.4% | not timed | not timed | 411.60 ± 6.5% | | 1.00 | 3.39 | 77.69 |
| reported/i787-keywords/opt-ascii | 5674 | 410.91 ± 2.7% | not timed | not timed | 212.93 ± 11.9% | 8.63 ± 17.7% | not timed | not timed | 409.36 ± 1.0% | | 1.00 | 1.93 | 47.62 |
| slow/quadratic-regex-1x | 100 | 5.91 ± 3.0% | not timed | not timed | 4.55 ± 0.4% | 0.04 ± 0.9% | not timed | not timed | 5.89 ± 2.1% | | 1.00 | 1.30 | 142.47 |
| slow/quadratic-regex-2x | 199 | 2.84 ± 4.2% | not timed | not timed | 2.47 ± 1.1% | 0.01 ± 1.7% | not timed | not timed | 2.83 ± 3.8% | | 1.00 | 1.15 | 267.89 |
| slow/quadratic-haystack-1x | 100 | 20.88 ± 5.3% | not timed | not timed | 8.97 ± 0.8% | 0.82 ± 12.9% | not timed | not timed | 20.73 ± 5.3% | | 1.01 | 2.33 | 25.45 |
| slow/quadratic-haystack-2x | 200 | 18.21 ± 4.0% | not timed | not timed | 4.89 ± 0.1% | 0.42 ± 13.3% | not timed | not timed | 18.69 ± 4.3% | | 0.97 | 3.72 | 43.34 |
| unicode/codepoints/any-one | 1112064 | 242.97 ± 4.6% | not timed | not timed | 184.68 ± 23.1% | 14.65 ± 21.9% | not timed | not timed | 242.20 ± 8.4% | | 1.00 | 1.32 | 16.59 |
| unicode/codepoints/any-all | 4382592 | 250.83 ± 4.3% | not timed | not timed | 234.62 ± 0.3% | 92.01 ± 33.4% | not timed | not timed | 250.88 ± 0.3% | | 1.00 | 1.07 | 2.73 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.29 ± 0.9% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 530.03 ± 1.2% | not timed | not timed | 532.06 ± 0.3% | 107.50 ± 2.7% | not timed | not timed | 529.70 ± 2.0% | | 1.00 | 1.00 | 4.93 |
| unicode/overlapping-words/ascii | 6156 | 27.95 ± 8.0% | not timed | not timed | 34.28 ± 1.3% | 3.07 ± 15.4% | not timed | not timed | 27.90 ± 55.8% | | 1.00 | 0.82 | 9.10 |
| unicode/overlapping-words/english | 6156 | 14.78 ± 1.8% | not timed | not timed | 3.13 ± 0.3% | 1.99 ± 10.4% | not timed | not timed | 14.04 ± 16.5% | | 1.05 | 4.72 | 7.43 |
| unicode/overlapping-words/russian | 5710 | 7.68 ± 8.9% | not timed | not timed | 2.75 ± 0.4% | 4.91 ± 7.0% | not timed | not timed | 7.07 ± 8.2% | | 1.09 | 2.79 | 1.56 |
| unicode/word/boundary-any-english | 450561 | 105.67 ± 7.5% | not timed | not timed | 73.93 ± 56.5% | 10.48 ± 15.9% | not timed | not timed | 104.11 ± 5.2% | | 1.01 | 1.43 | 10.08 |
| unicode/word/boundary-long-english | 3466 | 533.97 ± 0.4% | not timed | not timed | 521.11 ± 0.2% | 25.39 ± 2.6% | not timed | not timed | 533.83 ± 0.5% | | 1.00 | 1.02 | 21.03 |
| unicode/word/around-holmes-english | 27 | 42112.86 ± 0.3% | not timed | not timed | 38246.33 ± 1.2% | 17.37 ± 2.8% | not timed | not timed | 42078.25 ± 1.2% | | 1.00 | 1.10 | 2424.27 |
| wild/bibleref/long | 874 | 474.70 ± 0.7% | not timed | not timed | 488.27 ± 0.8% | 6.20 ± 2.8% | not timed | not timed | 473.88 ± 0.6% | | 1.00 | 0.97 | 76.61 |
| wild/bibleref/short | 30 | 18.47 ± 67.8% | not timed | not timed | 25.10 ± 1.1% | 11.50 ± 15.5% | not timed | not timed | 17.37 ± 4.2% | | 1.06 | 0.74 | 1.61 |
| wild/bibleref/line | 874 | 376.53 ± 1.5% | not timed | not timed | 217.83 ± 1.5% | 7.27 ± 1.9% | not timed | not timed | 378.38 ± 1.7% | | 1.00 | 1.73 | 51.82 |
| wild/caddy/caddy | 6 | 342.02 ± 3.0% | not timed | not timed | 242.25 ± 3.5% | 57.62 ± 15.2% | not timed | not timed | 343.98 ± 49.5% | | 0.99 | 1.41 | 5.94 |
| wild/dot-star-capture/rust-src-tools | 6 | 1274.54 ± 7.7% | not timed | not timed | 351.18 ± 2.0% | 11.07 ± 2.3% | not timed | not timed | 1273.36 ± 0.6% | | 1.00 | 3.63 | 115.11 |
| wild/ruff/noqa | 84 | 419.56 ± 1.1% | not timed | not timed | 434.76 ± 5.6% | 15.90 ± 1.3% | not timed | not timed | 413.61 ± 9.0% | | 1.01 | 0.97 | 26.39 |
| wild/ruff/unnecessary-coding-comment | 16 | 896.86 ± 0.6% | not timed | not timed | 577.33 ± 4.0% | 107.20 ± 7.1% | not timed | not timed | 896.42 ± 0.9% | | 1.00 | 1.55 | 8.37 |
| wild/ruff/string-quote-prefix | 2972 | 1290.68 ± 29.2% | not timed | not timed | 455.14 ± 3.1% | 303.25 ± 34.0% | not timed | not timed | 1312.50 ± 2.3% | | 0.98 | 2.84 | 4.26 |
| wild/ruff/space-around-operator | 1224378 | 184.61 ± 7.3% | not timed | not timed | 179.83 ± 2.1% | 14.64 ± 2.7% | not timed | not timed | 187.48 ± 13.4% | | 0.98 | 1.03 | 12.61 |
| wild/ruff/shebang | 282 | 914.78 ± 1.0% | not timed | not timed | 330.17 ± 1.5% | 92.99 ± 3.7% | not timed | not timed | 911.66 ± 21.2% | | 1.00 | 2.77 | 9.84 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17816.85 ± 2.7% | not timed | not timed | 19724.05 ± 0.8% | 6389.29 ± 1.5% | not timed | not timed | 17043.89 ± 1.5% | | 1.05 | 0.90 | 2.79 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16458.74 ± 4.4% | not timed | not timed | 18537.47 ± 1.0% | 5970.67 ± 3.6% | not timed | not timed | 16324.68 ± 1.3% | | 1.01 | 0.89 | 2.76 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 16862.23 ± 2.0% | not timed | not timed | 19340.56 ± 32.4% | 6098.81 ± 1.9% | not timed | not timed | 16628.37 ± 2.7% | | 1.01 | 0.87 | 2.76 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14362.26 ± 1.6% | not timed | not timed | 19208.56 ± 2.2% | 5643.11 ± 30.5% | not timed | not timed | 14083.41 ± 41.4% | | 1.02 | 0.75 | 2.55 |
| wild/url/search | 234965 | 387.36 ± 1.5% | not timed | not timed | 48.66 ± 3.5% | 1.85 ± 1.5% | not timed | not timed | 385.26 ± 1.4% | | 1.01 | 7.96 | 209.73 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 43.5% | not timed | not timed | 0.01 ± 17.7% | 0.01 ± 32.4% | not timed | not timed | 0.02 ± 16.2% | | 1.00 | 2.54 | 3.75 |
| dictionary/compile/english-15 | 1 | 0.27 ± 12.7% | not timed | not timed | 0.07 ± 2.2% | 0.08 ± 20.4% | not timed | not timed | 0.27 ± 14.2% | | 1.00 | 3.66 | 3.38 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 13.8% | not timed | not timed | 0.02 ± 3.9% | 28.47 ± 7.2% | not timed | not timed | 0.18 ± 36.9% | | 0.98 | 9.04 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 34.33 ± 20.3% | not timed | not timed | 12.84 ± 7.3% | 48.84 ± 30.8% | not timed | not timed | 35.35 ± 3.9% | | 0.97 | 2.67 | 0.70 |
| reported/i787-keywords/compile | 1 | 28.52 ± 2.5% | not timed | not timed | 1.92 ± 54.2% | 14.81 ± 32.7% | not timed | not timed | 28.44 ± 2.2% | | 1.00 | 14.89 | 1.93 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 323.77 ± 4.1% | not timed | not timed | 115.24 ± 0.6% | 452.02 ± 24.7% | not timed | not timed | 319.31 ± 5.1% | | 1.01 | 2.81 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 40.68 ± 7.5% | not timed | not timed | 4.19 ± 3.2% | 36.67 ± 5.2% | not timed | not timed | 40.36 ± 13.1% | | 1.01 | 9.72 | 1.11 |
| unicode/compile/one-letter | 53 | 5.35 ± 26.4% | not timed | not timed | 4.47 ± 0.6% | 51.43 ± 17.8% | not timed | not timed | 5.39 ± 1.1% | | 0.99 | 1.20 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.81 ± 3.7% | not timed | not timed | 0.10 ± 2.4% | 50.98 ± 18.3% | not timed | not timed | 0.82 ± 2.7% | | 0.98 | 7.81 | 0.0158 |
| unicode/compile/fifty-letters-ascii | 1 | 168.40 ± 13.8% | not timed | not timed | 53.99 ± 3.4% | 182.93 ± 35.9% | not timed | not timed | 163.66 ± 4.7% | | 1.03 | 3.12 | 0.92 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 354.67 ± 2.6% | not timed | not timed | 36.39 ± 1.0% | 547.28 ± 5.0% | not timed | not timed | 355.63 ± 0.9% | | 1.00 | 9.75 | 0.65 |
| unicode/compile/match-every-line-ascii | 4 | 560.42 ± 9.3% | not timed | not timed | 133.83 ± 1.6% | 556.57 ± 26.4% | not timed | not timed | 581.50 ± 6.3% | | 0.96 | 4.19 | 1.01 |
| unicode/compile/negated-class-matches-codepoint | 1 | 301.93 ± 8.2% | not timed | not timed | 39.54 ± 2.8% | 1069.81 ± 2.5% | not timed | not timed | 297.39 ± 6.6% | | 1.02 | 7.64 | 0.28 |
| wild/bibleref/compile | 3 | 4.60 ± 11.2% | not timed | not timed | 1.91 ± 1.0% | 25.73 ± 13.1% | not timed | not timed | 4.55 ± 20.9% | | 1.01 | 2.41 | 0.18 |
| wild/url/compile | 1 | 0.48 ± 5.2% | not timed | not timed | 0.16 ± 1.4% | 0.29 ± 25.1% | not timed | not timed | 0.49 ± 1.7% | | 0.99 | 2.98 | 1.64 |

