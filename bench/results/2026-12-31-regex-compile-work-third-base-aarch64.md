# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969311337 |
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
| literal: a word | 217 | 19089.96 ± 1.4% | 10693.37 ± 0.9% | 32.85 ± 0.3% | 18163.76 ± 2.4% | 9142.45 ± 7.2% | 17.65 ± 0.3% | 87.02 ± 0.2% | 19151.30 ± 1.5% | 1.79 | 1.00 | 1.05 | 2.09 |
| literal: a word that is not there | 0 | 21388.68 ± 1.8% | 9772.04 ± 0.8% | 32.76 ± 0.2% | 19589.74 ± 3.6% | 28386.81 ± 3.3% | 17.38 ± 0.1% | 82.88 ± 0.2% | 21301.24 ± 2.0% | 2.19 | 1.00 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6332.16 ± 0.5% | 1771.97 ± 0.5% | 16.43 ± 0.4% | 3946.44 ± 0.2% | 21.90 ± 0.1% | 5.48 ± 0.1% | 6.95 ± 0.9% | 6320.19 ± 0.6% | 3.57 | 1.00 | 1.60 | 289.10 |
| literal: a word in any case | 217 | 14127.50 ± 1.0% | 1900.71 ± 0.4% | 23.67 ± 0.2% | 3967.20 ± 0.3% | 37.63 ± 0.6% | refused | differs | 14156.28 ± 1.1% | 7.43 | 1.00 | 3.56 | 375.47 |
| literal: an href attribute | 33 | 15626.08 ± 0.9% | 609.00 ± 0.3% | 30.08 ± 0.1% | 16994.83 ± 0.7% | 2255.90 ± 6.8% | 13.37 ± 0.4% | 75.66 ± 0.2% | 15687.88 ± 1.4% | 25.66 | 1.00 | 0.92 | 6.93 |
| literal: a word, second text | 123 | 19575.60 ± 2.3% | 4516.40 ± 0.4% | 32.23 ± 0.2% | 18184.27 ± 2.7% | 7540.52 ± 1.5% | 20.36 ± 0.3% | 70.88 ± 0.6% | 19575.43 ± 0.9% | 4.33 | 1.00 | 1.08 | 2.60 |
| class: two capitalized words | 1331 | 1155.71 ± 0.4% | 605.38 ± 0.5% | 30.25 ± 0.1% | 585.37 ± 0.2% | 40.73 ± 9.1% | 14.87 ± 0.5% | 68.93 ± 0.5% | 1157.06 ± 0.3% | 1.91 | 1.00 | 1.97 | 28.38 |
| class: a word that ends in ing | 3399 | 577.57 ± 0.5% | 578.26 ± 0.4% | 19.85 ± 0.2% | 547.88 ± 0.1% | 29.63 ± 9.8% | 8.26 ± 0.1% | 18.43 ± 0.6% | 577.89 ± 0.4% | 1.00 | 1.00 | 1.05 | 19.49 |
| class: a word in capitals | 2332 | 1536.26 ± 0.1% | 607.68 ± 0.3% | 32.00 ± 0.2% | 572.20 ± 0.6% | 43.52 ± 0.3% | 17.24 ± 0.3% | 83.23 ± 2.4% | 1537.19 ± 0.2% | 2.53 | 1.00 | 2.68 | 35.30 |
| class: a number | 8288 | 2649.52 ± 0.3% | 848.08 ± 0.2% | 31.67 ± 0.2% | 1725.75 ± 0.3% | 40.16 ± 16.0% | 0.56 ± 0.1% | 56.73 ± 0.4% | 2661.72 ± 0.5% | 3.12 | 1.00 | 1.54 | 65.97 |
| class: two capitalized words, second text | 5359 | 523.52 ± 0.2% | 532.30 ± 0.3% | 26.99 ± 0.1% | 483.60 ± 0.1% | 34.11 ± 10.8% | 17.38 ± 0.2% | 64.03 ± 0.2% | 524.05 ± 0.2% | 0.98 | 1.00 | 1.08 | 15.35 |
| other: a word between two words | 6104 | 777.59 ± 0.5% | 604.52 ± 0.3% | 26.96 ± 0.1% | 737.80 ± 0.2% | 108.45 ± 12.8% | 11.30 ± 0.0% | 69.98 ± 0.2% | 779.06 ± 0.3% | 1.29 | 1.00 | 1.05 | 7.17 |
| other: a number before a unit, second text | 1481 | 6077.55 ± 0.8% | 1135.51 ± 0.4% | 30.43 ± 0.2% | 5633.56 ± 0.5% | 40.75 ± 1.5% | 18.46 ± 0.2% | 66.96 ± 1.4% | 6101.58 ± 0.4% | 5.35 | 1.00 | 1.08 | 149.15 |
| other: a heading's start tag | 110 | 13984.31 ± 1.0% | 742.37 ± 0.3% | 31.39 ± 0.3% | 1704.42 ± 0.3% | 1575.20 ± 5.8% | 16.41 ± 0.3% | 88.99 ± 0.2% | 14003.56 ± 0.7% | 18.84 | 1.00 | 8.20 | 8.88 |
| other: a whole word | 217 | 15948.67 ± 1.0% | 601.09 ± 0.6% | 33.20 ± 0.5% | 14530.78 ± 0.6% | 49.37 ± 0.3% | 13.32 ± 0.1% | 56.36 ± 0.3% | 16068.21 ± 1.4% | 26.53 | 0.99 | 1.10 | 323.04 |
| other: a line's first word, second text | 3716 | 2582.29 ± 0.5% | 596.86 ± 0.2% | 35.04 ± 0.3% | 1718.62 ± 0.3% | 61.95 ± 7.3% | refused | refused | 2601.40 ± 0.9% | 4.33 | 0.99 | 1.50 | 41.68 |
| other: fourteen octets before an x | 87 | 21815.93 ± 1.2% | 254.24 ± 0.4% | 7.69 ± 0.2% | 4028.06 ± 1.3% | 10.65 ± 0.2% | differs | 17.75 ± 0.3% | 21290.84 ± 7.2% | 85.81 | 1.02 | 5.42 | 2048.96 |
| other: a Greek word | 21815 | 527.87 ± 0.6% | 425.75 ± 0.2% | 40.24 ± 0.2% | 289.98 ± 0.4% | 44.34 ± 11.1% | differs | refused | 532.22 ± 0.7% | 1.24 | 0.99 | 1.82 | 11.90 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.41 ± 0.4% | 29.42 ± 0.3% | 0.99 ± 0.3% | 19.56 ± 0.5% | 2.78 ± 0.4% | differs | 4.02 ± 0.2% | 29.37 ± 0.3% | 1.00 | 1.00 | 1.50 | 10.59 |
| a UUID | 32895 | 23.87 ± 0.3% | 24.10 ± 0.7% | 0.82 ± 0.3% | 15.18 ± 0.3% | 3.11 ± 0.2% | 0.75 ± 0.4% | 3.59 ± 0.6% | 24.02 ± 0.3% | 0.99 | 0.99 | 1.57 | 7.67 |
| an IPv4 address | 33176 | 38.78 ± 0.4% | 38.72 ± 0.3% | 2.27 ± 0.2% | 29.32 ± 0.4% | 6.67 ± 0.2% | differs | 4.18 ± 0.3% | 38.75 ± 0.6% | 1.00 | 1.00 | 1.32 | 5.82 |
| a date and time | 32954 | 34.11 ± 0.1% | 34.32 ± 0.1% | 1.59 ± 0.2% | 21.37 ± 0.4% | 7.04 ± 0.2% | 1.30 ± 0.3% | 7.14 ± 0.4% | 34.38 ± 0.3% | 0.99 | 0.99 | 1.60 | 4.85 |
| a field path | 32606 | 32.68 ± 0.3% | 32.71 ± 0.3% | 1.12 ± 0.3% | 23.33 ± 0.7% | 3.51 ± 0.9% | differs | 2.97 ± 0.3% | 32.72 ± 0.3% | 1.00 | 1.00 | 1.40 | 9.30 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.46 ± 1.5% | 11.51 ± 1.2% | 11.41 ± 0.5% | 12.12 ± 0.1% | 4.95 ± 1.4% | 0.98 ± 0.4% | none | 11.51 ± 1.1% | 1.00 | 1.00 | 0.95 | 2.31 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 253.59 ± 0.1% | 253.53 ± 0.2% | 298.64 ± 0.2% | 87.21 ± 0.3% | 219.36 ± 1.4% | 495.92 ± 0.7% | 3870.02 ± 0.6% | 253.65 ± 0.2% | 1.00 | 1.00 | 2.91 | 1.16 |
| a UUID | 62 | 179.74 ± 0.2% | 179.89 ± 0.1% | 201.54 ± 0.3% | 46.19 ± 1.2% | 99.45 ± 1.9% | 208.17 ± 2.3% | 4267.36 ± 0.5% | 179.76 ± 0.2% | 1.00 | 1.00 | 3.89 | 1.81 |
| an IPv4 address | 29 | 415.53 ± 0.7% | 416.21 ± 0.4% | 551.25 ± 0.9% | 78.45 ± 0.2% | 130.20 ± 2.8% | 317.88 ± 0.5% | 7619.09 ± 0.3% | 416.39 ± 0.2% | 1.00 | 1.00 | 5.30 | 3.19 |
| a date and time | 56 | 265.13 ± 0.4% | 265.50 ± 0.3% | 314.89 ± 0.1% | 72.39 ± 0.6% | 135.70 ± 2.3% | 339.71 ± 0.9% | 4878.07 ± 0.7% | 265.43 ± 0.1% | 1.00 | 1.00 | 3.66 | 1.95 |
| a field path | 39 | 276.94 ± 0.7% | 276.74 ± 0.5% | 331.29 ± 0.8% | 79.79 ± 0.8% | 204.15 ± 1.6% | 523.49 ± 6.1% | 4910.43 ± 2.5% | 276.41 ± 0.8% | 1.00 | 1.00 | 3.47 | 1.36 |
| literal: a word | 7 | 575.02 ± 0.4% | 617.31 ± 0.5% | 978.79 ± 0.1% | 507.74 ± 0.1% | 623.13 ± 2.1% | 1009.49 ± 1.3% | 30520.38 ± 0.3% | 576.49 ± 0.3% | 0.93 | 1.00 | 1.13 | 0.92 |
| literal: a word that is not there | 8 | 545.37 ± 0.2% | 587.75 ± 0.3% | 908.82 ± 0.2% | 457.57 ± 0.2% | 595.93 ± 1.2% | 954.95 ± 0.5% | 29174.69 ± 0.2% | 545.80 ± 0.2% | 0.93 | 1.00 | 1.19 | 0.92 |
| literal: one of four words | 26 | 234.20 ± 0.4% | 346.10 ± 0.6% | 439.09 ± 0.7% | 50.75 ± 0.7% | 240.35 ± 1.6% | 395.95 ± 2.5% | 15451.80 ± 0.1% | 234.35 ± 0.6% | 0.68 | 1.00 | 4.61 | 0.97 |
| literal: a word in any case | 11 | 436.37 ± 0.3% | 465.87 ± 0.2% | 643.82 ± 0.4% | 16.03 ± 1.4% | 643.89 ± 2.4% | refused | 23163.89 ± 0.3% | 436.71 ± 0.2% | 0.94 | 1.00 | 27.23 | 0.68 |
| literal: an href attribute | 12 | 303.62 ± 0.4% | 313.19 ± 0.3% | 383.37 ± 2.1% | 45.33 ± 0.8% | 496.62 ± 1.7% | 821.60 ± 0.8% | 22148.37 ± 0.4% | 303.40 ± 0.5% | 0.97 | 1.00 | 6.70 | 0.61 |
| literal: a word, second text | 10 | 495.09 ± 0.3% | 538.96 ± 0.2% | 798.48 ± 0.2% | 414.51 ± 1.2% | 531.11 ± 1.2% | 845.35 ± 0.6% | 27177.54 ± 0.3% | 495.07 ± 0.2% | 0.92 | 1.00 | 1.19 | 0.93 |
| class: two capitalized words | 23 | 426.91 ± 0.2% | 445.81 ± 0.2% | 605.93 ± 0.3% | 102.24 ± 2.0% | 501.75 ± 1.7% | 807.98 ± 0.4% | 6601.89 ± 0.2% | 426.96 ± 0.2% | 0.96 | 1.00 | 4.18 | 0.85 |
| class: a word that ends in ing | 9 | 551.62 ± 0.4% | 606.03 ± 0.3% | 947.85 ± 0.2% | 135.43 ± 0.9% | 758.61 ± 1.0% | 1191.21 ± 1.1% | 16258.45 ± 0.1% | 552.18 ± 0.2% | 0.91 | 1.00 | 4.07 | 0.73 |
| class: a word in capitals | 16 | 517.41 ± 0.4% | 546.44 ± 0.5% | 805.29 ± 0.1% | 138.03 ± 1.0% | 752.29 ± 1.4% | 1098.91 ± 0.5% | 8704.88 ± 0.2% | 516.92 ± 0.3% | 0.95 | 1.00 | 3.75 | 0.69 |
| class: a number | 6 | 672.15 ± 0.2% | 721.24 ± 0.3% | 1242.80 ± 0.2% | 42.30 ± 1.1% | 1389.85 ± 1.6% | 2092.63 ± 5.9% | 22938.03 ± 0.3% | 672.06 ± 0.1% | 0.93 | 1.00 | 15.89 | 0.48 |
| class: two capitalized words, second text | 23 | 426.84 ± 0.1% | 445.77 ± 0.3% | 605.89 ± 0.2% | 100.38 ± 1.6% | 502.02 ± 1.7% | 777.26 ± 0.8% | 6597.41 ± 0.2% | 426.70 ± 0.3% | 0.96 | 1.00 | 4.25 | 0.85 |
| other: a word between two words | 13 | 482.31 ± 0.4% | 498.72 ± 0.5% | 707.85 ± 0.3% | 132.29 ± 1.5% | 496.51 ± 0.9% | 836.27 ± 2.2% | 14886.64 ± 0.7% | 482.15 ± 0.2% | 0.97 | 1.00 | 3.65 | 0.97 |
| other: a number before a unit, second text | 15 | 438.88 ± 0.4% | 479.74 ± 0.3% | 673.35 ± 0.2% | 39.85 ± 0.5% | 633.51 ± 1.7% | 939.39 ± 1.2% | 15335.59 ± 0.8% | 438.75 ± 0.3% | 0.91 | 1.00 | 11.01 | 0.69 |
| other: a heading's start tag | 13 | 319.68 ± 0.5% | 326.33 ± 0.7% | 403.23 ± 0.6% | 43.55 ± 0.7% | 625.08 ± 1.5% | 908.39 ± 0.4% | 18282.90 ± 0.6% | 319.67 ± 1.0% | 0.98 | 1.00 | 7.34 | 0.51 |
| other: a whole word | 11 | 508.28 ± 0.5% | 539.52 ± 0.2% | 796.16 ± 0.1% | 119.69 ± 1.2% | 564.07 ± 1.0% | 865.93 ± 2.5% | 26709.13 ± 2.1% | 507.58 ± 0.2% | 0.94 | 1.00 | 4.25 | 0.90 |
| other: a line's first word, second text | 17 | 510.04 ± 0.6% | 543.24 ± 0.2% | 804.51 ± 0.2% | 128.03 ± 0.1% | 708.22 ± 1.1% | refused | refused | 510.94 ± 0.7% | 0.94 | 1.00 | 3.98 | 0.72 |
| other: fourteen octets before an x | 16 | 104.67 ± 0.3% | 149.50 ± 0.4% | 165.12 ± 0.4% | 15.14 ± 0.3% | 453.29 ± 1.6% | 450.24 ± 1.2% | 12814.10 ± 0.3% | 104.79 ± 0.3% | 0.70 | 1.00 | 6.91 | 0.23 |
| other: a Greek word | 8 | 502.55 ± 0.2% | 631.36 ± 0.5% | 1009.70 ± 0.3% | 58.94 ± 1.1% | 1381.10 ± 1.3% | 1899.36 ± 0.5% | refused | 502.74 ± 0.4% | 0.80 | 1.00 | 8.53 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17186.75 ± 1.4% | not timed | not timed | 16106.54 ± 1.1% | 2204.21 ± 20.9% | not timed | not timed | 17132.20 ± 1.5% | | 1.00 | 1.07 | 7.80 |
| 01-literal/sherlock-casei-en | 522 | 11711.22 ± 1.6% | not timed | not timed | 3593.21 ± 0.3% | 32.42 ± 0.3% | not timed | not timed | 11749.44 ± 1.2% | | 1.00 | 3.26 | 361.19 |
| 01-literal/sherlock-ru | 724 | 17975.58 ± 0.6% | not timed | not timed | 17312.61 ± 0.4% | 1471.98 ± 20.4% | not timed | not timed | 17972.67 ± 0.4% | | 1.00 | 1.04 | 12.21 |
| 01-literal/sherlock-casei-ru | 746 | 6181.03 ± 0.3% | not timed | not timed | 3324.58 ± 0.4% | 30.70 ± 0.4% | not timed | not timed | 6174.54 ± 0.3% | | 1.00 | 1.86 | 201.32 |
| 01-literal/sherlock-zh | 30 | 18514.86 ± 0.3% | not timed | not timed | 18765.09 ± 1.7% | 2679.88 ± 6.5% | not timed | not timed | 18528.71 ± 0.5% | | 1.00 | 0.99 | 6.91 |
| 02-literal-alternate/sherlock-en | 714 | 6085.19 ± 0.3% | not timed | not timed | 3934.46 ± 0.0% | 16.63 ± 0.3% | not timed | not timed | 6090.95 ± 0.4% | | 1.00 | 1.55 | 365.97 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1959.76 ± 1.4% | not timed | not timed | 697.60 ± 0.3% | 11.05 ± 0.1% | not timed | not timed | 1967.03 ± 1.2% | | 1.00 | 2.81 | 177.32 |
| 02-literal-alternate/sherlock-ru | 899 | 5539.36 ± 0.4% | not timed | not timed | 3250.84 ± 0.2% | 22.22 ± 0.2% | not timed | not timed | 5548.47 ± 0.1% | | 1.00 | 1.70 | 249.34 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2032.51 ± 0.6% | not timed | not timed | 1229.08 ± 0.2% | 9.10 ± 0.3% | not timed | not timed | 2036.00 ± 0.5% | | 1.00 | 1.65 | 223.47 |
| 02-literal-alternate/sherlock-zh | 207 | 7297.02 ± 0.5% | not timed | not timed | 4165.49 ± 0.2% | 31.48 ± 0.1% | not timed | not timed | 7299.53 ± 0.3% | | 1.00 | 1.75 | 231.79 |
| 03-date/ascii | 111817 | 132.70 ± 0.4% | not timed | not timed | 95.35 ± 0.1% | 0.20 ± 3.1% | not timed | not timed | 133.36 ± 0.7% | | 1.00 | 1.39 | 660.15 |
| 04-ruff-noqa/real | 84 | 445.19 ± 0.3% | not timed | not timed | 475.67 ± 0.1% | 19.50 ± 0.3% | not timed | not timed | 445.46 ± 0.2% | | 1.00 | 0.94 | 22.84 |
| 04-ruff-noqa/tweaked | 44 | 826.73 ± 0.4% | not timed | not timed | 469.46 ± 0.0% | 364.15 ± 0.5% | not timed | not timed | 831.55 ± 0.1% | | 0.99 | 1.76 | 2.27 |
| 05-lexer-veryl/single | 124800 | 5.84 ± 4.9% | not timed | not timed | 5.40 ± 0.2% | 0.20 ± 1.3% | not timed | not timed | 5.87 ± 0.4% | | 0.99 | 1.08 | 28.61 |
| 06-cloud-flare-redos/original | 107 | 445.16 ± 0.1% | not timed | not timed | 216.95 ± 0.0% | 24.89 ± 0.4% | not timed | not timed | 445.32 ± 0.2% | | 1.00 | 2.05 | 17.89 |
| 06-cloud-flare-redos/simplified-short | 102 | 445.36 ± 0.2% | not timed | not timed | 229.38 ± 0.1% | 26.79 ± 0.2% | not timed | not timed | 446.27 ± 0.1% | | 1.00 | 1.94 | 16.62 |
| 06-cloud-flare-redos/simplified-long | 10000 | 622.74 ± 0.2% | not timed | not timed | 256.06 ± 0.1% | 28.90 ± 0.2% | not timed | not timed | 623.18 ± 0.1% | | 1.00 | 2.43 | 21.55 |
| 07-unicode-character-data/parse-line | 558784 | 240.58 ± 2.7% | not timed | not timed | 179.80 ± 0.1% | 42.16 ± 6.9% | not timed | not timed | 241.06 ± 1.6% | | 1.00 | 1.34 | 5.71 |
| 08-words/all-english | 56691 | 125.45 ± 0.4% | not timed | not timed | 82.62 ± 0.4% | 12.04 ± 13.1% | not timed | not timed | 125.81 ± 0.6% | | 1.00 | 1.52 | 10.42 |
| 08-words/long-english | 839 | 617.47 ± 0.4% | not timed | not timed | 595.23 ± 0.3% | 32.70 ± 0.4% | not timed | not timed | 615.89 ± 0.7% | | 1.00 | 1.04 | 18.88 |
| 09-aws-keys/full | 0 | 1001.40 ± 0.1% | not timed | not timed | 492.28 ± 0.1% | 64.61 ± 0.2% | not timed | not timed | 1001.19 ± 0.1% | | 1.00 | 2.03 | 15.50 |
| 09-aws-keys/quick | 0 | 959.94 ± 0.3% | not timed | not timed | 999.03 ± 0.2% | 419.04 ± 0.9% | not timed | not timed | 964.98 ± 0.1% | | 0.99 | 0.96 | 2.29 |
| 10-bounded-repeat/letters-en | 1833 | 581.46 ± 2.8% | not timed | not timed | 516.94 ± 0.5% | 19.52 ± 0.2% | not timed | not timed | 576.30 ± 2.9% | | 1.01 | 1.12 | 29.79 |
| 10-bounded-repeat/letters-ru | 3475 | 504.75 ± 1.7% | not timed | not timed | 478.28 ± 0.1% | 21.92 ± 8.7% | not timed | not timed | 505.08 ± 1.5% | | 1.00 | 1.06 | 23.03 |
| 10-bounded-repeat/context | 53 | 108.69 ± 1.8% | not timed | not timed | 66.02 ± 0.3% | 19.84 ± 0.2% | not timed | not timed | 108.28 ± 1.6% | | 1.00 | 1.65 | 5.48 |
| 10-bounded-repeat/capitals | 11 | 637.88 ± 8.3% | not timed | not timed | 615.26 ± 0.1% | 36.73 ± 0.1% | not timed | not timed | 636.87 ± 8.1% | | 1.00 | 1.04 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 91.55 ± 0.8% | not timed | not timed | 78.37 ± 0.2% | 48.80 ± 0.5% | not timed | not timed | 91.36 ± 0.7% | | 1.00 | 1.17 | 1.88 |
| 12-dictionary/single | 1 | 558.92 ± 0.7% | not timed | not timed | 554.57 ± 0.3% | 0.41 ± 0.1% | not timed | not timed | 560.17 ± 1.5% | | 1.00 | 1.01 | 1378.34 |
| 14-quadratic/1x | 100 | 22.46 ± 1.9% | not timed | not timed | 10.06 ± 0.4% | 0.96 ± 3.2% | not timed | not timed | 22.47 ± 1.0% | | 1.00 | 2.23 | 23.34 |
| 14-quadratic/2x | 200 | 19.92 ± 1.5% | not timed | not timed | 5.55 ± 0.2% | 0.53 ± 1.3% | not timed | not timed | 20.03 ± 0.8% | | 0.99 | 3.59 | 37.23 |
| 14-quadratic/10x | 1000 | 12.40 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.11 ± 2.1% | not timed | not timed | 12.44 ± 1.2% | | 1.00 | 10.22 | 109.15 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 2.0% | not timed | not timed | 0.34 ± 0.7% | 0.55 ± 3.7% | not timed | not timed | 1.10 ± 1.6% | | 1.00 | 3.19 | 1.99 |
| 04-ruff-noqa/compile-real | 1 | 116.50 ± 1.0% | not timed | not timed | 13.79 ± 1.0% | 140.04 ± 2.4% | not timed | not timed | 117.06 ± 2.2% | | 1.00 | 8.45 | 0.83 |
| 05-lexer-veryl/compile-single | 1 | 14.58 ± 1.3% | not timed | not timed | 2.51 ± 0.9% | 6.47 ± 1.8% | not timed | not timed | 14.58 ± 1.4% | | 1.00 | 5.81 | 2.25 |
| 07-unicode-character-data/compile | 1 | 117.07 ± 1.4% | not timed | not timed | 26.14 ± 0.2% | 36.41 ± 1.6% | not timed | not timed | 116.89 ± 0.9% | | 1.00 | 4.48 | 3.22 |
| 09-aws-keys/compile-full | 1 | 55.62 ± 0.4% | not timed | not timed | 8.26 ± 0.4% | 23.49 ± 1.0% | not timed | not timed | 55.64 ± 0.4% | | 1.00 | 6.74 | 2.37 |
| 09-aws-keys/compile-quick | 1 | 197.34 ± 0.3% | not timed | not timed | 47.93 ± 0.3% | 134.34 ± 1.6% | not timed | not timed | 195.73 ± 0.2% | | 1.01 | 4.12 | 1.47 |
| 10-bounded-repeat/compile-context | 1 | 68.22 ± 1.9% | not timed | not timed | 11.15 ± 0.2% | 16.40 ± 1.7% | not timed | not timed | 69.54 ± 1.3% | | 0.98 | 6.12 | 4.16 |
| 10-bounded-repeat/compile-capitals | 1 | 82.47 ± 1.0% | not timed | not timed | 8.05 ± 0.3% | 24.10 ± 2.3% | not timed | not timed | 82.11 ± 1.4% | | 1.00 | 10.25 | 3.42 |
| 11-unstructured-to-json/compile | 1 | 182.95 ± 0.8% | not timed | not timed | 41.03 ± 0.4% | 68.83 ± 15.0% | not timed | not timed | 183.02 ± 2.1% | | 1.00 | 4.46 | 2.66 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.5% | not timed | not timed | 0.07 ± 0.3% | 0.09 ± 8.4% | not timed | not timed | 0.34 ± 1.6% | | 1.00 | 5.00 | 3.66 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.81 ± 2.7% | not timed | not timed | 6.73 ± 0.2% | 0.56 ± 20.2% | not timed | not timed | 7.86 ± 6.3% | | 0.99 | 1.16 | 14.00 |
| dictionary/search/english-10 | 690 | 422.52 ± 6.1% | not timed | not timed | 164.45 ± 0.7% | 0.00 ± 0.3% | not timed | not timed | 381.43 ± 5.0% | | 1.11 | 2.57 | 148910.32 |
| dictionary/search/english-15 | 15 | 558.19 ± 1.6% | not timed | not timed | 560.08 ± 0.1% | 0.36 ± 0.6% | not timed | not timed | 560.01 ± 1.3% | | 1.00 | 1.00 | 1529.65 |
| folly/awyer-inn-busted | 1 | 21352.43 ± 0.2% | not timed | not timed | 143.41 ± 0.1% | 43.98 ± 0.2% | not timed | not timed | 21358.24 ± 0.2% | | 1.00 | 148.89 | 485.52 |
| folly/literal-never-match-rare | 0 | 21137.04 ± 0.2% | not timed | not timed | 19943.56 ± 0.1% | 40931.88 ± 0.3% | not timed | not timed | 21138.08 ± 0.4% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12554.56 ± 2.8% | not timed | not timed | 19894.71 ± 0.3% | 2196.01 ± 1.1% | not timed | not timed | 12586.67 ± 2.7% | | 1.00 | 0.63 | 5.72 |
| folly/literal-never-match-tricksy | 1 | 8921.84 ± 0.4% | not timed | not timed | 4415.02 ± 0.1% | 3052.40 ± 0.4% | not timed | not timed | 8913.07 ± 0.4% | | 1.00 | 2.02 | 2.92 |
| grep/every-line | 239963 | 1301.20 ± 2.6% | not timed | not timed | 959.85 ± 0.6% | 385.15 ± 19.1% | not timed | not timed | 1305.46 ± 0.8% | | 1.00 | 1.36 | 3.38 |
| grep/long-words-ascii | 5073 | 526.62 ± 0.2% | not timed | not timed | 469.34 ± 0.1% | 45.90 ± 8.4% | not timed | not timed | 525.87 ± 0.2% | | 1.00 | 1.12 | 11.47 |
| imported/leipzig/twain | 811 | 18891.62 ± 3.7% | not timed | not timed | 19606.34 ± 0.8% | 11890.07 ± 10.4% | not timed | not timed | 18970.44 ± 0.7% | | 1.00 | 0.96 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9580.37 ± 2.4% | not timed | not timed | 4245.74 ± 0.3% | 37.46 ± 0.2% | not timed | not timed | 9736.20 ± 2.4% | | 0.98 | 2.26 | 255.77 |
| imported/leipzig/shing | 1540 | 14196.72 ± 4.1% | not timed | not timed | 13506.39 ± 0.8% | 34.07 ± 0.1% | not timed | not timed | 14548.26 ± 3.3% | | 0.98 | 1.05 | 416.72 |
| imported/leipzig/huck-saw | 262 | 8237.73 ± 3.0% | not timed | not timed | 5591.76 ± 0.2% | 30.99 ± 0.1% | not timed | not timed | 8425.02 ± 2.9% | | 0.98 | 1.47 | 265.83 |
| imported/leipzig/word-ending-nn | 262 | 603.94 ± 0.6% | not timed | not timed | 615.69 ± 0.2% | 24.78 ± 0.1% | not timed | not timed | 603.19 ± 0.5% | | 1.00 | 0.98 | 24.38 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10243.04 ± 0.6% | not timed | not timed | 4498.27 ± 0.7% | 11.52 ± 0.1% | not timed | not timed | 10291.31 ± 1.4% | | 1.00 | 2.28 | 888.92 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7811.41 ± 2.7% | not timed | not timed | 5488.16 ± 0.2% | 16.85 ± 0.0% | not timed | not timed | 7911.27 ± 1.7% | | 0.99 | 1.42 | 463.57 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4146.74 ± 1.3% | not timed | not timed | 414.47 ± 1.2% | 11.08 ± 0.1% | not timed | not timed | 4156.49 ± 0.9% | | 1.00 | 10.00 | 374.13 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7348.56 ± 2.6% | not timed | not timed | 614.60 ± 0.1% | 11.15 ± 0.1% | not timed | not timed | 7323.85 ± 2.9% | | 1.00 | 11.96 | 659.11 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7186.84 ± 3.5% | not timed | not timed | 615.29 ± 0.1% | 9.74 ± 0.1% | not timed | not timed | 7233.82 ± 2.6% | | 0.99 | 11.68 | 737.88 |
| imported/leipzig/tom-river | 2 | 6527.30 ± 2.1% | not timed | not timed | 5151.23 ± 0.1% | 31.04 ± 0.1% | not timed | not timed | 6607.07 ± 1.7% | | 0.99 | 1.27 | 210.30 |
| imported/leipzig/ing | 78424 | 600.93 ± 0.6% | not timed | not timed | 570.34 ± 0.2% | 28.05 ± 3.4% | not timed | not timed | 601.38 ± 1.0% | | 1.00 | 1.05 | 21.42 |
| imported/leipzig/ing-whitespace | 55248 | 1898.62 ± 1.4% | not timed | not timed | 2080.96 ± 0.6% | 20.53 ± 2.9% | not timed | not timed | 1917.50 ± 0.9% | | 0.99 | 0.91 | 92.47 |
| imported/leipzig/awyer-inn | 209 | 6330.48 ± 1.9% | not timed | not timed | 4281.97 ± 0.1% | 22.70 ± 0.1% | not timed | not timed | 6406.17 ± 1.0% | | 0.99 | 1.48 | 278.86 |
| imported/leipzig/quotes-bounded | 8886 | 2497.24 ± 1.5% | not timed | not timed | 3020.98 ± 0.8% | 38.18 ± 0.2% | not timed | not timed | 2512.00 ± 1.3% | | 0.99 | 0.83 | 65.41 |
| imported/leipzig/non-ascii-alternate | 2 | 12819.90 ± 2.4% | not timed | not timed | 5664.94 ± 0.2% | 51.03 ± 0.0% | not timed | not timed | 13046.76 ± 2.7% | | 0.98 | 2.26 | 251.20 |
| imported/leipzig/math-symbols | 69 | 1982.80 ± 1.3% | not timed | not timed | 613.52 ± 0.2% | 36.61 ± 0.2% | not timed | not timed | 1979.79 ± 1.0% | | 1.00 | 3.23 | 54.16 |
| imported/leipzig/bounded-strings-ending-z | 0 | 574.35 ± 0.3% | not timed | not timed | 617.58 ± 0.2% | 22.45 ± 0.1% | not timed | not timed | 571.10 ± 0.2% | | 1.01 | 0.93 | 25.58 |
| imported/lh3lh3-reb/uri | 17549 | 905.14 ± 0.1% | not timed | not timed | 1075.73 ± 0.2% | 28.22 ± 2.5% | not timed | not timed | 916.51 ± 0.2% | | 0.99 | 0.84 | 32.07 |
| imported/lh3lh3-reb/email | 15057 | 1307.23 ± 0.5% | not timed | not timed | 1174.62 ± 0.2% | 30.78 ± 2.3% | not timed | not timed | 1320.45 ± 0.3% | | 0.99 | 1.11 | 42.47 |
| imported/lh3lh3-reb/date | 668 | 1094.57 ± 0.2% | not timed | not timed | 1047.45 ± 0.2% | 50.34 ± 4.0% | not timed | not timed | 1106.44 ± 0.3% | | 0.99 | 1.04 | 21.74 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.51 ± 0.2% | not timed | not timed | 424.17 ± 0.1% | 15.82 ± 1.3% | not timed | not timed | 660.63 ± 0.2% | | 1.00 | 1.56 | 41.75 |
| imported/mariomka/email | 92 | 23465.48 ± 1.1% | not timed | not timed | 29660.79 ± 0.3% | 32.84 ± 0.3% | not timed | not timed | 23676.37 ± 1.3% | | 0.99 | 0.79 | 714.63 |
| imported/mariomka/uri | 5301 | 5398.94 ± 0.8% | not timed | not timed | 6101.96 ± 0.2% | 32.82 ± 0.4% | not timed | not timed | 5447.64 ± 1.0% | | 0.99 | 0.88 | 164.49 |
| imported/mariomka/ip | 5 | 2596.33 ± 2.9% | not timed | not timed | 2944.57 ± 0.1% | 20.97 ± 0.2% | not timed | not timed | 2598.30 ± 3.7% | | 1.00 | 0.88 | 123.84 |
| imported/rsc/no-exponential | 0 | 603.77 ± 0.2% | not timed | not timed | 323.15 ± 0.1% | 23.84 ± 0.1% | not timed | not timed | 603.48 ± 0.1% | | 1.00 | 1.87 | 25.33 |
| imported/rsc/literal | 1 | 2366.87 ± 12.2% | not timed | not timed | 1601.16 ± 6.2% | 188.26 ± 17.6% | not timed | not timed | 2371.31 ± 12.7% | | 1.00 | 1.48 | 12.57 |
| imported/rsc/not-literal | 2 | 873.88 ± 1.7% | not timed | not timed | 730.26 ± 0.4% | 46.29 ± 8.1% | not timed | not timed | 874.54 ± 0.2% | | 1.00 | 1.20 | 18.88 |
| imported/rsc/match-class | 1 | 1710.82 ± 0.2% | not timed | not timed | 1662.05 ± 0.2% | 58.31 ± 12.6% | not timed | not timed | 1729.24 ± 2.7% | | 0.99 | 1.03 | 29.34 |
| imported/rsc/match-class-in-range | 1 | 1698.11 ± 11.1% | not timed | not timed | 2260.55 ± 6.8% | 59.92 ± 1.0% | not timed | not timed | 1721.40 ± 0.1% | | 0.99 | 0.75 | 28.34 |
| imported/rsc/match-class-unicode | 1 | 551.75 ± 7.7% | not timed | not timed | 513.24 ± 0.3% | 72.51 ± 1.9% | not timed | not timed | 553.08 ± 0.3% | | 1.00 | 1.08 | 7.61 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1453.03 ± 0.2% | not timed | not timed | 947.27 ± 0.2% | 230.26 ± 0.7% | not timed | not timed | 1454.12 ± 0.2% | | 1.00 | 1.53 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21790.74 ± 0.3% | not timed | not timed | 14030.49 ± 0.1% | 3452.23 ± 0.5% | not timed | not timed | 21760.20 ± 0.1% | | 1.00 | 1.55 | 6.31 |
| imported/rsc/anchored-literal-short-match | 4 | 717.45 ± 1.5% | not timed | not timed | 494.28 ± 0.5% | 83.62 ± 9.2% | not timed | not timed | 721.02 ± 0.4% | | 1.00 | 1.45 | 8.58 |
| imported/rsc/anchored-literal-long-match | 4 | 10732.57 ± 2.0% | not timed | not timed | 7385.92 ± 0.3% | 1234.69 ± 6.1% | not timed | not timed | 10827.27 ± 2.0% | | 0.99 | 1.45 | 8.69 |
| imported/rsc/one-pass-short | 17 | 424.16 ± 1.3% | not timed | not timed | 213.72 ± 0.3% | 31.74 ± 11.1% | not timed | not timed | 427.83 ± 6.9% | | 0.99 | 1.98 | 13.36 |
| imported/rsc/one-pass-short-not | 17 | 279.50 ± 7.2% | not timed | not timed | 227.08 ± 0.2% | 31.00 ± 10.2% | not timed | not timed | 280.51 ± 2.2% | | 1.00 | 1.23 | 9.02 |
| imported/rsc/one-pass-long-prefix | 26 | 383.90 ± 7.8% | not timed | not timed | 280.98 ± 0.3% | 96.88 ± 14.3% | not timed | not timed | 387.94 ± 1.9% | | 0.99 | 1.37 | 3.96 |
| imported/rsc/one-pass-long-prefix-not | 26 | 386.87 ± 1.8% | not timed | not timed | 282.76 ± 0.4% | 61.82 ± 19.2% | not timed | not timed | 387.46 ± 2.0% | | 1.00 | 1.37 | 6.26 |
| imported/rsc/long-needle1 | 31 | 21940.17 ± 0.1% | not timed | not timed | 20147.68 ± 0.1% | 3.76 ± 0.5% | not timed | not timed | 21931.00 ± 0.2% | | 1.00 | 1.09 | 5841.08 |
| imported/rsc/long-needle2 | 31 | 22098.84 ± 0.5% | not timed | not timed | 216.43 ± 0.2% | 3.75 ± 0.2% | not timed | not timed | 22111.61 ± 0.2% | | 1.00 | 102.11 | 5898.59 |
| imported/rsc/easy0-32 | 26 | 1365.48 ± 2.5% | not timed | not timed | 1593.95 ± 2.0% | 145.62 ± 18.7% | not timed | not timed | 1370.20 ± 0.7% | | 1.00 | 0.86 | 9.38 |
| imported/rsc/easy0-1k | 26 | 12765.38 ± 1.8% | not timed | not timed | 12627.78 ± 1.4% | 2309.61 ± 13.5% | not timed | not timed | 12775.22 ± 0.5% | | 1.00 | 1.01 | 5.53 |
| imported/rsc/easy0-32k | 26 | 22674.96 ± 0.1% | not timed | not timed | 20382.56 ± 0.2% | 18910.76 ± 0.1% | not timed | not timed | 22663.47 ± 0.7% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21405.10 ± 1.6% | not timed | not timed | 19607.58 ± 2.7% | 36387.17 ± 5.2% | not timed | not timed | 21244.92 ± 1.4% | | 1.01 | 1.09 | 0.59 |
| imported/rsc/easy1-32 | 19 | 805.33 ± 2.5% | not timed | not timed | 641.48 ± 0.3% | 131.27 ± 17.9% | not timed | not timed | 804.19 ± 2.8% | | 1.00 | 1.26 | 6.13 |
| imported/rsc/easy1-1k | 19 | 16514.95 ± 2.2% | not timed | not timed | 13090.42 ± 0.3% | 2471.97 ± 18.0% | not timed | not timed | 16526.29 ± 2.0% | | 1.00 | 1.26 | 6.68 |
| imported/rsc/easy1-32k | 19 | 518135.79 ± 2.3% | not timed | not timed | 411539.83 ± 0.3% | 20382.92 ± 29.5% | not timed | not timed | 517501.89 ± 0.2% | | 1.00 | 1.26 | 25.42 |
| imported/rsc/easy1-1mb | 19 | 16561127.77 ± 0.4% | not timed | not timed | 13269295.35 ± 0.5% | 38004.29 ± 2.4% | not timed | not timed | 16568036.75 ± 0.3% | | 1.00 | 1.25 | 435.77 |
| imported/rsc/medium-32 | 27 | 766.45 ± 6.6% | not timed | not timed | 639.70 ± 0.6% | 69.73 ± 3.4% | not timed | not timed | 770.88 ± 0.4% | | 0.99 | 1.20 | 10.99 |
| imported/rsc/medium-1k | 27 | 13729.41 ± 0.5% | not timed | not timed | 11179.36 ± 0.1% | 72.26 ± 0.1% | not timed | not timed | 13803.18 ± 0.5% | | 0.99 | 1.23 | 189.99 |
| imported/rsc/medium-32k | 27 | 426925.32 ± 1.0% | not timed | not timed | 352287.81 ± 0.3% | 48.38 ± 0.2% | not timed | not timed | 428910.78 ± 0.3% | | 1.00 | 1.21 | 8824.07 |
| imported/rsc/medium-1mb | 27 | 13647857.18 ± 0.4% | not timed | not timed | 11387309.82 ± 0.3% | 48.53 ± 0.2% | not timed | not timed | 13741075.34 ± 0.0% | | 0.99 | 1.20 | 281227.26 |
| imported/rsc/hard-32 | 58 | 421.05 ± 1.8% | not timed | not timed | 367.80 ± 0.3% | 49.71 ± 7.5% | not timed | not timed | 423.49 ± 0.1% | | 0.99 | 1.14 | 8.47 |
| imported/rsc/hard-1k | 27 | 13619.52 ± 0.3% | not timed | not timed | 11651.76 ± 0.3% | 40.79 ± 0.2% | not timed | not timed | 13576.18 ± 0.2% | | 1.00 | 1.17 | 333.90 |
| imported/rsc/hard-32k | 27 | 425717.81 ± 0.1% | not timed | not timed | 358293.89 ± 0.2% | 29.37 ± 0.2% | not timed | not timed | 423316.45 ± 0.6% | | 1.01 | 1.19 | 14495.20 |
| imported/rsc/hard-1mb | 51 | 8449318.94 ± 0.1% | not timed | not timed | 7275909.96 ± 0.1% | 29.44 ± 0.0% | not timed | not timed | 8417032.82 ± 0.4% | | 1.00 | 1.16 | 287025.61 |
| imported/rsc/reallyhard0-32 | 58 | 268.59 ± 2.3% | not timed | not timed | 222.82 ± 0.3% | 49.71 ± 6.7% | not timed | not timed | 267.02 ± 0.4% | | 1.01 | 1.21 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 583.14 ± 0.5% | not timed | not timed | 584.37 ± 0.1% | 40.62 ± 0.1% | not timed | not timed | 577.70 ± 0.4% | | 1.01 | 1.00 | 14.36 |
| imported/rsc/reallyhard0-32k | 27 | 600.03 ± 0.1% | not timed | not timed | 617.84 ± 0.1% | 29.42 ± 0.2% | not timed | not timed | 598.46 ± 0.6% | | 1.00 | 0.97 | 20.40 |
| imported/rsc/reallyhard0-1mb | 51 | 569.42 ± 1.1% | not timed | not timed | 617.21 ± 0.2% | 29.44 ± 0.1% | not timed | not timed | 570.36 ± 0.3% | | 1.00 | 0.92 | 19.34 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.22 ± 5.4% | not timed | not timed | 197.26 ± 1.9% | 61.07 ± 6.8% | not timed | not timed | 291.89 ± 1.8% | | 1.00 | 1.48 | 4.79 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6899.48 ± 0.1% | not timed | not timed | 5907.51 ± 0.2% | 34.29 ± 0.4% | not timed | not timed | 6911.45 ± 0.1% | | 1.00 | 1.17 | 201.18 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21792.44 ± 0.2% | not timed | not timed | 19246.99 ± 0.1% | 24.58 ± 1.0% | not timed | not timed | 21798.34 ± 0.1% | | 1.00 | 1.13 | 886.49 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21602.16 ± 1.7% | not timed | not timed | 19681.58 ± 1.3% | 24.67 ± 2.2% | not timed | not timed | 21528.80 ± 1.1% | | 1.00 | 1.10 | 875.79 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 286.40 ± 2.0% | not timed | not timed | 213.53 ± 0.3% | 60.27 ± 14.3% | not timed | not timed | 286.39 ± 1.8% | | 1.00 | 1.34 | 4.75 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5884.34 ± 0.1% | not timed | not timed | 6182.44 ± 0.1% | 34.36 ± 1.2% | not timed | not timed | 5893.04 ± 0.0% | | 1.00 | 0.95 | 171.27 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21097.85 ± 0.1% | not timed | not timed | 19361.96 ± 0.3% | 25.20 ± 1.4% | not timed | not timed | 21060.16 ± 0.4% | | 1.00 | 1.09 | 837.15 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21446.39 ± 1.6% | not timed | not timed | 19617.95 ± 1.6% | 24.19 ± 6.2% | not timed | not timed | 21456.75 ± 1.8% | | 1.00 | 1.09 | 886.67 |
| imported/sherlock/name-sherlock | 776 | 19293.16 ± 1.8% | not timed | not timed | 18319.15 ± 1.2% | 10100.19 ± 28.3% | not timed | not timed | 19345.06 ± 1.8% | | 1.00 | 1.05 | 1.91 |
| imported/sherlock/name-holmes | 2766 | 14380.31 ± 1.6% | not timed | not timed | 15513.68 ± 0.4% | 3114.74 ± 15.2% | not timed | not timed | 14514.27 ± 1.7% | | 0.99 | 0.93 | 4.62 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19373.68 ± 1.6% | not timed | not timed | 18332.29 ± 0.7% | 8046.46 ± 20.1% | not timed | not timed | 19405.93 ± 2.0% | | 1.00 | 1.06 | 2.41 |
| imported/sherlock/name-sherlock-casei | 816 | 15317.55 ± 0.5% | not timed | not timed | 4019.14 ± 0.2% | 32.46 ± 0.1% | not timed | not timed | 15319.29 ± 0.3% | | 1.00 | 3.81 | 471.88 |
| imported/sherlock/name-holmes-casei | 2802 | 9254.61 ± 6.0% | not timed | not timed | 3289.33 ± 0.2% | 37.42 ± 3.8% | not timed | not timed | 9233.89 ± 1.5% | | 1.00 | 2.81 | 247.30 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12153.14 ± 0.2% | not timed | not timed | 3950.32 ± 0.1% | 32.30 ± 0.9% | not timed | not timed | 12164.59 ± 0.3% | | 1.00 | 3.08 | 376.27 |
| imported/sherlock/name-whitespace | 1461 | 15106.29 ± 7.2% | not timed | not timed | 14498.27 ± 0.6% | 7237.64 ± 36.0% | not timed | not timed | 15194.19 ± 5.0% | | 0.99 | 1.04 | 2.09 |
| imported/sherlock/name-alt1 | 1142 | 11564.24 ± 0.4% | not timed | not timed | 16105.37 ± 0.6% | 4130.65 ± 17.9% | not timed | not timed | 11584.66 ± 2.9% | | 1.00 | 0.72 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8804.73 ± 0.3% | not timed | not timed | 3824.28 ± 0.1% | 31.37 ± 0.3% | not timed | not timed | 8836.36 ± 0.3% | | 1.00 | 2.30 | 280.70 |
| imported/sherlock/name-alt3 | 4507 | 5464.84 ± 0.8% | not timed | not timed | 3627.31 ± 0.2% | 9.85 ± 0.3% | not timed | not timed | 5470.25 ± 0.3% | | 1.00 | 1.51 | 554.79 |
| imported/sherlock/name-alt3-casei | 4593 | 1510.74 ± 1.7% | not timed | not timed | 285.15 ± 0.2% | 6.43 ± 0.3% | not timed | not timed | 1516.47 ± 0.8% | | 1.00 | 5.30 | 235.02 |
| imported/sherlock/name-alt4 | 3686 | 6354.95 ± 0.3% | not timed | not timed | 3797.12 ± 0.2% | 31.29 ± 0.3% | not timed | not timed | 6292.78 ± 0.1% | | 1.01 | 1.67 | 203.12 |
| imported/sherlock/name-alt4-casei | 4254 | 2746.06 ± 1.7% | not timed | not timed | 2589.13 ± 0.3% | 19.81 ± 0.4% | not timed | not timed | 2753.34 ± 0.9% | | 1.00 | 1.06 | 138.62 |
| imported/sherlock/name-alt5 | 4028 | 6340.52 ± 0.3% | not timed | not timed | 3746.85 ± 0.2% | 21.85 ± 0.1% | not timed | not timed | 6359.08 ± 0.4% | | 1.00 | 1.69 | 290.16 |
| imported/sherlock/name-alt5-casei | 4104 | 3419.74 ± 1.4% | not timed | not timed | 2222.77 ± 0.4% | 14.31 ± 0.3% | not timed | not timed | 3415.28 ± 0.8% | | 1.00 | 1.54 | 238.99 |
| imported/sherlock/no-match-uncommon | 0 | 21295.02 ± 0.6% | not timed | not timed | 19273.97 ± 1.0% | 34571.13 ± 0.6% | not timed | not timed | 21221.71 ± 0.5% | | 1.00 | 1.10 | 0.62 |
| imported/sherlock/no-match-common | 0 | 19460.24 ± 0.3% | not timed | not timed | 19398.21 ± 1.0% | 1281.68 ± 0.7% | not timed | not timed | 19457.61 ± 0.5% | | 1.00 | 1.00 | 15.18 |
| imported/sherlock/no-match-really-common | 0 | 15211.38 ± 0.3% | not timed | not timed | 18400.57 ± 0.5% | 1279.47 ± 1.4% | not timed | not timed | 15222.27 ± 0.4% | | 1.00 | 0.83 | 11.89 |
| imported/sherlock/the-lower | 21654 | 2195.44 ± 0.9% | not timed | not timed | 2331.80 ± 0.2% | 245.77 ± 17.4% | not timed | not timed | 2202.52 ± 1.1% | | 1.00 | 0.94 | 8.93 |
| imported/sherlock/the-upper | 2223 | 12087.86 ± 9.3% | not timed | not timed | 13320.56 ± 0.7% | 2712.42 ± 22.3% | not timed | not timed | 12087.49 ± 1.9% | | 1.00 | 0.91 | 4.46 |
| imported/sherlock/the-casei | 23961 | 1914.63 ± 0.2% | not timed | not timed | 1321.35 ± 0.5% | 34.89 ± 23.9% | not timed | not timed | 1913.58 ± 1.1% | | 1.00 | 1.45 | 54.87 |
| imported/sherlock/everything-greedy | 581881 | 279.33 ± 0.9% | not timed | not timed | 164.51 ± 0.2% | 29.14 ± 31.6% | not timed | not timed | 278.74 ± 0.8% | | 1.00 | 1.70 | 9.59 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.23 ± 0.5% | not timed | not timed | 212.79 ± 0.3% | 33.05 ± 0.3% | not timed | not timed | 492.16 ± 0.1% | | 1.00 | 2.31 | 14.87 |
| imported/sherlock/letters | 447175 | 60.04 ± 0.3% | not timed | not timed | 33.23 ± 0.2% | 6.78 ± 3.3% | not timed | not timed | 60.68 ± 0.3% | | 0.99 | 1.81 | 8.85 |
| imported/sherlock/letters-upper | 14180 | 447.40 ± 1.1% | not timed | not timed | 369.74 ± 0.1% | 29.65 ± 22.7% | not timed | not timed | 447.90 ± 0.2% | | 1.00 | 1.21 | 15.09 |
| imported/sherlock/letters-lower | 432995 | 61.45 ± 0.9% | not timed | not timed | 33.72 ± 0.1% | 6.32 ± 57.1% | not timed | not timed | 61.78 ± 0.7% | | 0.99 | 1.82 | 9.72 |
| imported/sherlock/words | 447639 | 112.16 ± 0.9% | not timed | not timed | 82.91 ± 1.4% | 13.87 ± 27.3% | not timed | not timed | 112.80 ± 0.6% | | 0.99 | 1.35 | 8.09 |
| imported/sherlock/before-holmes | 4073 | 10255.29 ± 0.6% | not timed | not timed | 8470.32 ± 0.5% | 24.07 ± 1.5% | not timed | not timed | 10256.15 ± 0.3% | | 1.00 | 1.21 | 426.15 |
| imported/sherlock/before-after-holmes | 2593 | 9555.04 ± 0.9% | not timed | not timed | 9506.46 ± 0.4% | 24.07 ± 0.5% | not timed | not timed | 9619.98 ± 0.4% | | 0.99 | 1.01 | 397.04 |
| imported/sherlock/holmes-cochar-watson | 150 | 5219.42 ± 0.4% | not timed | not timed | 3427.20 ± 0.2% | 30.99 ± 0.2% | not timed | not timed | 5228.07 ± 0.3% | | 1.00 | 1.52 | 168.43 |
| imported/sherlock/holmes-coword-watson | 14309 | 1187.12 ± 0.4% | not timed | not timed | 1124.08 ± 0.3% | 6.77 ± 0.1% | not timed | not timed | 1190.04 ± 0.2% | | 1.00 | 1.06 | 175.24 |
| imported/sherlock/quotes | 14437 | 1471.74 ± 0.3% | not timed | not timed | 1754.93 ± 0.6% | 35.17 ± 0.1% | not timed | not timed | 1469.92 ± 0.1% | | 1.00 | 0.84 | 41.84 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17094.95 ± 0.3% | not timed | not timed | 15931.46 ± 0.7% | 36.80 ± 0.1% | not timed | not timed | 17106.66 ± 0.3% | | 1.00 | 1.07 | 464.48 |
| imported/sherlock/word-ending-n | 35297 | 479.77 ± 0.4% | not timed | not timed | 409.28 ± 0.2% | 23.60 ± 0.7% | not timed | not timed | 480.13 ± 0.3% | | 1.00 | 1.17 | 20.33 |
| imported/sherlock/repeated-class-negation | 2130 | 12214.34 ± 1.1% | not timed | not timed | 10725.29 ± 0.4% | 11.61 ± 0.3% | not timed | not timed | 12238.57 ± 0.8% | | 1.00 | 1.14 | 1051.61 |
| imported/sherlock/ing-suffix | 20547 | 560.38 ± 1.5% | not timed | not timed | 516.93 ± 0.1% | 28.85 ± 31.8% | not timed | not timed | 561.19 ± 0.4% | | 1.00 | 1.08 | 19.43 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1634.36 ± 0.3% | not timed | not timed | 2092.02 ± 0.3% | 20.52 ± 0.4% | not timed | not timed | 1638.08 ± 0.4% | | 1.00 | 0.78 | 79.63 |
| opt/accelerate/whole-line | 239963 | 457.56 ± 0.1% | not timed | not timed | 374.60 ± 0.3% | 91.79 ± 17.1% | not timed | not timed | 457.08 ± 0.4% | | 1.00 | 1.22 | 4.98 |
| opt/accelerate/non-dna | 16745 | 420.76 ± 0.8% | not timed | not timed | 399.71 ± 0.1% | 26.51 ± 19.2% | not timed | not timed | 420.84 ± 0.8% | | 1.00 | 1.05 | 15.87 |
| opt/backtrack/words-english | 40536 | 134.14 ± 7.1% | not timed | not timed | 97.64 ± 0.2% | 19.55 ± 8.1% | not timed | not timed | 134.11 ± 1.1% | | 1.00 | 1.37 | 6.86 |
| opt/fixed-length/too-small-ascii | 0 | 1319.38 ± 0.8% | not timed | not timed | 686.79 ± 1.9% | 79.94 ± 0.8% | not timed | not timed | 1321.78 ± 0.8% | | 1.00 | 1.92 | 16.51 |
| opt/fixed-length/too-big-ascii | 0 | 10602.36 ± 1.1% | not timed | not timed | 5815.58 ± 0.1% | 126.29 ± 1.1% | not timed | not timed | 10627.09 ± 0.7% | | 1.00 | 1.82 | 83.95 |
| opt/fixed-length/go33484-1 | 0 | 2042757.86 ± 0.1% | not timed | not timed | 1112136.63 ± 0.4% | 61786.22 ± 0.5% | not timed | not timed | 2029833.35 ± 1.2% | | 1.01 | 1.84 | 33.06 |
| opt/fixed-length/go33484-2 | 0 | 2030142.95 ± 0.9% | not timed | not timed | 1100440.30 ± 0.2% | 32678.51 ± 1.9% | not timed | not timed | 2031560.79 ± 0.6% | | 1.00 | 1.84 | 62.12 |
| opt/fixed-length/go33484-3 | 0 | 203630.80 ± 1.5% | not timed | not timed | 110383.77 ± 0.3% | 768.45 ± 0.3% | not timed | not timed | 202066.11 ± 0.9% | | 1.01 | 1.84 | 264.99 |
| opt/literal-alt/one-pattern | 1 | 560.84 ± 3.4% | not timed | not timed | 545.63 ± 0.5% | 0.40 ± 0.3% | not timed | not timed | 561.15 ± 1.9% | | 1.00 | 1.03 | 1407.60 |
| opt/onepass/fn-predicate | 916 | 375.57 ± 0.9% | not timed | not timed | 340.89 ± 0.1% | 203.59 ± 14.6% | not timed | not timed | 380.86 ± 0.7% | | 0.99 | 1.10 | 1.84 |
| opt/onepass/first-three-words-english | 35128 | 180.93 ± 10.6% | not timed | not timed | 201.19 ± 0.1% | 82.41 ± 13.4% | not timed | not timed | 184.27 ± 2.0% | | 0.98 | 0.90 | 2.20 |
| opt/prefilter/literal-english | 1 | 19767.40 ± 0.2% | not timed | not timed | 19961.59 ± 0.5% | 17597.44 ± 0.5% | not timed | not timed | 19790.43 ± 0.2% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13514.78 ± 0.2% | not timed | not timed | 4310.63 ± 0.1% | 32.56 ± 0.6% | not timed | not timed | 13521.86 ± 0.2% | | 1.00 | 3.14 | 415.13 |
| opt/prefilter/literal-russian | 1 | 21069.09 ± 0.9% | not timed | not timed | 19663.95 ± 0.4% | 3323.87 ± 0.7% | not timed | not timed | 21054.63 ± 0.7% | | 1.00 | 1.07 | 6.34 |
| opt/prefilter/literal-casei-russian | 1 | 8592.77 ± 0.2% | not timed | not timed | 3888.39 ± 0.1% | 30.93 ± 0.2% | not timed | not timed | 8591.55 ± 0.3% | | 1.00 | 2.21 | 277.83 |
| opt/prefilter/rust-functions | 948 | 6828.06 ± 0.2% | not timed | not timed | 9005.74 ± 0.2% | 1867.24 ± 0.5% | not timed | not timed | 6828.64 ± 0.3% | | 1.00 | 0.76 | 3.66 |
| opt/reverse-anchored/word-end | 1 | 29667713.29 ± 0.4% | not timed | not timed | 21363624.19 ± 0.3% | 50.39 ± 0.4% | not timed | not timed | 29635986.95 ± 0.4% | | 1.00 | 1.39 | 588735.42 |
| opt/reverse-inner/holmes | 2593 | 9545.51 ± 0.9% | not timed | not timed | 9481.69 ± 0.4% | 24.11 ± 2.0% | not timed | not timed | 9609.30 ± 0.7% | | 0.99 | 1.01 | 395.94 |
| opt/reverse-inner/email | 47 | 35577.29 ± 4.4% | not timed | not timed | 44868.15 ± 0.7% | 32.43 ± 0.2% | not timed | not timed | 35442.05 ± 1.9% | | 1.00 | 0.79 | 1097.10 |
| opt/reverse-inner/factored-prefix | 3542 | 592.83 ± 1.2% | not timed | not timed | 597.22 ± 0.3% | 12.57 ± 1.4% | not timed | not timed | 592.10 ± 0.2% | | 1.00 | 0.99 | 47.18 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20525.31 ± 0.3% | not timed | not timed | 606.66 ± 0.7% | 74.81 ± 1.0% | not timed | not timed | 20524.35 ± 1.0% | | 1.00 | 33.83 | 274.38 |
| opt/reverse-inner/no-quadratic-forward | 0 | 602.49 ± 7.0% | not timed | not timed | 286.78 ± 0.6% | 24.72 ± 1.0% | not timed | not timed | 668.73 ± 4.6% | | 0.90 | 2.10 | 24.37 |
| opt/reverse-suffix/holmes | 4073 | 10199.50 ± 1.4% | not timed | not timed | 8185.34 ± 0.4% | 23.85 ± 1.4% | not timed | not timed | 10214.38 ± 0.6% | | 1.00 | 1.25 | 427.66 |
| opt/reverse-suffix/no-quadratic | 0 | 20818.00 ± 1.0% | not timed | not timed | 610.87 ± 1.8% | 74.53 ± 0.5% | not timed | not timed | 20913.72 ± 1.7% | | 1.00 | 34.08 | 279.31 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 158.39 ± 5.1% | not timed | not timed | 134.93 ± 0.3% | 13.37 ± 15.2% | not timed | not timed | 161.08 ± 2.4% | | 0.98 | 1.17 | 11.84 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 161.47 ± 3.0% | not timed | not timed | 133.30 ± 1.3% | 13.07 ± 15.8% | not timed | not timed | 161.35 ± 3.8% | | 1.00 | 1.21 | 12.35 |
| reported/i1095-word-repetition/unicode-search | 512 | 198.18 ± 22.7% | not timed | not timed | 0.54 ± 0.6% | 112.72 ± 1.8% | not timed | not timed | 202.21 ± 21.9% | | 0.98 | 365.43 | 1.76 |
| reported/i1095-word-repetition/ascii-search | 256 | 320.24 ± 0.5% | not timed | not timed | 292.05 ± 0.2% | 102.94 ± 6.9% | not timed | not timed | 320.42 ± 3.8% | | 1.00 | 1.10 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10162.15 ± 0.8% | not timed | not timed | 4467.46 ± 1.4% | 11.51 ± 0.1% | not timed | not timed | 10222.43 ± 0.9% | | 0.99 | 2.27 | 883.09 |
| reported/i13-subset-regex/original-unicode | 4094 | 10160.07 ± 3.2% | not timed | not timed | 247.53 ± 3.8% | 11.48 ± 0.5% | not timed | not timed | 10166.05 ± 16.0% | | 1.00 | 41.05 | 885.19 |
| reported/i13-subset-regex/big-ascii | 1955 | 9680.58 ± 3.9% | not timed | not timed | 67.68 ± 3.6% | 9.85 ± 0.4% | not timed | not timed | 9650.06 ± 8.0% | | 1.00 | 143.03 | 983.06 |
| reported/i13-subset-regex/big-unicode | 1955 | 9720.59 ± 2.7% | not timed | not timed | 12.29 ± 55.0% | 9.88 ± 0.2% | not timed | not timed | 9770.35 ± 1.9% | | 0.99 | 791.16 | 984.02 |
| reported/i13-subset-regex/huge-ascii | 55 | 9276.08 ± 2.7% | not timed | not timed | 10.99 ± 0.2% | 8.76 ± 0.3% | not timed | not timed | 9327.84 ± 3.0% | | 0.99 | 844.29 | 1058.32 |
| reported/i13-subset-regex/huge-unicode | 55 | 9207.03 ± 3.9% | not timed | not timed | 10.93 ± 0.3% | 8.66 ± 0.2% | not timed | not timed | 9293.54 ± 2.5% | | 0.99 | 842.46 | 1063.60 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.97 ± 0.1% | not timed | not timed | 11.05 ± 0.1% | 8.77 ± 1.0% | not timed | not timed | 5.94 ± 0.2% | | 1.00 | 0.54 | 0.68 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.95 ± 0.1% | not timed | not timed | 11.02 ± 0.3% | 8.78 ± 0.4% | not timed | not timed | 5.94 ± 0.1% | | 1.00 | 0.54 | 0.68 |
| reported/i787-keywords/ascii | 5674 | 483.43 ± 0.4% | not timed | not timed | 103.83 ± 0.2% | 6.63 ± 0.2% | not timed | not timed | 478.16 ± 0.2% | | 1.01 | 4.66 | 72.95 |
| reported/i787-keywords/opt-ascii | 5674 | 483.66 ± 0.6% | not timed | not timed | 274.41 ± 0.2% | 10.35 ± 0.2% | not timed | not timed | 483.23 ± 0.2% | | 1.00 | 1.76 | 46.71 |
| slow/quadratic-regex-1x | 100 | 7.19 ± 0.2% | not timed | not timed | 4.98 ± 0.9% | 0.05 ± 0.2% | not timed | not timed | 7.15 ± 0.3% | | 1.00 | 1.44 | 146.21 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.76 ± 0.2% | 0.01 ± 0.1% | not timed | not timed | 3.43 ± 0.2% | | 1.00 | 1.25 | 269.04 |
| slow/quadratic-haystack-1x | 100 | 22.54 ± 7.6% | not timed | not timed | 10.09 ± 0.2% | 1.02 ± 11.3% | not timed | not timed | 22.56 ± 1.8% | | 1.00 | 2.23 | 22.19 |
| slow/quadratic-haystack-2x | 200 | 20.04 ± 1.2% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 0.5% | not timed | not timed | 20.10 ± 7.4% | | 1.00 | 3.61 | 36.66 |
| unicode/codepoints/any-one | 1112064 | 288.13 ± 0.2% | not timed | not timed | 176.25 ± 0.2% | 18.35 ± 15.1% | not timed | not timed | 289.40 ± 0.3% | | 1.00 | 1.63 | 15.70 |
| unicode/codepoints/any-all | 4382592 | 288.43 ± 0.4% | not timed | not timed | 246.48 ± 0.1% | 117.42 ± 0.1% | not timed | not timed | 287.77 ± 0.3% | | 1.00 | 1.17 | 2.46 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.79 ± 0.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.89 ± 0.5% | not timed | not timed | 616.62 ± 0.3% | 135.24 ± 0.4% | not timed | not timed | 603.01 ± 1.2% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 45.33 ± 0.2% | not timed | not timed | 39.36 ± 0.1% | 3.91 ± 1.4% | not timed | not timed | 45.25 ± 0.4% | | 1.00 | 1.15 | 11.61 |
| unicode/overlapping-words/english | 6156 | 26.59 ± 3.4% | not timed | not timed | 6.13 ± 0.2% | 2.36 ± 0.7% | not timed | not timed | 26.36 ± 3.7% | | 1.01 | 4.34 | 11.26 |
| unicode/overlapping-words/russian | 5710 | 12.97 ± 7.0% | not timed | not timed | 5.37 ± 0.3% | 6.34 ± 10.4% | not timed | not timed | 12.89 ± 0.2% | | 1.01 | 2.41 | 2.05 |
| unicode/word/boundary-any-english | 450561 | 124.74 ± 7.7% | not timed | not timed | 82.84 ± 0.1% | 11.69 ± 23.3% | not timed | not timed | 126.16 ± 0.4% | | 0.99 | 1.51 | 10.67 |
| unicode/word/boundary-long-english | 3466 | 609.50 ± 0.2% | not timed | not timed | 603.58 ± 0.5% | 32.73 ± 0.5% | not timed | not timed | 608.41 ± 0.5% | | 1.00 | 1.01 | 18.62 |
| unicode/word/around-holmes-english | 27 | 18121.15 ± 0.2% | not timed | not timed | 19583.76 ± 0.2% | 21.96 ± 1.6% | not timed | not timed | 18134.04 ± 0.3% | | 1.00 | 0.93 | 825.13 |
| wild/bibleref/long | 874 | 569.63 ± 0.1% | not timed | not timed | 584.78 ± 0.1% | 6.82 ± 0.3% | not timed | not timed | 569.41 ± 0.3% | | 1.00 | 0.97 | 83.48 |
| wild/bibleref/short | 30 | 29.31 ± 2.4% | not timed | not timed | 32.25 ± 0.9% | 13.99 ± 9.7% | not timed | not timed | 29.57 ± 1.5% | | 0.99 | 0.91 | 2.10 |
| wild/bibleref/line | 874 | 397.55 ± 0.3% | not timed | not timed | 223.70 ± 0.1% | 9.23 ± 0.3% | not timed | not timed | 397.39 ± 0.2% | | 1.00 | 1.78 | 43.07 |
| wild/caddy/caddy | 6 | 421.08 ± 5.8% | not timed | not timed | 248.44 ± 0.2% | 69.02 ± 14.0% | not timed | not timed | 421.09 ± 0.5% | | 1.00 | 1.69 | 6.10 |
| wild/dot-star-capture/rust-src-tools | 6 | 1046.00 ± 0.5% | not timed | not timed | 344.94 ± 0.6% | 13.51 ± 0.1% | not timed | not timed | 1053.07 ± 1.0% | | 0.99 | 3.03 | 77.44 |
| wild/ruff/noqa | 84 | 444.44 ± 0.2% | not timed | not timed | 477.98 ± 0.1% | 19.64 ± 2.2% | not timed | not timed | 444.29 ± 0.2% | | 1.00 | 0.93 | 22.63 |
| wild/ruff/unnecessary-coding-comment | 16 | 975.33 ± 0.3% | not timed | not timed | 704.95 ± 0.2% | 136.40 ± 11.2% | not timed | not timed | 969.75 ± 0.4% | | 1.01 | 1.38 | 7.15 |
| wild/ruff/string-quote-prefix | 2972 | 1410.13 ± 0.7% | not timed | not timed | 499.93 ± 0.1% | 377.26 ± 30.9% | not timed | not timed | 1409.96 ± 0.7% | | 1.00 | 2.82 | 3.74 |
| wild/ruff/space-around-operator | 1224378 | 226.68 ± 1.9% | not timed | not timed | 190.14 ± 0.1% | 18.45 ± 1.9% | not timed | not timed | 227.39 ± 2.0% | | 1.00 | 1.19 | 12.29 |
| wild/ruff/shebang | 282 | 1016.59 ± 0.6% | not timed | not timed | 326.27 ± 0.1% | 111.67 ± 11.7% | not timed | not timed | 1018.20 ± 0.4% | | 1.00 | 3.12 | 9.10 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13642.97 ± 0.6% | not timed | not timed | 13879.48 ± 0.3% | 6902.49 ± 1.0% | not timed | not timed | 13622.24 ± 0.4% | | 1.00 | 0.98 | 1.98 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12962.59 ± 0.4% | not timed | not timed | 13560.36 ± 0.2% | 6413.88 ± 0.7% | not timed | not timed | 12961.36 ± 0.4% | | 1.00 | 0.96 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12797.95 ± 0.3% | not timed | not timed | 13732.26 ± 0.3% | 6622.92 ± 1.0% | not timed | not timed | 12834.37 ± 0.7% | | 1.00 | 0.93 | 1.93 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9786.53 ± 0.3% | not timed | not timed | 13723.81 ± 0.3% | 6733.21 ± 0.5% | not timed | not timed | 9792.46 ± 0.3% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 465.64 ± 0.4% | not timed | not timed | 65.94 ± 0.4% | 2.22 ± 0.6% | not timed | not timed | 458.86 ± 0.7% | | 1.01 | 7.06 | 209.86 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 2.3% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 24.7% | not timed | not timed | 0.03 ± 62.7% | | 1.00 | 3.07 | 3.86 |
| dictionary/compile/english-15 | 1 | 0.34 ± 19.3% | not timed | not timed | 0.07 ± 1.2% | 0.10 ± 23.4% | not timed | not timed | 0.35 ± 0.7% | | 0.99 | 4.87 | 3.25 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.24 ± 14.0% | not timed | not timed | 0.02 ± 1.3% | 35.69 ± 17.0% | not timed | not timed | 0.24 ± 3.9% | | 1.00 | 12.34 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.22 ± 2.4% | not timed | not timed | 11.59 ± 0.7% | 51.75 ± 20.0% | not timed | not timed | 47.57 ± 2.6% | | 0.99 | 4.07 | 0.91 |
| reported/i787-keywords/compile | 1 | 36.00 ± 14.1% | not timed | not timed | 2.15 ± 0.5% | 17.11 ± 27.5% | not timed | not timed | 36.01 ± 3.5% | | 1.00 | 16.71 | 2.10 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 393.88 ± 6.8% | not timed | not timed | 112.57 ± 0.4% | 571.91 ± 27.8% | not timed | not timed | 415.14 ± 6.4% | | 0.95 | 3.50 | 0.69 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.50 ± 1.8% | not timed | not timed | 4.09 ± 1.9% | 43.99 ± 5.8% | not timed | not timed | 49.15 ± 2.2% | | 0.99 | 11.84 | 1.10 |
| unicode/compile/one-letter | 53 | 6.55 ± 12.3% | not timed | not timed | 4.56 ± 1.2% | 64.58 ± 7.1% | not timed | not timed | 6.68 ± 1.3% | | 0.98 | 1.44 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.05 ± 16.8% | not timed | not timed | 0.10 ± 0.6% | 66.14 ± 8.3% | not timed | not timed | 1.07 ± 11.0% | | 0.99 | 10.51 | 0.0159 |
| unicode/compile/fifty-letters-ascii | 1 | 239.02 ± 4.0% | not timed | not timed | 52.76 ± 0.5% | 195.56 ± 16.4% | not timed | not timed | 242.01 ± 3.8% | | 0.99 | 4.53 | 1.22 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 364.09 ± 1.8% | not timed | not timed | 46.15 ± 0.2% | 644.67 ± 18.9% | not timed | not timed | 365.69 ± 19.1% | | 1.00 | 7.89 | 0.56 |
| unicode/compile/match-every-line-ascii | 4 | 660.43 ± 14.3% | not timed | not timed | 145.98 ± 0.2% | 668.03 ± 18.4% | not timed | not timed | 661.19 ± 24.0% | | 1.00 | 4.52 | 0.99 |
| unicode/compile/negated-class-matches-codepoint | 1 | 325.67 ± 14.4% | not timed | not timed | 51.53 ± 0.3% | 1266.37 ± 30.5% | not timed | not timed | 329.50 ± 7.6% | | 0.99 | 6.32 | 0.26 |
| wild/bibleref/compile | 3 | 5.81 ± 19.1% | not timed | not timed | 1.92 ± 1.1% | 32.90 ± 17.2% | not timed | not timed | 5.97 ± 8.3% | | 0.97 | 3.02 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 15.2% | not timed | not timed | 0.14 ± 0.7% | 0.44 ± 30.4% | not timed | not timed | 0.55 ± 14.3% | | 0.99 | 3.77 | 1.23 |

