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
| literal: a word | 217 | 19262.79 ± 1.0% | 10628.08 ± 0.3% | 29.16 ± 0.4% | 18106.86 ± 1.0% | 9161.77 ± 6.8% | 17.61 ± 0.3% | 86.14 ± 0.2% | 19283.40 ± 1.9% | 1.81 | 1.00 | 1.06 | 2.10 |
| literal: a word that is not there | 0 | 21400.12 ± 2.9% | 9709.25 ± 0.7% | 29.19 ± 0.3% | 19688.10 ± 3.2% | 28679.13 ± 1.4% | 17.41 ± 0.2% | 81.92 ± 0.4% | 21381.24 ± 2.5% | 2.20 | 1.00 | 1.09 | 0.75 |
| literal: one of four words | 661 | 6441.97 ± 0.2% | 1777.17 ± 0.3% | 15.60 ± 0.0% | 3945.22 ± 0.1% | 21.88 ± 0.2% | 5.30 ± 0.2% | 6.70 ± 0.4% | 6437.98 ± 0.5% | 3.62 | 1.00 | 1.63 | 294.46 |
| literal: a word in any case | 217 | 14233.96 ± 0.6% | 1910.42 ± 0.2% | 21.84 ± 0.2% | 3969.88 ± 0.4% | 37.95 ± 1.1% | refused | differs | 14207.19 ± 1.6% | 7.45 | 1.00 | 3.59 | 375.07 |
| literal: an href attribute | 33 | 15592.90 ± 1.3% | 610.61 ± 0.4% | 27.05 ± 0.3% | 17071.03 ± 1.3% | 2253.27 ± 0.4% | 13.36 ± 0.2% | 75.33 ± 0.1% | 15601.35 ± 1.2% | 25.54 | 1.00 | 0.91 | 6.92 |
| literal: a word, second text | 123 | 19885.52 ± 3.2% | 4531.40 ± 0.5% | 28.61 ± 0.3% | 18291.13 ± 1.2% | 7575.90 ± 7.0% | 19.64 ± 0.9% | 68.86 ± 0.5% | 19801.44 ± 0.7% | 4.39 | 1.00 | 1.09 | 2.62 |
| class: two capitalized words | 1331 | 1152.00 ± 0.1% | 601.63 ± 0.4% | 27.17 ± 0.2% | 585.18 ± 0.0% | 40.58 ± 3.9% | 15.00 ± 0.3% | 68.52 ± 0.4% | 1156.08 ± 0.4% | 1.91 | 1.00 | 1.97 | 28.39 |
| class: a word that ends in ing | 3399 | 576.88 ± 0.5% | 575.73 ± 0.3% | 18.68 ± 0.6% | 547.97 ± 0.2% | 29.63 ± 13.1% | 8.24 ± 0.2% | 18.25 ± 0.2% | 576.99 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.47 |
| class: a word in capitals | 2332 | 1536.04 ± 0.3% | 606.51 ± 0.3% | 28.48 ± 0.3% | 572.78 ± 0.1% | 43.52 ± 13.4% | 17.27 ± 0.2% | 83.41 ± 0.6% | 1534.06 ± 0.2% | 2.53 | 1.00 | 2.68 | 35.29 |
| class: a number | 8288 | 2585.15 ± 0.2% | 849.69 ± 0.1% | 28.04 ± 0.3% | 1727.41 ± 0.1% | 42.26 ± 16.6% | 0.55 ± 0.9% | 56.74 ± 0.1% | 2595.53 ± 0.5% | 3.04 | 1.00 | 1.50 | 61.18 |
| class: two capitalized words, second text | 5359 | 521.70 ± 0.1% | 528.70 ± 0.2% | 24.58 ± 0.2% | 485.64 ± 0.1% | 35.41 ± 14.4% | 16.62 ± 0.1% | 63.67 ± 0.1% | 520.89 ± 0.2% | 0.99 | 1.00 | 1.07 | 14.73 |
| other: a word between two words | 6104 | 778.99 ± 0.1% | 599.89 ± 0.2% | 24.60 ± 0.1% | 732.77 ± 0.1% | 111.77 ± 14.4% | 11.33 ± 0.2% | 69.44 ± 0.1% | 779.13 ± 0.2% | 1.30 | 1.00 | 1.06 | 6.97 |
| other: a number before a unit, second text | 1481 | 6185.33 ± 2.2% | 1132.44 ± 0.1% | 27.46 ± 0.3% | 5657.41 ± 0.6% | 40.68 ± 0.3% | 17.70 ± 0.1% | 66.75 ± 0.2% | 6157.82 ± 0.6% | 5.46 | 1.00 | 1.09 | 152.06 |
| other: a heading's start tag | 110 | 13972.99 ± 0.7% | 745.02 ± 0.1% | 28.18 ± 0.4% | 1709.91 ± 0.2% | 1580.05 ± 4.8% | 16.26 ± 14.4% | 88.38 ± 0.3% | 14058.27 ± 1.0% | 18.76 | 0.99 | 8.17 | 8.84 |
| other: a whole word | 217 | 16034.40 ± 2.0% | 601.79 ± 0.5% | 29.05 ± 1.6% | 14469.19 ± 0.7% | 49.47 ± 0.3% | 13.75 ± 0.1% | 55.44 ± 0.2% | 16097.59 ± 1.6% | 26.64 | 1.00 | 1.11 | 324.11 |
| other: a line's first word, second text | 3716 | 2586.13 ± 0.6% | 591.85 ± 0.3% | 30.62 ± 0.3% | 1728.85 ± 0.3% | 62.75 ± 3.4% | refused | refused | 2589.91 ± 1.8% | 4.37 | 1.00 | 1.50 | 41.21 |
| other: fourteen octets before an x | 87 | 21654.82 ± 3.3% | 217.42 ± 0.4% | 7.58 ± 0.1% | 3970.61 ± 1.6% | 10.65 ± 0.2% | differs | 17.63 ± 0.1% | 21745.31 ± 8.2% | 99.60 | 1.00 | 5.45 | 2033.34 |
| other: a Greek word | 21815 | 530.30 ± 0.4% | 424.13 ± 0.4% | 38.76 ± 0.2% | 289.32 ± 0.2% | 44.33 ± 8.8% | differs | refused | 531.06 ± 0.8% | 1.25 | 1.00 | 1.83 | 11.96 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.64 ± 0.2% | 29.69 ± 0.2% | 1.00 ± 0.3% | 19.73 ± 0.7% | 2.77 ± 0.7% | differs | 4.00 ± 0.1% | 29.67 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.70 |
| a UUID | 32895 | 24.46 ± 0.0% | 24.30 ± 0.1% | 0.83 ± 0.2% | 15.13 ± 0.6% | 3.11 ± 0.1% | 0.72 ± 0.3% | 3.61 ± 0.9% | 24.30 ± 0.2% | 1.01 | 1.01 | 1.62 | 7.85 |
| an IPv4 address | 33176 | 39.10 ± 0.2% | 39.06 ± 0.3% | 2.27 ± 0.2% | 28.92 ± 0.7% | 6.65 ± 0.3% | differs | 4.13 ± 0.1% | 39.08 ± 0.3% | 1.00 | 1.00 | 1.35 | 5.88 |
| a date and time | 32954 | 34.43 ± 0.2% | 34.34 ± 0.1% | 1.60 ± 0.3% | 21.21 ± 0.4% | 7.05 ± 0.1% | 1.20 ± 0.2% | 7.04 ± 0.2% | 34.34 ± 0.5% | 1.00 | 1.00 | 1.62 | 4.89 |
| a field path | 32606 | 33.08 ± 0.3% | 33.12 ± 0.2% | 1.13 ± 0.3% | 23.02 ± 0.6% | 3.49 ± 0.7% | differs | 2.89 ± 0.5% | 33.11 ± 0.1% | 1.00 | 1.00 | 1.44 | 9.47 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.10 ± 0.2% | 11.11 ± 0.3% | 11.09 ± 0.2% | 11.46 ± 0.1% | 4.98 ± 0.9% | 0.92 ± 0.3% | none | 11.11 ± 0.4% | 1.00 | 1.00 | 0.97 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 222.38 ± 0.8% | 222.64 ± 1.0% | 269.09 ± 0.8% | 86.24 ± 0.6% | 220.52 ± 0.9% | 473.34 ± 1.7% | 3756.53 ± 0.6% | 223.05 ± 0.8% | 1.00 | 1.00 | 2.58 | 1.01 |
| a UUID | 62 | 154.63 ± 0.5% | 154.50 ± 0.6% | 176.14 ± 1.0% | 46.27 ± 1.1% | 99.15 ± 1.4% | 187.85 ± 2.0% | 4477.61 ± 0.3% | 154.63 ± 0.5% | 1.00 | 1.00 | 3.34 | 1.56 |
| an IPv4 address | 29 | 398.93 ± 0.3% | 400.19 ± 0.3% | 576.65 ± 0.4% | 78.01 ± 0.9% | 131.44 ± 1.1% | 292.50 ± 0.3% | 7633.37 ± 0.2% | 399.29 ± 0.4% | 1.00 | 1.00 | 5.11 | 3.04 |
| a date and time | 56 | 275.83 ± 0.2% | 276.33 ± 0.2% | 349.92 ± 0.3% | 72.70 ± 0.5% | 137.54 ± 1.9% | 320.76 ± 4.3% | 4942.13 ± 0.2% | 275.99 ± 0.3% | 1.00 | 1.00 | 3.79 | 2.01 |
| a field path | 39 | 227.06 ± 1.0% | 227.46 ± 0.9% | 275.26 ± 1.3% | 79.67 ± 2.2% | 203.67 ± 1.0% | 500.07 ± 4.8% | 4822.15 ± 0.5% | 227.03 ± 1.1% | 1.00 | 1.00 | 2.85 | 1.11 |
| literal: a word | 7 | 540.05 ± 0.5% | 575.56 ± 0.5% | 1025.64 ± 0.4% | 518.54 ± 0.4% | 633.33 ± 2.6% | 944.90 ± 1.1% | 29646.52 ± 0.1% | 540.57 ± 0.4% | 0.94 | 1.00 | 1.04 | 0.85 |
| literal: a word that is not there | 8 | 514.88 ± 0.3% | 549.78 ± 0.4% | 954.22 ± 0.5% | 473.54 ± 0.4% | 603.91 ± 1.5% | 891.11 ± 0.5% | 28515.87 ± 0.1% | 514.38 ± 0.4% | 0.94 | 1.00 | 1.09 | 0.85 |
| literal: one of four words | 26 | 221.04 ± 0.5% | 337.41 ± 0.5% | 458.61 ± 0.2% | 49.94 ± 0.9% | 243.23 ± 2.0% | 366.06 ± 0.3% | 15416.98 ± 0.1% | 221.37 ± 0.4% | 0.66 | 1.00 | 4.43 | 0.91 |
| literal: a word in any case | 11 | 415.26 ± 0.2% | 440.22 ± 0.3% | 662.31 ± 0.2% | 15.93 ± 1.5% | 650.13 ± 2.5% | refused | 23309.80 ± 0.1% | 414.79 ± 0.3% | 0.94 | 1.00 | 26.07 | 0.64 |
| literal: an href attribute | 12 | 291.41 ± 0.6% | 300.51 ± 0.2% | 391.35 ± 0.4% | 44.88 ± 1.0% | 501.47 ± 1.8% | 762.36 ± 0.3% | 21584.59 ± 0.1% | 291.56 ± 0.3% | 0.97 | 1.00 | 6.49 | 0.58 |
| literal: a word, second text | 10 | 471.98 ± 0.5% | 510.84 ± 0.0% | 841.36 ± 0.6% | 422.29 ± 1.0% | 542.35 ± 1.8% | 788.89 ± 0.4% | 26525.00 ± 0.1% | 472.19 ± 0.2% | 0.92 | 1.00 | 1.12 | 0.87 |
| class: two capitalized words | 23 | 412.49 ± 0.2% | 443.09 ± 0.4% | 666.41 ± 0.8% | 100.91 ± 1.1% | 503.38 ± 2.8% | 737.83 ± 0.5% | 6344.07 ± 0.1% | 412.73 ± 0.2% | 0.93 | 1.00 | 4.09 | 0.82 |
| class: a word that ends in ing | 9 | 497.09 ± 0.1% | 559.46 ± 0.4% | 1003.23 ± 0.2% | 133.40 ± 0.8% | 758.49 ± 0.9% | 1103.89 ± 0.3% | 15727.49 ± 0.1% | 497.28 ± 0.3% | 0.89 | 1.00 | 3.73 | 0.66 |
| class: a word in capitals | 16 | 465.86 ± 0.2% | 507.81 ± 0.2% | 868.57 ± 0.1% | 136.43 ± 0.9% | 756.66 ± 1.0% | 1018.03 ± 0.5% | 8333.52 ± 0.1% | 465.59 ± 0.3% | 0.92 | 1.00 | 3.41 | 0.62 |
| class: a number | 6 | 583.02 ± 0.1% | 649.93 ± 0.4% | 1316.39 ± 0.1% | 41.72 ± 1.3% | 1405.56 ± 1.9% | 1857.18 ± 1.0% | 22472.99 ± 0.1% | 583.01 ± 0.3% | 0.90 | 1.00 | 13.97 | 0.41 |
| class: two capitalized words, second text | 23 | 412.66 ± 0.5% | 442.79 ± 0.3% | 666.77 ± 0.6% | 101.54 ± 1.1% | 503.12 ± 1.4% | 759.83 ± 0.8% | 6342.74 ± 0.1% | 412.58 ± 0.6% | 0.93 | 1.00 | 4.06 | 0.82 |
| other: a word between two words | 13 | 469.87 ± 0.2% | 485.71 ± 0.2% | 765.93 ± 0.6% | 134.54 ± 0.8% | 505.56 ± 1.0% | 809.46 ± 0.5% | 14567.23 ± 0.1% | 469.69 ± 0.3% | 0.97 | 1.00 | 3.49 | 0.93 |
| other: a number before a unit, second text | 15 | 375.40 ± 0.5% | 414.96 ± 0.7% | 621.36 ± 0.9% | 39.38 ± 1.1% | 639.90 ± 0.4% | 883.78 ± 2.9% | 15161.40 ± 0.1% | 375.60 ± 0.5% | 0.90 | 1.00 | 9.53 | 0.59 |
| other: a heading's start tag | 13 | 306.92 ± 0.9% | 312.94 ± 0.6% | 412.79 ± 0.3% | 44.19 ± 0.6% | 632.92 ± 1.7% | 874.15 ± 0.1% | 17961.49 ± 0.0% | 307.56 ± 0.6% | 0.98 | 1.00 | 6.95 | 0.48 |
| other: a whole word | 11 | 489.17 ± 0.3% | 516.00 ± 0.2% | 849.73 ± 0.3% | 120.34 ± 0.8% | 571.57 ± 1.2% | 826.67 ± 0.8% | 26425.99 ± 0.2% | 489.40 ± 0.1% | 0.95 | 1.00 | 4.06 | 0.86 |
| other: a line's first word, second text | 17 | 477.18 ± 0.5% | 508.05 ± 0.2% | 850.53 ± 0.5% | 130.24 ± 0.3% | 712.46 ± 0.6% | refused | refused | 478.76 ± 0.1% | 0.94 | 1.00 | 3.66 | 0.67 |
| other: fourteen octets before an x | 16 | 100.08 ± 0.9% | 141.72 ± 0.8% | 163.45 ± 0.4% | 15.05 ± 1.7% | 456.45 ± 1.1% | 410.62 ± 0.5% | 12643.16 ± 0.2% | 99.90 ± 0.6% | 0.71 | 1.00 | 6.65 | 0.22 |
| other: a Greek word | 8 | 412.70 ± 0.6% | 551.23 ± 0.5% | 1024.25 ± 0.6% | 59.07 ± 0.8% | 1394.53 ± 2.3% | 1812.04 ± 0.6% | refused | 413.19 ± 0.3% | 0.75 | 1.00 | 6.99 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17182.29 ± 1.8% | not timed | not timed | 16219.80 ± 1.5% | 2121.27 ± 11.4% | not timed | not timed | 17326.11 ± 1.7% | | 0.99 | 1.06 | 8.10 |
| 01-literal/sherlock-casei-en | 522 | 11880.53 ± 0.9% | not timed | not timed | 3591.61 ± 0.2% | 32.52 ± 0.2% | not timed | not timed | 11915.22 ± 1.1% | | 1.00 | 3.31 | 365.36 |
| 01-literal/sherlock-ru | 724 | 17976.80 ± 0.6% | not timed | not timed | 17297.41 ± 0.4% | 1591.37 ± 12.7% | not timed | not timed | 17989.34 ± 0.3% | | 1.00 | 1.04 | 11.30 |
| 01-literal/sherlock-casei-ru | 746 | 6161.32 ± 0.7% | not timed | not timed | 3332.87 ± 0.1% | 31.80 ± 0.2% | not timed | not timed | 6157.85 ± 0.4% | | 1.00 | 1.85 | 193.73 |
| 01-literal/sherlock-zh | 30 | 18386.56 ± 0.5% | not timed | not timed | 18567.84 ± 1.4% | 2552.48 ± 11.6% | not timed | not timed | 18430.32 ± 0.2% | | 1.00 | 0.99 | 7.20 |
| 02-literal-alternate/sherlock-en | 714 | 6119.16 ± 0.9% | not timed | not timed | 3936.65 ± 0.5% | 16.64 ± 0.2% | not timed | not timed | 6116.70 ± 0.2% | | 1.00 | 1.55 | 367.76 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1970.37 ± 0.9% | not timed | not timed | 697.51 ± 0.4% | 11.11 ± 0.5% | not timed | not timed | 1982.20 ± 0.9% | | 0.99 | 2.82 | 177.40 |
| 02-literal-alternate/sherlock-ru | 899 | 5556.55 ± 0.1% | not timed | not timed | 3256.49 ± 0.1% | 22.63 ± 0.2% | not timed | not timed | 5556.11 ± 0.3% | | 1.00 | 1.71 | 245.50 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.01 ± 0.6% | not timed | not timed | 1224.63 ± 0.6% | 9.14 ± 2.0% | not timed | not timed | 2058.43 ± 0.6% | | 1.00 | 1.68 | 224.77 |
| 02-literal-alternate/sherlock-zh | 207 | 7335.21 ± 0.7% | not timed | not timed | 4163.66 ± 0.2% | 31.49 ± 0.1% | not timed | not timed | 7334.60 ± 0.1% | | 1.00 | 1.76 | 232.91 |
| 03-date/ascii | 111817 | 132.71 ± 0.6% | not timed | not timed | 95.90 ± 0.2% | 0.20 ± 6.4% | not timed | not timed | 132.91 ± 1.5% | | 1.00 | 1.38 | 655.17 |
| 04-ruff-noqa/real | 84 | 441.31 ± 0.1% | not timed | not timed | 462.72 ± 0.1% | 18.86 ± 1.3% | not timed | not timed | 441.30 ± 0.3% | | 1.00 | 0.95 | 23.40 |
| 04-ruff-noqa/tweaked | 44 | 834.07 ± 0.1% | not timed | not timed | 459.18 ± 0.0% | 361.81 ± 0.5% | not timed | not timed | 824.01 ± 0.2% | | 1.01 | 1.82 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.48 ± 1.3% | not timed | not timed | 4.99 ± 0.2% | 0.21 ± 2.6% | not timed | not timed | 5.52 ± 0.5% | | 0.99 | 1.10 | 26.57 |
| 06-cloud-flare-redos/original | 107 | 444.76 ± 0.5% | not timed | not timed | 217.05 ± 0.1% | 24.93 ± 0.2% | not timed | not timed | 445.10 ± 0.1% | | 1.00 | 2.05 | 17.84 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.39 ± 0.1% | not timed | not timed | 228.10 ± 0.1% | 26.79 ± 0.1% | not timed | not timed | 447.75 ± 0.1% | | 1.00 | 1.96 | 16.70 |
| 06-cloud-flare-redos/simplified-long | 10000 | 628.22 ± 0.1% | not timed | not timed | 255.24 ± 0.2% | 28.85 ± 0.1% | not timed | not timed | 628.07 ± 0.1% | | 1.00 | 2.46 | 21.77 |
| 07-unicode-character-data/parse-line | 558784 | 238.95 ± 2.6% | not timed | not timed | 170.17 ± 0.1% | 42.71 ± 5.4% | not timed | not timed | 234.93 ± 2.2% | | 1.02 | 1.40 | 5.59 |
| 08-words/all-english | 56691 | 124.84 ± 0.7% | not timed | not timed | 77.24 ± 0.4% | 12.83 ± 12.1% | not timed | not timed | 125.00 ± 0.4% | | 1.00 | 1.62 | 9.73 |
| 08-words/long-english | 839 | 614.92 ± 0.5% | not timed | not timed | 594.32 ± 0.1% | 32.56 ± 0.4% | not timed | not timed | 617.12 ± 0.1% | | 1.00 | 1.03 | 18.88 |
| 09-aws-keys/full | 0 | 998.11 ± 0.1% | not timed | not timed | 463.07 ± 0.1% | 64.60 ± 3.5% | not timed | not timed | 996.87 ± 0.1% | | 1.00 | 2.16 | 15.45 |
| 09-aws-keys/quick | 0 | 966.90 ± 0.2% | not timed | not timed | 983.16 ± 0.2% | 419.29 ± 1.8% | not timed | not timed | 967.78 ± 0.4% | | 1.00 | 0.98 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 578.42 ± 2.3% | not timed | not timed | 515.73 ± 0.5% | 19.48 ± 0.7% | not timed | not timed | 578.56 ± 0.8% | | 1.00 | 1.12 | 29.69 |
| 10-bounded-repeat/letters-ru | 3475 | 506.10 ± 1.0% | not timed | not timed | 479.23 ± 0.6% | 22.10 ± 9.8% | not timed | not timed | 505.74 ± 1.0% | | 1.00 | 1.06 | 22.90 |
| 10-bounded-repeat/context | 53 | 107.43 ± 2.0% | not timed | not timed | 65.94 ± 0.3% | 19.84 ± 0.2% | not timed | not timed | 107.45 ± 2.0% | | 1.00 | 1.63 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 634.67 ± 8.3% | not timed | not timed | 616.80 ± 0.1% | 36.50 ± 0.1% | not timed | not timed | 636.84 ± 8.0% | | 1.00 | 1.03 | 17.39 |
| 11-unstructured-to-json/extract | 600 | 90.23 ± 0.2% | not timed | not timed | 77.69 ± 0.1% | 48.91 ± 0.2% | not timed | not timed | 89.79 ± 0.3% | | 1.00 | 1.16 | 1.84 |
| 12-dictionary/single | 1 | 560.37 ± 1.4% | not timed | not timed | 561.34 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 561.16 ± 1.5% | | 1.00 | 1.00 | 1384.02 |
| 14-quadratic/1x | 100 | 22.12 ± 1.5% | not timed | not timed | 10.07 ± 0.3% | 0.98 ± 3.7% | not timed | not timed | 22.23 ± 1.6% | | 1.00 | 2.20 | 22.59 |
| 14-quadratic/2x | 200 | 19.94 ± 2.4% | not timed | not timed | 5.55 ± 0.3% | 0.53 ± 0.9% | not timed | not timed | 19.87 ± 0.6% | | 1.00 | 3.59 | 37.41 |
| 14-quadratic/10x | 1000 | 12.40 ± 0.4% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.8% | not timed | not timed | 12.37 ± 0.4% | | 1.00 | 10.22 | 107.21 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 0.6% | not timed | not timed | 0.34 ± 0.3% | 0.54 ± 1.6% | not timed | not timed | 1.11 ± 0.6% | | 1.00 | 3.24 | 2.04 |
| 04-ruff-noqa/compile-real | 1 | 104.30 ± 2.1% | not timed | not timed | 13.92 ± 0.5% | 137.67 ± 15.9% | not timed | not timed | 104.04 ± 1.0% | | 1.00 | 7.49 | 0.76 |
| 05-lexer-veryl/compile-single | 1 | 14.57 ± 1.7% | not timed | not timed | 2.51 ± 0.8% | 6.38 ± 1.7% | not timed | not timed | 14.58 ± 2.2% | | 1.00 | 5.79 | 2.28 |
| 07-unicode-character-data/compile | 1 | 117.59 ± 1.3% | not timed | not timed | 25.89 ± 0.6% | 35.25 ± 3.6% | not timed | not timed | 117.38 ± 1.5% | | 1.00 | 4.54 | 3.34 |
| 09-aws-keys/compile-full | 1 | 54.23 ± 1.2% | not timed | not timed | 8.27 ± 0.6% | 23.08 ± 1.9% | not timed | not timed | 54.28 ± 1.2% | | 1.00 | 6.56 | 2.35 |
| 09-aws-keys/compile-quick | 1 | 183.86 ± 0.9% | not timed | not timed | 47.58 ± 0.2% | 133.02 ± 4.5% | not timed | not timed | 182.12 ± 0.9% | | 1.01 | 3.86 | 1.38 |
| 10-bounded-repeat/compile-context | 1 | 64.12 ± 1.2% | not timed | not timed | 11.21 ± 0.4% | 15.89 ± 2.1% | not timed | not timed | 63.69 ± 2.4% | | 1.01 | 5.72 | 4.04 |
| 10-bounded-repeat/compile-capitals | 1 | 78.48 ± 1.3% | not timed | not timed | 8.16 ± 0.2% | 23.60 ± 2.2% | not timed | not timed | 77.99 ± 1.1% | | 1.01 | 9.62 | 3.32 |
| 11-unstructured-to-json/compile | 1 | 181.23 ± 1.9% | not timed | not timed | 40.22 ± 0.6% | 67.26 ± 2.1% | not timed | not timed | 179.49 ± 0.8% | | 1.01 | 4.51 | 2.69 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.2% | not timed | not timed | 0.07 ± 1.1% | 0.10 ± 13.8% | not timed | not timed | 0.35 ± 0.5% | | 0.99 | 5.02 | 3.52 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.60 ± 5.6% | not timed | not timed | 6.49 ± 0.1% | 0.56 ± 20.8% | not timed | not timed | 7.62 ± 2.7% | | 1.00 | 1.17 | 13.55 |
| dictionary/search/english-10 | 690 | 393.59 ± 10.9% | not timed | not timed | 164.93 ± 1.8% | 0.00 ± 0.6% | not timed | not timed | 425.38 ± 6.6% | | 0.93 | 2.39 | 144977.31 |
| dictionary/search/english-15 | 15 | 561.32 ± 1.4% | not timed | not timed | 560.11 ± 0.1% | 0.37 ± 0.3% | not timed | not timed | 561.51 ± 1.8% | | 1.00 | 1.00 | 1520.66 |
| folly/awyer-inn-busted | 1 | 21174.69 ± 0.1% | not timed | not timed | 142.34 ± 0.0% | 41.29 ± 6.5% | not timed | not timed | 21149.82 ± 0.1% | | 1.00 | 148.76 | 512.80 |
| folly/literal-never-match-rare | 0 | 21110.89 ± 0.3% | not timed | not timed | 19893.63 ± 0.2% | 40911.83 ± 0.3% | not timed | not timed | 21108.02 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12870.97 ± 3.3% | not timed | not timed | 19839.25 ± 0.3% | 2195.49 ± 0.9% | not timed | not timed | 12908.39 ± 3.2% | | 1.00 | 0.65 | 5.86 |
| folly/literal-never-match-tricksy | 1 | 8932.72 ± 0.1% | not timed | not timed | 4416.83 ± 0.2% | 3048.86 ± 0.3% | not timed | not timed | 8934.31 ± 0.1% | | 1.00 | 2.02 | 2.93 |
| grep/every-line | 239963 | 1312.00 ± 0.5% | not timed | not timed | 951.40 ± 0.9% | 369.26 ± 16.1% | not timed | not timed | 1316.59 ± 1.1% | | 1.00 | 1.38 | 3.55 |
| grep/long-words-ascii | 5073 | 527.13 ± 0.1% | not timed | not timed | 466.27 ± 0.2% | 46.18 ± 8.3% | not timed | not timed | 527.92 ± 0.3% | | 1.00 | 1.13 | 11.42 |
| imported/leipzig/twain | 811 | 18804.92 ± 1.9% | not timed | not timed | 19446.63 ± 1.3% | 11803.15 ± 9.4% | not timed | not timed | 18891.88 ± 1.2% | | 1.00 | 0.97 | 1.59 |
| imported/leipzig/twain-insensitive | 965 | 9637.77 ± 2.7% | not timed | not timed | 4243.86 ± 0.1% | 37.67 ± 0.7% | not timed | not timed | 9774.04 ± 2.2% | | 0.99 | 2.27 | 255.82 |
| imported/leipzig/shing | 1540 | 14424.08 ± 2.6% | not timed | not timed | 13494.73 ± 0.2% | 34.04 ± 0.1% | not timed | not timed | 14711.65 ± 3.1% | | 0.98 | 1.07 | 423.72 |
| imported/leipzig/huck-saw | 262 | 8291.92 ± 1.9% | not timed | not timed | 5590.05 ± 0.2% | 31.92 ± 0.2% | not timed | not timed | 8286.03 ± 3.3% | | 1.00 | 1.48 | 259.77 |
| imported/leipzig/word-ending-nn | 262 | 603.18 ± 0.4% | not timed | not timed | 618.00 ± 0.3% | 24.80 ± 0.6% | not timed | not timed | 604.30 ± 0.1% | | 1.00 | 0.98 | 24.32 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10178.90 ± 0.8% | not timed | not timed | 4473.85 ± 0.7% | 11.52 ± 0.1% | not timed | not timed | 10242.01 ± 1.1% | | 0.99 | 2.28 | 883.67 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7778.77 ± 1.5% | not timed | not timed | 5478.15 ± 0.2% | 16.85 ± 0.1% | not timed | not timed | 7866.02 ± 1.9% | | 0.99 | 1.42 | 461.65 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4183.69 ± 0.8% | not timed | not timed | 425.01 ± 1.7% | 11.11 ± 0.0% | not timed | not timed | 4181.73 ± 1.7% | | 1.00 | 9.84 | 376.63 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7320.19 ± 2.4% | not timed | not timed | 614.52 ± 0.1% | 11.15 ± 0.0% | not timed | not timed | 7322.59 ± 3.4% | | 1.00 | 11.91 | 656.75 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7141.80 ± 2.8% | not timed | not timed | 615.38 ± 0.1% | 9.75 ± 0.1% | not timed | not timed | 7201.93 ± 2.7% | | 0.99 | 11.61 | 732.68 |
| imported/leipzig/tom-river | 2 | 6492.24 ± 2.0% | not timed | not timed | 5135.82 ± 0.3% | 31.06 ± 0.1% | not timed | not timed | 6556.68 ± 2.0% | | 0.99 | 1.26 | 209.00 |
| imported/leipzig/ing | 78424 | 602.36 ± 0.8% | not timed | not timed | 570.58 ± 0.1% | 28.14 ± 3.3% | not timed | not timed | 603.18 ± 0.8% | | 1.00 | 1.06 | 21.41 |
| imported/leipzig/ing-whitespace | 55248 | 1917.83 ± 1.0% | not timed | not timed | 2069.16 ± 0.7% | 20.58 ± 2.9% | not timed | not timed | 1927.47 ± 0.2% | | 0.99 | 0.93 | 93.18 |
| imported/leipzig/awyer-inn | 209 | 6335.17 ± 0.8% | not timed | not timed | 4269.78 ± 0.3% | 22.73 ± 0.1% | not timed | not timed | 6360.80 ± 1.5% | | 1.00 | 1.48 | 278.74 |
| imported/leipzig/quotes-bounded | 8886 | 2378.28 ± 0.3% | not timed | not timed | 2968.81 ± 0.7% | 38.25 ± 0.1% | not timed | not timed | 2381.76 ± 0.8% | | 1.00 | 0.80 | 62.18 |
| imported/leipzig/non-ascii-alternate | 2 | 12852.43 ± 1.4% | not timed | not timed | 5661.84 ± 0.4% | 50.55 ± 0.1% | not timed | not timed | 12980.72 ± 1.9% | | 0.99 | 2.27 | 254.23 |
| imported/leipzig/math-symbols | 69 | 1987.84 ± 0.5% | not timed | not timed | 618.57 ± 0.0% | 36.47 ± 0.1% | not timed | not timed | 1995.90 ± 0.5% | | 1.00 | 3.21 | 54.50 |
| imported/leipzig/bounded-strings-ending-z | 0 | 576.27 ± 0.1% | not timed | not timed | 616.19 ± 0.1% | 22.53 ± 0.1% | not timed | not timed | 574.17 ± 0.1% | | 1.00 | 0.94 | 25.57 |
| imported/lh3lh3-reb/uri | 17549 | 918.30 ± 0.1% | not timed | not timed | 1064.33 ± 0.4% | 28.11 ± 2.2% | not timed | not timed | 920.15 ± 0.3% | | 1.00 | 0.86 | 32.67 |
| imported/lh3lh3-reb/email | 15057 | 1326.06 ± 0.1% | not timed | not timed | 1156.78 ± 0.2% | 30.89 ± 2.3% | not timed | not timed | 1329.10 ± 0.1% | | 1.00 | 1.15 | 42.93 |
| imported/lh3lh3-reb/date | 668 | 1104.85 ± 0.2% | not timed | not timed | 1030.35 ± 0.2% | 49.69 ± 3.8% | not timed | not timed | 1106.36 ± 0.1% | | 1.00 | 1.07 | 22.24 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.23 ± 0.2% | not timed | not timed | 421.16 ± 0.8% | 15.79 ± 1.3% | not timed | not timed | 659.38 ± 0.1% | | 1.00 | 1.57 | 41.82 |
| imported/mariomka/email | 92 | 23643.17 ± 0.9% | not timed | not timed | 29404.76 ± 0.5% | 32.84 ± 0.1% | not timed | not timed | 23582.96 ± 1.1% | | 1.00 | 0.80 | 720.03 |
| imported/mariomka/uri | 5301 | 5579.92 ± 1.1% | not timed | not timed | 6102.37 ± 0.2% | 32.70 ± 0.3% | not timed | not timed | 5535.91 ± 1.6% | | 1.01 | 0.91 | 170.64 |
| imported/mariomka/ip | 5 | 2569.67 ± 2.9% | not timed | not timed | 2965.19 ± 0.2% | 21.08 ± 0.3% | not timed | not timed | 2564.15 ± 3.4% | | 1.00 | 0.87 | 121.88 |
| imported/rsc/no-exponential | 0 | 607.08 ± 0.1% | not timed | not timed | 317.83 ± 0.1% | 23.80 ± 0.4% | not timed | not timed | 606.28 ± 0.0% | | 1.00 | 1.91 | 25.51 |
| imported/rsc/literal | 1 | 2416.40 ± 15.0% | not timed | not timed | 1542.85 ± 2.3% | 187.14 ± 16.5% | not timed | not timed | 2423.59 ± 3.6% | | 1.00 | 1.57 | 12.91 |
| imported/rsc/not-literal | 2 | 881.63 ± 0.2% | not timed | not timed | 730.46 ± 0.2% | 46.45 ± 9.4% | not timed | not timed | 881.95 ± 0.2% | | 1.00 | 1.21 | 18.98 |
| imported/rsc/match-class | 1 | 1717.61 ± 0.2% | not timed | not timed | 1590.44 ± 0.1% | 58.67 ± 1.7% | not timed | not timed | 1722.51 ± 11.1% | | 1.00 | 1.08 | 29.28 |
| imported/rsc/match-class-in-range | 1 | 1721.75 ± 0.3% | not timed | not timed | 2393.96 ± 4.7% | 59.89 ± 6.9% | not timed | not timed | 1713.59 ± 2.5% | | 1.00 | 0.72 | 28.75 |
| imported/rsc/match-class-unicode | 1 | 552.49 ± 0.5% | not timed | not timed | 513.62 ± 0.4% | 72.28 ± 0.1% | not timed | not timed | 553.44 ± 0.2% | | 1.00 | 1.08 | 7.64 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1443.87 ± 0.1% | not timed | not timed | 938.35 ± 0.0% | 228.78 ± 0.2% | not timed | not timed | 1449.50 ± 0.1% | | 1.00 | 1.54 | 6.31 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21553.14 ± 0.1% | not timed | not timed | 14269.53 ± 0.1% | 3430.52 ± 1.0% | not timed | not timed | 21688.85 ± 0.2% | | 0.99 | 1.51 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 706.23 ± 3.7% | not timed | not timed | 489.54 ± 0.3% | 85.24 ± 11.8% | not timed | not timed | 718.76 ± 6.8% | | 0.98 | 1.44 | 8.28 |
| imported/rsc/anchored-literal-long-match | 4 | 10705.43 ± 2.4% | not timed | not timed | 7259.90 ± 0.3% | 1236.79 ± 6.3% | not timed | not timed | 10795.90 ± 1.7% | | 0.99 | 1.47 | 8.66 |
| imported/rsc/one-pass-short | 17 | 425.55 ± 1.2% | not timed | not timed | 216.52 ± 0.1% | 32.37 ± 12.8% | not timed | not timed | 424.87 ± 8.1% | | 1.00 | 1.97 | 13.15 |
| imported/rsc/one-pass-short-not | 17 | 281.19 ± 7.7% | not timed | not timed | 224.16 ± 0.1% | 31.16 ± 10.3% | not timed | not timed | 280.66 ± 2.4% | | 1.00 | 1.25 | 9.02 |
| imported/rsc/one-pass-long-prefix | 26 | 376.34 ± 8.1% | not timed | not timed | 281.15 ± 0.1% | 96.38 ± 17.5% | not timed | not timed | 384.12 ± 0.5% | | 0.98 | 1.34 | 3.90 |
| imported/rsc/one-pass-long-prefix-not | 26 | 382.90 ± 2.1% | not timed | not timed | 274.83 ± 0.3% | 60.89 ± 19.0% | not timed | not timed | 385.07 ± 2.4% | | 0.99 | 1.39 | 6.29 |
| imported/rsc/long-needle1 | 31 | 21926.11 ± 0.3% | not timed | not timed | 20067.98 ± 0.2% | 3.76 ± 0.2% | not timed | not timed | 21914.74 ± 0.3% | | 1.00 | 1.09 | 5837.40 |
| imported/rsc/long-needle2 | 31 | 22074.83 ± 0.1% | not timed | not timed | 216.61 ± 0.2% | 3.77 ± 0.2% | not timed | not timed | 22058.58 ± 0.1% | | 1.00 | 101.91 | 5860.11 |
| imported/rsc/easy0-32 | 26 | 1406.53 ± 2.0% | not timed | not timed | 1631.51 ± 1.5% | 148.62 ± 20.1% | not timed | not timed | 1405.36 ± 0.5% | | 1.00 | 0.86 | 9.46 |
| imported/rsc/easy0-1k | 26 | 12952.45 ± 2.0% | not timed | not timed | 12487.37 ± 0.1% | 2308.74 ± 13.7% | not timed | not timed | 12945.89 ± 0.1% | | 1.00 | 1.04 | 5.61 |
| imported/rsc/easy0-32k | 26 | 22628.60 ± 0.0% | not timed | not timed | 20428.64 ± 0.1% | 18806.18 ± 0.1% | not timed | not timed | 22699.44 ± 0.2% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21580.60 ± 2.7% | not timed | not timed | 19848.21 ± 1.4% | 37307.88 ± 2.4% | not timed | not timed | 21507.47 ± 2.3% | | 1.00 | 1.09 | 0.58 |
| imported/rsc/easy1-32 | 19 | 804.53 ± 7.6% | not timed | not timed | 633.21 ± 0.3% | 134.86 ± 17.6% | not timed | not timed | 813.19 ± 2.3% | | 0.99 | 1.27 | 5.97 |
| imported/rsc/easy1-1k | 19 | 16526.31 ± 2.5% | not timed | not timed | 12838.45 ± 0.6% | 2491.29 ± 17.4% | not timed | not timed | 16621.76 ± 2.0% | | 0.99 | 1.29 | 6.63 |
| imported/rsc/easy1-32k | 19 | 517269.85 ± 2.3% | not timed | not timed | 405389.16 ± 0.4% | 20585.00 ± 26.2% | not timed | not timed | 523242.57 ± 0.1% | | 0.99 | 1.28 | 25.13 |
| imported/rsc/easy1-1mb | 19 | 16606578.83 ± 0.2% | not timed | not timed | 13205930.19 ± 0.2% | 36847.36 ± 1.2% | not timed | not timed | 16716690.46 ± 0.2% | | 0.99 | 1.26 | 450.69 |
| imported/rsc/medium-32 | 27 | 780.84 ± 7.7% | not timed | not timed | 635.68 ± 0.1% | 69.99 ± 1.4% | not timed | not timed | 776.61 ± 1.1% | | 1.01 | 1.23 | 11.16 |
| imported/rsc/medium-1k | 27 | 13910.44 ± 0.6% | not timed | not timed | 11235.52 ± 0.1% | 72.36 ± 0.3% | not timed | not timed | 13787.74 ± 0.1% | | 1.01 | 1.24 | 192.24 |
| imported/rsc/medium-32k | 27 | 434219.44 ± 0.7% | not timed | not timed | 357107.17 ± 0.3% | 48.54 ± 0.1% | not timed | not timed | 432656.82 ± 0.6% | | 1.00 | 1.22 | 8945.05 |
| imported/rsc/medium-1mb | 27 | 13806125.37 ± 0.7% | not timed | not timed | 11311619.95 ± 0.1% | 48.58 ± 0.2% | not timed | not timed | 13809892.68 ± 0.8% | | 1.00 | 1.22 | 284191.65 |
| imported/rsc/hard-32 | 58 | 423.37 ± 1.8% | not timed | not timed | 368.50 ± 0.1% | 49.83 ± 7.3% | not timed | not timed | 422.19 ± 0.1% | | 1.00 | 1.15 | 8.50 |
| imported/rsc/hard-1k | 27 | 13642.43 ± 0.4% | not timed | not timed | 11714.90 ± 0.2% | 40.73 ± 0.2% | not timed | not timed | 13406.99 ± 1.1% | | 1.02 | 1.16 | 334.94 |
| imported/rsc/hard-32k | 27 | 428683.00 ± 0.1% | not timed | not timed | 363910.13 ± 0.2% | 29.36 ± 0.1% | not timed | not timed | 421899.92 ± 0.2% | | 1.02 | 1.18 | 14601.44 |
| imported/rsc/hard-1mb | 51 | 8449012.75 ± 0.1% | not timed | not timed | 7312810.19 ± 0.1% | 29.40 ± 0.1% | not timed | not timed | 8424908.86 ± 0.2% | | 1.00 | 1.16 | 287411.82 |
| imported/rsc/reallyhard0-32 | 58 | 267.91 ± 2.4% | not timed | not timed | 224.14 ± 0.0% | 49.80 ± 8.8% | not timed | not timed | 268.06 ± 0.3% | | 1.00 | 1.20 | 5.38 |
| imported/rsc/reallyhard0-1k | 27 | 586.60 ± 0.2% | not timed | not timed | 586.00 ± 0.0% | 40.81 ± 0.1% | not timed | not timed | 583.29 ± 1.0% | | 1.01 | 1.00 | 14.37 |
| imported/rsc/reallyhard0-32k | 27 | 603.84 ± 0.4% | not timed | not timed | 616.38 ± 0.1% | 29.38 ± 0.2% | not timed | not timed | 600.27 ± 0.3% | | 1.01 | 0.98 | 20.55 |
| imported/rsc/reallyhard0-1mb | 51 | 576.38 ± 0.2% | not timed | not timed | 618.00 ± 0.2% | 29.44 ± 0.2% | not timed | not timed | 570.93 ± 0.6% | | 1.01 | 0.93 | 19.58 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.52 ± 2.0% | not timed | not timed | 196.98 ± 0.1% | 60.90 ± 15.3% | not timed | not timed | 289.02 ± 1.7% | | 1.01 | 1.49 | 4.80 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6966.75 ± 0.4% | not timed | not timed | 5980.94 ± 0.2% | 34.07 ± 0.4% | not timed | not timed | 6980.41 ± 0.2% | | 1.00 | 1.16 | 204.48 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21736.13 ± 0.1% | not timed | not timed | 19285.24 ± 0.1% | 24.74 ± 1.1% | not timed | not timed | 21747.60 ± 0.0% | | 1.00 | 1.13 | 878.53 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21280.60 ± 1.8% | not timed | not timed | 19669.82 ± 1.1% | 24.96 ± 0.8% | not timed | not timed | 21488.41 ± 1.7% | | 0.99 | 1.08 | 852.44 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.01 ± 1.8% | not timed | not timed | 213.83 ± 0.3% | 60.08 ± 10.1% | not timed | not timed | 285.08 ± 1.6% | | 1.00 | 1.33 | 4.74 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5889.10 ± 0.2% | not timed | not timed | 6236.32 ± 0.1% | 34.39 ± 1.9% | not timed | not timed | 5884.83 ± 0.2% | | 1.00 | 0.94 | 171.23 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21072.73 ± 0.1% | not timed | not timed | 19292.70 ± 0.1% | 25.08 ± 0.8% | not timed | not timed | 21087.50 ± 0.1% | | 1.00 | 1.09 | 840.23 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20841.72 ± 1.3% | not timed | not timed | 19447.74 ± 2.1% | 25.21 ± 0.1% | not timed | not timed | 20779.69 ± 1.4% | | 1.00 | 1.07 | 826.74 |
| imported/sherlock/name-sherlock | 776 | 19277.80 ± 1.8% | not timed | not timed | 18124.22 ± 1.0% | 9971.82 ± 26.4% | not timed | not timed | 19329.74 ± 2.4% | | 1.00 | 1.06 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14526.93 ± 1.6% | not timed | not timed | 15284.20 ± 0.5% | 3146.41 ± 15.3% | not timed | not timed | 14700.85 ± 1.7% | | 0.99 | 0.95 | 4.62 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19323.91 ± 1.7% | not timed | not timed | 18138.35 ± 0.7% | 7997.74 ± 15.8% | not timed | not timed | 19348.66 ± 1.8% | | 1.00 | 1.07 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15300.61 ± 0.6% | not timed | not timed | 4013.96 ± 0.2% | 32.61 ± 0.3% | not timed | not timed | 15281.65 ± 0.7% | | 1.00 | 3.81 | 469.23 |
| imported/sherlock/name-holmes-casei | 2802 | 9368.88 ± 2.8% | not timed | not timed | 3320.68 ± 0.1% | 37.54 ± 1.2% | not timed | not timed | 9356.33 ± 2.6% | | 1.00 | 2.82 | 249.57 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12235.28 ± 1.9% | not timed | not timed | 3949.22 ± 0.3% | 32.54 ± 0.3% | not timed | not timed | 12231.76 ± 0.7% | | 1.00 | 3.10 | 376.02 |
| imported/sherlock/name-whitespace | 1461 | 15054.07 ± 6.9% | not timed | not timed | 14308.92 ± 1.1% | 7012.41 ± 22.4% | not timed | not timed | 15053.69 ± 8.2% | | 1.00 | 1.05 | 2.15 |
| imported/sherlock/name-alt1 | 1142 | 11363.04 ± 1.8% | not timed | not timed | 16020.18 ± 2.2% | 4157.47 ± 21.9% | not timed | not timed | 11332.98 ± 3.7% | | 1.00 | 0.71 | 2.73 |
| imported/sherlock/name-alt2 | 3542 | 8752.68 ± 1.0% | not timed | not timed | 3831.16 ± 0.1% | 31.30 ± 0.1% | not timed | not timed | 8709.30 ± 0.9% | | 1.00 | 2.28 | 279.67 |
| imported/sherlock/name-alt3 | 4507 | 5512.34 ± 0.4% | not timed | not timed | 3631.94 ± 0.4% | 9.95 ± 3.4% | not timed | not timed | 5513.43 ± 0.4% | | 1.00 | 1.52 | 554.24 |
| imported/sherlock/name-alt3-casei | 4593 | 1524.05 ± 2.4% | not timed | not timed | 285.75 ± 0.2% | 6.48 ± 0.1% | not timed | not timed | 1526.05 ± 0.5% | | 1.00 | 5.33 | 235.31 |
| imported/sherlock/name-alt4 | 3686 | 6373.99 ± 0.4% | not timed | not timed | 3786.61 ± 0.1% | 31.33 ± 0.1% | not timed | not timed | 6359.00 ± 0.3% | | 1.00 | 1.68 | 203.48 |
| imported/sherlock/name-alt4-casei | 4254 | 2800.98 ± 2.3% | not timed | not timed | 2575.72 ± 0.2% | 19.91 ± 0.2% | not timed | not timed | 2795.12 ± 1.2% | | 1.00 | 1.09 | 140.71 |
| imported/sherlock/name-alt5 | 4028 | 6313.68 ± 0.2% | not timed | not timed | 3743.18 ± 0.2% | 21.75 ± 0.1% | not timed | not timed | 6320.81 ± 0.2% | | 1.00 | 1.69 | 290.24 |
| imported/sherlock/name-alt5-casei | 4104 | 3496.52 ± 2.1% | not timed | not timed | 2235.14 ± 0.1% | 14.35 ± 0.1% | not timed | not timed | 3505.59 ± 0.7% | | 1.00 | 1.56 | 243.67 |
| imported/sherlock/no-match-uncommon | 0 | 21113.72 ± 0.5% | not timed | not timed | 18945.04 ± 0.6% | 33332.33 ± 1.2% | not timed | not timed | 21037.20 ± 0.9% | | 1.00 | 1.11 | 0.63 |
| imported/sherlock/no-match-common | 0 | 19185.30 ± 0.8% | not timed | not timed | 19033.45 ± 0.9% | 1278.88 ± 0.9% | not timed | not timed | 19167.55 ± 0.9% | | 1.00 | 1.01 | 15.00 |
| imported/sherlock/no-match-really-common | 0 | 15121.04 ± 0.6% | not timed | not timed | 18275.25 ± 1.3% | 1279.06 ± 0.4% | not timed | not timed | 15136.95 ± 0.5% | | 1.00 | 0.83 | 11.82 |
| imported/sherlock/the-lower | 21654 | 2225.74 ± 1.9% | not timed | not timed | 2332.06 ± 0.3% | 243.00 ± 15.4% | not timed | not timed | 2237.50 ± 6.0% | | 0.99 | 0.95 | 9.16 |
| imported/sherlock/the-upper | 2223 | 12072.60 ± 1.6% | not timed | not timed | 13413.37 ± 1.0% | 2738.03 ± 2.1% | not timed | not timed | 12213.94 ± 2.2% | | 0.99 | 0.90 | 4.41 |
| imported/sherlock/the-casei | 23961 | 1931.48 ± 1.1% | not timed | not timed | 1315.05 ± 0.4% | 34.57 ± 39.1% | not timed | not timed | 1938.45 ± 0.4% | | 1.00 | 1.47 | 55.88 |
| imported/sherlock/everything-greedy | 581881 | 279.50 ± 0.2% | not timed | not timed | 164.27 ± 0.1% | 28.75 ± 30.6% | not timed | not timed | 279.92 ± 0.7% | | 1.00 | 1.70 | 9.72 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.45 ± 0.1% | not timed | not timed | 213.52 ± 0.4% | 32.98 ± 0.1% | not timed | not timed | 489.31 ± 0.1% | | 1.00 | 2.30 | 14.90 |
| imported/sherlock/letters | 447175 | 60.18 ± 1.4% | not timed | not timed | 33.02 ± 0.2% | 6.59 ± 31.2% | not timed | not timed | 60.20 ± 1.0% | | 1.00 | 1.82 | 9.13 |
| imported/sherlock/letters-upper | 14180 | 442.15 ± 1.2% | not timed | not timed | 371.17 ± 0.1% | 29.44 ± 21.8% | not timed | not timed | 446.32 ± 0.1% | | 0.99 | 1.19 | 15.02 |
| imported/sherlock/letters-lower | 432995 | 61.34 ± 1.2% | not timed | not timed | 33.75 ± 0.2% | 6.77 ± 39.9% | not timed | not timed | 61.45 ± 2.4% | | 1.00 | 1.82 | 9.06 |
| imported/sherlock/words | 447639 | 113.11 ± 1.0% | not timed | not timed | 82.81 ± 0.1% | 13.88 ± 3.7% | not timed | not timed | 113.03 ± 6.5% | | 1.00 | 1.37 | 8.15 |
| imported/sherlock/before-holmes | 4073 | 10240.51 ± 0.5% | not timed | not timed | 8421.18 ± 0.5% | 23.90 ± 2.5% | not timed | not timed | 10247.49 ± 0.2% | | 1.00 | 1.22 | 428.49 |
| imported/sherlock/before-after-holmes | 2593 | 9622.82 ± 0.7% | not timed | not timed | 9469.02 ± 0.5% | 23.76 ± 1.4% | not timed | not timed | 9611.84 ± 0.4% | | 1.00 | 1.02 | 405.04 |
| imported/sherlock/holmes-cochar-watson | 150 | 5209.42 ± 0.1% | not timed | not timed | 3429.69 ± 0.3% | 30.96 ± 0.3% | not timed | not timed | 5210.20 ± 0.4% | | 1.00 | 1.52 | 168.29 |
| imported/sherlock/holmes-coword-watson | 14309 | 1266.91 ± 3.7% | not timed | not timed | 1122.51 ± 0.1% | 6.79 ± 0.1% | not timed | not timed | 1273.01 ± 4.3% | | 1.00 | 1.13 | 186.56 |
| imported/sherlock/quotes | 14437 | 1462.68 ± 0.2% | not timed | not timed | 1744.67 ± 0.7% | 35.10 ± 0.3% | not timed | not timed | 1470.94 ± 0.3% | | 0.99 | 0.84 | 41.67 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16952.11 ± 1.2% | not timed | not timed | 15808.51 ± 0.7% | 36.85 ± 0.2% | not timed | not timed | 17004.70 ± 0.6% | | 1.00 | 1.07 | 459.99 |
| imported/sherlock/word-ending-n | 35297 | 475.52 ± 1.0% | not timed | not timed | 409.72 ± 0.1% | 23.46 ± 21.9% | not timed | not timed | 475.02 ± 0.2% | | 1.00 | 1.16 | 20.27 |
| imported/sherlock/repeated-class-negation | 2130 | 12287.19 ± 0.5% | not timed | not timed | 10914.12 ± 0.4% | 11.58 ± 0.2% | not timed | not timed | 12290.62 ± 0.8% | | 1.00 | 1.13 | 1061.10 |
| imported/sherlock/ing-suffix | 20547 | 560.10 ± 0.2% | not timed | not timed | 517.01 ± 0.1% | 28.86 ± 0.1% | not timed | not timed | 560.13 ± 0.1% | | 1.00 | 1.08 | 19.41 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1659.49 ± 0.2% | not timed | not timed | 2099.57 ± 0.5% | 20.52 ± 0.2% | not timed | not timed | 1657.93 ± 0.1% | | 1.00 | 0.79 | 80.86 |
| opt/accelerate/whole-line | 239963 | 459.31 ± 0.1% | not timed | not timed | 371.08 ± 0.4% | 93.12 ± 17.5% | not timed | not timed | 458.85 ± 0.4% | | 1.00 | 1.24 | 4.93 |
| opt/accelerate/non-dna | 16745 | 427.51 ± 0.8% | not timed | not timed | 401.69 ± 0.1% | 28.44 ± 19.0% | not timed | not timed | 430.22 ± 0.3% | | 0.99 | 1.06 | 15.03 |
| opt/backtrack/words-english | 40536 | 129.98 ± 0.3% | not timed | not timed | 94.62 ± 0.2% | 19.77 ± 9.2% | not timed | not timed | 130.18 ± 1.9% | | 1.00 | 1.37 | 6.58 |
| opt/fixed-length/too-small-ascii | 0 | 1337.19 ± 0.3% | not timed | not timed | 695.25 ± 1.3% | 79.80 ± 0.7% | not timed | not timed | 1337.24 ± 0.8% | | 1.00 | 1.92 | 16.76 |
| opt/fixed-length/too-big-ascii | 0 | 10465.73 ± 0.5% | not timed | not timed | 5761.27 ± 0.2% | 127.02 ± 2.6% | not timed | not timed | 10434.58 ± 1.0% | | 1.00 | 1.82 | 82.39 |
| opt/fixed-length/go33484-1 | 0 | 2012042.79 ± 0.5% | not timed | not timed | 1106287.67 ± 0.1% | 61713.47 ± 0.4% | not timed | not timed | 1998602.20 ± 0.5% | | 1.01 | 1.82 | 32.60 |
| opt/fixed-length/go33484-2 | 0 | 2009822.83 ± 0.5% | not timed | not timed | 1100964.80 ± 0.1% | 32374.67 ± 0.7% | not timed | not timed | 1993144.54 ± 0.9% | | 1.01 | 1.83 | 62.08 |
| opt/fixed-length/go33484-3 | 0 | 200996.89 ± 1.1% | not timed | not timed | 110099.23 ± 0.1% | 765.69 ± 0.1% | not timed | not timed | 198968.77 ± 0.9% | | 1.01 | 1.83 | 262.51 |
| opt/literal-alt/one-pattern | 1 | 559.03 ± 2.0% | not timed | not timed | 541.86 ± 0.1% | 0.39 ± 0.2% | not timed | not timed | 558.98 ± 1.7% | | 1.00 | 1.03 | 1423.31 |
| opt/onepass/fn-predicate | 916 | 378.13 ± 0.9% | not timed | not timed | 335.59 ± 0.1% | 200.98 ± 15.0% | not timed | not timed | 376.07 ± 1.3% | | 1.01 | 1.13 | 1.88 |
| opt/onepass/first-three-words-english | 35128 | 180.16 ± 9.6% | not timed | not timed | 200.91 ± 0.1% | 80.72 ± 10.0% | not timed | not timed | 183.45 ± 6.5% | | 0.98 | 0.90 | 2.23 |
| opt/prefilter/literal-english | 1 | 18998.42 ± 0.5% | not timed | not timed | 19416.55 ± 0.8% | 17466.47 ± 0.7% | not timed | not timed | 19039.06 ± 0.3% | | 1.00 | 0.98 | 1.09 |
| opt/prefilter/literal-casei-english | 1 | 13360.69 ± 0.4% | not timed | not timed | 4315.12 ± 0.3% | 32.72 ± 0.2% | not timed | not timed | 13354.96 ± 0.2% | | 1.00 | 3.10 | 408.33 |
| opt/prefilter/literal-russian | 1 | 21227.86 ± 0.6% | not timed | not timed | 20159.29 ± 0.1% | 3325.07 ± 0.3% | not timed | not timed | 21246.36 ± 0.3% | | 1.00 | 1.05 | 6.38 |
| opt/prefilter/literal-casei-russian | 1 | 8530.49 ± 0.7% | not timed | not timed | 3891.16 ± 0.2% | 31.61 ± 0.3% | not timed | not timed | 8531.80 ± 0.6% | | 1.00 | 2.19 | 269.83 |
| opt/prefilter/rust-functions | 948 | 6806.92 ± 0.5% | not timed | not timed | 8922.60 ± 0.2% | 1875.21 ± 0.2% | not timed | not timed | 6807.51 ± 0.4% | | 1.00 | 0.76 | 3.63 |
| opt/reverse-anchored/word-end | 1 | 29686579.00 ± 0.1% | not timed | not timed | 21610040.01 ± 0.4% | 50.19 ± 0.3% | not timed | not timed | 29682585.64 ± 0.1% | | 1.00 | 1.37 | 591482.46 |
| opt/reverse-inner/holmes | 2593 | 9605.39 ± 0.7% | not timed | not timed | 9445.39 ± 0.9% | 24.02 ± 1.8% | not timed | not timed | 9597.77 ± 0.4% | | 1.00 | 1.02 | 399.83 |
| opt/reverse-inner/email | 47 | 35813.18 ± 1.8% | not timed | not timed | 44716.20 ± 0.4% | 32.43 ± 0.8% | not timed | not timed | 35817.84 ± 1.6% | | 1.00 | 0.80 | 1104.29 |
| opt/reverse-inner/factored-prefix | 3542 | 593.81 ± 0.3% | not timed | not timed | 597.20 ± 0.1% | 12.43 ± 0.1% | not timed | not timed | 595.13 ± 0.3% | | 1.00 | 0.99 | 47.79 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20303.18 ± 0.3% | not timed | not timed | 612.11 ± 0.3% | 75.12 ± 0.1% | not timed | not timed | 20446.44 ± 0.1% | | 0.99 | 33.17 | 270.28 |
| opt/reverse-inner/no-quadratic-forward | 0 | 676.30 ± 4.2% | not timed | not timed | 288.01 ± 0.1% | 24.87 ± 0.1% | not timed | not timed | 674.00 ± 4.5% | | 1.00 | 2.35 | 27.19 |
| opt/reverse-suffix/holmes | 4073 | 10242.29 ± 0.5% | not timed | not timed | 8422.10 ± 0.4% | 24.15 ± 1.8% | not timed | not timed | 10251.86 ± 0.5% | | 1.00 | 1.22 | 424.05 |
| opt/reverse-suffix/no-quadratic | 0 | 20461.73 ± 0.2% | not timed | not timed | 616.36 ± 0.2% | 75.06 ± 0.1% | not timed | not timed | 20600.97 ± 0.1% | | 0.99 | 33.20 | 272.59 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 161.10 ± 4.0% | not timed | not timed | 132.82 ± 0.2% | 13.20 ± 13.1% | not timed | not timed | 159.09 ± 2.7% | | 1.01 | 1.21 | 12.21 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 161.61 ± 2.5% | not timed | not timed | 131.15 ± 0.2% | 13.11 ± 12.9% | not timed | not timed | 159.97 ± 3.6% | | 1.01 | 1.23 | 12.33 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.24 ± 22.8% | not timed | not timed | 0.55 ± 0.3% | 109.72 ± 5.2% | not timed | not timed | 197.65 ± 21.9% | | 1.04 | 373.47 | 1.87 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.90 ± 0.4% | not timed | not timed | 295.18 ± 0.1% | 103.72 ± 0.2% | not timed | not timed | 321.63 ± 0.3% | | 1.00 | 1.09 | 3.10 |
| reported/i13-subset-regex/original-ascii | 4094 | 10249.75 ± 0.9% | not timed | not timed | 4503.88 ± 1.2% | 11.51 ± 0.1% | not timed | not timed | 10301.66 ± 1.2% | | 0.99 | 2.28 | 890.54 |
| reported/i13-subset-regex/original-unicode | 4094 | 10238.25 ± 1.4% | not timed | not timed | 250.78 ± 3.1% | 11.51 ± 0.2% | not timed | not timed | 10209.06 ± 1.0% | | 1.00 | 40.83 | 889.67 |
| reported/i13-subset-regex/big-ascii | 1955 | 9744.76 ± 2.4% | not timed | not timed | 68.04 ± 3.6% | 9.86 ± 0.2% | not timed | not timed | 9711.79 ± 2.5% | | 1.00 | 143.22 | 988.32 |
| reported/i13-subset-regex/big-unicode | 1955 | 9690.53 ± 3.4% | not timed | not timed | 12.26 ± 54.9% | 9.84 ± 0.1% | not timed | not timed | 9784.39 ± 1.9% | | 0.99 | 790.10 | 985.13 |
| reported/i13-subset-regex/huge-ascii | 55 | 9212.93 ± 2.2% | not timed | not timed | 11.05 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 9223.54 ± 3.3% | | 1.00 | 833.41 | 1051.56 |
| reported/i13-subset-regex/huge-unicode | 55 | 9190.58 ± 2.5% | not timed | not timed | 11.03 ± 0.4% | 8.77 ± 0.3% | not timed | not timed | 9258.74 ± 2.6% | | 0.99 | 833.26 | 1048.39 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.89 ± 0.0% | not timed | not timed | 11.06 ± 0.1% | 8.76 ± 0.1% | not timed | not timed | 5.86 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 11.06 ± 0.3% | 8.76 ± 0.3% | not timed | not timed | 5.88 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.35 ± 0.3% | not timed | not timed | 104.31 ± 0.2% | 6.65 ± 0.3% | not timed | not timed | 482.65 ± 0.5% | | 1.00 | 4.62 | 72.58 |
| reported/i787-keywords/opt-ascii | 5674 | 482.70 ± 0.3% | not timed | not timed | 254.18 ± 0.1% | 10.31 ± 0.1% | not timed | not timed | 482.57 ± 0.2% | | 1.00 | 1.90 | 46.81 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.94 ± 0.1% | 0.05 ± 0.4% | not timed | not timed | 7.16 ± 0.1% | | 1.00 | 1.45 | 145.56 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.1% | not timed | not timed | 2.76 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.43 ± 0.1% | | 1.00 | 1.25 | 269.80 |
| slow/quadratic-haystack-1x | 100 | 22.25 ± 6.5% | not timed | not timed | 10.05 ± 0.3% | 1.02 ± 14.0% | not timed | not timed | 22.29 ± 1.6% | | 1.00 | 2.21 | 21.88 |
| slow/quadratic-haystack-2x | 200 | 19.85 ± 0.8% | not timed | not timed | 5.55 ± 0.3% | 0.55 ± 1.0% | not timed | not timed | 19.85 ± 7.1% | | 1.00 | 3.57 | 36.40 |
| unicode/codepoints/any-one | 1112064 | 294.52 ± 0.2% | not timed | not timed | 173.66 ± 0.1% | 18.41 ± 7.4% | not timed | not timed | 295.40 ± 0.7% | | 1.00 | 1.70 | 16.00 |
| unicode/codepoints/any-all | 4382592 | 291.90 ± 0.5% | not timed | not timed | 245.68 ± 0.3% | 117.20 ± 0.3% | not timed | not timed | 291.90 ± 0.3% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.71 ± 1.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.58 ± 0.3% | not timed | not timed | 616.58 ± 0.2% | 133.51 ± 1.1% | not timed | not timed | 603.82 ± 0.4% | | 1.00 | 0.98 | 4.52 |
| unicode/overlapping-words/ascii | 6156 | 44.71 ± 0.1% | not timed | not timed | 39.03 ± 0.1% | 3.95 ± 0.9% | not timed | not timed | 44.69 ± 0.3% | | 1.00 | 1.15 | 11.32 |
| unicode/overlapping-words/english | 6156 | 18.15 ± 0.2% | not timed | not timed | 4.12 ± 0.1% | 2.34 ± 0.4% | not timed | not timed | 17.34 ± 0.3% | | 1.05 | 4.41 | 7.76 |
| unicode/overlapping-words/russian | 5710 | 8.92 ± 10.7% | not timed | not timed | 3.87 ± 0.4% | 6.31 ± 9.5% | not timed | not timed | 6.83 ± 1.1% | | 1.30 | 2.30 | 1.41 |
| unicode/word/boundary-any-english | 450561 | 125.77 ± 3.3% | not timed | not timed | 82.55 ± 0.1% | 11.31 ± 17.0% | not timed | not timed | 126.40 ± 0.6% | | 0.99 | 1.52 | 11.12 |
| unicode/word/boundary-long-english | 3466 | 608.73 ± 0.2% | not timed | not timed | 605.69 ± 0.1% | 32.77 ± 0.6% | not timed | not timed | 608.18 ± 0.4% | | 1.00 | 1.01 | 18.58 |
| unicode/word/around-holmes-english | 27 | 17884.79 ± 0.3% | not timed | not timed | 19164.14 ± 0.8% | 22.08 ± 1.4% | not timed | not timed | 17919.61 ± 0.6% | | 1.00 | 0.93 | 810.13 |
| wild/bibleref/long | 874 | 568.52 ± 0.3% | not timed | not timed | 584.73 ± 0.1% | 6.63 ± 0.1% | not timed | not timed | 566.92 ± 0.3% | | 1.00 | 0.97 | 85.73 |
| wild/bibleref/short | 30 | 28.70 ± 7.5% | not timed | not timed | 30.22 ± 0.3% | 14.10 ± 11.1% | not timed | not timed | 28.67 ± 2.6% | | 1.00 | 0.95 | 2.04 |
| wild/bibleref/line | 874 | 393.75 ± 0.3% | not timed | not timed | 211.75 ± 0.2% | 9.23 ± 0.3% | not timed | not timed | 393.18 ± 0.1% | | 1.00 | 1.86 | 42.67 |
| wild/caddy/caddy | 6 | 413.77 ± 9.1% | not timed | not timed | 246.42 ± 0.1% | 68.64 ± 14.0% | not timed | not timed | 414.20 ± 0.4% | | 1.00 | 1.68 | 6.03 |
| wild/dot-star-capture/rust-src-tools | 6 | 1059.29 ± 0.7% | not timed | not timed | 344.35 ± 0.2% | 13.51 ± 0.1% | not timed | not timed | 1058.30 ± 0.6% | | 1.00 | 3.08 | 78.43 |
| wild/ruff/noqa | 84 | 441.01 ± 0.3% | not timed | not timed | 457.22 ± 0.2% | 19.73 ± 2.2% | not timed | not timed | 440.21 ± 0.1% | | 1.00 | 0.96 | 22.35 |
| wild/ruff/unnecessary-coding-comment | 16 | 984.33 ± 0.4% | not timed | not timed | 702.24 ± 0.1% | 136.14 ± 11.0% | not timed | not timed | 981.05 ± 0.5% | | 1.00 | 1.40 | 7.23 |
| wild/ruff/string-quote-prefix | 2972 | 1423.93 ± 0.6% | not timed | not timed | 419.67 ± 0.2% | 315.61 ± 25.4% | not timed | not timed | 1424.17 ± 0.7% | | 1.00 | 3.39 | 4.51 |
| wild/ruff/space-around-operator | 1224378 | 222.51 ± 1.9% | not timed | not timed | 185.52 ± 0.1% | 18.21 ± 2.3% | not timed | not timed | 222.72 ± 1.4% | | 1.00 | 1.20 | 12.22 |
| wild/ruff/shebang | 282 | 1021.43 ± 0.5% | not timed | not timed | 330.83 ± 0.3% | 121.24 ± 9.8% | not timed | not timed | 1020.38 ± 0.4% | | 1.00 | 3.09 | 8.42 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13549.09 ± 0.5% | not timed | not timed | 13834.49 ± 0.6% | 6925.43 ± 0.3% | not timed | not timed | 13518.16 ± 2.5% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12833.89 ± 10.9% | not timed | not timed | 13506.47 ± 6.3% | 6398.87 ± 1.3% | not timed | not timed | 12868.06 ± 0.4% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12692.06 ± 0.2% | not timed | not timed | 13704.59 ± 0.6% | 6623.33 ± 34.4% | not timed | not timed | 12703.09 ± 2.9% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9750.01 ± 0.3% | not timed | not timed | 13564.18 ± 0.3% | 6769.15 ± 0.9% | not timed | not timed | 9759.51 ± 0.2% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 462.78 ± 0.4% | not timed | not timed | 65.66 ± 0.6% | 2.25 ± 0.7% | not timed | not timed | 462.46 ± 0.6% | | 1.00 | 7.05 | 205.96 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 7.0% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 16.7% | not timed | not timed | 0.03 ± 2.8% | | 0.99 | 3.05 | 4.03 |
| dictionary/compile/english-15 | 1 | 0.34 ± 1.6% | not timed | not timed | 0.07 ± 0.8% | 0.10 ± 10.7% | not timed | not timed | 0.35 ± 20.0% | | 0.99 | 4.98 | 3.40 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 15.7% | not timed | not timed | 0.02 ± 11.1% | 34.52 ± 5.3% | not timed | not timed | 0.22 ± 13.3% | | 0.99 | 11.79 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.02 ± 1.6% | not timed | not timed | 11.59 ± 0.2% | 60.08 ± 21.1% | not timed | not timed | 46.36 ± 2.5% | | 0.99 | 3.97 | 0.77 |
| reported/i787-keywords/compile | 1 | 36.40 ± 4.8% | not timed | not timed | 2.13 ± 0.4% | 16.84 ± 40.7% | not timed | not timed | 36.29 ± 5.7% | | 1.00 | 17.09 | 2.16 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 346.94 ± 8.9% | not timed | not timed | 118.11 ± 0.3% | 562.07 ± 28.9% | not timed | not timed | 347.12 ± 1.6% | | 1.00 | 2.94 | 0.62 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.38 ± 3.9% | not timed | not timed | 4.13 ± 0.8% | 40.90 ± 8.2% | not timed | not timed | 45.83 ± 2.7% | | 0.99 | 11.00 | 1.11 |
| unicode/compile/one-letter | 53 | 6.60 ± 3.3% | not timed | not timed | 4.54 ± 0.5% | 64.76 ± 5.8% | not timed | not timed | 6.60 ± 12.9% | | 1.00 | 1.45 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 4.4% | not timed | not timed | 0.10 ± 0.4% | 66.52 ± 12.6% | not timed | not timed | 1.05 ± 13.5% | | 0.95 | 10.14 | 0.0150 |
| unicode/compile/fifty-letters-ascii | 1 | 214.72 ± 4.2% | not timed | not timed | 52.54 ± 0.2% | 188.30 ± 26.9% | not timed | not timed | 217.04 ± 3.5% | | 0.99 | 4.09 | 1.14 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 343.37 ± 23.1% | not timed | not timed | 47.04 ± 0.3% | 672.90 ± 15.5% | not timed | not timed | 340.90 ± 16.3% | | 1.01 | 7.30 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 593.72 ± 12.5% | not timed | not timed | 147.62 ± 0.2% | 697.58 ± 19.2% | not timed | not timed | 594.00 ± 7.9% | | 1.00 | 4.02 | 0.85 |
| unicode/compile/negated-class-matches-codepoint | 1 | 283.34 ± 4.5% | not timed | not timed | 51.31 ± 0.8% | 1235.33 ± 12.1% | not timed | not timed | 289.01 ± 4.7% | | 0.98 | 5.52 | 0.23 |
| wild/bibleref/compile | 3 | 5.72 ± 3.5% | not timed | not timed | 1.93 ± 0.3% | 31.17 ± 4.2% | not timed | not timed | 5.87 ± 4.8% | | 0.98 | 2.97 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 14.5% | not timed | not timed | 0.14 ± 0.3% | 0.42 ± 23.2% | not timed | not timed | 0.56 ± 17.8% | | 0.99 | 3.84 | 1.33 |

