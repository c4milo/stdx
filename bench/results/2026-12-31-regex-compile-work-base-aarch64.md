# bench-regex

| Field | Value |
|---|---|
| Commit | 1ef6abae |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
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
| literal: a word | 217 | 19060.87 ± 2.2% | 10700.70 ± 0.9% | 32.58 ± 1.0% | 18185.88 ± 2.0% | 9260.20 ± 10.6% | 17.58 ± 0.6% | 86.78 ± 0.3% | 19091.05 ± 3.2% | 1.78 | 1.00 | 1.05 | 2.06 |
| literal: a word that is not there | 0 | 21619.74 ± 4.0% | 9836.92 ± 1.3% | 32.46 ± 0.3% | 19622.41 ± 1.1% | 28988.18 ± 1.8% | 17.35 ± 0.1% | 83.29 ± 0.1% | 21590.86 ± 1.7% | 2.20 | 1.00 | 1.10 | 0.75 |
| literal: one of four words | 661 | 6380.69 ± 0.1% | 1766.54 ± 0.3% | 16.31 ± 0.2% | 3945.99 ± 0.1% | 21.90 ± 0.0% | 5.48 ± 0.1% | 6.75 ± 0.3% | 6387.98 ± 0.3% | 3.61 | 1.00 | 1.62 | 291.38 |
| literal: a word in any case | 217 | 14112.51 ± 0.3% | 1908.18 ± 0.2% | 23.34 ± 0.1% | 3969.23 ± 0.5% | 38.06 ± 0.3% | refused | differs | 14132.36 ± 0.5% | 7.40 | 1.00 | 3.56 | 370.81 |
| literal: an href attribute | 33 | 15712.87 ± 1.5% | 613.97 ± 0.6% | 29.92 ± 0.1% | 16938.30 ± 2.8% | 2267.99 ± 0.4% | 13.35 ± 0.2% | 76.03 ± 0.3% | 15725.03 ± 1.0% | 25.59 | 1.00 | 0.93 | 6.93 |
| literal: a word, second text | 123 | 19127.92 ± 4.7% | 4558.92 ± 0.2% | 31.98 ± 0.2% | 17830.04 ± 4.9% | 7593.70 ± 6.6% | 20.25 ± 0.3% | 71.31 ± 0.6% | 19232.98 ± 7.2% | 4.20 | 0.99 | 1.07 | 2.52 |
| class: two capitalized words | 1331 | 1153.57 ± 1.2% | 608.70 ± 0.1% | 30.02 ± 0.1% | 585.19 ± 0.4% | 40.77 ± 0.2% | 14.86 ± 0.3% | 69.20 ± 0.3% | 1154.75 ± 0.3% | 1.90 | 1.00 | 1.97 | 28.30 |
| class: a word that ends in ing | 3399 | 577.96 ± 0.1% | 577.61 ± 0.2% | 20.01 ± 0.1% | 547.87 ± 0.1% | 29.64 ± 0.4% | 8.27 ± 0.1% | 18.48 ± 0.3% | 578.22 ± 0.5% | 1.00 | 1.00 | 1.05 | 19.50 |
| class: a word in capitals | 2332 | 1530.56 ± 0.2% | 612.00 ± 0.2% | 31.79 ± 0.2% | 572.59 ± 0.1% | 43.62 ± 6.3% | 17.22 ± 0.1% | 84.10 ± 0.3% | 1525.84 ± 0.3% | 2.50 | 1.00 | 2.67 | 35.09 |
| class: a number | 8288 | 2598.08 ± 0.7% | 830.96 ± 0.0% | 31.42 ± 0.3% | 1726.55 ± 0.3% | 43.21 ± 8.3% | 0.56 ± 0.2% | 57.65 ± 0.2% | 2605.08 ± 0.8% | 3.13 | 1.00 | 1.50 | 60.13 |
| class: two capitalized words, second text | 5359 | 522.47 ± 0.2% | 529.46 ± 0.1% | 26.82 ± 0.2% | 483.73 ± 0.1% | 35.56 ± 8.1% | 17.38 ± 0.2% | 64.36 ± 0.2% | 522.31 ± 0.1% | 0.99 | 1.00 | 1.08 | 14.69 |
| other: a word between two words | 6104 | 775.82 ± 0.7% | 597.42 ± 0.1% | 26.72 ± 0.2% | 738.86 ± 0.2% | 101.86 ± 12.5% | 11.25 ± 0.2% | 70.14 ± 0.1% | 777.51 ± 0.2% | 1.30 | 1.00 | 1.05 | 7.62 |
| other: a number before a unit, second text | 1481 | 6095.24 ± 1.2% | 1126.24 ± 0.2% | 30.29 ± 0.4% | 5651.43 ± 0.5% | 40.88 ± 0.1% | 18.46 ± 0.2% | 67.58 ± 0.1% | 6092.54 ± 1.1% | 5.41 | 1.00 | 1.08 | 149.10 |
| other: a heading's start tag | 110 | 13840.24 ± 3.1% | 747.83 ± 0.1% | 31.24 ± 0.2% | 1706.61 ± 0.6% | 1584.50 ± 4.4% | 16.32 ± 0.3% | 89.78 ± 0.5% | 13865.69 ± 3.1% | 18.51 | 1.00 | 8.11 | 8.73 |
| other: a whole word | 217 | 15954.31 ± 1.5% | 606.64 ± 0.4% | 32.79 ± 1.8% | 14504.25 ± 1.9% | 49.47 ± 0.2% | 13.26 ± 0.2% | 56.63 ± 0.4% | 16169.64 ± 0.9% | 26.30 | 0.99 | 1.10 | 322.50 |
| other: a line's first word, second text | 3716 | 2552.36 ± 0.7% | 596.53 ± 0.2% | 34.91 ± 0.2% | 1721.10 ± 0.2% | 62.54 ± 2.5% | refused | refused | 2569.83 ± 1.1% | 4.28 | 0.99 | 1.48 | 40.81 |
| other: fourteen octets before an x | 87 | 21630.44 ± 0.9% | 240.44 ± 0.4% | 7.47 ± 0.2% | 4019.72 ± 1.3% | 10.64 ± 0.1% | differs | 17.88 ± 0.2% | 21402.85 ± 9.7% | 89.96 | 1.01 | 5.38 | 2032.38 |
| other: a Greek word | 21815 | 519.30 ± 0.5% | 410.47 ± 0.1% | 40.27 ± 0.1% | 289.64 ± 0.2% | 44.72 ± 9.9% | differs | refused | 522.43 ± 0.6% | 1.27 | 0.99 | 1.79 | 11.61 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.52 ± 0.1% | 29.51 ± 0.2% | 0.96 ± 0.3% | 19.79 ± 0.2% | 2.77 ± 0.8% | differs | 4.05 ± 0.2% | 29.49 ± 0.1% | 1.00 | 1.00 | 1.49 | 10.65 |
| a UUID | 32895 | 24.13 ± 0.2% | 24.28 ± 0.3% | 0.80 ± 0.3% | 15.11 ± 0.6% | 2.98 ± 0.8% | 0.75 ± 0.5% | 3.61 ± 0.4% | 24.15 ± 0.2% | 0.99 | 1.00 | 1.60 | 8.10 |
| an IPv4 address | 33176 | 38.99 ± 0.4% | 38.88 ± 0.6% | 2.24 ± 0.3% | 29.45 ± 0.4% | 6.69 ± 0.3% | differs | 4.15 ± 0.6% | 38.93 ± 0.4% | 1.00 | 1.00 | 1.32 | 5.83 |
| a date and time | 32954 | 34.11 ± 0.2% | 34.33 ± 0.3% | 1.54 ± 0.4% | 21.50 ± 0.6% | 7.05 ± 0.4% | 1.31 ± 0.3% | 7.14 ± 0.1% | 34.44 ± 0.1% | 0.99 | 0.99 | 1.59 | 4.84 |
| a field path | 32606 | 32.83 ± 0.2% | 32.83 ± 0.2% | 1.12 ± 0.2% | 23.26 ± 0.3% | 3.50 ± 0.8% | differs | 2.97 ± 0.1% | 32.80 ± 0.2% | 1.00 | 1.00 | 1.41 | 9.39 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.45 ± 0.3% | 11.52 ± 0.6% | 11.36 ± 0.2% | 12.11 ± 0.3% | 5.02 ± 1.0% | 0.98 ± 0.4% | none | 11.49 ± 0.6% | 0.99 | 1.00 | 0.95 | 2.28 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 253.58 ± 0.3% | 253.65 ± 0.2% | 299.82 ± 0.1% | 87.39 ± 0.1% | 221.41 ± 6.6% | 511.03 ± 0.3% | 3821.90 ± 0.6% | 253.74 ± 0.1% | 1.00 | 1.00 | 2.90 | 1.15 |
| a UUID | 62 | 179.81 ± 0.2% | 179.68 ± 0.2% | 202.18 ± 0.2% | 46.05 ± 0.6% | 99.19 ± 0.6% | 197.45 ± 0.8% | 4359.74 ± 0.5% | 179.72 ± 0.2% | 1.00 | 1.00 | 3.90 | 1.81 |
| an IPv4 address | 29 | 414.17 ± 0.5% | 413.08 ± 0.7% | 550.16 ± 0.5% | 77.25 ± 0.8% | 130.96 ± 0.9% | 310.49 ± 0.6% | 7687.71 ± 0.2% | 414.05 ± 0.7% | 1.00 | 1.00 | 5.36 | 3.16 |
| a date and time | 56 | 264.47 ± 0.3% | 264.56 ± 0.4% | 314.65 ± 0.3% | 73.24 ± 0.8% | 137.00 ± 0.7% | 339.00 ± 1.3% | 4926.34 ± 0.6% | 264.45 ± 0.3% | 1.00 | 1.00 | 3.61 | 1.93 |
| a field path | 39 | 275.18 ± 0.4% | 275.71 ± 0.7% | 331.19 ± 0.8% | 79.78 ± 1.2% | 205.37 ± 0.8% | 506.07 ± 1.4% | 4898.70 ± 1.1% | 275.82 ± 0.5% | 1.00 | 1.00 | 3.45 | 1.34 |
| literal: a word | 7 | 569.76 ± 0.5% | 611.57 ± 0.2% | 977.69 ± 0.2% | 498.54 ± 0.1% | 630.63 ± 1.3% | 957.10 ± 0.5% | 30839.29 ± 0.1% | 569.67 ± 0.4% | 0.93 | 1.00 | 1.14 | 0.90 |
| literal: a word that is not there | 8 | 539.62 ± 0.3% | 581.54 ± 0.3% | 907.50 ± 0.1% | 451.90 ± 0.1% | 603.64 ± 1.4% | 899.92 ± 0.5% | 29366.22 ± 0.3% | 539.28 ± 0.3% | 0.93 | 1.00 | 1.19 | 0.89 |
| literal: one of four words | 26 | 233.93 ± 0.4% | 343.58 ± 0.2% | 437.67 ± 0.4% | 50.11 ± 1.1% | 242.65 ± 1.6% | 365.40 ± 0.3% | 15952.18 ± 0.1% | 233.90 ± 0.2% | 0.68 | 1.00 | 4.67 | 0.96 |
| literal: a word in any case | 11 | 434.40 ± 0.4% | 463.88 ± 0.3% | 642.51 ± 0.1% | 15.89 ± 0.4% | 648.44 ± 1.1% | refused | 23589.02 ± 0.3% | 433.64 ± 0.5% | 0.94 | 1.00 | 27.35 | 0.67 |
| literal: an href attribute | 12 | 303.04 ± 0.2% | 311.81 ± 0.1% | 384.08 ± 0.1% | 45.14 ± 0.8% | 502.59 ± 1.0% | 792.17 ± 1.5% | 22213.61 ± 0.3% | 302.58 ± 0.4% | 0.97 | 1.00 | 6.71 | 0.60 |
| literal: a word, second text | 10 | 490.08 ± 0.4% | 533.47 ± 0.3% | 796.42 ± 0.1% | 410.42 ± 1.8% | 537.36 ± 1.2% | 822.34 ± 0.7% | 27337.59 ± 0.3% | 490.86 ± 0.3% | 0.92 | 1.00 | 1.19 | 0.91 |
| class: two capitalized words | 23 | 424.99 ± 0.3% | 443.74 ± 0.3% | 604.12 ± 0.5% | 100.38 ± 1.9% | 504.84 ± 0.4% | 770.98 ± 2.5% | 6506.38 ± 0.5% | 424.93 ± 0.2% | 0.96 | 1.00 | 4.23 | 0.84 |
| class: a word that ends in ing | 9 | 547.76 ± 0.4% | 602.85 ± 0.9% | 948.50 ± 0.2% | 134.25 ± 1.3% | 757.30 ± 4.9% | 1133.98 ± 0.8% | 16190.46 ± 0.3% | 548.09 ± 0.4% | 0.91 | 1.00 | 4.08 | 0.72 |
| class: a word in capitals | 16 | 515.06 ± 0.3% | 543.09 ± 0.4% | 804.91 ± 0.3% | 136.11 ± 0.6% | 754.98 ± 1.2% | 1040.45 ± 1.6% | 8569.37 ± 0.5% | 514.36 ± 1.2% | 0.95 | 1.00 | 3.78 | 0.68 |
| class: a number | 6 | 667.27 ± 0.2% | 715.74 ± 0.4% | 1242.75 ± 0.1% | 42.39 ± 0.6% | 1397.06 ± 0.5% | 1963.33 ± 1.8% | 23114.59 ± 0.1% | 667.11 ± 0.3% | 0.93 | 1.00 | 15.74 | 0.48 |
| class: two capitalized words, second text | 23 | 424.25 ± 0.2% | 443.45 ± 0.5% | 604.60 ± 0.1% | 99.68 ± 0.4% | 505.63 ± 1.7% | 790.88 ± 3.0% | 6537.02 ± 0.7% | 424.82 ± 0.3% | 0.96 | 1.00 | 4.26 | 0.84 |
| other: a word between two words | 13 | 479.33 ± 0.2% | 495.61 ± 0.3% | 706.86 ± 0.1% | 133.24 ± 0.4% | 501.73 ± 1.6% | 837.66 ± 0.4% | 14946.83 ± 0.3% | 478.97 ± 0.2% | 0.97 | 1.00 | 3.60 | 0.96 |
| other: a number before a unit, second text | 15 | 437.13 ± 0.3% | 477.33 ± 0.3% | 673.97 ± 0.2% | 39.85 ± 0.3% | 635.80 ± 3.8% | 932.53 ± 0.2% | 15443.94 ± 0.4% | 437.34 ± 0.2% | 0.92 | 1.00 | 10.97 | 0.69 |
| other: a heading's start tag | 13 | 320.01 ± 0.2% | 325.01 ± 0.5% | 404.44 ± 0.2% | 43.60 ± 0.3% | 625.74 ± 1.2% | 910.48 ± 0.3% | 18525.76 ± 0.2% | 320.20 ± 0.4% | 0.98 | 1.00 | 7.34 | 0.51 |
| other: a whole word | 11 | 504.53 ± 0.4% | 536.10 ± 0.4% | 795.15 ± 0.2% | 120.60 ± 0.8% | 563.20 ± 2.6% | 865.06 ± 1.2% | 27318.53 ± 0.3% | 504.16 ± 0.2% | 0.94 | 1.00 | 4.18 | 0.90 |
| other: a line's first word, second text | 17 | 508.87 ± 0.5% | 540.70 ± 0.3% | 806.78 ± 0.4% | 129.72 ± 0.2% | 710.92 ± 0.9% | refused | refused | 509.41 ± 0.5% | 0.94 | 1.00 | 3.92 | 0.72 |
| other: fourteen octets before an x | 16 | 104.86 ± 0.2% | 149.46 ± 0.3% | 165.29 ± 0.4% | 15.12 ± 0.8% | 452.31 ± 1.4% | 449.38 ± 0.7% | 12969.03 ± 0.5% | 104.81 ± 0.4% | 0.70 | 1.00 | 6.94 | 0.23 |
| other: a Greek word | 8 | 500.12 ± 0.6% | 628.31 ± 0.5% | 1009.32 ± 0.3% | 58.82 ± 1.3% | 1383.95 ± 1.0% | 1943.82 ± 0.4% | refused | 499.83 ± 0.2% | 0.80 | 1.00 | 8.50 | 0.36 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17070.27 ± 1.7% | not timed | not timed | 15831.81 ± 1.3% | 2108.78 ± 23.5% | not timed | not timed | 16978.24 ± 1.6% | | 1.01 | 1.08 | 8.09 |
| 01-literal/sherlock-casei-en | 522 | 11688.60 ± 3.3% | not timed | not timed | 3587.94 ± 0.1% | 32.35 ± 10.1% | not timed | not timed | 11699.98 ± 2.7% | | 1.00 | 3.26 | 361.27 |
| 01-literal/sherlock-ru | 724 | 17940.52 ± 0.6% | not timed | not timed | 17220.51 ± 1.5% | 1584.28 ± 9.0% | not timed | not timed | 18015.06 ± 0.3% | | 1.00 | 1.04 | 11.32 |
| 01-literal/sherlock-casei-ru | 746 | 6119.72 ± 0.1% | not timed | not timed | 3323.37 ± 0.2% | 30.75 ± 0.5% | not timed | not timed | 6160.89 ± 0.4% | | 0.99 | 1.84 | 199.03 |
| 01-literal/sherlock-zh | 30 | 17983.78 ± 0.6% | not timed | not timed | 18360.85 ± 0.8% | 2599.21 ± 14.4% | not timed | not timed | 17937.61 ± 0.9% | | 1.00 | 0.98 | 6.92 |
| 02-literal-alternate/sherlock-en | 714 | 6102.26 ± 0.3% | not timed | not timed | 3932.92 ± 0.3% | 16.55 ± 0.1% | not timed | not timed | 6110.57 ± 0.3% | | 1.00 | 1.55 | 368.75 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1966.72 ± 1.3% | not timed | not timed | 697.42 ± 0.4% | 11.04 ± 0.1% | not timed | not timed | 1971.97 ± 0.8% | | 1.00 | 2.82 | 178.08 |
| 02-literal-alternate/sherlock-ru | 899 | 5494.89 ± 0.1% | not timed | not timed | 3257.62 ± 0.1% | 22.68 ± 0.1% | not timed | not timed | 5556.22 ± 0.2% | | 0.99 | 1.69 | 242.29 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2047.12 ± 0.7% | not timed | not timed | 1229.23 ± 0.2% | 9.10 ± 0.2% | not timed | not timed | 2048.29 ± 0.5% | | 1.00 | 1.67 | 224.92 |
| 02-literal-alternate/sherlock-zh | 207 | 7297.64 ± 0.5% | not timed | not timed | 4162.89 ± 0.1% | 31.57 ± 0.1% | not timed | not timed | 7271.53 ± 0.7% | | 1.00 | 1.75 | 231.15 |
| 03-date/ascii | 111817 | 132.00 ± 0.7% | not timed | not timed | 95.61 ± 0.1% | 0.20 ± 1.6% | not timed | not timed | 132.72 ± 0.7% | | 0.99 | 1.38 | 651.61 |
| 04-ruff-noqa/real | 84 | 444.73 ± 0.2% | not timed | not timed | 475.39 ± 0.0% | 19.12 ± 0.4% | not timed | not timed | 444.71 ± 0.1% | | 1.00 | 0.94 | 23.26 |
| 04-ruff-noqa/tweaked | 44 | 840.70 ± 0.2% | not timed | not timed | 470.74 ± 0.1% | 361.78 ± 0.3% | not timed | not timed | 841.16 ± 0.1% | | 1.00 | 1.79 | 2.32 |
| 05-lexer-veryl/single | 124800 | 5.88 ± 0.8% | not timed | not timed | 5.42 ± 0.3% | 0.21 ± 3.8% | not timed | not timed | 5.88 ± 5.7% | | 1.00 | 1.09 | 28.65 |
| 06-cloud-flare-redos/original | 107 | 446.35 ± 5.2% | not timed | not timed | 215.03 ± 0.0% | 24.82 ± 2.5% | not timed | not timed | 446.56 ± 0.1% | | 1.00 | 2.08 | 17.98 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.76 ± 2.6% | not timed | not timed | 229.54 ± 0.0% | 26.67 ± 2.3% | not timed | not timed | 448.09 ± 0.3% | | 1.00 | 1.95 | 16.75 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.69 ± 2.0% | not timed | not timed | 256.46 ± 0.1% | 28.85 ± 5.0% | not timed | not timed | 627.88 ± 0.1% | | 1.00 | 2.45 | 21.76 |
| 07-unicode-character-data/parse-line | 558784 | 241.60 ± 0.4% | not timed | not timed | 180.04 ± 0.0% | 43.18 ± 1.2% | not timed | not timed | 241.90 ± 0.8% | | 1.00 | 1.34 | 5.60 |
| 08-words/all-english | 56691 | 124.91 ± 0.3% | not timed | not timed | 82.88 ± 0.1% | 12.74 ± 9.8% | not timed | not timed | 125.47 ± 0.6% | | 1.00 | 1.51 | 9.80 |
| 08-words/long-english | 839 | 623.72 ± 0.2% | not timed | not timed | 596.48 ± 0.2% | 32.63 ± 13.4% | not timed | not timed | 623.05 ± 0.1% | | 1.00 | 1.05 | 19.11 |
| 09-aws-keys/full | 0 | 999.49 ± 0.2% | not timed | not timed | 507.99 ± 0.2% | 64.66 ± 0.9% | not timed | not timed | 999.11 ± 0.1% | | 1.00 | 1.97 | 15.46 |
| 09-aws-keys/quick | 0 | 967.81 ± 0.2% | not timed | not timed | 1000.53 ± 0.2% | 419.09 ± 0.4% | not timed | not timed | 968.04 ± 0.2% | | 1.00 | 0.97 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 577.66 ± 1.3% | not timed | not timed | 517.28 ± 0.5% | 19.62 ± 0.3% | not timed | not timed | 580.63 ± 1.6% | | 0.99 | 1.12 | 29.45 |
| 10-bounded-repeat/letters-ru | 3475 | 502.35 ± 1.6% | not timed | not timed | 478.49 ± 0.1% | 21.50 ± 12.0% | not timed | not timed | 503.80 ± 1.6% | | 1.00 | 1.05 | 23.37 |
| 10-bounded-repeat/context | 53 | 107.45 ± 2.2% | not timed | not timed | 65.72 ± 0.6% | 19.80 ± 0.3% | not timed | not timed | 107.27 ± 1.9% | | 1.00 | 1.64 | 5.43 |
| 10-bounded-repeat/capitals | 11 | 637.75 ± 8.1% | not timed | not timed | 618.64 ± 0.0% | 36.49 ± 0.0% | not timed | not timed | 638.61 ± 8.3% | | 1.00 | 1.03 | 17.48 |
| 11-unstructured-to-json/extract | 600 | 90.12 ± 0.6% | not timed | not timed | 78.62 ± 0.3% | 49.05 ± 1.3% | not timed | not timed | 89.97 ± 1.0% | | 1.00 | 1.15 | 1.84 |
| 12-dictionary/single | 1 | 559.71 ± 1.4% | not timed | not timed | 562.20 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 560.87 ± 1.7% | | 1.00 | 1.00 | 1400.08 |
| 14-quadratic/1x | 100 | 22.60 ± 2.5% | not timed | not timed | 10.08 ± 0.2% | 0.97 ± 2.6% | not timed | not timed | 22.69 ± 3.0% | | 1.00 | 2.24 | 23.38 |
| 14-quadratic/2x | 200 | 19.96 ± 1.1% | not timed | not timed | 5.55 ± 0.1% | 0.53 ± 0.8% | not timed | not timed | 20.03 ± 1.4% | | 1.00 | 3.60 | 37.56 |
| 14-quadratic/10x | 1000 | 12.37 ± 0.8% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.7% | not timed | not timed | 12.31 ± 1.1% | | 1.01 | 10.20 | 107.08 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 0.9% | not timed | not timed | 0.34 ± 0.7% | 0.55 ± 38.1% | not timed | not timed | 1.10 ± 1.7% | | 1.00 | 3.21 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 116.23 ± 1.7% | not timed | not timed | 13.99 ± 0.4% | 139.58 ± 2.4% | not timed | not timed | 116.04 ± 0.6% | | 1.00 | 8.31 | 0.83 |
| 05-lexer-veryl/compile-single | 1 | 14.56 ± 0.6% | not timed | not timed | 2.52 ± 0.4% | 6.43 ± 0.8% | not timed | not timed | 14.54 ± 0.9% | | 1.00 | 5.78 | 2.26 |
| 07-unicode-character-data/compile | 1 | 117.04 ± 1.5% | not timed | not timed | 26.25 ± 0.2% | 35.81 ± 3.3% | not timed | not timed | 117.01 ± 0.5% | | 1.00 | 4.46 | 3.27 |
| 09-aws-keys/compile-full | 1 | 55.60 ± 1.2% | not timed | not timed | 8.26 ± 0.6% | 23.19 ± 1.9% | not timed | not timed | 55.60 ± 0.5% | | 1.00 | 6.73 | 2.40 |
| 09-aws-keys/compile-quick | 1 | 196.93 ± 0.9% | not timed | not timed | 47.74 ± 0.3% | 133.89 ± 2.3% | not timed | not timed | 196.61 ± 1.0% | | 1.00 | 4.12 | 1.47 |
| 10-bounded-repeat/compile-context | 1 | 68.39 ± 1.6% | not timed | not timed | 11.17 ± 0.3% | 15.96 ± 2.3% | not timed | not timed | 69.50 ± 0.6% | | 0.98 | 6.12 | 4.29 |
| 10-bounded-repeat/compile-capitals | 1 | 82.50 ± 1.5% | not timed | not timed | 8.05 ± 0.3% | 23.55 ± 2.0% | not timed | not timed | 82.18 ± 1.2% | | 1.00 | 10.25 | 3.50 |
| 11-unstructured-to-json/compile | 1 | 183.34 ± 1.1% | not timed | not timed | 41.40 ± 0.4% | 68.12 ± 1.5% | not timed | not timed | 182.71 ± 1.4% | | 1.00 | 4.43 | 2.69 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.5% | not timed | not timed | 0.07 ± 20.9% | 0.10 ± 11.0% | not timed | not timed | 0.34 ± 2.7% | | 1.00 | 5.04 | 3.52 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.91 ± 1.5% | not timed | not timed | 6.71 ± 0.3% | 0.53 ± 12.3% | not timed | not timed | 7.91 ± 0.3% | | 1.00 | 1.18 | 15.03 |
| dictionary/search/english-10 | 690 | 431.51 ± 6.8% | not timed | not timed | 164.70 ± 0.7% | 0.00 ± 0.5% | not timed | not timed | 405.42 ± 6.5% | | 1.06 | 2.62 | 168193.37 |
| dictionary/search/english-15 | 15 | 564.72 ± 1.4% | not timed | not timed | 562.07 ± 0.5% | 0.36 ± 0.4% | not timed | not timed | 566.69 ± 1.6% | | 1.00 | 1.00 | 1548.29 |
| folly/awyer-inn-busted | 1 | 21373.99 ± 0.1% | not timed | not timed | 143.90 ± 0.1% | 44.01 ± 0.2% | not timed | not timed | 21386.39 ± 0.2% | | 1.00 | 148.53 | 485.67 |
| folly/literal-never-match-rare | 0 | 21111.69 ± 0.2% | not timed | not timed | 19908.35 ± 0.1% | 40849.00 ± 0.2% | not timed | not timed | 21113.04 ± 0.5% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12900.69 ± 3.2% | not timed | not timed | 19849.02 ± 0.5% | 2202.51 ± 1.2% | not timed | not timed | 12942.77 ± 2.8% | | 1.00 | 0.65 | 5.86 |
| folly/literal-never-match-tricksy | 1 | 8926.07 ± 0.3% | not timed | not timed | 4414.38 ± 0.1% | 3057.61 ± 0.0% | not timed | not timed | 8934.29 ± 0.2% | | 1.00 | 2.02 | 2.92 |
| grep/every-line | 239963 | 1302.53 ± 0.6% | not timed | not timed | 962.29 ± 0.3% | 386.65 ± 19.8% | not timed | not timed | 1304.83 ± 0.5% | | 1.00 | 1.35 | 3.37 |
| grep/long-words-ascii | 5073 | 527.10 ± 0.1% | not timed | not timed | 470.96 ± 0.2% | 46.03 ± 7.7% | not timed | not timed | 526.19 ± 0.3% | | 1.00 | 1.12 | 11.45 |
| imported/leipzig/twain | 811 | 19053.78 ± 2.2% | not timed | not timed | 19608.61 ± 0.4% | 11850.39 ± 9.8% | not timed | not timed | 19082.95 ± 0.7% | | 1.00 | 0.97 | 1.61 |
| imported/leipzig/twain-insensitive | 965 | 9727.58 ± 1.5% | not timed | not timed | 4253.78 ± 0.2% | 37.71 ± 0.4% | not timed | not timed | 9842.18 ± 1.6% | | 0.99 | 2.29 | 257.94 |
| imported/leipzig/shing | 1540 | 14387.22 ± 3.2% | not timed | not timed | 13427.19 ± 0.6% | 34.07 ± 0.1% | not timed | not timed | 14763.16 ± 3.0% | | 0.97 | 1.07 | 422.24 |
| imported/leipzig/huck-saw | 262 | 8308.55 ± 2.5% | not timed | not timed | 5600.05 ± 0.2% | 31.72 ± 0.0% | not timed | not timed | 8464.52 ± 2.4% | | 0.98 | 1.48 | 261.93 |
| imported/leipzig/word-ending-nn | 262 | 601.84 ± 0.3% | not timed | not timed | 614.72 ± 0.3% | 24.74 ± 0.3% | not timed | not timed | 602.28 ± 0.8% | | 1.00 | 0.98 | 24.32 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10179.40 ± 0.3% | not timed | not timed | 4476.76 ± 0.5% | 11.51 ± 0.1% | not timed | not timed | 10209.38 ± 1.0% | | 1.00 | 2.27 | 884.09 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7847.36 ± 1.6% | not timed | not timed | 5489.51 ± 0.1% | 16.91 ± 0.2% | not timed | not timed | 7935.98 ± 1.9% | | 0.99 | 1.43 | 464.13 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4168.12 ± 0.8% | not timed | not timed | 413.94 ± 1.0% | 11.08 ± 0.1% | not timed | not timed | 4180.28 ± 1.4% | | 1.00 | 10.07 | 376.16 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7357.83 ± 2.3% | not timed | not timed | 614.88 ± 0.3% | 11.15 ± 0.1% | not timed | not timed | 7437.22 ± 1.9% | | 0.99 | 11.97 | 660.19 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7208.42 ± 3.1% | not timed | not timed | 615.90 ± 0.1% | 9.72 ± 0.1% | not timed | not timed | 7340.37 ± 2.8% | | 0.98 | 11.70 | 741.87 |
| imported/leipzig/tom-river | 2 | 6520.45 ± 1.6% | not timed | not timed | 5151.07 ± 0.1% | 30.97 ± 0.1% | not timed | not timed | 6599.22 ± 1.6% | | 0.99 | 1.27 | 210.51 |
| imported/leipzig/ing | 78424 | 603.07 ± 0.8% | not timed | not timed | 572.29 ± 0.1% | 28.10 ± 3.4% | not timed | not timed | 604.32 ± 1.1% | | 1.00 | 1.05 | 21.47 |
| imported/leipzig/ing-whitespace | 55248 | 1927.37 ± 1.4% | not timed | not timed | 2079.86 ± 0.5% | 20.55 ± 2.8% | not timed | not timed | 1934.60 ± 0.5% | | 1.00 | 0.93 | 93.81 |
| imported/leipzig/awyer-inn | 209 | 6381.95 ± 1.0% | not timed | not timed | 4283.13 ± 0.1% | 22.71 ± 0.1% | not timed | not timed | 6415.67 ± 0.8% | | 0.99 | 1.49 | 281.06 |
| imported/leipzig/quotes-bounded | 8886 | 2394.09 ± 1.2% | not timed | not timed | 2822.76 ± 9.9% | 38.31 ± 0.2% | not timed | not timed | 2399.13 ± 1.1% | | 1.00 | 0.85 | 62.50 |
| imported/leipzig/non-ascii-alternate | 2 | 12914.15 ± 1.7% | not timed | not timed | 5670.43 ± 0.4% | 50.73 ± 0.1% | not timed | not timed | 13097.02 ± 1.7% | | 0.99 | 2.28 | 254.57 |
| imported/leipzig/math-symbols | 69 | 1983.56 ± 0.8% | not timed | not timed | 614.46 ± 0.1% | 36.56 ± 0.1% | not timed | not timed | 1977.14 ± 0.5% | | 1.00 | 3.23 | 54.26 |
| imported/leipzig/bounded-strings-ending-z | 0 | 566.01 ± 0.9% | not timed | not timed | 617.80 ± 0.1% | 22.25 ± 0.1% | not timed | not timed | 561.47 ± 0.4% | | 1.01 | 0.92 | 25.44 |
| imported/lh3lh3-reb/uri | 17549 | 906.97 ± 0.1% | not timed | not timed | 1074.76 ± 0.2% | 28.36 ± 2.3% | not timed | not timed | 910.74 ± 0.3% | | 1.00 | 0.84 | 31.98 |
| imported/lh3lh3-reb/email | 15057 | 1315.54 ± 0.0% | not timed | not timed | 1174.49 ± 0.2% | 31.02 ± 2.4% | not timed | not timed | 1315.61 ± 0.2% | | 1.00 | 1.12 | 42.42 |
| imported/lh3lh3-reb/date | 668 | 1096.08 ± 0.2% | not timed | not timed | 1045.36 ± 0.2% | 51.60 ± 3.8% | not timed | not timed | 1100.91 ± 0.3% | | 1.00 | 1.05 | 21.24 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 661.35 ± 0.1% | not timed | not timed | 423.49 ± 0.1% | 15.80 ± 1.2% | not timed | not timed | 660.88 ± 0.1% | | 1.00 | 1.56 | 41.85 |
| imported/mariomka/email | 92 | 23383.87 ± 0.4% | not timed | not timed | 29318.73 ± 0.9% | 32.87 ± 0.2% | not timed | not timed | 23424.06 ± 0.9% | | 1.00 | 0.80 | 711.30 |
| imported/mariomka/uri | 5301 | 5550.68 ± 0.7% | not timed | not timed | 6119.10 ± 0.7% | 32.79 ± 0.2% | not timed | not timed | 5565.73 ± 0.5% | | 1.00 | 0.91 | 169.27 |
| imported/mariomka/ip | 5 | 2577.67 ± 3.0% | not timed | not timed | 2950.28 ± 0.1% | 21.00 ± 0.3% | not timed | not timed | 2583.04 ± 3.0% | | 1.00 | 0.87 | 122.76 |
| imported/rsc/no-exponential | 0 | 603.10 ± 0.1% | not timed | not timed | 320.53 ± 0.1% | 23.83 ± 0.3% | not timed | not timed | 602.59 ± 0.1% | | 1.00 | 1.88 | 25.31 |
| imported/rsc/literal | 1 | 2363.65 ± 2.0% | not timed | not timed | 1509.28 ± 5.2% | 186.40 ± 16.6% | not timed | not timed | 2370.48 ± 6.3% | | 1.00 | 1.57 | 12.68 |
| imported/rsc/not-literal | 2 | 872.35 ± 0.2% | not timed | not timed | 731.15 ± 0.2% | 46.27 ± 3.5% | not timed | not timed | 870.34 ± 8.9% | | 1.00 | 1.19 | 18.85 |
| imported/rsc/match-class | 1 | 1752.56 ± 0.2% | not timed | not timed | 1613.25 ± 0.7% | 58.25 ± 13.6% | not timed | not timed | 1747.00 ± 1.6% | | 1.00 | 1.09 | 30.09 |
| imported/rsc/match-class-in-range | 1 | 1738.97 ± 0.3% | not timed | not timed | 2166.79 ± 2.5% | 59.95 ± 6.9% | not timed | not timed | 1739.22 ± 3.1% | | 1.00 | 0.80 | 29.01 |
| imported/rsc/match-class-unicode | 1 | 558.60 ± 0.4% | not timed | not timed | 510.29 ± 0.2% | 72.64 ± 0.3% | not timed | not timed | 558.89 ± 0.1% | | 1.00 | 1.09 | 7.69 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.79 ± 0.1% | not timed | not timed | 947.58 ± 0.1% | 230.37 ± 0.6% | not timed | not timed | 1444.73 ± 0.1% | | 1.00 | 1.52 | 6.27 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21650.69 ± 0.1% | not timed | not timed | 14177.27 ± 0.1% | 3462.44 ± 0.6% | not timed | not timed | 21599.42 ± 0.1% | | 1.00 | 1.53 | 6.25 |
| imported/rsc/anchored-literal-short-match | 4 | 716.67 ± 1.7% | not timed | not timed | 492.02 ± 0.4% | 84.58 ± 8.6% | not timed | not timed | 719.76 ± 1.2% | | 1.00 | 1.46 | 8.47 |
| imported/rsc/anchored-literal-long-match | 4 | 10777.76 ± 0.5% | not timed | not timed | 7248.27 ± 0.7% | 1230.21 ± 1.0% | not timed | not timed | 10811.12 ± 0.6% | | 1.00 | 1.49 | 8.76 |
| imported/rsc/one-pass-short | 17 | 416.95 ± 5.6% | not timed | not timed | 224.40 ± 0.1% | 31.05 ± 10.5% | not timed | not timed | 421.15 ± 2.4% | | 0.99 | 1.86 | 13.43 |
| imported/rsc/one-pass-short-not | 17 | 279.16 ± 3.3% | not timed | not timed | 225.62 ± 0.5% | 29.88 ± 10.5% | not timed | not timed | 280.30 ± 1.6% | | 1.00 | 1.24 | 9.34 |
| imported/rsc/one-pass-long-prefix | 26 | 384.11 ± 2.2% | not timed | not timed | 284.37 ± 0.2% | 97.07 ± 17.1% | not timed | not timed | 388.92 ± 0.4% | | 0.99 | 1.35 | 3.96 |
| imported/rsc/one-pass-long-prefix-not | 26 | 388.65 ± 2.0% | not timed | not timed | 281.69 ± 0.2% | 61.25 ± 18.0% | not timed | not timed | 390.42 ± 2.7% | | 1.00 | 1.38 | 6.35 |
| imported/rsc/long-needle1 | 31 | 21865.90 ± 0.1% | not timed | not timed | 20143.17 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 21864.37 ± 0.1% | | 1.00 | 1.09 | 5812.90 |
| imported/rsc/long-needle2 | 31 | 22124.12 ± 0.0% | not timed | not timed | 215.92 ± 0.1% | 3.75 ± 0.1% | not timed | not timed | 22125.68 ± 0.1% | | 1.00 | 102.46 | 5892.00 |
| imported/rsc/easy0-32 | 26 | 1363.03 ± 1.9% | not timed | not timed | 1520.56 ± 3.7% | 148.33 ± 17.1% | not timed | not timed | 1366.55 ± 0.8% | | 1.00 | 0.90 | 9.19 |
| imported/rsc/easy0-1k | 26 | 12779.57 ± 1.6% | not timed | not timed | 12412.11 ± 1.4% | 2312.61 ± 14.5% | not timed | not timed | 12804.41 ± 0.4% | | 1.00 | 1.03 | 5.53 |
| imported/rsc/easy0-32k | 26 | 22693.01 ± 0.3% | not timed | not timed | 20381.64 ± 0.0% | 18822.38 ± 0.1% | not timed | not timed | 22725.38 ± 0.4% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 20359.02 ± 3.6% | not timed | not timed | 19046.98 ± 2.7% | 32044.16 ± 2.8% | not timed | not timed | 20409.74 ± 1.7% | | 1.00 | 1.07 | 0.64 |
| imported/rsc/easy1-32 | 19 | 808.29 ± 2.4% | not timed | not timed | 635.74 ± 0.4% | 131.76 ± 14.5% | not timed | not timed | 803.46 ± 2.3% | | 1.01 | 1.27 | 6.13 |
| imported/rsc/easy1-1k | 19 | 16525.63 ± 2.7% | not timed | not timed | 12899.59 ± 0.1% | 2474.62 ± 15.9% | not timed | not timed | 16470.47 ± 2.1% | | 1.00 | 1.28 | 6.68 |
| imported/rsc/easy1-32k | 19 | 519572.67 ± 2.3% | not timed | not timed | 408008.49 ± 1.2% | 20479.88 ± 28.7% | not timed | not timed | 516144.34 ± 0.4% | | 1.01 | 1.27 | 25.37 |
| imported/rsc/easy1-1mb | 19 | 16624052.15 ± 0.4% | not timed | not timed | 13157485.07 ± 0.5% | 36878.33 ± 3.5% | not timed | not timed | 16494139.09 ± 0.2% | | 1.01 | 1.26 | 450.78 |
| imported/rsc/medium-32 | 27 | 768.69 ± 4.5% | not timed | not timed | 628.17 ± 0.4% | 69.30 ± 4.8% | not timed | not timed | 778.47 ± 0.2% | | 0.99 | 1.22 | 11.09 |
| imported/rsc/medium-1k | 27 | 13708.35 ± 0.0% | not timed | not timed | 11258.35 ± 0.8% | 72.43 ± 0.1% | not timed | not timed | 13870.20 ± 0.2% | | 0.99 | 1.22 | 189.25 |
| imported/rsc/medium-32k | 27 | 425762.30 ± 0.7% | not timed | not timed | 350562.93 ± 0.7% | 48.64 ± 0.3% | not timed | not timed | 430984.62 ± 0.0% | | 0.99 | 1.21 | 8753.05 |
| imported/rsc/medium-1mb | 27 | 13615115.82 ± 0.0% | not timed | not timed | 11311828.84 ± 0.6% | 48.61 ± 0.3% | not timed | not timed | 13873312.04 ± 0.4% | | 0.98 | 1.20 | 280071.19 |
| imported/rsc/hard-32 | 58 | 419.92 ± 1.8% | not timed | not timed | 367.72 ± 0.2% | 49.62 ± 7.2% | not timed | not timed | 423.32 ± 0.1% | | 0.99 | 1.14 | 8.46 |
| imported/rsc/hard-1k | 27 | 13451.12 ± 0.6% | not timed | not timed | 11443.67 ± 0.8% | 40.81 ± 0.1% | not timed | not timed | 13623.66 ± 0.3% | | 0.99 | 1.18 | 329.63 |
| imported/rsc/hard-32k | 27 | 421646.03 ± 0.8% | not timed | not timed | 361660.23 ± 0.3% | 29.41 ± 0.1% | not timed | not timed | 425559.91 ± 0.1% | | 0.99 | 1.17 | 14338.17 |
| imported/rsc/hard-1mb | 51 | 8409058.80 ± 0.6% | not timed | not timed | 7164603.01 ± 0.1% | 29.44 ± 0.0% | not timed | not timed | 8443802.48 ± 0.2% | | 1.00 | 1.17 | 285679.90 |
| imported/rsc/reallyhard0-32 | 58 | 270.26 ± 2.2% | not timed | not timed | 222.06 ± 0.1% | 49.83 ± 7.4% | not timed | not timed | 269.00 ± 0.2% | | 1.00 | 1.22 | 5.42 |
| imported/rsc/reallyhard0-1k | 27 | 587.36 ± 0.3% | not timed | not timed | 585.48 ± 0.1% | 40.62 ± 0.1% | not timed | not timed | 587.16 ± 0.2% | | 1.00 | 1.00 | 14.46 |
| imported/rsc/reallyhard0-32k | 27 | 606.72 ± 0.2% | not timed | not timed | 617.50 ± 0.6% | 29.37 ± 0.0% | not timed | not timed | 605.88 ± 0.0% | | 1.00 | 0.98 | 20.66 |
| imported/rsc/reallyhard0-1mb | 51 | 560.83 ± 0.6% | not timed | not timed | 617.76 ± 0.1% | 29.37 ± 0.2% | not timed | not timed | 558.61 ± 0.5% | | 1.00 | 0.91 | 19.09 |
| imported/rsc/reallyreallyhard0-32 | 47 | 293.63 ± 5.6% | not timed | not timed | 197.11 ± 2.0% | 60.76 ± 5.7% | not timed | not timed | 293.46 ± 1.8% | | 1.00 | 1.49 | 4.83 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6873.62 ± 0.1% | not timed | not timed | 5894.34 ± 0.1% | 33.92 ± 1.9% | not timed | not timed | 6876.41 ± 0.1% | | 1.00 | 1.17 | 202.63 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21737.34 ± 0.3% | not timed | not timed | 19251.88 ± 0.1% | 25.05 ± 2.1% | not timed | not timed | 21774.38 ± 0.1% | | 1.00 | 1.13 | 867.62 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21302.22 ± 4.2% | not timed | not timed | 19533.18 ± 1.6% | 25.15 ± 1.5% | not timed | not timed | 21205.68 ± 2.4% | | 1.00 | 1.09 | 847.11 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 288.26 ± 1.7% | not timed | not timed | 212.16 ± 0.3% | 60.98 ± 13.3% | not timed | not timed | 287.83 ± 1.8% | | 1.00 | 1.36 | 4.73 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5884.16 ± 0.0% | not timed | not timed | 6181.23 ± 0.1% | 33.66 ± 2.4% | not timed | not timed | 5889.34 ± 0.3% | | 1.00 | 0.95 | 174.82 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21063.64 ± 0.4% | not timed | not timed | 19318.10 ± 0.1% | 25.11 ± 1.7% | not timed | not timed | 21061.65 ± 0.3% | | 1.00 | 1.09 | 838.83 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20181.62 ± 2.3% | not timed | not timed | 18884.63 ± 0.9% | 24.53 ± 2.3% | not timed | not timed | 20231.70 ± 2.3% | | 1.00 | 1.07 | 822.60 |
| imported/sherlock/name-sherlock | 776 | 19525.15 ± 2.1% | not timed | not timed | 18482.86 ± 0.2% | 10056.10 ± 29.3% | not timed | not timed | 19510.78 ± 2.0% | | 1.00 | 1.06 | 1.94 |
| imported/sherlock/name-holmes | 2766 | 14377.41 ± 1.7% | not timed | not timed | 15517.02 ± 0.3% | 3139.66 ± 15.0% | not timed | not timed | 14533.63 ± 1.7% | | 0.99 | 0.93 | 4.58 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19487.06 ± 1.5% | not timed | not timed | 18406.72 ± 0.6% | 8031.29 ± 18.7% | not timed | not timed | 19524.39 ± 1.9% | | 1.00 | 1.06 | 2.43 |
| imported/sherlock/name-sherlock-casei | 816 | 15289.52 ± 0.3% | not timed | not timed | 4014.84 ± 0.1% | 32.53 ± 0.2% | not timed | not timed | 15281.81 ± 0.3% | | 1.00 | 3.81 | 470.08 |
| imported/sherlock/name-holmes-casei | 2802 | 9282.50 ± 4.2% | not timed | not timed | 3321.22 ± 0.2% | 37.35 ± 2.4% | not timed | not timed | 9284.86 ± 1.4% | | 1.00 | 2.79 | 248.51 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12193.00 ± 0.5% | not timed | not timed | 3957.04 ± 0.2% | 32.45 ± 0.3% | not timed | not timed | 12197.01 ± 0.5% | | 1.00 | 3.08 | 375.74 |
| imported/sherlock/name-whitespace | 1461 | 15193.58 ± 6.9% | not timed | not timed | 14523.75 ± 0.2% | 7038.81 ± 42.3% | not timed | not timed | 15254.95 ± 1.9% | | 1.00 | 1.05 | 2.16 |
| imported/sherlock/name-alt1 | 1142 | 11578.96 ± 0.4% | not timed | not timed | 16117.76 ± 0.9% | 4128.86 ± 17.2% | not timed | not timed | 11579.88 ± 2.5% | | 1.00 | 0.72 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8864.63 ± 0.5% | not timed | not timed | 3831.29 ± 0.1% | 31.32 ± 0.1% | not timed | not timed | 8863.67 ± 0.4% | | 1.00 | 2.31 | 283.03 |
| imported/sherlock/name-alt3 | 4507 | 5504.96 ± 0.5% | not timed | not timed | 3626.31 ± 0.2% | 9.97 ± 0.1% | not timed | not timed | 5508.92 ± 0.2% | | 1.00 | 1.52 | 552.37 |
| imported/sherlock/name-alt3-casei | 4593 | 1520.18 ± 2.2% | not timed | not timed | 286.24 ± 0.2% | 6.44 ± 0.3% | not timed | not timed | 1521.63 ± 0.6% | | 1.00 | 5.31 | 236.15 |
| imported/sherlock/name-alt4 | 3686 | 6405.10 ± 0.1% | not timed | not timed | 3791.35 ± 0.3% | 31.34 ± 0.1% | not timed | not timed | 6397.40 ± 0.2% | | 1.00 | 1.69 | 204.36 |
| imported/sherlock/name-alt4-casei | 4254 | 2781.17 ± 1.8% | not timed | not timed | 2597.68 ± 0.2% | 19.87 ± 0.1% | not timed | not timed | 2787.14 ± 1.1% | | 1.00 | 1.07 | 139.99 |
| imported/sherlock/name-alt5 | 4028 | 6351.34 ± 0.3% | not timed | not timed | 3745.39 ± 0.2% | 21.91 ± 0.1% | not timed | not timed | 6356.66 ± 0.4% | | 1.00 | 1.70 | 289.93 |
| imported/sherlock/name-alt5-casei | 4104 | 3457.58 ± 1.8% | not timed | not timed | 2221.63 ± 0.1% | 14.34 ± 0.1% | not timed | not timed | 3457.50 ± 0.7% | | 1.00 | 1.56 | 241.10 |
| imported/sherlock/no-match-uncommon | 0 | 21507.20 ± 0.4% | not timed | not timed | 19514.74 ± 0.9% | 35165.58 ± 2.3% | not timed | not timed | 21531.61 ± 1.0% | | 1.00 | 1.10 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19515.65 ± 0.3% | not timed | not timed | 19549.41 ± 0.5% | 1283.38 ± 1.3% | not timed | not timed | 19489.65 ± 0.7% | | 1.00 | 1.00 | 15.21 |
| imported/sherlock/no-match-really-common | 0 | 15214.48 ± 0.3% | not timed | not timed | 18693.70 ± 0.9% | 1275.34 ± 1.2% | not timed | not timed | 15221.67 ± 0.4% | | 1.00 | 0.81 | 11.93 |
| imported/sherlock/the-lower | 21654 | 2194.76 ± 1.0% | not timed | not timed | 2336.13 ± 0.4% | 229.04 ± 17.1% | not timed | not timed | 2197.67 ± 1.2% | | 1.00 | 0.94 | 9.58 |
| imported/sherlock/the-upper | 2223 | 12019.58 ± 0.8% | not timed | not timed | 13414.55 ± 0.5% | 2724.12 ± 16.5% | not timed | not timed | 12032.60 ± 2.2% | | 1.00 | 0.90 | 4.41 |
| imported/sherlock/the-casei | 23961 | 1895.37 ± 0.2% | not timed | not timed | 1322.26 ± 0.5% | 34.91 ± 36.9% | not timed | not timed | 1895.98 ± 1.1% | | 1.00 | 1.43 | 54.30 |
| imported/sherlock/everything-greedy | 581881 | 279.45 ± 0.9% | not timed | not timed | 166.08 ± 0.2% | 29.01 ± 36.1% | not timed | not timed | 279.03 ± 0.9% | | 1.00 | 1.68 | 9.63 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.86 ± 0.1% | not timed | not timed | 211.83 ± 0.3% | 33.00 ± 0.1% | not timed | not timed | 492.72 ± 0.2% | | 1.00 | 2.32 | 14.91 |
| imported/sherlock/letters | 447175 | 58.50 ± 0.4% | not timed | not timed | 33.07 ± 0.1% | 6.75 ± 2.1% | not timed | not timed | 58.80 ± 0.3% | | 0.99 | 1.77 | 8.67 |
| imported/sherlock/letters-upper | 14180 | 451.37 ± 1.9% | not timed | not timed | 371.32 ± 0.1% | 30.01 ± 23.1% | not timed | not timed | 451.17 ± 0.1% | | 1.00 | 1.22 | 15.04 |
| imported/sherlock/letters-lower | 432995 | 59.81 ± 0.9% | not timed | not timed | 33.91 ± 0.3% | 5.34 ± 42.2% | not timed | not timed | 60.01 ± 1.2% | | 1.00 | 1.76 | 11.21 |
| imported/sherlock/words | 447639 | 111.47 ± 1.4% | not timed | not timed | 83.15 ± 0.2% | 13.93 ± 5.2% | not timed | not timed | 111.88 ± 0.6% | | 1.00 | 1.34 | 8.00 |
| imported/sherlock/before-holmes | 4073 | 10264.94 ± 0.5% | not timed | not timed | 8436.99 ± 0.5% | 23.99 ± 1.2% | not timed | not timed | 10291.08 ± 0.4% | | 1.00 | 1.22 | 427.91 |
| imported/sherlock/before-after-holmes | 2593 | 9659.81 ± 0.9% | not timed | not timed | 9508.23 ± 0.5% | 24.03 ± 1.1% | not timed | not timed | 9666.62 ± 0.7% | | 1.00 | 1.02 | 401.99 |
| imported/sherlock/holmes-cochar-watson | 150 | 5219.82 ± 0.3% | not timed | not timed | 3433.09 ± 0.1% | 31.09 ± 0.4% | not timed | not timed | 5227.93 ± 0.2% | | 1.00 | 1.52 | 167.91 |
| imported/sherlock/holmes-coword-watson | 14309 | 1205.14 ± 1.1% | not timed | not timed | 1118.64 ± 0.4% | 6.77 ± 0.2% | not timed | not timed | 1203.80 ± 0.6% | | 1.00 | 1.08 | 178.08 |
| imported/sherlock/quotes | 14437 | 1471.04 ± 2.4% | not timed | not timed | 1759.10 ± 0.8% | 35.15 ± 0.1% | not timed | not timed | 1465.77 ± 0.5% | | 1.00 | 0.84 | 41.85 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17142.78 ± 0.6% | not timed | not timed | 15970.93 ± 0.7% | 36.76 ± 0.1% | not timed | not timed | 17266.82 ± 0.3% | | 0.99 | 1.07 | 466.39 |
| imported/sherlock/word-ending-n | 35297 | 476.12 ± 0.2% | not timed | not timed | 408.94 ± 0.1% | 23.68 ± 20.2% | not timed | not timed | 476.31 ± 1.0% | | 1.00 | 1.16 | 20.11 |
| imported/sherlock/repeated-class-negation | 2130 | 12318.96 ± 0.8% | not timed | not timed | 10825.04 ± 0.4% | 11.59 ± 0.2% | not timed | not timed | 12317.82 ± 0.6% | | 1.00 | 1.14 | 1062.89 |
| imported/sherlock/ing-suffix | 20547 | 563.17 ± 0.2% | not timed | not timed | 513.92 ± 0.1% | 28.80 ± 0.1% | not timed | not timed | 563.47 ± 0.2% | | 1.00 | 1.10 | 19.55 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1664.26 ± 0.4% | not timed | not timed | 2077.00 ± 0.3% | 20.52 ± 0.1% | not timed | not timed | 1662.86 ± 0.2% | | 1.00 | 0.80 | 81.12 |
| opt/accelerate/whole-line | 239963 | 457.42 ± 0.3% | not timed | not timed | 367.74 ± 0.3% | 92.42 ± 13.3% | not timed | not timed | 457.01 ± 0.3% | | 1.00 | 1.24 | 4.95 |
| opt/accelerate/non-dna | 16745 | 423.89 ± 0.9% | not timed | not timed | 402.26 ± 0.3% | 29.60 ± 48.2% | not timed | not timed | 423.93 ± 0.2% | | 1.00 | 1.05 | 14.32 |
| opt/backtrack/words-english | 40536 | 133.47 ± 8.2% | not timed | not timed | 97.56 ± 0.0% | 19.73 ± 5.9% | not timed | not timed | 134.57 ± 0.1% | | 0.99 | 1.37 | 6.76 |
| opt/fixed-length/too-small-ascii | 0 | 1314.63 ± 0.6% | not timed | not timed | 682.71 ± 0.3% | 79.85 ± 0.3% | not timed | not timed | 1316.22 ± 0.7% | | 1.00 | 1.93 | 16.46 |
| opt/fixed-length/too-big-ascii | 0 | 10569.40 ± 0.3% | not timed | not timed | 5843.15 ± 0.1% | 124.99 ± 1.0% | not timed | not timed | 10616.09 ± 0.2% | | 1.00 | 1.81 | 84.56 |
| opt/fixed-length/go33484-1 | 0 | 2042446.62 ± 0.5% | not timed | not timed | 1124525.62 ± 0.1% | 61997.99 ± 0.4% | not timed | not timed | 2031348.89 ± 0.4% | | 1.01 | 1.82 | 32.94 |
| opt/fixed-length/go33484-2 | 0 | 2039754.18 ± 0.8% | not timed | not timed | 1119243.33 ± 0.1% | 32509.22 ± 3.0% | not timed | not timed | 2030828.59 ± 0.5% | | 1.00 | 1.82 | 62.74 |
| opt/fixed-length/go33484-3 | 0 | 203260.45 ± 1.1% | not timed | not timed | 112293.34 ± 0.2% | 765.43 ± 0.4% | not timed | not timed | 201881.68 ± 1.1% | | 1.01 | 1.81 | 265.55 |
| opt/literal-alt/one-pattern | 1 | 560.49 ± 1.6% | not timed | not timed | 541.90 ± 0.1% | 0.40 ± 0.4% | not timed | not timed | 559.79 ± 1.9% | | 1.00 | 1.03 | 1403.07 |
| opt/onepass/fn-predicate | 916 | 379.14 ± 0.7% | not timed | not timed | 341.65 ± 0.5% | 202.52 ± 13.1% | not timed | not timed | 380.64 ± 0.4% | | 1.00 | 1.11 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 181.42 ± 11.0% | not timed | not timed | 202.90 ± 0.2% | 82.60 ± 12.1% | not timed | not timed | 183.55 ± 1.4% | | 0.99 | 0.89 | 2.20 |
| opt/prefilter/literal-english | 1 | 19104.69 ± 0.5% | not timed | not timed | 19109.79 ± 0.5% | 17091.36 ± 0.8% | not timed | not timed | 19113.78 ± 0.5% | | 1.00 | 1.00 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13398.06 ± 0.4% | not timed | not timed | 4307.00 ± 0.2% | 32.56 ± 0.2% | not timed | not timed | 13406.33 ± 0.2% | | 1.00 | 3.11 | 411.55 |
| opt/prefilter/literal-russian | 1 | 20485.74 ± 0.5% | not timed | not timed | 18897.23 ± 2.0% | 3308.89 ± 0.7% | not timed | not timed | 20457.45 ± 1.4% | | 1.00 | 1.08 | 6.19 |
| opt/prefilter/literal-casei-russian | 1 | 8557.84 ± 0.4% | not timed | not timed | 3881.72 ± 0.2% | 30.91 ± 0.4% | not timed | not timed | 8564.95 ± 0.2% | | 1.00 | 2.20 | 276.88 |
| opt/prefilter/rust-functions | 948 | 6820.81 ± 0.1% | not timed | not timed | 8927.14 ± 0.4% | 1867.02 ± 0.4% | not timed | not timed | 6821.50 ± 0.5% | | 1.00 | 0.76 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29482188.54 ± 0.0% | not timed | not timed | 21120077.56 ± 0.2% | 50.28 ± 0.1% | not timed | not timed | 29395285.66 ± 0.1% | | 1.00 | 1.40 | 586310.91 |
| opt/reverse-inner/holmes | 2593 | 9678.03 ± 0.7% | not timed | not timed | 9470.63 ± 0.2% | 23.85 ± 1.5% | not timed | not timed | 9649.29 ± 0.5% | | 1.00 | 1.02 | 405.84 |
| opt/reverse-inner/email | 47 | 35828.85 ± 1.7% | not timed | not timed | 44830.04 ± 0.4% | 32.24 ± 0.2% | not timed | not timed | 36277.72 ± 2.3% | | 0.99 | 0.80 | 1111.28 |
| opt/reverse-inner/factored-prefix | 3542 | 601.48 ± 0.2% | not timed | not timed | 596.16 ± 0.1% | 12.21 ± 0.1% | not timed | not timed | 599.31 ± 0.1% | | 1.00 | 1.01 | 49.27 |
| opt/reverse-inner/no-quadratic-backward | 0 | 21029.26 ± 0.1% | not timed | not timed | 616.57 ± 0.1% | 74.95 ± 0.2% | not timed | not timed | 21030.65 ± 0.1% | | 1.00 | 34.11 | 280.56 |
| opt/reverse-inner/no-quadratic-forward | 0 | 662.79 ± 4.3% | not timed | not timed | 290.14 ± 0.1% | 24.87 ± 0.1% | not timed | not timed | 663.50 ± 4.8% | | 1.00 | 2.28 | 26.65 |
| opt/reverse-suffix/holmes | 4073 | 10283.35 ± 0.6% | not timed | not timed | 8411.04 ± 0.5% | 24.12 ± 1.1% | not timed | not timed | 10291.05 ± 0.2% | | 1.00 | 1.22 | 426.26 |
| opt/reverse-suffix/no-quadratic | 0 | 20616.78 ± 0.2% | not timed | not timed | 619.01 ± 0.5% | 74.94 ± 0.0% | not timed | not timed | 20611.55 ± 0.1% | | 1.00 | 33.31 | 275.11 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.16 ± 3.2% | not timed | not timed | 135.26 ± 0.2% | 13.68 ± 16.3% | not timed | not timed | 158.80 ± 2.5% | | 1.00 | 1.18 | 11.64 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 157.78 ± 3.4% | not timed | not timed | 131.75 ± 0.6% | 13.43 ± 15.2% | not timed | not timed | 158.74 ± 0.8% | | 0.99 | 1.20 | 11.75 |
| reported/i1095-word-repetition/unicode-search | 512 | 206.74 ± 21.2% | not timed | not timed | 0.54 ± 0.2% | 113.30 ± 0.3% | not timed | not timed | 208.43 ± 23.6% | | 0.99 | 380.40 | 1.82 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.90 ± 0.3% | not timed | not timed | 291.24 ± 0.0% | 103.93 ± 8.3% | not timed | not timed | 322.34 ± 3.3% | | 1.00 | 1.11 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10177.92 ± 0.7% | not timed | not timed | 4491.93 ± 0.5% | 11.52 ± 0.2% | not timed | not timed | 10216.38 ± 1.1% | | 1.00 | 2.27 | 883.67 |
| reported/i13-subset-regex/original-unicode | 4094 | 10157.00 ± 1.1% | not timed | not timed | 253.08 ± 3.5% | 11.51 ± 0.1% | not timed | not timed | 10196.16 ± 1.2% | | 1.00 | 40.13 | 882.78 |
| reported/i13-subset-regex/big-ascii | 1955 | 9619.04 ± 2.5% | not timed | not timed | 68.10 ± 3.6% | 9.85 ± 0.1% | not timed | not timed | 9596.21 ± 2.9% | | 1.00 | 141.25 | 976.69 |
| reported/i13-subset-regex/big-unicode | 1955 | 9637.14 ± 2.4% | not timed | not timed | 12.25 ± 54.9% | 9.85 ± 0.1% | not timed | not timed | 9690.49 ± 2.4% | | 0.99 | 786.60 | 978.35 |
| reported/i13-subset-regex/huge-ascii | 55 | 9174.38 ± 2.5% | not timed | not timed | 11.01 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9196.48 ± 2.6% | | 1.00 | 833.30 | 1046.98 |
| reported/i13-subset-regex/huge-unicode | 55 | 9148.53 ± 2.2% | not timed | not timed | 10.97 ± 0.3% | 8.75 ± 0.1% | not timed | not timed | 9219.20 ± 2.1% | | 0.99 | 833.69 | 1045.38 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.80 ± 0.1% | not timed | not timed | 11.09 ± 0.1% | 8.65 ± 1.0% | not timed | not timed | 5.78 ± 0.1% | | 1.00 | 0.52 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.77 ± 0.1% | not timed | not timed | 11.03 ± 0.4% | 8.76 ± 0.3% | not timed | not timed | 5.76 ± 0.1% | | 1.00 | 0.52 | 0.66 |
| reported/i787-keywords/ascii | 5674 | 486.67 ± 0.2% | not timed | not timed | 104.17 ± 0.2% | 6.44 ± 0.2% | not timed | not timed | 486.53 ± 0.3% | | 1.00 | 4.67 | 75.61 |
| reported/i787-keywords/opt-ascii | 5674 | 487.38 ± 0.2% | not timed | not timed | 273.40 ± 0.4% | 10.38 ± 0.2% | not timed | not timed | 486.70 ± 0.3% | | 1.00 | 1.78 | 46.96 |
| slow/quadratic-regex-1x | 100 | 7.22 ± 0.3% | not timed | not timed | 4.95 ± 0.1% | 0.05 ± 0.3% | not timed | not timed | 7.18 ± 0.3% | | 1.00 | 1.46 | 146.07 |
| slow/quadratic-regex-2x | 199 | 3.45 ± 0.1% | not timed | not timed | 2.77 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.44 ± 0.3% | | 1.00 | 1.25 | 269.78 |
| slow/quadratic-haystack-1x | 100 | 22.40 ± 7.9% | not timed | not timed | 10.08 ± 0.3% | 1.02 ± 11.2% | not timed | not timed | 22.47 ± 2.7% | | 1.00 | 2.22 | 22.06 |
| slow/quadratic-haystack-2x | 200 | 20.06 ± 0.9% | not timed | not timed | 5.55 ± 0.1% | 0.55 ± 0.4% | not timed | not timed | 20.06 ± 7.6% | | 1.00 | 3.62 | 36.78 |
| unicode/codepoints/any-one | 1112064 | 285.78 ± 0.2% | not timed | not timed | 175.09 ± 0.1% | 18.25 ± 1.8% | not timed | not timed | 286.65 ± 0.2% | | 1.00 | 1.63 | 15.66 |
| unicode/codepoints/any-all | 4382592 | 285.77 ± 0.7% | not timed | not timed | 247.01 ± 0.1% | 117.64 ± 0.0% | not timed | not timed | 285.38 ± 0.9% | | 1.00 | 1.16 | 2.43 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.76 ± 1.8% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.33 ± 0.6% | not timed | not timed | 615.97 ± 0.1% | 135.40 ± 0.4% | not timed | not timed | 603.35 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 45.38 ± 0.3% | not timed | not timed | 39.33 ± 0.1% | 3.93 ± 1.6% | not timed | not timed | 45.36 ± 0.2% | | 1.00 | 1.15 | 11.55 |
| unicode/overlapping-words/english | 6156 | 26.53 ± 3.6% | not timed | not timed | 6.14 ± 0.4% | 2.33 ± 0.8% | not timed | not timed | 26.24 ± 3.6% | | 1.01 | 4.32 | 11.36 |
| unicode/overlapping-words/russian | 5710 | 12.94 ± 6.7% | not timed | not timed | 5.36 ± 0.4% | 6.31 ± 10.5% | not timed | not timed | 12.85 ± 0.4% | | 1.01 | 2.41 | 2.05 |
| unicode/word/boundary-any-english | 450561 | 122.91 ± 1.1% | not timed | not timed | 82.57 ± 0.3% | 12.68 ± 20.0% | not timed | not timed | 125.61 ± 7.9% | | 0.98 | 1.49 | 9.69 |
| unicode/word/boundary-long-english | 3466 | 615.65 ± 0.1% | not timed | not timed | 607.17 ± 0.1% | 32.66 ± 0.3% | not timed | not timed | 613.41 ± 0.1% | | 1.00 | 1.01 | 18.85 |
| unicode/word/around-holmes-english | 27 | 17862.21 ± 0.6% | not timed | not timed | 19061.76 ± 1.1% | 22.14 ± 0.7% | not timed | not timed | 17764.53 ± 0.5% | | 1.01 | 0.94 | 806.94 |
| wild/bibleref/long | 874 | 570.40 ± 0.2% | not timed | not timed | 586.06 ± 0.1% | 6.83 ± 0.3% | not timed | not timed | 569.05 ± 0.0% | | 1.00 | 0.97 | 83.57 |
| wild/bibleref/short | 30 | 29.16 ± 4.9% | not timed | not timed | 32.31 ± 0.3% | 14.03 ± 10.6% | not timed | not timed | 29.48 ± 1.9% | | 0.99 | 0.90 | 2.08 |
| wild/bibleref/line | 874 | 396.61 ± 0.1% | not timed | not timed | 222.08 ± 0.1% | 9.22 ± 0.2% | not timed | not timed | 395.80 ± 0.2% | | 1.00 | 1.79 | 43.00 |
| wild/caddy/caddy | 6 | 416.80 ± 1.2% | not timed | not timed | 249.81 ± 0.2% | 67.68 ± 13.1% | not timed | not timed | 420.19 ± 8.0% | | 0.99 | 1.67 | 6.16 |
| wild/dot-star-capture/rust-src-tools | 6 | 1060.21 ± 0.9% | not timed | not timed | 349.25 ± 0.5% | 13.52 ± 0.2% | not timed | not timed | 1068.59 ± 0.5% | | 0.99 | 3.04 | 78.40 |
| wild/ruff/noqa | 84 | 443.46 ± 0.2% | not timed | not timed | 473.02 ± 0.1% | 19.59 ± 2.1% | not timed | not timed | 443.54 ± 1.8% | | 1.00 | 0.94 | 22.63 |
| wild/ruff/unnecessary-coding-comment | 16 | 975.77 ± 0.4% | not timed | not timed | 703.53 ± 0.1% | 135.68 ± 10.9% | not timed | not timed | 970.26 ± 0.4% | | 1.01 | 1.39 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1435.48 ± 0.6% | not timed | not timed | 500.77 ± 0.3% | 372.14 ± 30.0% | not timed | not timed | 1436.14 ± 3.0% | | 1.00 | 2.87 | 3.86 |
| wild/ruff/space-around-operator | 1224378 | 225.19 ± 1.8% | not timed | not timed | 190.17 ± 0.1% | 18.44 ± 1.9% | not timed | not timed | 225.40 ± 2.0% | | 1.00 | 1.18 | 12.21 |
| wild/ruff/shebang | 282 | 1016.73 ± 0.4% | not timed | not timed | 329.80 ± 0.1% | 116.40 ± 9.3% | not timed | not timed | 1027.84 ± 0.4% | | 0.99 | 3.08 | 8.73 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13592.92 ± 0.3% | not timed | not timed | 13859.85 ± 0.3% | 6937.80 ± 1.0% | not timed | not timed | 13588.15 ± 0.3% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12937.46 ± 0.3% | not timed | not timed | 13550.36 ± 0.9% | 6424.46 ± 0.2% | not timed | not timed | 12917.83 ± 0.4% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12746.86 ± 0.6% | not timed | not timed | 13710.18 ± 0.6% | 6634.21 ± 1.1% | not timed | not timed | 12762.23 ± 0.3% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9755.11 ± 0.4% | not timed | not timed | 13645.73 ± 0.3% | 6724.90 ± 0.5% | not timed | not timed | 9751.55 ± 0.2% | | 1.00 | 0.71 | 1.45 |
| wild/url/search | 234965 | 467.66 ± 3.5% | not timed | not timed | 65.57 ± 0.3% | 2.21 ± 0.9% | not timed | not timed | 468.70 ± 2.7% | | 1.00 | 7.13 | 211.25 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 6.4% | not timed | not timed | 0.01 ± 15.6% | 0.01 ± 46.9% | not timed | not timed | 0.02 ± 8.6% | | 1.00 | 3.29 | 4.65 |
| dictionary/compile/english-15 | 1 | 0.34 ± 1.7% | not timed | not timed | 0.07 ± 0.7% | 0.10 ± 9.4% | not timed | not timed | 0.35 ± 19.3% | | 1.00 | 4.96 | 3.33 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.23 ± 2.9% | not timed | not timed | 0.02 ± 0.5% | 35.16 ± 14.0% | not timed | not timed | 0.24 ± 15.1% | | 0.99 | 12.36 | 0.0066 |
| reported/i1095-word-repetition/ascii-compile | 1 | 47.31 ± 1.8% | not timed | not timed | 11.59 ± 0.2% | 60.21 ± 21.7% | not timed | not timed | 47.68 ± 2.6% | | 0.99 | 4.08 | 0.79 |
| reported/i787-keywords/compile | 1 | 35.94 ± 4.0% | not timed | not timed | 2.13 ± 1.1% | 16.45 ± 38.0% | not timed | not timed | 35.90 ± 5.2% | | 1.00 | 16.91 | 2.19 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 409.38 ± 1.7% | not timed | not timed | 128.62 ± 0.3% | 568.03 ± 6.9% | not timed | not timed | 414.27 ± 2.1% | | 0.99 | 3.18 | 0.72 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 48.55 ± 7.2% | not timed | not timed | 4.15 ± 0.7% | 43.62 ± 19.0% | not timed | not timed | 49.00 ± 2.5% | | 0.99 | 11.70 | 1.11 |
| unicode/compile/one-letter | 53 | 6.56 ± 11.3% | not timed | not timed | 4.55 ± 0.4% | 63.48 ± 10.1% | not timed | not timed | 6.68 ± 2.7% | | 0.98 | 1.44 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.04 ± 14.2% | not timed | not timed | 0.10 ± 0.3% | 65.89 ± 4.1% | not timed | not timed | 1.07 ± 16.3% | | 0.98 | 10.45 | 0.0159 |
| unicode/compile/fifty-letters-ascii | 1 | 241.80 ± 10.0% | not timed | not timed | 52.75 ± 0.2% | 198.08 ± 27.6% | not timed | not timed | 241.54 ± 11.5% | | 1.00 | 4.58 | 1.22 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 362.67 ± 3.6% | not timed | not timed | 47.31 ± 0.2% | 678.50 ± 30.4% | not timed | not timed | 363.41 ± 2.6% | | 1.00 | 7.67 | 0.53 |
| unicode/compile/match-every-line-ascii | 4 | 653.11 ± 13.2% | not timed | not timed | 145.39 ± 0.2% | 672.72 ± 18.6% | not timed | not timed | 662.84 ± 21.7% | | 0.99 | 4.49 | 0.97 |
| unicode/compile/negated-class-matches-codepoint | 1 | 326.11 ± 11.6% | not timed | not timed | 49.52 ± 0.3% | 1213.60 ± 23.9% | not timed | not timed | 326.12 ± 6.5% | | 1.00 | 6.59 | 0.27 |
| wild/bibleref/compile | 3 | 5.94 ± 2.1% | not timed | not timed | 1.92 ± 0.6% | 31.25 ± 3.3% | not timed | not timed | 5.96 ± 1.7% | | 1.00 | 3.09 | 0.19 |
| wild/url/compile | 1 | 0.54 ± 13.9% | not timed | not timed | 0.14 ± 0.5% | 0.41 ± 19.7% | not timed | not timed | 0.55 ± 8.6% | | 0.99 | 3.76 | 1.32 |

