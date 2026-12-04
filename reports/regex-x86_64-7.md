# bench-regex

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47290499140 |
| Date | 2026-12-04 |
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
| literal: a word | 217 | 38176.90 ± 1.3% | 9474.57 ± 0.6% | 21.52 ± 1.5% | 31298.47 ± 2.7% | 8940.34 ± 8.9% | 10.86 ± 0.2% | 76.47 ± 0.3% | 38190.36 ± 1.3% | 4.03 | 1.00 | 1.22 | 4.27 |
| literal: a word that is not there | 0 | 53353.68 ± 1.7% | 8439.11 ± 1.4% | 21.15 ± 2.0% | 39910.16 ± 2.6% | 29850.70 ± 0.7% | 10.81 ± 0.2% | 72.42 ± 0.5% | 54519.09 ± 3.9% | 6.32 | 0.98 | 1.34 | 1.79 |
| literal: one of four words | 661 | 11754.60 ± 1.0% | 1372.82 ± 0.9% | 11.21 ± 0.8% | 9053.22 ± 0.3% | 19.05 ± 1.6% | 3.96 ± 0.2% | 6.51 ± 3.8% | 11755.04 ± 0.9% | 8.56 | 1.00 | 1.30 | 617.07 |
| literal: a word in any case | 217 | 33093.14 ± 2.5% | 1454.06 ± 0.1% | 15.73 ± 1.3% | 9246.29 ± 0.5% | 37.31 ± 0.7% | refused | differs | 33119.45 ± 0.9% | 22.76 | 1.00 | 3.58 | 886.97 |
| literal: an href attribute | 33 | 30391.06 ± 1.0% | 536.87 ± 1.1% | 19.92 ± 3.0% | 27241.28 ± 3.0% | 2059.19 ± 1.0% | 8.30 ± 4.7% | 67.35 ± 2.3% | 30501.70 ± 0.7% | 56.61 | 1.00 | 1.12 | 14.76 |
| literal: a word, second text | 123 | 38447.95 ± 2.8% | 3745.97 ± 0.8% | 21.13 ± 1.4% | 31826.56 ± 1.7% | 7079.14 ± 7.2% | 11.88 ± 0.1% | 65.50 ± 4.3% | 38694.69 ± 1.2% | 10.26 | 0.99 | 1.21 | 5.43 |
| class: two capitalized words | 1331 | 938.87 ± 0.2% | 522.89 ± 1.3% | 20.09 ± 5.0% | 506.26 ± 0.1% | 34.45 ± 1.4% | 9.42 ± 0.2% | 59.17 ± 2.4% | 908.94 ± 5.2% | 1.80 | 1.03 | 1.85 | 27.25 |
| class: a word that ends in ing | 3399 | 502.03 ± 0.6% | 501.79 ± 0.4% | 14.14 ± 1.2% | 472.65 ± 0.7% | 25.74 ± 3.3% | 5.34 ± 0.4% | 17.16 ± 0.2% | 501.35 ± 0.2% | 1.00 | 1.00 | 1.06 | 19.50 |
| class: a word in capitals | 2332 | 1286.16 ± 0.2% | 531.01 ± 1.4% | 20.84 ± 0.9% | 497.55 ± 0.4% | 36.74 ± 7.1% | 10.46 ± 0.6% | 77.36 ± 1.1% | 1284.86 ± 0.5% | 2.42 | 1.00 | 2.58 | 35.01 |
| class: a number | 8288 | 2248.42 ± 0.5% | 726.75 ± 0.1% | 20.80 ± 3.5% | 1421.19 ± 0.5% | 34.60 ± 11.5% | 0.34 ± 0.7% | 56.65 ± 0.3% | 2246.07 ± 0.5% | 3.09 | 1.00 | 1.58 | 64.99 |
| class: two capitalized words, second text | 5359 | 444.40 ± 0.2% | 446.94 ± 0.6% | 18.34 ± 2.8% | 418.23 ± 0.2% | 29.10 ± 10.4% | 10.61 ± 0.2% | 54.52 ± 1.8% | 441.56 ± 0.9% | 0.99 | 1.01 | 1.06 | 15.27 |
| other: a word between two words | 6104 | 715.50 ± 0.8% | 522.12 ± 0.3% | 17.91 ± 4.1% | 700.51 ± 0.7% | 96.77 ± 12.8% | 7.28 ± 0.2% | 60.89 ± 1.7% | 718.68 ± 5.0% | 1.37 | 1.00 | 1.02 | 7.39 |
| other: a number before a unit, second text | 1481 | 7276.34 ± 1.2% | 962.05 ± 0.4% | 19.42 ± 12.8% | 6406.82 ± 7.8% | 35.01 ± 2.7% | 11.05 ± 1.3% | 59.10 ± 1.1% | 7276.51 ± 0.9% | 7.56 | 1.00 | 1.14 | 207.86 |
| other: a heading's start tag | 110 | 18682.55 ± 0.5% | 652.41 ± 0.5% | 20.72 ± 1.5% | 2052.01 ± 0.4% | 1483.43 ± 3.6% | 10.11 ± 4.3% | 78.48 ± 0.4% | 18687.29 ± 8.9% | 28.64 | 1.00 | 9.10 | 12.59 |
| other: a whole word | 217 | 23897.07 ± 1.8% | 529.21 ± 0.4% | 20.08 ± 2.8% | 22769.35 ± 0.5% | 41.33 ± 1.9% | 9.57 ± 1.4% | 46.34 ± 1.8% | 24056.42 ± 1.7% | 45.16 | 0.99 | 1.05 | 578.23 |
| other: a line's first word, second text | 3716 | 2221.33 ± 5.9% | 517.15 ± 0.6% | 22.04 ± 3.2% | 1712.24 ± 8.3% | 53.46 ± 4.6% | refused | refused | 2226.63 ± 0.6% | 4.30 | 1.00 | 1.30 | 41.55 |
| other: fourteen octets before an x | 87 | 24680.78 ± 2.7% | 193.58 ± 2.4% | 6.46 ± 0.4% | 2767.79 ± 1.2% | 9.02 ± 0.4% | differs | 17.04 ± 16.7% | 24736.43 ± 1.9% | 127.49 | 1.00 | 8.92 | 2736.61 |
| other: a Greek word | 21815 | 436.76 ± 0.7% | 351.98 ± 0.7% | 29.69 ± 1.1% | 265.17 ± 0.8% | 39.34 ± 19.0% | differs | refused | 438.35 ± 0.5% | 1.24 | 1.00 | 1.65 | 11.10 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 26.45 ± 0.2% | 26.41 ± 1.1% | 0.71 ± 0.3% | 16.81 ± 1.2% | 2.34 ± 2.4% | differs | 3.46 ± 16.0% | 26.49 ± 0.2% | 1.00 | 1.00 | 1.57 | 11.30 |
| a UUID | 32895 | 23.16 ± 0.7% | 23.12 ± 2.9% | 0.67 ± 0.6% | 12.84 ± 0.2% | 2.50 ± 1.5% | 0.44 ± 0.3% | 3.17 ± 1.7% | 22.96 ± 0.6% | 1.00 | 1.01 | 1.80 | 9.27 |
| an IPv4 address | 33176 | 33.92 ± 0.2% | 33.89 ± 1.7% | 1.83 ± 0.4% | 23.99 ± 3.3% | 5.70 ± 2.2% | differs | 3.51 ± 1.0% | 33.64 ± 2.9% | 1.00 | 1.01 | 1.41 | 5.95 |
| a date and time | 32954 | 30.97 ± 0.5% | 31.24 ± 2.2% | 1.33 ± 0.8% | 17.63 ± 2.6% | 6.62 ± 8.2% | 0.75 ± 0.3% | 6.02 ± 2.6% | 31.25 ± 0.5% | 0.99 | 0.99 | 1.76 | 4.68 |
| a field path | 32606 | 28.82 ± 1.2% | 28.84 ± 0.1% | 0.93 ± 2.1% | 19.38 ± 0.6% | 2.93 ± 0.4% | differs | 2.33 ± 0.3% | 28.78 ± 2.4% | 1.00 | 1.00 | 1.49 | 9.84 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 8.69 ± 0.4% | 8.76 ± 1.0% | 8.71 ± 2.7% | 10.64 ± 2.1% | 4.80 ± 1.2% | 0.64 ± 0.4% | none | 8.72 ± 2.7% | 0.99 | 1.00 | 0.82 | 1.81 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 189.88 ± 2.8% | 181.48 ± 4.9% | 224.65 ± 3.5% | 79.38 ± 5.3% | 183.17 ± 3.9% | 541.72 ± 4.2% | 3992.62 ± 2.3% | 188.66 ± 2.7% | 1.05 | 1.01 | 2.39 | 1.04 |
| a UUID | 62 | 128.62 ± 0.8% | 128.15 ± 0.8% | 144.08 ± 1.0% | 45.61 ± 12.1% | 89.60 ± 1.3% | 201.32 ± 0.8% | 4125.35 ± 0.4% | 128.30 ± 0.7% | 1.00 | 1.00 | 2.82 | 1.44 |
| an IPv4 address | 29 | 359.64 ± 0.7% | 360.90 ± 1.6% | 507.12 ± 14.2% | 70.66 ± 1.2% | 114.30 ± 3.7% | 328.39 ± 1.8% | 7071.35 ± 0.3% | 360.51 ± 1.0% | 1.00 | 1.00 | 5.09 | 3.15 |
| a date and time | 56 | 266.26 ± 0.1% | 266.88 ± 0.2% | 338.72 ± 1.8% | 68.43 ± 1.2% | 122.98 ± 3.4% | 366.93 ± 3.5% | 4285.78 ± 0.4% | 266.81 ± 0.5% | 1.00 | 1.00 | 3.89 | 2.17 |
| a field path | 39 | 195.37 ± 6.4% | 195.19 ± 3.7% | 232.46 ± 0.7% | 73.54 ± 1.2% | 171.10 ± 3.9% | 593.44 ± 2.1% | 4882.22 ± 0.6% | 195.34 ± 0.4% | 1.00 | 1.00 | 2.66 | 1.14 |
| literal: a word | 7 | 532.43 ± 0.9% | 569.20 ± 0.8% | 1055.23 ± 0.7% | 503.92 ± 19.4% | 580.43 ± 1.5% | 1272.34 ± 10.8% | 24953.46 ± 1.3% | 534.08 ± 0.6% | 0.94 | 1.00 | 1.06 | 0.92 |
| literal: a word that is not there | 8 | 510.98 ± 0.8% | 549.73 ± 0.4% | 988.03 ± 0.5% | 454.63 ± 0.4% | 555.17 ± 2.9% | 1185.69 ± 0.9% | 23740.61 ± 1.1% | 511.20 ± 0.7% | 0.93 | 1.00 | 1.12 | 0.92 |
| literal: one of four words | 26 | 209.39 ± 1.9% | 332.30 ± 1.4% | 457.32 ± 2.6% | 42.18 ± 1.4% | 215.76 ± 2.5% | 448.68 ± 1.4% | 12591.88 ± 3.4% | 209.64 ± 10.9% | 0.63 | 1.00 | 4.96 | 0.97 |
| literal: a word in any case | 11 | 370.94 ± 0.3% | 391.62 ± 0.4% | 572.92 ± 1.3% | 14.55 ± 0.8% | 584.01 ± 3.9% | refused | 19709.24 ± 0.6% | 370.64 ± 0.4% | 0.95 | 1.00 | 25.50 | 0.64 |
| literal: an href attribute | 12 | 299.70 ± 0.7% | 309.75 ± 2.4% | 414.35 ± 0.4% | 36.57 ± 11.2% | 421.87 ± 8.4% | 989.99 ± 1.3% | 19039.98 ± 1.3% | 300.45 ± 0.3% | 0.97 | 1.00 | 8.20 | 0.71 |
| literal: a word, second text | 10 | 468.09 ± 1.2% | 509.86 ± 1.4% | 868.67 ± 0.5% | 411.52 ± 0.4% | 483.25 ± 1.6% | 1020.67 ± 0.7% | 21569.31 ± 2.0% | 469.54 ± 0.7% | 0.92 | 1.00 | 1.14 | 0.97 |
| class: two capitalized words | 23 | 381.93 ± 2.6% | 415.51 ± 2.0% | 618.03 ± 3.0% | 93.96 ± 0.7% | 448.81 ± 1.8% | 957.89 ± 0.5% | 6443.23 ± 0.4% | 380.68 ± 2.2% | 0.92 | 1.00 | 4.06 | 0.85 |
| class: a word that ends in ing | 9 | 454.43 ± 0.9% | 523.97 ± 0.3% | 968.24 ± 0.5% | 114.89 ± 11.5% | 625.02 ± 1.8% | 1466.16 ± 2.7% | 15367.85 ± 0.5% | 455.31 ± 6.7% | 0.87 | 1.00 | 3.96 | 0.73 |
| class: a word in capitals | 16 | 407.10 ± 0.3% | 442.28 ± 0.2% | 757.86 ± 1.0% | 122.78 ± 1.6% | 644.50 ± 1.4% | 1354.35 ± 8.4% | 8471.86 ± 0.4% | 407.16 ± 0.4% | 0.92 | 1.00 | 3.32 | 0.63 |
| class: a number | 6 | 503.78 ± 0.3% | 559.81 ± 4.8% | 1122.27 ± 12.2% | 36.69 ± 5.6% | 1160.37 ± 1.3% | 2324.55 ± 2.0% | 20468.19 ± 0.2% | 506.15 ± 0.4% | 0.90 | 1.00 | 13.73 | 0.43 |
| class: two capitalized words, second text | 23 | 384.31 ± 0.3% | 416.70 ± 2.4% | 622.20 ± 3.8% | 93.24 ± 2.0% | 449.79 ± 3.2% | 945.42 ± 0.7% | 6462.36 ± 0.4% | 384.59 ± 1.1% | 0.92 | 1.00 | 4.12 | 0.85 |
| other: a word between two words | 13 | 460.54 ± 0.3% | 478.13 ± 0.5% | 775.82 ± 7.8% | 120.53 ± 3.6% | 435.56 ± 1.1% | 1011.37 ± 4.3% | 14212.94 ± 0.3% | 461.04 ± 0.7% | 0.96 | 1.00 | 3.82 | 1.06 |
| other: a number before a unit, second text | 15 | 335.41 ± 0.5% | 377.05 ± 0.4% | 570.94 ± 0.4% | 34.13 ± 0.8% | 531.47 ± 1.8% | 1118.50 ± 1.3% | 13379.19 ± 1.2% | 335.32 ± 0.5% | 0.89 | 1.00 | 9.83 | 0.63 |
| other: a heading's start tag | 13 | 309.40 ± 0.3% | 315.95 ± 0.2% | 426.06 ± 2.6% | 35.32 ± 2.0% | 519.09 ± 1.4% | 1074.14 ± 0.7% | 16178.07 ± 0.4% | 309.60 ± 4.2% | 0.98 | 1.00 | 8.76 | 0.60 |
| other: a whole word | 11 | 468.44 ± 4.0% | 494.10 ± 14.5% | 823.36 ± 0.5% | 112.19 ± 1.7% | 504.19 ± 1.2% | 1046.28 ± 0.7% | 21578.74 ± 2.2% | 468.88 ± 13.7% | 0.95 | 1.00 | 4.18 | 0.93 |
| other: a line's first word, second text | 17 | 432.19 ± 0.3% | 463.59 ± 2.4% | 777.29 ± 9.5% | 113.00 ± 2.5% | 587.45 ± 1.2% | refused | refused | 432.70 ± 1.9% | 0.93 | 1.00 | 3.82 | 0.74 |
| other: fourteen octets before an x | 16 | 78.21 ± 3.9% | 108.16 ± 10.5% | 123.72 ± 2.4% | 14.22 ± 4.0% | 394.50 ± 3.6% | 447.51 ± 2.8% | 12171.83 ± 2.3% | 77.55 ± 11.8% | 0.72 | 1.01 | 5.50 | 0.20 |
| other: a Greek word | 8 | 350.34 ± 0.3% | 479.83 ± 3.4% | 921.56 ± 0.5% | 46.54 ± 1.7% | 1128.31 ± 4.3% | 2162.70 ± 0.8% | refused | 350.54 ± 0.5% | 0.73 | 1.00 | 7.53 | 0.31 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 40036.26 ± 1.5% | not timed | not timed | 26978.84 ± 1.2% | 1764.23 ± 30.6% | not timed | not timed | 40089.04 ± 1.2% | | 1.00 | 1.48 | 22.69 |
| 01-literal/sherlock-casei-en | 522 | 34691.42 ± 0.6% | not timed | not timed | 7039.20 ± 0.4% | 28.09 ± 1.0% | not timed | not timed | 34140.05 ± 3.7% | | 1.02 | 4.93 | 1235.03 |
| 01-literal/sherlock-ru | 724 | 39791.63 ± 0.6% | not timed | not timed | 27979.90 ± 0.4% | 1067.55 ± 4.1% | not timed | not timed | 39990.65 ± 1.0% | | 1.00 | 1.42 | 37.27 |
| 01-literal/sherlock-casei-ru | 746 | 9311.25 ± 0.8% | not timed | not timed | 5500.53 ± 1.8% | 30.36 ± 8.8% | not timed | not timed | 9412.31 ± 0.2% | | 0.99 | 1.69 | 306.68 |
| 01-literal/sherlock-zh | 30 | 45265.75 ± 1.5% | not timed | not timed | 36798.96 ± 0.8% | 1265.27 ± 0.4% | not timed | not timed | 45263.83 ± 1.2% | | 1.00 | 1.23 | 35.78 |
| 02-literal-alternate/sherlock-en | 714 | 10243.72 ± 7.0% | not timed | not timed | 8905.36 ± 0.7% | 14.19 ± 5.5% | not timed | not timed | 10257.30 ± 0.7% | | 1.00 | 1.15 | 721.98 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2010.24 ± 1.9% | not timed | not timed | 1818.53 ± 1.0% | 9.49 ± 1.1% | not timed | not timed | 2051.56 ± 1.2% | | 0.98 | 1.11 | 211.85 |
| 02-literal-alternate/sherlock-ru | 899 | 7875.14 ± 0.4% | not timed | not timed | 4096.27 ± 0.2% | 19.64 ± 3.8% | not timed | not timed | 7918.13 ± 1.6% | | 0.99 | 1.92 | 401.07 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2011.61 ± 0.8% | not timed | not timed | 1048.77 ± 0.2% | 8.51 ± 8.6% | not timed | not timed | 2043.17 ± 1.6% | | 0.98 | 1.92 | 236.37 |
| 02-literal-alternate/sherlock-zh | 207 | 14327.50 ± 0.7% | not timed | not timed | 10413.34 ± 0.3% | 26.84 ± 2.9% | not timed | not timed | 14345.99 ± 0.5% | | 1.00 | 1.38 | 533.76 |
| 03-date/ascii | 111817 | 110.46 ± 1.4% | not timed | not timed | 84.63 ± 1.0% | 0.17 ± 1.1% | not timed | not timed | 110.59 ± 1.2% | | 1.00 | 1.31 | 646.39 |
| 04-ruff-noqa/real | 84 | 437.08 ± 0.6% | not timed | not timed | 427.93 ± 0.1% | 15.91 ± 1.5% | not timed | not timed | 436.59 ± 0.8% | | 1.00 | 1.02 | 27.47 |
| 04-ruff-noqa/tweaked | 44 | 737.70 ± 0.2% | not timed | not timed | 419.30 ± 1.5% | 294.82 ± 3.0% | not timed | not timed | 739.88 ± 0.6% | | 1.00 | 1.76 | 2.50 |
| 05-lexer-veryl/single | 124800 | 3.60 ± 2.6% | not timed | not timed | 4.07 ± 1.7% | 0.21 ± 6.1% | not timed | not timed | 3.58 ± 3.3% | | 1.01 | 0.89 | 16.82 |
| 06-cloud-flare-redos/original | 107 | 379.91 ± 2.2% | not timed | not timed | 185.10 ± 6.1% | 20.12 ± 2.9% | not timed | not timed | 379.72 ± 1.9% | | 1.00 | 2.05 | 18.88 |
| 06-cloud-flare-redos/simplified-short | 102 | 355.26 ± 3.1% | not timed | not timed | 192.44 ± 0.3% | 21.81 ± 6.8% | not timed | not timed | 362.62 ± 11.4% | | 0.98 | 1.85 | 16.29 |
| 06-cloud-flare-redos/simplified-long | 10000 | 511.70 ± 0.1% | not timed | not timed | 211.67 ± 11.5% | 24.08 ± 0.3% | not timed | not timed | 511.78 ± 1.6% | | 1.00 | 2.42 | 21.25 |
| 07-unicode-character-data/parse-line | 558784 | 206.88 ± 0.3% | not timed | not timed | 161.44 ± 0.8% | 35.09 ± 1.5% | not timed | not timed | 205.94 ± 0.3% | | 1.00 | 1.28 | 5.90 |
| 08-words/all-english | 56691 | 106.41 ± 0.5% | not timed | not timed | 74.04 ± 1.0% | 10.28 ± 4.2% | not timed | not timed | 105.13 ± 0.2% | | 1.01 | 1.44 | 10.35 |
| 08-words/long-english | 839 | 535.18 ± 0.3% | not timed | not timed | 513.32 ± 0.9% | 26.69 ± 9.3% | not timed | not timed | 537.18 ± 0.2% | | 1.00 | 1.04 | 20.05 |
| 09-aws-keys/full | 0 | 949.62 ± 1.1% | not timed | not timed | 449.98 ± 1.4% | 54.53 ± 1.3% | not timed | not timed | 947.73 ± 2.5% | | 1.00 | 2.11 | 17.41 |
| 09-aws-keys/quick | 0 | 983.73 ± 12.6% | not timed | not timed | 799.45 ± 0.4% | 331.50 ± 16.6% | not timed | not timed | 982.07 ± 1.2% | | 1.00 | 1.23 | 2.97 |
| 10-bounded-repeat/letters-en | 1833 | 485.71 ± 0.3% | not timed | not timed | 431.59 ± 0.3% | 16.87 ± 1.0% | not timed | not timed | 486.31 ± 0.6% | | 1.00 | 1.13 | 28.79 |
| 10-bounded-repeat/letters-ru | 3475 | 431.42 ± 0.4% | not timed | not timed | 406.14 ± 0.4% | 19.34 ± 23.9% | not timed | not timed | 431.36 ± 0.2% | | 1.00 | 1.06 | 22.30 |
| 10-bounded-repeat/context | 53 | 86.88 ± 2.8% | not timed | not timed | 55.47 ± 0.3% | 16.95 ± 0.8% | not timed | not timed | 86.68 ± 6.9% | | 1.00 | 1.57 | 5.13 |
| 10-bounded-repeat/capitals | 11 | 559.83 ± 8.4% | not timed | not timed | 533.85 ± 0.1% | 30.93 ± 0.5% | not timed | not timed | 559.48 ± 7.8% | | 1.00 | 1.05 | 18.10 |
| 11-unstructured-to-json/extract | 600 | 60.45 ± 0.6% | not timed | not timed | 62.49 ± 1.1% | 40.68 ± 0.8% | not timed | not timed | 60.59 ± 0.4% | | 1.00 | 0.97 | 1.49 |
| 12-dictionary/single | 1 | 460.20 ± 2.5% | not timed | not timed | 441.44 ± 1.2% | 0.33 ± 5.4% | not timed | not timed | 465.19 ± 1.8% | | 0.99 | 1.04 | 1384.29 |
| 14-quadratic/1x | 100 | 21.88 ± 1.6% | not timed | not timed | 9.04 ± 3.7% | 0.81 ± 1.8% | not timed | not timed | 21.93 ± 5.9% | | 1.00 | 2.42 | 27.09 |
| 14-quadratic/2x | 200 | 19.83 ± 0.6% | not timed | not timed | 4.92 ± 0.9% | 0.43 ± 1.0% | not timed | not timed | 19.84 ± 30.7% | | 1.00 | 4.03 | 45.91 |
| 14-quadratic/10x | 1000 | 11.57 ± 0.5% | not timed | not timed | 1.05 ± 0.3% | 0.09 ± 18.3% | not timed | not timed | 11.60 ± 1.0% | | 1.00 | 11.00 | 129.46 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 0.96 ± 0.3% | not timed | not timed | 0.39 ± 0.8% | 0.48 ± 3.0% | not timed | not timed | 0.95 ± 10.0% | | 1.00 | 2.46 | 1.98 |
| 04-ruff-noqa/compile-real | 1 | 95.46 ± 11.5% | not timed | not timed | 12.63 ± 1.6% | 124.77 ± 1.8% | not timed | not timed | 95.94 ± 1.8% | | 0.99 | 7.56 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 11.87 ± 1.4% | not timed | not timed | 2.35 ± 0.9% | 5.94 ± 1.9% | not timed | not timed | 11.89 ± 10.2% | | 1.00 | 5.05 | 2.00 |
| 07-unicode-character-data/compile | 1 | 103.82 ± 27.1% | not timed | not timed | 24.01 ± 16.1% | 33.33 ± 1.5% | not timed | not timed | 104.28 ± 1.2% | | 1.00 | 4.32 | 3.11 |
| 09-aws-keys/compile-full | 1 | 42.44 ± 5.0% | not timed | not timed | 7.39 ± 1.2% | 20.41 ± 3.4% | not timed | not timed | 42.33 ± 16.3% | | 1.00 | 5.74 | 2.08 |
| 09-aws-keys/compile-quick | 1 | 152.13 ± 2.2% | not timed | not timed | 44.06 ± 0.7% | 118.90 ± 4.9% | not timed | not timed | 153.18 ± 1.9% | | 0.99 | 3.45 | 1.28 |
| 10-bounded-repeat/compile-context | 1 | 48.46 ± 11.0% | not timed | not timed | 11.55 ± 32.1% | 15.18 ± 6.2% | not timed | not timed | 48.70 ± 0.2% | | 1.00 | 4.20 | 3.19 |
| 10-bounded-repeat/compile-capitals | 1 | 66.78 ± 3.3% | not timed | not timed | 8.81 ± 0.6% | 22.47 ± 2.9% | not timed | not timed | 67.43 ± 22.3% | | 0.99 | 7.58 | 2.97 |
| 11-unstructured-to-json/compile | 1 | 156.63 ± 1.5% | not timed | not timed | 35.79 ± 1.6% | 60.39 ± 3.5% | not timed | not timed | 157.89 ± 2.5% | | 0.99 | 4.38 | 2.59 |
| 12-dictionary/compile-single | 1 | 0.28 ± 7.6% | not timed | not timed | 0.07 ± 22.5% | 0.08 ± 18.5% | not timed | not timed | 0.28 ± 2.6% | | 1.00 | 4.17 | 3.45 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 5.44 ± 1.4% | not timed | not timed | 5.60 ± 0.2% | 0.53 ± 13.5% | not timed | not timed | 5.35 ± 1.7% | | 1.02 | 0.97 | 10.27 |
| dictionary/search/english-10 | 690 | 333.90 ± 15.7% | not timed | not timed | 115.05 ± 3.5% | 0.00 ± 0.2% | not timed | not timed | 335.84 ± 20.1% | | 0.99 | 2.90 | 72650.23 |
| dictionary/search/english-15 | 15 | 457.39 ± 1.8% | not timed | not timed | 443.09 ± 3.4% | 0.29 ± 0.3% | not timed | not timed | 460.87 ± 1.6% | | 0.99 | 1.03 | 1553.81 |
| folly/awyer-inn-busted | 1 | 18934.61 ± 0.2% | not timed | not timed | 113.16 ± 3.0% | 37.43 ± 30.2% | not timed | not timed | 18930.22 ± 0.2% | | 1.00 | 167.33 | 505.84 |
| folly/literal-never-match-rare | 0 | 54778.97 ± 1.6% | not timed | not timed | 40205.49 ± 37.6% | 53968.58 ± 1.0% | not timed | not timed | 54209.50 ± 3.5% | | 1.01 | 1.36 | 1.02 |
| folly/literal-never-match-frequent | 0 | 20341.98 ± 3.2% | not timed | not timed | 39627.39 ± 1.2% | 2086.92 ± 0.2% | not timed | not timed | 20353.84 ± 0.4% | | 1.00 | 0.51 | 9.75 |
| folly/literal-never-match-tricksy | 1 | 22293.49 ± 0.2% | not timed | not timed | 4729.88 ± 2.2% | 1505.07 ± 0.7% | not timed | not timed | 22246.81 ± 0.8% | | 1.00 | 4.71 | 14.81 |
| grep/every-line | 239963 | 1206.45 ± 0.2% | not timed | not timed | 793.21 ± 0.5% | 296.93 ± 33.8% | not timed | not timed | 1197.73 ± 2.6% | | 1.01 | 1.52 | 4.06 |
| grep/long-words-ascii | 5073 | 490.39 ± 0.4% | not timed | not timed | 414.34 ± 1.4% | 37.81 ± 7.1% | not timed | not timed | 491.49 ± 0.3% | | 1.00 | 1.18 | 12.97 |
| imported/leipzig/twain | 811 | 44589.97 ± 4.4% | not timed | not timed | 36526.89 ± 1.2% | 10121.23 ± 21.2% | not timed | not timed | 44358.60 ± 3.7% | | 1.01 | 1.22 | 4.41 |
| imported/leipzig/twain-insensitive | 965 | 14950.42 ± 4.2% | not timed | not timed | 11169.01 ± 0.4% | 35.35 ± 0.5% | not timed | not timed | 15041.67 ± 0.9% | | 0.99 | 1.34 | 422.91 |
| imported/leipzig/shing | 1540 | 22521.69 ± 2.9% | not timed | not timed | 18719.19 ± 8.2% | 29.83 ± 3.4% | not timed | not timed | 22735.98 ± 2.5% | | 0.99 | 1.20 | 754.98 |
| imported/leipzig/huck-saw | 262 | 20522.14 ± 2.5% | not timed | not timed | 15678.53 ± 1.0% | 27.56 ± 3.8% | not timed | not timed | 20790.32 ± 1.9% | | 0.99 | 1.31 | 744.58 |
| imported/leipzig/word-ending-nn | 262 | 534.16 ± 0.6% | not timed | not timed | 532.31 ± 0.2% | 21.59 ± 3.4% | not timed | not timed | 534.71 ± 0.1% | | 1.00 | 1.00 | 24.74 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 9556.34 ± 0.9% | not timed | not timed | 3143.46 ± 1.4% | 9.66 ± 0.9% | not timed | not timed | 9567.71 ± 0.9% | | 1.00 | 3.04 | 989.50 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 16907.16 ± 8.3% | not timed | not timed | 14103.23 ± 5.3% | 15.09 ± 4.1% | not timed | not timed | 16579.58 ± 5.8% | | 1.02 | 1.20 | 1120.43 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4876.29 ± 0.8% | not timed | not timed | 704.12 ± 0.4% | 9.48 ± 1.1% | not timed | not timed | 4913.50 ± 6.1% | | 0.99 | 6.93 | 514.35 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 14468.24 ± 3.4% | not timed | not timed | 530.73 ± 0.2% | 9.74 ± 2.1% | not timed | not timed | 14643.57 ± 4.0% | | 0.99 | 27.26 | 1484.74 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 14046.28 ± 1.0% | not timed | not timed | 532.01 ± 0.2% | 8.39 ± 2.8% | not timed | not timed | 14021.95 ± 1.4% | | 1.00 | 26.40 | 1673.64 |
| imported/leipzig/tom-river | 2 | 10813.08 ± 1.2% | not timed | not timed | 11212.82 ± 21.0% | 26.98 ± 3.3% | not timed | not timed | 10925.46 ± 1.0% | | 0.99 | 0.96 | 400.73 |
| imported/leipzig/ing | 78424 | 526.04 ± 0.6% | not timed | not timed | 493.14 ± 0.6% | 24.31 ± 3.0% | not timed | not timed | 524.20 ± 0.5% | | 1.00 | 1.07 | 21.64 |
| imported/leipzig/ing-whitespace | 55248 | 1548.14 ± 1.1% | not timed | not timed | 1886.15 ± 16.1% | 17.87 ± 2.7% | not timed | not timed | 1555.36 ± 0.7% | | 1.00 | 0.82 | 86.65 |
| imported/leipzig/awyer-inn | 209 | 9051.43 ± 1.3% | not timed | not timed | 11431.26 ± 1.2% | 19.41 ± 0.7% | not timed | not timed | 9105.01 ± 0.5% | | 0.99 | 0.79 | 466.33 |
| imported/leipzig/quotes-bounded | 8886 | 2016.37 ± 0.4% | not timed | not timed | 2845.28 ± 7.3% | 31.61 ± 4.1% | not timed | not timed | 2015.96 ± 0.3% | | 1.00 | 0.71 | 63.78 |
| imported/leipzig/non-ascii-alternate | 2 | 30185.45 ± 23.6% | not timed | not timed | 16518.84 ± 0.3% | 42.73 ± 0.8% | not timed | not timed | 30392.71 ± 3.0% | | 0.99 | 1.83 | 706.36 |
| imported/leipzig/math-symbols | 69 | 2135.51 ± 0.8% | not timed | not timed | 534.28 ± 0.6% | 31.37 ± 0.3% | not timed | not timed | 2133.36 ± 1.4% | | 1.00 | 4.00 | 68.08 |
| imported/leipzig/bounded-strings-ending-z | 0 | 534.80 ± 0.4% | not timed | not timed | 531.73 ± 1.4% | 20.09 ± 2.1% | not timed | not timed | 535.50 ± 0.2% | | 1.00 | 1.01 | 26.62 |
| imported/lh3lh3-reb/uri | 17549 | 755.07 ± 1.2% | not timed | not timed | 895.71 ± 1.1% | 23.76 ± 4.3% | not timed | not timed | 756.42 ± 0.3% | | 1.00 | 0.84 | 31.78 |
| imported/lh3lh3-reb/email | 15057 | 1222.62 ± 1.0% | not timed | not timed | 927.12 ± 0.5% | 25.85 ± 3.3% | not timed | not timed | 1219.22 ± 1.7% | | 1.00 | 1.32 | 47.29 |
| imported/lh3lh3-reb/date | 668 | 981.41 ± 0.5% | not timed | not timed | 821.92 ± 0.1% | 43.81 ± 4.0% | not timed | not timed | 983.26 ± 0.1% | | 1.00 | 1.19 | 22.40 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 634.50 ± 1.4% | not timed | not timed | 373.75 ± 0.1% | 12.73 ± 1.0% | not timed | not timed | 627.52 ± 0.5% | | 1.01 | 1.70 | 49.85 |
| imported/mariomka/email | 92 | 27937.34 ± 2.2% | not timed | not timed | 39002.47 ± 2.7% | 28.23 ± 8.8% | not timed | not timed | 28393.15 ± 3.3% | | 0.98 | 0.72 | 989.55 |
| imported/mariomka/uri | 5301 | 5181.23 ± 0.2% | not timed | not timed | 6543.27 ± 0.4% | 28.44 ± 6.2% | not timed | not timed | 5154.74 ± 10.5% | | 1.01 | 0.79 | 182.20 |
| imported/mariomka/ip | 5 | 2124.39 ± 4.1% | not timed | not timed | 2044.20 ± 1.7% | 17.61 ± 3.0% | not timed | not timed | 2133.68 ± 4.1% | | 1.00 | 1.04 | 120.65 |
| imported/rsc/no-exponential | 0 | 663.02 ± 0.5% | not timed | not timed | 335.75 ± 0.5% | 19.55 ± 3.5% | not timed | not timed | 640.60 ± 22.1% | | 1.04 | 1.97 | 33.91 |
| imported/rsc/literal | 1 | 2042.88 ± 4.9% | not timed | not timed | 1681.55 ± 8.1% | 163.63 ± 17.5% | not timed | not timed | 2041.32 ± 5.4% | | 1.00 | 1.21 | 12.49 |
| imported/rsc/not-literal | 2 | 806.24 ± 1.3% | not timed | not timed | 722.06 ± 0.6% | 41.63 ± 0.5% | not timed | not timed | 814.28 ± 11.6% | | 0.99 | 1.12 | 19.37 |
| imported/rsc/match-class | 1 | 1581.83 ± 1.4% | not timed | not timed | 1486.46 ± 0.4% | 50.09 ± 0.8% | not timed | not timed | 1581.16 ± 1.4% | | 1.00 | 1.06 | 31.58 |
| imported/rsc/match-class-in-range | 1 | 1574.86 ± 2.1% | not timed | not timed | 2667.79 ± 0.6% | 51.76 ± 9.0% | not timed | not timed | 1577.72 ± 6.8% | | 1.00 | 0.59 | 30.43 |
| imported/rsc/match-class-unicode | 1 | 480.96 ± 3.2% | not timed | not timed | 459.41 ± 0.2% | 51.22 ± 0.5% | not timed | not timed | 485.70 ± 0.8% | | 0.99 | 1.05 | 9.39 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1176.18 ± 5.0% | not timed | not timed | 898.71 ± 0.1% | 207.55 ± 22.1% | not timed | not timed | 1177.57 ± 4.2% | | 1.00 | 1.31 | 5.67 |
| imported/rsc/anchored-literal-long-non-match | 0 | 18398.46 ± 0.8% | not timed | not timed | 13451.07 ± 30.3% | 3100.09 ± 0.2% | not timed | not timed | 18406.19 ± 0.3% | | 1.00 | 1.37 | 5.93 |
| imported/rsc/anchored-literal-short-match | 4 | 646.01 ± 0.4% | not timed | not timed | 517.18 ± 5.1% | 83.13 ± 6.0% | not timed | not timed | 644.71 ± 5.2% | | 1.00 | 1.25 | 7.77 |
| imported/rsc/anchored-literal-long-match | 4 | 9569.82 ± 3.7% | not timed | not timed | 7774.56 ± 2.2% | 1192.62 ± 9.9% | not timed | not timed | 9702.90 ± 2.1% | | 0.99 | 1.23 | 8.02 |
| imported/rsc/one-pass-short | 17 | 422.48 ± 1.6% | not timed | not timed | 222.28 ± 0.9% | 26.53 ± 10.6% | not timed | not timed | 446.85 ± 3.5% | | 0.95 | 1.90 | 15.93 |
| imported/rsc/one-pass-short-not | 17 | 261.87 ± 2.1% | not timed | not timed | 230.58 ± 0.3% | 23.84 ± 17.8% | not timed | not timed | 264.95 ± 2.9% | | 0.99 | 1.14 | 10.99 |
| imported/rsc/one-pass-long-prefix | 26 | 367.02 ± 1.2% | not timed | not timed | 284.62 ± 0.8% | 79.11 ± 10.1% | not timed | not timed | 371.58 ± 1.8% | | 0.99 | 1.29 | 4.64 |
| imported/rsc/one-pass-long-prefix-not | 26 | 358.30 ± 0.6% | not timed | not timed | 273.15 ± 0.4% | 62.99 ± 20.8% | not timed | not timed | 378.25 ± 0.7% | | 0.95 | 1.31 | 5.69 |
| imported/rsc/long-needle1 | 31 | 54585.96 ± 0.4% | not timed | not timed | 39705.48 ± 4.5% | 3.32 ± 2.9% | not timed | not timed | 54869.93 ± 1.6% | | 0.99 | 1.37 | 16438.48 |
| imported/rsc/long-needle2 | 31 | 56511.35 ± 0.5% | not timed | not timed | 171.80 ± 0.5% | 3.32 ± 16.2% | not timed | not timed | 56509.58 ± 28.4% | | 1.00 | 328.94 | 17025.67 |
| imported/rsc/easy0-32 | 26 | 1439.72 ± 1.6% | not timed | not timed | 1425.34 ± 2.7% | 127.36 ± 20.4% | not timed | not timed | 1442.59 ± 1.5% | | 1.00 | 1.01 | 11.30 |
| imported/rsc/easy0-1k | 26 | 16715.82 ± 9.8% | not timed | not timed | 15962.18 ± 1.4% | 1865.20 ± 7.9% | not timed | not timed | 16708.32 ± 25.5% | | 1.00 | 1.05 | 8.96 |
| imported/rsc/easy0-32k | 26 | 53637.72 ± 1.3% | not timed | not timed | 38559.05 ± 3.0% | 20720.34 ± 26.5% | not timed | not timed | 53580.03 ± 7.2% | | 1.00 | 1.39 | 2.59 |
| imported/rsc/easy0-1mb | 26 | 55547.30 ± 2.5% | not timed | not timed | 40076.01 ± 1.9% | 54257.35 ± 0.6% | not timed | not timed | 55619.88 ± 1.2% | | 1.00 | 1.39 | 1.02 |
| imported/rsc/easy1-32 | 19 | 678.67 ± 1.0% | not timed | not timed | 647.54 ± 0.5% | 118.89 ± 42.1% | not timed | not timed | 721.57 ± 15.2% | | 0.94 | 1.05 | 5.71 |
| imported/rsc/easy1-1k | 19 | 13755.39 ± 3.9% | not timed | not timed | 13247.09 ± 3.6% | 1883.98 ± 9.7% | not timed | not timed | 14736.57 ± 1.7% | | 0.93 | 1.04 | 7.30 |
| imported/rsc/easy1-32k | 19 | 437336.02 ± 7.9% | not timed | not timed | 415890.79 ± 3.8% | 22646.79 ± 15.5% | not timed | not timed | 464719.80 ± 10.0% | | 0.94 | 1.05 | 19.31 |
| imported/rsc/easy1-1mb | 19 | 13971805.16 ± 1.1% | not timed | not timed | 13318392.38 ± 0.6% | 54234.32 ± 2.1% | not timed | not timed | 14841666.78 ± 0.5% | | 0.94 | 1.05 | 257.62 |
| imported/rsc/medium-32 | 27 | 682.71 ± 1.1% | not timed | not timed | 627.56 ± 0.5% | 59.97 ± 12.4% | not timed | not timed | 683.69 ± 1.1% | | 1.00 | 1.09 | 11.38 |
| imported/rsc/medium-1k | 27 | 12143.09 ± 11.5% | not timed | not timed | 11181.80 ± 0.4% | 58.47 ± 10.6% | not timed | not timed | 12170.69 ± 0.5% | | 1.00 | 1.09 | 207.67 |
| imported/rsc/medium-32k | 27 | 380380.47 ± 8.0% | not timed | not timed | 346001.79 ± 3.7% | 41.65 ± 4.6% | not timed | not timed | 379237.41 ± 0.5% | | 1.00 | 1.10 | 9132.90 |
| imported/rsc/medium-1mb | 27 | 12095126.02 ± 19.0% | not timed | not timed | 11091690.96 ± 0.7% | 41.60 ± 0.2% | not timed | not timed | 12117973.36 ± 0.2% | | 1.00 | 1.09 | 290770.07 |
| imported/rsc/hard-32 | 58 | 373.93 ± 1.6% | not timed | not timed | 340.87 ± 14.8% | 41.33 ± 7.7% | not timed | not timed | 373.70 ± 0.4% | | 1.00 | 1.10 | 9.05 |
| imported/rsc/hard-1k | 27 | 11725.45 ± 0.4% | not timed | not timed | 11196.64 ± 1.1% | 33.44 ± 57.3% | not timed | not timed | 11638.34 ± 0.4% | | 1.01 | 1.05 | 350.65 |
| imported/rsc/hard-32k | 27 | 361785.55 ± 18.8% | not timed | not timed | 348268.12 ± 0.2% | 25.62 ± 0.2% | not timed | not timed | 363569.76 ± 5.5% | | 1.00 | 1.04 | 14122.56 |
| imported/rsc/hard-1mb | 51 | 7464813.28 ± 0.4% | not timed | not timed | 6768879.46 ± 0.6% | 25.73 ± 16.3% | not timed | not timed | 7476845.39 ± 0.5% | | 1.00 | 1.10 | 290128.70 |
| imported/rsc/reallyhard0-32 | 58 | 256.67 ± 2.8% | not timed | not timed | 215.08 ± 0.2% | 41.28 ± 7.5% | not timed | not timed | 257.28 ± 2.8% | | 1.00 | 1.19 | 6.22 |
| imported/rsc/reallyhard0-1k | 27 | 516.26 ± 0.6% | not timed | not timed | 510.39 ± 0.8% | 33.28 ± 10.1% | not timed | not timed | 515.67 ± 0.8% | | 1.00 | 1.01 | 15.51 |
| imported/rsc/reallyhard0-32k | 27 | 530.24 ± 1.2% | not timed | not timed | 532.34 ± 0.4% | 25.54 ± 0.3% | not timed | not timed | 529.15 ± 0.8% | | 1.00 | 1.00 | 20.76 |
| imported/rsc/reallyhard0-1mb | 51 | 533.86 ± 0.1% | not timed | not timed | 531.32 ± 0.7% | 25.67 ± 0.4% | not timed | not timed | 533.81 ± 0.6% | | 1.00 | 1.00 | 20.80 |
| imported/rsc/reallyreallyhard0-32 | 47 | 277.57 ± 4.3% | not timed | not timed | 184.06 ± 0.4% | 50.91 ± 6.6% | not timed | not timed | 279.35 ± 1.8% | | 0.99 | 1.51 | 5.45 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6309.42 ± 29.6% | not timed | not timed | 6413.13 ± 2.2% | 27.76 ± 2.6% | not timed | not timed | 6317.92 ± 2.4% | | 1.00 | 0.98 | 227.25 |
| imported/rsc/reallyreallyhard0-32k | 16 | 45529.58 ± 2.2% | not timed | not timed | 32394.35 ± 2.2% | 20.93 ± 1.0% | not timed | not timed | 45575.04 ± 0.2% | | 1.00 | 1.41 | 2175.62 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 53056.07 ± 0.8% | not timed | not timed | 39279.46 ± 38.9% | 20.90 ± 4.5% | not timed | not timed | 53030.53 ± 1.4% | | 1.00 | 1.35 | 2539.14 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 269.96 ± 3.7% | not timed | not timed | 189.07 ± 0.7% | 50.73 ± 1.7% | not timed | not timed | 270.11 ± 3.5% | | 1.00 | 1.43 | 5.32 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5249.42 ± 3.3% | not timed | not timed | 6609.07 ± 0.6% | 28.25 ± 7.1% | not timed | not timed | 5256.74 ± 0.4% | | 1.00 | 0.79 | 185.79 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 42326.48 ± 27.8% | not timed | not timed | 32898.81 ± 0.6% | 21.02 ± 0.3% | not timed | not timed | 42170.64 ± 0.4% | | 1.00 | 1.29 | 2014.10 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 53345.52 ± 2.0% | not timed | not timed | 39339.80 ± 0.9% | 20.93 ± 0.4% | not timed | not timed | 53217.97 ± 0.9% | | 1.00 | 1.36 | 2548.61 |
| imported/sherlock/name-sherlock | 776 | 37564.51 ± 9.2% | not timed | not timed | 31712.97 ± 0.6% | 9599.65 ± 14.5% | not timed | not timed | 37793.41 ± 1.2% | | 0.99 | 1.18 | 3.91 |
| imported/sherlock/name-holmes | 2766 | 21663.31 ± 2.2% | not timed | not timed | 18381.53 ± 0.7% | 2958.75 ± 10.4% | not timed | not timed | 21781.54 ± 2.7% | | 0.99 | 1.18 | 7.32 |
| imported/sherlock/name-sherlock-holmes | 1365 | 38405.41 ± 3.1% | not timed | not timed | 31851.32 ± 1.3% | 7381.75 ± 16.8% | not timed | not timed | 38502.05 ± 0.8% | | 1.00 | 1.21 | 5.20 |
| imported/sherlock/name-sherlock-casei | 816 | 34702.53 ± 1.1% | not timed | not timed | 9458.97 ± 0.3% | 28.37 ± 1.0% | not timed | not timed | 34636.37 ± 1.4% | | 1.00 | 3.67 | 1223.00 |
| imported/sherlock/name-holmes-casei | 2802 | 18432.92 ± 0.3% | not timed | not timed | 5908.43 ± 1.4% | 35.40 ± 0.4% | not timed | not timed | 18369.99 ± 2.5% | | 1.00 | 3.12 | 520.66 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 29736.79 ± 3.0% | not timed | not timed | 9056.47 ± 0.3% | 28.36 ± 0.7% | not timed | not timed | 29816.57 ± 1.0% | | 1.00 | 3.28 | 1048.60 |
| imported/sherlock/name-whitespace | 1461 | 21479.95 ± 2.3% | not timed | not timed | 22434.30 ± 0.9% | 6016.31 ± 22.0% | not timed | not timed | 21734.59 ± 10.6% | | 0.99 | 0.96 | 3.57 |
| imported/sherlock/name-alt1 | 1142 | 20796.43 ± 23.8% | not timed | not timed | 22760.07 ± 12.3% | 3754.64 ± 30.5% | not timed | not timed | 20820.55 ± 1.7% | | 1.00 | 0.91 | 5.54 |
| imported/sherlock/name-alt2 | 3542 | 12233.35 ± 0.6% | not timed | not timed | 7766.62 ± 0.5% | 27.20 ± 1.1% | not timed | not timed | 12345.67 ± 0.6% | | 0.99 | 1.58 | 449.77 |
| imported/sherlock/name-alt3 | 4507 | 8517.98 ± 2.6% | not timed | not timed | 6949.32 ± 1.6% | 8.69 ± 3.6% | not timed | not timed | 8532.11 ± 0.8% | | 1.00 | 1.23 | 980.26 |
| imported/sherlock/name-alt3-casei | 4593 | 1585.38 ± 0.1% | not timed | not timed | 1086.10 ± 10.0% | 5.68 ± 0.6% | not timed | not timed | 1587.33 ± 15.9% | | 1.00 | 1.46 | 279.05 |
| imported/sherlock/name-alt4 | 3686 | 7195.48 ± 0.6% | not timed | not timed | 5922.91 ± 0.7% | 26.94 ± 25.0% | not timed | not timed | 7196.75 ± 0.1% | | 1.00 | 1.21 | 267.12 |
| imported/sherlock/name-alt4-casei | 4254 | 3166.26 ± 0.2% | not timed | not timed | 3148.40 ± 5.2% | 16.63 ± 1.5% | not timed | not timed | 3167.96 ± 1.1% | | 1.00 | 1.01 | 190.43 |
| imported/sherlock/name-alt5 | 4028 | 10293.90 ± 0.7% | not timed | not timed | 7400.39 ± 0.5% | 18.80 ± 2.1% | not timed | not timed | 10546.35 ± 1.8% | | 0.98 | 1.39 | 547.50 |
| imported/sherlock/name-alt5-casei | 4104 | 4820.36 ± 2.5% | not timed | not timed | 2356.03 ± 1.0% | 12.25 ± 18.3% | not timed | not timed | 4832.00 ± 12.1% | | 1.00 | 2.05 | 393.52 |
| imported/sherlock/no-match-uncommon | 0 | 54446.27 ± 0.5% | not timed | not timed | 49245.94 ± 7.3% | 44700.84 ± 0.4% | not timed | not timed | 54851.32 ± 0.3% | | 0.99 | 1.11 | 1.22 |
| imported/sherlock/no-match-common | 0 | 51762.73 ± 2.0% | not timed | not timed | 49507.22 ± 11.0% | 1577.03 ± 20.6% | not timed | not timed | 52152.39 ± 0.8% | | 0.99 | 1.05 | 32.82 |
| imported/sherlock/no-match-really-common | 0 | 41354.70 ± 1.7% | not timed | not timed | 30677.37 ± 24.5% | 1577.77 ± 0.1% | not timed | not timed | 41241.01 ± 1.1% | | 1.00 | 1.35 | 26.21 |
| imported/sherlock/the-lower | 21654 | 2448.56 ± 1.1% | not timed | not timed | 2194.63 ± 1.4% | 227.58 ± 16.8% | not timed | not timed | 2439.79 ± 8.8% | | 1.00 | 1.12 | 10.76 |
| imported/sherlock/the-upper | 2223 | 17252.78 ± 1.3% | not timed | not timed | 18993.07 ± 0.7% | 2465.61 ± 3.4% | not timed | not timed | 17276.81 ± 8.2% | | 1.00 | 0.91 | 7.00 |
| imported/sherlock/the-casei | 23961 | 2317.29 ± 0.9% | not timed | not timed | 1132.13 ± 0.7% | 32.41 ± 23.2% | not timed | not timed | 2308.41 ± 3.0% | | 1.00 | 2.05 | 71.50 |
| imported/sherlock/everything-greedy | 581881 | 244.99 ± 4.1% | not timed | not timed | 144.35 ± 2.5% | 24.24 ± 22.1% | not timed | not timed | 244.83 ± 0.6% | | 1.00 | 1.70 | 10.11 |
| imported/sherlock/everything-greedy-nl | 594933 | 446.93 ± 0.2% | not timed | not timed | 186.70 ± 0.5% | 27.09 ± 1.2% | not timed | not timed | 447.21 ± 0.6% | | 1.00 | 2.39 | 16.50 |
| imported/sherlock/letters | 447175 | 52.65 ± 7.7% | not timed | not timed | 29.62 ± 32.0% | 4.50 ± 21.6% | not timed | not timed | 52.74 ± 0.4% | | 1.00 | 1.78 | 11.70 |
| imported/sherlock/letters-upper | 14180 | 380.30 ± 0.9% | not timed | not timed | 322.28 ± 5.7% | 24.24 ± 18.7% | not timed | not timed | 385.23 ± 0.2% | | 0.99 | 1.18 | 15.69 |
| imported/sherlock/letters-lower | 432995 | 53.52 ± 0.3% | not timed | not timed | 30.89 ± 0.4% | 4.85 ± 20.3% | not timed | not timed | 53.60 ± 1.0% | | 1.00 | 1.73 | 11.03 |
| imported/sherlock/words | 447639 | 91.40 ± 18.0% | not timed | not timed | 72.64 ± 0.3% | 11.39 ± 31.9% | not timed | not timed | 92.10 ± 0.7% | | 0.99 | 1.26 | 8.03 |
| imported/sherlock/before-holmes | 4073 | 9815.94 ± 12.2% | not timed | not timed | 9863.98 ± 2.7% | 20.31 ± 0.5% | not timed | not timed | 9875.42 ± 0.8% | | 0.99 | 1.00 | 483.20 |
| imported/sherlock/before-after-holmes | 2593 | 9411.77 ± 0.8% | not timed | not timed | 10898.87 ± 0.5% | 20.18 ± 0.3% | not timed | not timed | 9356.75 ± 1.2% | | 1.01 | 0.86 | 466.36 |
| imported/sherlock/holmes-cochar-watson | 150 | 7416.67 ± 9.6% | not timed | not timed | 5950.45 ± 0.6% | 27.00 ± 2.1% | not timed | not timed | 7368.25 ± 0.9% | | 1.01 | 1.25 | 274.74 |
| imported/sherlock/holmes-coword-watson | 14309 | 1117.87 ± 6.4% | not timed | not timed | 1077.09 ± 0.2% | 5.89 ± 0.3% | not timed | not timed | 1118.50 ± 0.4% | | 1.00 | 1.04 | 189.69 |
| imported/sherlock/quotes | 14437 | 1247.55 ± 1.3% | not timed | not timed | 1552.39 ± 0.9% | 29.26 ± 0.7% | not timed | not timed | 1244.91 ± 2.0% | | 1.00 | 0.80 | 42.64 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 26360.63 ± 2.6% | not timed | not timed | 25052.38 ± 3.5% | 31.75 ± 2.6% | not timed | not timed | 25565.38 ± 14.7% | | 1.03 | 1.05 | 830.28 |
| imported/sherlock/word-ending-n | 35297 | 403.60 ± 1.6% | not timed | not timed | 352.85 ± 1.7% | 20.32 ± 16.4% | not timed | not timed | 400.80 ± 1.6% | | 1.01 | 1.14 | 19.86 |
| imported/sherlock/repeated-class-negation | 2130 | 10833.47 ± 0.5% | not timed | not timed | 11774.51 ± 1.8% | 9.80 ± 0.2% | not timed | not timed | 10879.12 ± 0.7% | | 1.00 | 0.92 | 1105.56 |
| imported/sherlock/ing-suffix | 20547 | 483.58 ± 2.2% | not timed | not timed | 446.87 ± 0.6% | 24.57 ± 1.0% | not timed | not timed | 485.96 ± 0.4% | | 1.00 | 1.08 | 19.68 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1333.00 ± 2.9% | not timed | not timed | 1925.48 ± 1.4% | 17.80 ± 54.2% | not timed | not timed | 1331.93 ± 0.4% | | 1.00 | 0.69 | 74.88 |
| opt/accelerate/whole-line | 239963 | 434.94 ± 0.8% | not timed | not timed | 327.58 ± 0.1% | 75.42 ± 17.6% | not timed | not timed | 437.42 ± 0.8% | | 0.99 | 1.33 | 5.77 |
| opt/accelerate/non-dna | 16745 | 384.35 ± 0.8% | not timed | not timed | 369.75 ± 6.8% | 25.64 ± 19.7% | not timed | not timed | 384.78 ± 0.9% | | 1.00 | 1.04 | 14.99 |
| opt/backtrack/words-english | 40536 | 97.19 ± 2.9% | not timed | not timed | 83.25 ± 8.4% | 16.51 ± 6.3% | not timed | not timed | 98.03 ± 5.7% | | 0.99 | 1.17 | 5.89 |
| opt/fixed-length/too-small-ascii | 0 | 962.77 ± 1.7% | not timed | not timed | 621.16 ± 0.5% | 99.57 ± 1.1% | not timed | not timed | 962.87 ± 0.4% | | 1.00 | 1.55 | 9.67 |
| opt/fixed-length/too-big-ascii | 0 | 7951.72 ± 0.2% | not timed | not timed | 4898.62 ± 14.7% | 114.55 ± 1.4% | not timed | not timed | 7947.10 ± 8.8% | | 1.00 | 1.62 | 69.42 |
| opt/fixed-length/go33484-1 | 0 | 1528010.51 ± 0.2% | not timed | not timed | 944926.10 ± 0.4% | 58989.78 ± 1.7% | not timed | not timed | 1529838.35 ± 0.3% | | 1.00 | 1.62 | 25.90 |
| opt/fixed-length/go33484-2 | 0 | 1530043.22 ± 0.2% | not timed | not timed | 945440.97 ± 2.7% | 23683.95 ± 13.7% | not timed | not timed | 1528770.20 ± 1.5% | | 1.00 | 1.62 | 64.60 |
| opt/fixed-length/go33484-3 | 0 | 152928.48 ± 0.8% | not timed | not timed | 94577.21 ± 0.4% | 744.24 ± 0.7% | not timed | not timed | 152322.74 ± 3.1% | | 1.00 | 1.62 | 205.48 |
| opt/literal-alt/one-pattern | 1 | 507.68 ± 2.0% | not timed | not timed | 483.69 ± 0.2% | 0.31 ± 2.8% | not timed | not timed | 506.27 ± 1.9% | | 1.00 | 1.05 | 1639.96 |
| opt/onepass/fn-predicate | 916 | 321.56 ± 1.2% | not timed | not timed | 327.70 ± 0.2% | 159.54 ± 34.4% | not timed | not timed | 324.17 ± 1.3% | | 0.99 | 0.98 | 2.02 |
| opt/onepass/first-three-words-english | 35128 | 128.59 ± 11.1% | not timed | not timed | 190.12 ± 1.2% | 62.85 ± 11.6% | not timed | not timed | 130.62 ± 1.0% | | 0.98 | 0.68 | 2.05 |
| opt/prefilter/literal-english | 1 | 54123.02 ± 1.9% | not timed | not timed | 39605.63 ± 1.1% | 19182.68 ± 2.9% | not timed | not timed | 54175.78 ± 0.7% | | 1.00 | 1.37 | 2.82 |
| opt/prefilter/literal-casei-english | 1 | 34007.92 ± 9.0% | not timed | not timed | 11889.67 ± 2.8% | 28.04 ± 1.4% | not timed | not timed | 34140.39 ± 7.0% | | 1.00 | 2.86 | 1212.64 |
| opt/prefilter/literal-russian | 1 | 54336.54 ± 2.3% | not timed | not timed | 39648.31 ± 1.1% | 1583.34 ± 0.4% | not timed | not timed | 54585.90 ± 1.2% | | 1.00 | 1.37 | 34.32 |
| opt/prefilter/literal-casei-russian | 1 | 22027.87 ± 0.7% | not timed | not timed | 8253.80 ± 2.0% | 30.05 ± 1.2% | not timed | not timed | 22134.57 ± 0.4% | | 1.00 | 2.67 | 732.99 |
| opt/prefilter/rust-functions | 948 | 11599.69 ± 0.6% | not timed | not timed | 10477.75 ± 0.7% | 1479.19 ± 0.6% | not timed | not timed | 11677.96 ± 0.9% | | 0.99 | 1.11 | 7.84 |
| opt/reverse-anchored/word-end | 1 | 29547450.74 ± 3.2% | not timed | not timed | 22622137.60 ± 2.6% | 41.64 ± 0.3% | not timed | not timed | 29532068.85 ± 0.6% | | 1.00 | 1.31 | 709538.88 |
| opt/reverse-inner/holmes | 2593 | 9420.01 ± 1.3% | not timed | not timed | 10939.78 ± 0.6% | 18.58 ± 1.1% | not timed | not timed | 9417.93 ± 1.6% | | 1.00 | 0.86 | 507.08 |
| opt/reverse-inner/email | 47 | 53073.87 ± 3.1% | not timed | not timed | 58086.77 ± 1.4% | 25.42 ± 0.7% | not timed | not timed | 54147.97 ± 2.1% | | 0.98 | 0.91 | 2087.81 |
| opt/reverse-inner/factored-prefix | 3542 | 519.01 ± 0.8% | not timed | not timed | 515.61 ± 0.1% | 10.03 ± 1.2% | not timed | not timed | 520.92 ± 0.6% | | 1.00 | 1.01 | 51.75 |
| opt/reverse-inner/no-quadratic-backward | 0 | 17864.57 ± 0.4% | not timed | not timed | 533.01 ± 0.4% | 64.20 ± 2.9% | not timed | not timed | 17879.12 ± 0.2% | | 1.00 | 33.52 | 278.28 |
| opt/reverse-inner/no-quadratic-forward | 0 | 620.71 ± 5.8% | not timed | not timed | 246.06 ± 1.0% | 20.98 ± 0.4% | not timed | not timed | 622.07 ± 4.8% | | 1.00 | 2.52 | 29.59 |
| opt/reverse-suffix/holmes | 4073 | 9816.43 ± 1.1% | not timed | not timed | 9781.37 ± 23.7% | 18.54 ± 2.5% | not timed | not timed | 9849.84 ± 0.5% | | 1.00 | 1.00 | 529.45 |
| opt/reverse-suffix/no-quadratic | 0 | 17839.96 ± 0.6% | not timed | not timed | 533.21 ± 0.6% | 64.28 ± 0.7% | not timed | not timed | 17803.28 ± 0.5% | | 1.00 | 33.46 | 277.55 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 139.36 ± 1.7% | not timed | not timed | 137.52 ± 0.4% | 12.24 ± 14.4% | not timed | not timed | 139.57 ± 1.1% | | 1.00 | 1.01 | 11.39 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 138.25 ± 1.2% | not timed | not timed | 134.91 ± 0.4% | 13.04 ± 14.5% | not timed | not timed | 139.59 ± 10.5% | | 0.99 | 1.02 | 10.60 |
| reported/i1095-word-repetition/unicode-search | 512 | 150.29 ± 80.4% | not timed | not timed | 0.39 ± 0.5% | 92.30 ± 13.0% | not timed | not timed | 143.10 ± 80.1% | | 1.05 | 388.39 | 1.63 |
| reported/i1095-word-repetition/ascii-search | 256 | 269.05 ± 0.3% | not timed | not timed | 247.23 ± 0.3% | 81.19 ± 1.1% | not timed | not timed | 269.12 ± 0.2% | | 1.00 | 1.09 | 3.31 |
| reported/i13-subset-regex/original-ascii | 4094 | 9547.66 ± 1.2% | not timed | not timed | 3159.47 ± 3.1% | 9.60 ± 1.2% | not timed | not timed | 9538.47 ± 4.0% | | 1.00 | 3.02 | 995.02 |
| reported/i13-subset-regex/original-unicode | 4094 | 9391.14 ± 1.7% | not timed | not timed | 174.07 ± 1.8% | 9.63 ± 0.5% | not timed | not timed | 9474.86 ± 1.4% | | 0.99 | 53.95 | 975.30 |
| reported/i13-subset-regex/big-ascii | 1955 | 8822.61 ± 3.1% | not timed | not timed | 43.75 ± 3.2% | 8.25 ± 0.5% | not timed | not timed | 8910.32 ± 2.2% | | 0.99 | 201.66 | 1068.81 |
| reported/i13-subset-regex/big-unicode | 1955 | 8919.87 ± 4.3% | not timed | not timed | 7.78 ± 55.3% | 8.13 ± 1.3% | not timed | not timed | 8965.26 ± 0.7% | | 0.99 | 1146.91 | 1097.24 |
| reported/i13-subset-regex/huge-ascii | 55 | 8372.30 ± 2.0% | not timed | not timed | 7.26 ± 0.7% | 7.26 ± 1.5% | not timed | not timed | 8400.93 ± 1.0% | | 1.00 | 1153.53 | 1153.69 |
| reported/i13-subset-regex/huge-unicode | 55 | 8300.08 ± 6.3% | not timed | not timed | 7.06 ± 0.6% | 7.25 ± 1.0% | not timed | not timed | 8239.13 ± 3.5% | | 1.01 | 1176.14 | 1144.59 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.10 ± 0.8% | not timed | not timed | 6.80 ± 0.7% | 7.26 ± 1.7% | not timed | not timed | 5.00 ± 1.0% | | 1.02 | 0.75 | 0.70 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.10 ± 1.1% | not timed | not timed | 7.07 ± 0.9% | 7.03 ± 1.8% | not timed | not timed | 5.10 ± 0.7% | | 1.00 | 0.72 | 0.73 |
| reported/i787-keywords/ascii | 5674 | 412.96 ± 0.1% | not timed | not timed | 123.04 ± 2.3% | 5.48 ± 0.5% | not timed | not timed | 414.05 ± 0.9% | | 1.00 | 3.36 | 75.30 |
| reported/i787-keywords/opt-ascii | 5674 | 413.94 ± 0.3% | not timed | not timed | 212.79 ± 4.6% | 9.14 ± 0.9% | not timed | not timed | 414.74 ± 0.4% | | 1.00 | 1.95 | 45.30 |
| slow/quadratic-regex-1x | 100 | 6.18 ± 0.8% | not timed | not timed | 4.62 ± 1.1% | 0.04 ± 15.0% | not timed | not timed | 6.18 ± 2.1% | | 1.00 | 1.34 | 147.68 |
| slow/quadratic-regex-2x | 199 | 2.94 ± 0.3% | not timed | not timed | 2.49 ± 0.7% | 0.01 ± 0.7% | not timed | not timed | 2.94 ± 1.2% | | 1.00 | 1.18 | 272.57 |
| slow/quadratic-haystack-1x | 100 | 22.01 ± 8.5% | not timed | not timed | 9.11 ± 0.2% | 0.83 ± 15.1% | not timed | not timed | 22.06 ± 1.1% | | 1.00 | 2.42 | 26.56 |
| slow/quadratic-haystack-2x | 200 | 19.85 ± 0.9% | not timed | not timed | 4.92 ± 0.8% | 0.44 ± 1.8% | not timed | not timed | 19.90 ± 0.3% | | 1.00 | 4.03 | 45.18 |
| unicode/codepoints/any-one | 1112064 | 262.07 ± 17.1% | not timed | not timed | 185.58 ± 0.5% | 16.39 ± 24.9% | not timed | not timed | 262.85 ± 0.7% | | 1.00 | 1.41 | 15.99 |
| unicode/codepoints/any-all | 4382592 | 250.33 ± 0.3% | not timed | not timed | 234.78 ± 0.4% | 98.90 ± 1.0% | not timed | not timed | 250.62 ± 0.2% | | 1.00 | 1.07 | 2.53 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 6.33 ± 0.4% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 534.59 ± 0.2% | not timed | not timed | 531.65 ± 0.6% | 121.78 ± 10.8% | not timed | not timed | 534.74 ± 0.1% | | 1.00 | 1.01 | 4.39 |
| unicode/overlapping-words/ascii | 6156 | 30.69 ± 4.4% | not timed | not timed | 33.55 ± 0.8% | 3.49 ± 2.5% | not timed | not timed | 30.22 ± 2.3% | | 1.02 | 0.91 | 8.80 |
| unicode/overlapping-words/english | 6156 | 11.95 ± 3.5% | not timed | not timed | 2.60 ± 0.2% | 2.15 ± 5.5% | not timed | not timed | 10.67 ± 7.7% | | 1.12 | 4.60 | 5.55 |
| unicode/overlapping-words/russian | 5710 | 6.00 ± 9.7% | not timed | not timed | 2.62 ± 0.9% | 5.41 ± 8.3% | not timed | not timed | 5.38 ± 9.2% | | 1.11 | 2.29 | 1.11 |
| unicode/word/boundary-any-english | 450561 | 106.19 ± 2.6% | not timed | not timed | 72.55 ± 2.2% | 10.24 ± 18.0% | not timed | not timed | 108.37 ± 8.0% | | 0.98 | 1.46 | 10.37 |
| unicode/word/boundary-long-english | 3466 | 531.91 ± 1.3% | not timed | not timed | 519.29 ± 1.1% | 26.23 ± 2.6% | not timed | not timed | 531.45 ± 1.2% | | 1.00 | 1.02 | 20.28 |
| unicode/word/around-holmes-english | 27 | 42275.03 ± 0.4% | not timed | not timed | 38283.50 ± 0.3% | 18.50 ± 5.1% | not timed | not timed | 42418.76 ± 1.1% | | 1.00 | 1.10 | 2285.20 |
| wild/bibleref/long | 874 | 490.41 ± 0.5% | not timed | not timed | 497.73 ± 0.2% | 6.43 ± 1.7% | not timed | not timed | 490.29 ± 0.8% | | 1.00 | 0.99 | 76.21 |
| wild/bibleref/short | 30 | 19.11 ± 2.9% | not timed | not timed | 25.96 ± 12.1% | 12.24 ± 17.8% | not timed | not timed | 19.35 ± 2.2% | | 0.99 | 0.74 | 1.56 |
| wild/bibleref/line | 874 | 396.49 ± 2.1% | not timed | not timed | 206.00 ± 0.5% | 7.42 ± 0.5% | not timed | not timed | 398.45 ± 15.4% | | 1.00 | 1.92 | 53.42 |
| wild/caddy/caddy | 6 | 359.41 ± 1.4% | not timed | not timed | 235.75 ± 1.3% | 61.59 ± 12.2% | not timed | not timed | 360.26 ± 0.8% | | 1.00 | 1.52 | 5.84 |
| wild/dot-star-capture/rust-src-tools | 6 | 1274.22 ± 5.7% | not timed | not timed | 353.33 ± 1.1% | 8.27 ± 37.2% | not timed | not timed | 1276.49 ± 20.0% | | 1.00 | 3.61 | 154.05 |
| wild/ruff/noqa | 84 | 437.00 ± 0.2% | not timed | not timed | 426.84 ± 0.3% | 16.50 ± 3.7% | not timed | not timed | 436.85 ± 0.4% | | 1.00 | 1.02 | 26.48 |
| wild/ruff/unnecessary-coding-comment | 16 | 915.55 ± 0.4% | not timed | not timed | 606.16 ± 10.0% | 112.05 ± 12.5% | not timed | not timed | 915.46 ± 13.5% | | 1.00 | 1.51 | 8.17 |
| wild/ruff/string-quote-prefix | 2972 | 1341.29 ± 0.6% | not timed | not timed | 347.08 ± 1.0% | 308.58 ± 10.2% | not timed | not timed | 1343.49 ± 3.4% | | 1.00 | 3.86 | 4.35 |
| wild/ruff/space-around-operator | 1224378 | 186.38 ± 1.3% | not timed | not timed | 181.93 ± 9.1% | 14.90 ± 2.8% | not timed | not timed | 187.08 ± 1.5% | | 1.00 | 1.02 | 12.51 |
| wild/ruff/shebang | 282 | 889.31 ± 7.9% | not timed | not timed | 319.66 ± 2.3% | 94.86 ± 12.6% | not timed | not timed | 923.86 ± 2.2% | | 0.96 | 2.78 | 9.38 |
| wild/rustsec-cargo-audit/original-unix | 471 | 17811.17 ± 2.0% | not timed | not timed | 19418.42 ± 0.7% | 6404.28 ± 0.7% | not timed | not timed | 17865.53 ± 1.4% | | 1.00 | 0.92 | 2.78 |
| wild/rustsec-cargo-audit/original-windows | 462 | 16569.29 ± 1.7% | not timed | not timed | 18574.15 ± 0.7% | 5953.52 ± 7.4% | not timed | not timed | 16536.56 ± 1.0% | | 1.00 | 0.89 | 2.78 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 17094.98 ± 1.2% | not timed | not timed | 19430.75 ± 0.3% | 6091.07 ± 1.6% | not timed | not timed | 16932.35 ± 2.1% | | 1.01 | 0.88 | 2.81 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 14698.72 ± 0.9% | not timed | not timed | 19490.34 ± 2.8% | 6193.54 ± 0.9% | not timed | not timed | 14375.75 ± 2.6% | | 1.02 | 0.75 | 2.37 |
| wild/url/search | 234965 | 389.83 ± 1.7% | not timed | not timed | 49.85 ± 4.3% | 1.90 ± 0.7% | not timed | not timed | 391.07 ± 1.0% | | 1.00 | 7.82 | 205.60 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.02 ± 22.8% | not timed | not timed | 0.01 ± 1.4% | 0.01 ± 25.5% | not timed | not timed | 0.02 ± 2.4% | | 0.99 | 2.48 | 3.70 |
| dictionary/compile/english-15 | 1 | 0.28 ± 3.2% | not timed | not timed | 0.08 ± 1.4% | 0.10 ± 10.2% | not timed | not timed | 0.28 ± 21.7% | | 1.00 | 3.75 | 2.87 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.18 ± 12.0% | not timed | not timed | 0.02 ± 0.7% | 31.88 ± 10.2% | not timed | not timed | 0.18 ± 0.9% | | 1.00 | 9.15 | 0.0058 |
| reported/i1095-word-repetition/ascii-compile | 1 | 34.15 ± 33.6% | not timed | not timed | 13.63 ± 0.7% | 48.75 ± 38.8% | not timed | not timed | 34.52 ± 2.0% | | 0.99 | 2.51 | 0.70 |
| reported/i787-keywords/compile | 1 | 28.41 ± 1.8% | not timed | not timed | 1.96 ± 0.6% | 15.81 ± 32.8% | not timed | not timed | 27.88 ± 4.3% | | 1.02 | 14.53 | 1.80 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 293.31 ± 5.3% | not timed | not timed | 110.57 ± 0.7% | 482.83 ± 26.7% | not timed | not timed | 297.55 ± 7.1% | | 0.99 | 2.65 | 0.61 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 38.83 ± 3.1% | not timed | not timed | 4.26 ± 1.3% | 38.26 ± 3.9% | not timed | not timed | 39.62 ± 5.9% | | 0.98 | 9.11 | 1.01 |
| unicode/compile/one-letter | 53 | 5.40 ± 23.6% | not timed | not timed | 4.53 ± 0.6% | 53.43 ± 10.4% | not timed | not timed | 5.36 ± 10.2% | | 1.01 | 1.19 | 0.10 |
| unicode/compile/fifty-letters | 1 | 0.83 ± 11.0% | not timed | not timed | 0.10 ± 2.2% | 55.99 ± 16.0% | not timed | not timed | 0.84 ± 4.1% | | 0.99 | 8.06 | 0.0149 |
| unicode/compile/fifty-letters-ascii | 1 | 160.85 ± 5.2% | not timed | not timed | 54.83 ± 0.2% | 176.47 ± 35.7% | not timed | not timed | 160.76 ± 23.1% | | 1.00 | 2.93 | 0.91 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 335.75 ± 9.0% | not timed | not timed | 37.40 ± 0.9% | 557.27 ± 26.1% | not timed | not timed | 343.00 ± 2.4% | | 0.98 | 8.98 | 0.60 |
| unicode/compile/match-every-line-ascii | 4 | 529.53 ± 4.5% | not timed | not timed | 132.10 ± 0.8% | 579.59 ± 32.0% | not timed | not timed | 544.55 ± 4.7% | | 0.97 | 4.01 | 0.91 |
| unicode/compile/negated-class-matches-codepoint | 1 | 272.57 ± 17.3% | not timed | not timed | 41.80 ± 15.0% | 1088.55 ± 4.5% | not timed | not timed | 288.27 ± 6.5% | | 0.95 | 6.52 | 0.25 |
| wild/bibleref/compile | 3 | 4.59 ± 37.9% | not timed | not timed | 1.96 ± 1.0% | 30.00 ± 12.1% | not timed | not timed | 4.81 ± 13.8% | | 0.95 | 2.34 | 0.15 |
| wild/url/compile | 1 | 0.49 ± 13.0% | not timed | not timed | 0.17 ± 22.3% | 0.36 ± 28.2% | not timed | not timed | 0.49 ± 12.8% | | 1.00 | 2.92 | 1.36 |

