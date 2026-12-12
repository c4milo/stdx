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
| literal: a word | 217 | 19538.06 ± 3.7% | 10624.69 ± 0.7% | 29.18 ± 0.6% | 18167.96 ± 3.7% | 9099.64 ± 8.2% | 17.62 ± 0.4% | 86.14 ± 0.1% | 19141.16 ± 3.1% | 1.84 | 1.02 | 1.08 | 2.15 |
| literal: a word that is not there | 0 | 21474.88 ± 1.7% | 9764.65 ± 0.7% | 29.14 ± 0.5% | 19543.94 ± 1.0% | 29079.35 ± 2.1% | 17.37 ± 0.3% | 81.92 ± 0.1% | 21314.52 ± 1.9% | 2.20 | 1.01 | 1.10 | 0.74 |
| literal: one of four words | 661 | 6437.46 ± 0.9% | 1778.76 ± 0.3% | 15.62 ± 1.7% | 3948.73 ± 0.2% | 21.84 ± 0.1% | 5.30 ± 0.1% | 6.72 ± 0.3% | 6432.78 ± 1.2% | 3.62 | 1.00 | 1.63 | 294.73 |
| literal: a word in any case | 217 | 14226.86 ± 0.4% | 1905.34 ± 0.3% | 21.84 ± 0.2% | 3966.54 ± 0.9% | 37.90 ± 0.6% | refused | differs | 14257.57 ± 0.4% | 7.47 | 1.00 | 3.59 | 375.36 |
| literal: an href attribute | 33 | 15643.29 ± 1.2% | 611.15 ± 1.0% | 26.97 ± 0.3% | 16963.16 ± 1.7% | 2251.33 ± 0.4% | 13.39 ± 0.2% | 75.37 ± 0.3% | 15628.86 ± 1.7% | 25.60 | 1.00 | 0.92 | 6.95 |
| literal: a word, second text | 123 | 19716.04 ± 3.1% | 4534.10 ± 0.3% | 28.61 ± 0.1% | 18225.84 ± 2.5% | 7631.93 ± 5.0% | 19.68 ± 0.5% | 68.91 ± 0.3% | 19710.83 ± 3.3% | 4.35 | 1.00 | 1.08 | 2.58 |
| class: two capitalized words | 1331 | 1151.20 ± 0.5% | 602.11 ± 0.5% | 27.18 ± 0.1% | 585.45 ± 0.1% | 40.55 ± 8.5% | 15.01 ± 0.1% | 68.47 ± 0.3% | 1149.42 ± 0.3% | 1.91 | 1.00 | 1.97 | 28.39 |
| class: a word that ends in ing | 3399 | 576.59 ± 0.2% | 576.01 ± 0.4% | 18.67 ± 0.2% | 548.03 ± 0.0% | 29.65 ± 6.4% | 8.24 ± 0.2% | 18.25 ± 0.2% | 576.72 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.45 |
| class: a word in capitals | 2332 | 1534.40 ± 0.4% | 606.65 ± 0.4% | 28.47 ± 0.2% | 572.62 ± 0.4% | 43.44 ± 9.0% | 17.23 ± 0.4% | 83.37 ± 0.5% | 1532.54 ± 0.2% | 2.53 | 1.00 | 2.68 | 35.32 |
| class: a number | 8288 | 2589.13 ± 4.3% | 849.78 ± 0.4% | 28.02 ± 0.5% | 1727.37 ± 0.1% | 40.38 ± 14.8% | 0.56 ± 0.7% | 56.76 ± 0.2% | 2596.13 ± 0.7% | 3.05 | 1.00 | 1.50 | 64.12 |
| class: two capitalized words, second text | 5359 | 521.41 ± 0.1% | 527.81 ± 0.6% | 24.54 ± 0.2% | 485.09 ± 0.3% | 34.29 ± 10.8% | 16.63 ± 0.3% | 63.64 ± 0.1% | 519.86 ± 0.6% | 0.99 | 1.00 | 1.07 | 15.21 |
| other: a word between two words | 6104 | 778.06 ± 0.3% | 599.30 ± 0.2% | 24.56 ± 0.1% | 731.59 ± 0.4% | 109.40 ± 14.0% | 11.32 ± 0.1% | 69.43 ± 0.1% | 778.23 ± 0.3% | 1.30 | 1.00 | 1.06 | 7.11 |
| other: a number before a unit, second text | 1481 | 6156.81 ± 0.8% | 1132.16 ± 0.4% | 27.40 ± 0.3% | 5644.52 ± 0.4% | 40.75 ± 4.6% | 17.71 ± 0.1% | 66.65 ± 0.3% | 6145.85 ± 0.6% | 5.44 | 1.00 | 1.09 | 151.07 |
| other: a heading's start tag | 110 | 13929.36 ± 0.5% | 744.18 ± 0.4% | 28.20 ± 0.3% | 1713.91 ± 0.4% | 1583.81 ± 7.0% | 16.25 ± 0.7% | 88.34 ± 0.1% | 14038.17 ± 1.0% | 18.72 | 0.99 | 8.13 | 8.79 |
| other: a whole word | 217 | 15960.63 ± 1.9% | 602.63 ± 0.6% | 29.11 ± 0.5% | 14480.29 ± 0.5% | 49.47 ± 0.2% | 13.76 ± 0.2% | 55.43 ± 0.3% | 16144.96 ± 1.4% | 26.48 | 0.99 | 1.10 | 322.62 |
| other: a line's first word, second text | 3716 | 2582.70 ± 0.6% | 592.54 ± 0.4% | 30.64 ± 0.2% | 1728.53 ± 0.3% | 61.12 ± 8.4% | refused | refused | 2582.41 ± 1.2% | 4.36 | 1.00 | 1.49 | 42.26 |
| other: fourteen octets before an x | 87 | 21423.26 ± 2.3% | 242.25 ± 0.4% | 7.58 ± 0.1% | 4007.58 ± 1.2% | 10.57 ± 0.2% | differs | 17.59 ± 0.2% | 21476.30 ± 4.6% | 88.43 | 1.00 | 5.35 | 2026.14 |
| other: a Greek word | 21815 | 530.27 ± 0.3% | 423.45 ± 0.4% | 38.76 ± 0.1% | 289.67 ± 0.2% | 49.19 ± 10.2% | differs | refused | 530.80 ± 0.5% | 1.25 | 1.00 | 1.83 | 10.78 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.67 ± 0.2% | 29.52 ± 0.1% | 1.00 ± 0.1% | 19.68 ± 0.4% | 2.77 ± 0.4% | differs | 3.99 ± 0.1% | 29.65 ± 0.1% | 1.01 | 1.00 | 1.51 | 10.73 |
| a UUID | 32895 | 24.50 ± 0.1% | 24.34 ± 0.2% | 0.83 ± 0.2% | 15.08 ± 0.6% | 3.10 ± 0.5% | 0.72 ± 0.5% | 3.60 ± 0.7% | 24.34 ± 0.1% | 1.01 | 1.01 | 1.63 | 7.90 |
| an IPv4 address | 33176 | 39.08 ± 0.3% | 39.10 ± 0.2% | 2.27 ± 0.2% | 28.99 ± 0.2% | 6.66 ± 0.1% | differs | 4.13 ± 0.2% | 39.01 ± 0.1% | 1.00 | 1.00 | 1.35 | 5.87 |
| a date and time | 32954 | 34.48 ± 0.3% | 34.36 ± 0.1% | 1.60 ± 0.2% | 21.19 ± 0.3% | 7.04 ± 0.4% | 1.20 ± 0.2% | 7.04 ± 0.2% | 34.36 ± 0.2% | 1.00 | 1.00 | 1.63 | 4.90 |
| a field path | 32606 | 33.11 ± 0.2% | 33.17 ± 0.2% | 1.13 ± 0.1% | 23.00 ± 0.4% | 3.52 ± 0.8% | differs | 2.89 ± 0.1% | 33.15 ± 0.3% | 1.00 | 1.00 | 1.44 | 9.42 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.06 ± 0.2% | 11.10 ± 0.1% | 11.09 ± 0.2% | 11.45 ± 0.2% | 4.90 ± 1.1% | 0.91 ± 0.8% | none | 11.09 ± 0.2% | 1.00 | 1.00 | 0.97 | 2.26 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 221.66 ± 1.0% | 223.14 ± 0.6% | 269.39 ± 0.2% | 86.94 ± 0.1% | 217.20 ± 0.8% | 481.53 ± 0.3% | 3767.85 ± 0.3% | 222.79 ± 0.6% | 0.99 | 0.99 | 2.55 | 1.02 |
| a UUID | 62 | 153.87 ± 0.6% | 154.37 ± 1.1% | 175.64 ± 0.2% | 46.17 ± 0.8% | 98.02 ± 1.0% | 180.03 ± 1.0% | 4486.59 ± 0.4% | 154.21 ± 1.4% | 1.00 | 1.00 | 3.33 | 1.57 |
| an IPv4 address | 29 | 399.25 ± 0.3% | 400.08 ± 0.3% | 576.37 ± 0.6% | 76.61 ± 0.9% | 129.96 ± 0.7% | 290.33 ± 0.4% | 7636.69 ± 0.2% | 398.95 ± 0.4% | 1.00 | 1.00 | 5.21 | 3.07 |
| a date and time | 56 | 275.76 ± 0.2% | 276.30 ± 0.1% | 349.50 ± 0.3% | 72.96 ± 1.1% | 135.55 ± 1.1% | 317.85 ± 2.3% | 4931.79 ± 0.5% | 276.01 ± 0.2% | 1.00 | 1.00 | 3.78 | 2.03 |
| a field path | 39 | 227.13 ± 0.3% | 227.53 ± 0.5% | 275.00 ± 1.0% | 79.83 ± 0.2% | 201.16 ± 2.5% | 478.44 ± 1.6% | 4824.96 ± 0.5% | 226.85 ± 0.9% | 1.00 | 1.00 | 2.85 | 1.13 |
| literal: a word | 7 | 541.07 ± 0.4% | 575.94 ± 0.6% | 1027.64 ± 0.7% | 499.93 ± 1.3% | 609.05 ± 3.3% | 912.31 ± 0.5% | 29586.37 ± 0.2% | 541.28 ± 0.6% | 0.94 | 1.00 | 1.08 | 0.89 |
| literal: a word that is not there | 8 | 514.58 ± 0.9% | 549.89 ± 0.1% | 955.68 ± 0.1% | 458.82 ± 0.4% | 591.67 ± 2.5% | 861.59 ± 0.5% | 28478.41 ± 0.1% | 515.15 ± 0.2% | 0.94 | 1.00 | 1.12 | 0.87 |
| literal: one of four words | 26 | 221.33 ± 0.2% | 338.01 ± 0.2% | 458.41 ± 0.8% | 49.51 ± 0.4% | 234.52 ± 1.5% | 352.58 ± 0.4% | 15397.71 ± 0.2% | 220.79 ± 0.4% | 0.65 | 1.00 | 4.47 | 0.94 |
| literal: a word in any case | 11 | 415.69 ± 0.5% | 440.91 ± 0.2% | 663.27 ± 0.2% | 15.69 ± 0.6% | 637.59 ± 2.8% | refused | 23225.19 ± 0.3% | 415.47 ± 0.4% | 0.94 | 1.00 | 26.49 | 0.65 |
| literal: an href attribute | 12 | 291.04 ± 0.2% | 299.97 ± 0.7% | 390.36 ± 0.3% | 45.04 ± 0.9% | 498.43 ± 2.5% | 743.25 ± 0.4% | 21555.86 ± 0.2% | 290.79 ± 0.5% | 0.97 | 1.00 | 6.46 | 0.58 |
| literal: a word, second text | 10 | 472.37 ± 0.5% | 511.61 ± 0.1% | 842.59 ± 0.2% | 419.95 ± 1.2% | 536.06 ± 2.4% | 772.59 ± 0.3% | 26496.30 ± 0.2% | 473.34 ± 0.3% | 0.92 | 1.00 | 1.12 | 0.88 |
| class: two capitalized words | 23 | 412.34 ± 0.5% | 443.12 ± 0.5% | 665.25 ± 0.8% | 100.41 ± 1.3% | 500.58 ± 1.4% | 763.04 ± 0.7% | 6338.45 ± 0.1% | 412.95 ± 0.3% | 0.93 | 1.00 | 4.11 | 0.82 |
| class: a word that ends in ing | 9 | 497.43 ± 0.2% | 559.05 ± 0.2% | 1002.41 ± 0.5% | 133.35 ± 0.4% | 749.49 ± 1.9% | 1078.96 ± 0.5% | 15700.77 ± 0.1% | 497.06 ± 0.3% | 0.89 | 1.00 | 3.73 | 0.66 |
| class: a word in capitals | 16 | 465.91 ± 0.4% | 508.13 ± 0.2% | 868.65 ± 0.1% | 134.78 ± 0.4% | 748.69 ± 2.3% | 1001.09 ± 0.6% | 8331.89 ± 0.0% | 465.53 ± 0.3% | 0.92 | 1.00 | 3.46 | 0.62 |
| class: a number | 6 | 583.46 ± 0.2% | 649.86 ± 0.2% | 1318.37 ± 0.1% | 42.01 ± 1.5% | 1394.38 ± 0.8% | 1903.58 ± 0.8% | 22432.33 ± 0.1% | 583.79 ± 0.3% | 0.90 | 1.00 | 13.89 | 0.42 |
| class: two capitalized words, second text | 23 | 412.65 ± 0.4% | 442.30 ± 0.4% | 666.09 ± 0.3% | 101.84 ± 3.6% | 502.40 ± 0.8% | 752.14 ± 0.5% | 6339.64 ± 0.1% | 413.03 ± 0.4% | 0.93 | 1.00 | 4.05 | 0.82 |
| other: a word between two words | 13 | 470.04 ± 0.4% | 485.33 ± 0.4% | 766.85 ± 0.1% | 135.53 ± 1.1% | 503.07 ± 2.9% | 812.79 ± 0.6% | 14549.60 ± 0.0% | 469.95 ± 0.4% | 0.97 | 1.00 | 3.47 | 0.93 |
| other: a number before a unit, second text | 15 | 374.57 ± 0.3% | 414.58 ± 0.9% | 620.61 ± 1.3% | 39.41 ± 0.3% | 633.45 ± 10.7% | 891.41 ± 0.5% | 15145.52 ± 0.1% | 375.42 ± 0.6% | 0.90 | 1.00 | 9.50 | 0.59 |
| other: a heading's start tag | 13 | 306.60 ± 0.8% | 313.01 ± 0.4% | 413.88 ± 0.2% | 43.42 ± 0.4% | 630.87 ± 0.4% | 862.69 ± 1.2% | 17933.87 ± 0.1% | 307.58 ± 0.6% | 0.98 | 1.00 | 7.06 | 0.49 |
| other: a whole word | 11 | 489.14 ± 0.3% | 516.37 ± 0.4% | 850.47 ± 0.3% | 120.68 ± 0.3% | 561.63 ± 12.9% | 820.21 ± 0.9% | 26391.08 ± 0.3% | 489.56 ± 0.2% | 0.95 | 1.00 | 4.05 | 0.87 |
| other: a line's first word, second text | 17 | 476.91 ± 0.3% | 507.04 ± 0.2% | 847.85 ± 0.4% | 129.72 ± 0.1% | 706.82 ± 0.7% | refused | refused | 478.17 ± 0.4% | 0.94 | 1.00 | 3.68 | 0.67 |
| other: fourteen octets before an x | 16 | 100.03 ± 1.1% | 142.46 ± 0.2% | 164.77 ± 0.6% | 15.16 ± 0.4% | 452.35 ± 1.8% | 408.01 ± 0.9% | 12658.72 ± 0.4% | 100.21 ± 0.5% | 0.70 | 1.00 | 6.60 | 0.22 |
| other: a Greek word | 8 | 412.31 ± 0.2% | 551.41 ± 0.2% | 1023.09 ± 0.4% | 58.98 ± 0.4% | 1375.76 ± 1.1% | 1830.91 ± 0.7% | refused | 412.57 ± 0.4% | 0.75 | 1.00 | 6.99 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17058.90 ± 0.5% | not timed | not timed | 16038.29 ± 0.8% | 2121.07 ± 17.7% | not timed | not timed | 17042.10 ± 1.3% | | 1.00 | 1.06 | 8.04 |
| 01-literal/sherlock-casei-en | 522 | 11792.21 ± 1.6% | not timed | not timed | 3595.37 ± 0.2% | 32.56 ± 3.2% | not timed | not timed | 11859.46 ± 1.2% | | 0.99 | 3.28 | 362.21 |
| 01-literal/sherlock-ru | 724 | 17982.66 ± 0.5% | not timed | not timed | 17324.44 ± 0.2% | 1532.83 ± 9.6% | not timed | not timed | 17983.25 ± 0.2% | | 1.00 | 1.04 | 11.73 |
| 01-literal/sherlock-casei-ru | 746 | 6157.95 ± 0.3% | not timed | not timed | 3335.57 ± 0.1% | 31.26 ± 1.1% | not timed | not timed | 6155.50 ± 0.2% | | 1.00 | 1.85 | 196.97 |
| 01-literal/sherlock-zh | 30 | 18321.11 ± 0.9% | not timed | not timed | 18554.90 ± 1.7% | 2494.04 ± 12.1% | not timed | not timed | 18351.40 ± 0.7% | | 1.00 | 0.99 | 7.35 |
| 02-literal-alternate/sherlock-en | 714 | 6116.90 ± 0.2% | not timed | not timed | 3937.33 ± 0.2% | 16.63 ± 0.2% | not timed | not timed | 6130.65 ± 0.4% | | 1.00 | 1.55 | 367.72 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1973.56 ± 1.3% | not timed | not timed | 697.41 ± 0.2% | 11.11 ± 0.1% | not timed | not timed | 1980.62 ± 0.9% | | 1.00 | 2.83 | 177.63 |
| 02-literal-alternate/sherlock-ru | 899 | 5562.92 ± 0.2% | not timed | not timed | 3250.40 ± 0.1% | 22.64 ± 0.1% | not timed | not timed | 5558.67 ± 0.2% | | 1.00 | 1.71 | 245.75 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2058.37 ± 0.6% | not timed | not timed | 1230.40 ± 0.5% | 9.14 ± 0.1% | not timed | not timed | 2056.65 ± 0.6% | | 1.00 | 1.67 | 225.26 |
| 02-literal-alternate/sherlock-zh | 207 | 7342.74 ± 0.2% | not timed | not timed | 4168.84 ± 0.2% | 31.47 ± 0.2% | not timed | not timed | 7340.55 ± 0.6% | | 1.00 | 1.76 | 233.35 |
| 03-date/ascii | 111817 | 132.73 ± 0.9% | not timed | not timed | 96.69 ± 0.2% | 0.20 ± 3.7% | not timed | not timed | 132.93 ± 1.5% | | 1.00 | 1.37 | 655.46 |
| 04-ruff-noqa/real | 84 | 441.54 ± 0.1% | not timed | not timed | 465.40 ± 0.1% | 19.57 ± 1.3% | not timed | not timed | 441.49 ± 0.1% | | 1.00 | 0.95 | 22.56 |
| 04-ruff-noqa/tweaked | 44 | 834.04 ± 0.1% | not timed | not timed | 458.97 ± 0.1% | 363.90 ± 0.9% | not timed | not timed | 823.61 ± 0.2% | | 1.01 | 1.82 | 2.29 |
| 05-lexer-veryl/single | 124800 | 5.47 ± 3.2% | not timed | not timed | 4.96 ± 0.3% | 0.21 ± 1.4% | not timed | not timed | 5.51 ± 1.0% | | 0.99 | 1.10 | 26.61 |
| 06-cloud-flare-redos/original | 107 | 444.86 ± 0.1% | not timed | not timed | 215.07 ± 0.0% | 24.96 ± 0.2% | not timed | not timed | 444.87 ± 0.1% | | 1.00 | 2.07 | 17.82 |
| 06-cloud-flare-redos/simplified-short | 102 | 447.53 ± 0.1% | not timed | not timed | 226.68 ± 0.1% | 26.77 ± 0.1% | not timed | not timed | 447.55 ± 0.2% | | 1.00 | 1.97 | 16.72 |
| 06-cloud-flare-redos/simplified-long | 10000 | 627.82 ± 0.3% | not timed | not timed | 254.74 ± 0.1% | 28.85 ± 0.1% | not timed | not timed | 628.14 ± 0.0% | | 1.00 | 2.46 | 21.76 |
| 07-unicode-character-data/parse-line | 558784 | 239.31 ± 0.4% | not timed | not timed | 169.93 ± 0.2% | 42.95 ± 4.8% | not timed | not timed | 235.44 ± 2.5% | | 1.02 | 1.41 | 5.57 |
| 08-words/all-english | 56691 | 124.84 ± 0.5% | not timed | not timed | 82.87 ± 0.1% | 12.61 ± 11.5% | not timed | not timed | 125.30 ± 0.8% | | 1.00 | 1.51 | 9.90 |
| 08-words/long-english | 839 | 615.16 ± 0.4% | not timed | not timed | 596.13 ± 0.2% | 32.73 ± 0.2% | not timed | not timed | 616.57 ± 0.2% | | 1.00 | 1.03 | 18.80 |
| 09-aws-keys/full | 0 | 997.56 ± 0.2% | not timed | not timed | 462.16 ± 0.2% | 64.35 ± 4.2% | not timed | not timed | 996.89 ± 0.9% | | 1.00 | 2.16 | 15.50 |
| 09-aws-keys/quick | 0 | 967.81 ± 0.2% | not timed | not timed | 981.38 ± 0.5% | 420.11 ± 0.7% | not timed | not timed | 968.01 ± 0.2% | | 1.00 | 0.99 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 578.86 ± 2.7% | not timed | not timed | 516.89 ± 0.6% | 19.49 ± 0.2% | not timed | not timed | 577.74 ± 1.6% | | 1.00 | 1.12 | 29.71 |
| 10-bounded-repeat/letters-ru | 3475 | 507.02 ± 0.9% | not timed | not timed | 478.89 ± 0.1% | 22.02 ± 9.6% | not timed | not timed | 505.54 ± 0.9% | | 1.00 | 1.06 | 23.03 |
| 10-bounded-repeat/context | 53 | 107.96 ± 2.4% | not timed | not timed | 66.19 ± 0.7% | 19.83 ± 0.1% | not timed | not timed | 107.54 ± 2.2% | | 1.00 | 1.63 | 5.44 |
| 10-bounded-repeat/capitals | 11 | 634.20 ± 8.2% | not timed | not timed | 618.23 ± 0.1% | 36.50 ± 0.1% | not timed | not timed | 637.65 ± 8.1% | | 0.99 | 1.03 | 17.37 |
| 11-unstructured-to-json/extract | 600 | 90.07 ± 0.3% | not timed | not timed | 78.14 ± 0.1% | 49.14 ± 0.3% | not timed | not timed | 89.67 ± 0.3% | | 1.00 | 1.15 | 1.83 |
| 12-dictionary/single | 1 | 561.26 ± 1.7% | not timed | not timed | 560.95 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 562.25 ± 1.8% | | 1.00 | 1.00 | 1386.40 |
| 14-quadratic/1x | 100 | 22.30 ± 1.6% | not timed | not timed | 10.02 ± 0.2% | 0.98 ± 4.2% | not timed | not timed | 22.27 ± 1.6% | | 1.00 | 2.23 | 22.81 |
| 14-quadratic/2x | 200 | 19.96 ± 1.0% | not timed | not timed | 5.54 ± 0.3% | 0.53 ± 0.7% | not timed | not timed | 19.86 ± 0.3% | | 1.00 | 3.60 | 37.52 |
| 14-quadratic/10x | 1000 | 12.41 ± 0.5% | not timed | not timed | 1.21 ± 0.2% | 0.12 ± 1.9% | not timed | not timed | 12.36 ± 0.6% | | 1.00 | 10.23 | 107.46 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.11 ± 0.6% | not timed | not timed | 0.34 ± 0.4% | 0.54 ± 3.1% | not timed | not timed | 1.11 ± 0.7% | | 1.00 | 3.24 | 2.05 |
| 04-ruff-noqa/compile-real | 1 | 104.65 ± 1.2% | not timed | not timed | 13.95 ± 0.6% | 139.54 ± 3.9% | not timed | not timed | 104.27 ± 1.1% | | 1.00 | 7.50 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 14.51 ± 1.6% | not timed | not timed | 2.54 ± 1.0% | 6.46 ± 1.4% | not timed | not timed | 14.58 ± 1.3% | | 1.00 | 5.72 | 2.25 |
| 07-unicode-character-data/compile | 1 | 117.54 ± 1.3% | not timed | not timed | 26.24 ± 0.2% | 36.44 ± 7.4% | not timed | not timed | 117.41 ± 1.4% | | 1.00 | 4.48 | 3.23 |
| 09-aws-keys/compile-full | 1 | 54.03 ± 1.5% | not timed | not timed | 8.33 ± 0.6% | 23.34 ± 1.7% | not timed | not timed | 54.15 ± 0.4% | | 1.00 | 6.49 | 2.31 |
| 09-aws-keys/compile-quick | 1 | 183.87 ± 0.5% | not timed | not timed | 48.08 ± 0.6% | 134.77 ± 3.9% | not timed | not timed | 182.15 ± 1.1% | | 1.01 | 3.82 | 1.36 |
| 10-bounded-repeat/compile-context | 1 | 63.62 ± 1.1% | not timed | not timed | 11.23 ± 0.3% | 16.23 ± 1.8% | not timed | not timed | 63.82 ± 1.9% | | 1.00 | 5.67 | 3.92 |
| 10-bounded-repeat/compile-capitals | 1 | 78.73 ± 0.6% | not timed | not timed | 8.14 ± 0.3% | 23.99 ± 3.1% | not timed | not timed | 78.27 ± 0.8% | | 1.01 | 9.68 | 3.28 |
| 11-unstructured-to-json/compile | 1 | 180.54 ± 1.0% | not timed | not timed | 41.18 ± 0.3% | 68.20 ± 23.0% | not timed | not timed | 179.52 ± 0.5% | | 1.01 | 4.38 | 2.65 |
| 12-dictionary/compile-single | 1 | 0.34 ± 2.7% | not timed | not timed | 0.07 ± 0.7% | 0.10 ± 16.1% | not timed | not timed | 0.35 ± 0.8% | | 0.99 | 4.97 | 3.59 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.56 ± 2.1% | not timed | not timed | 6.48 ± 0.1% | 0.58 ± 8.2% | not timed | not timed | 7.63 ± 0.4% | | 0.99 | 1.17 | 12.95 |
| dictionary/search/english-10 | 690 | 366.38 ± 6.0% | not timed | not timed | 166.90 ± 0.4% | 0.00 ± 0.2% | not timed | not timed | 408.42 ± 11.0% | | 0.90 | 2.20 | 133786.67 |
| dictionary/search/english-15 | 15 | 560.60 ± 1.7% | not timed | not timed | 561.90 ± 0.2% | 0.37 ± 0.2% | not timed | not timed | 561.52 ± 1.4% | | 1.00 | 1.00 | 1522.54 |
| folly/awyer-inn-busted | 1 | 21177.28 ± 0.1% | not timed | not timed | 142.44 ± 0.1% | 43.79 ± 0.1% | not timed | not timed | 21156.27 ± 0.1% | | 1.00 | 148.68 | 483.63 |
| folly/literal-never-match-rare | 0 | 21128.37 ± 0.7% | not timed | not timed | 19957.20 ± 0.2% | 41019.02 ± 0.3% | not timed | not timed | 21130.42 ± 0.2% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12890.86 ± 2.9% | not timed | not timed | 19892.77 ± 0.2% | 2188.56 ± 1.0% | not timed | not timed | 12903.23 ± 2.7% | | 1.00 | 0.65 | 5.89 |
| folly/literal-never-match-tricksy | 1 | 8937.57 ± 0.3% | not timed | not timed | 4415.55 ± 0.1% | 3009.19 ± 0.6% | not timed | not timed | 8939.44 ± 0.1% | | 1.00 | 2.02 | 2.97 |
| grep/every-line | 239963 | 1312.86 ± 0.5% | not timed | not timed | 941.07 ± 0.9% | 385.48 ± 17.8% | not timed | not timed | 1316.74 ± 0.4% | | 1.00 | 1.40 | 3.41 |
| grep/long-words-ascii | 5073 | 528.73 ± 0.2% | not timed | not timed | 467.70 ± 0.1% | 45.91 ± 7.7% | not timed | not timed | 528.40 ± 0.4% | | 1.00 | 1.13 | 11.52 |
| imported/leipzig/twain | 811 | 18992.71 ± 3.2% | not timed | not timed | 19672.98 ± 0.2% | 11859.68 ± 11.5% | not timed | not timed | 19049.64 ± 1.0% | | 1.00 | 0.97 | 1.60 |
| imported/leipzig/twain-insensitive | 965 | 9684.26 ± 1.6% | not timed | not timed | 4252.85 ± 0.1% | 37.71 ± 0.3% | not timed | not timed | 9792.35 ± 1.7% | | 0.99 | 2.28 | 256.83 |
| imported/leipzig/shing | 1540 | 14370.05 ± 2.7% | not timed | not timed | 13539.77 ± 0.7% | 34.06 ± 0.1% | not timed | not timed | 14760.83 ± 3.5% | | 0.97 | 1.06 | 421.87 |
| imported/leipzig/huck-saw | 262 | 8292.97 ± 3.0% | not timed | not timed | 5602.02 ± 0.1% | 31.91 ± 0.2% | not timed | not timed | 8453.54 ± 2.6% | | 0.98 | 1.48 | 259.89 |
| imported/leipzig/word-ending-nn | 262 | 602.51 ± 0.5% | not timed | not timed | 615.70 ± 0.3% | 24.71 ± 0.8% | not timed | not timed | 604.68 ± 0.3% | | 1.00 | 0.98 | 24.38 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10254.89 ± 0.7% | not timed | not timed | 4508.09 ± 0.7% | 11.52 ± 0.2% | not timed | not timed | 10300.33 ± 1.2% | | 1.00 | 2.27 | 890.55 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7833.97 ± 1.3% | not timed | not timed | 5487.99 ± 0.1% | 16.85 ± 0.1% | not timed | not timed | 7896.02 ± 1.3% | | 0.99 | 1.43 | 464.88 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4194.20 ± 0.8% | not timed | not timed | 421.90 ± 2.1% | 11.11 ± 0.1% | not timed | not timed | 4188.77 ± 0.8% | | 1.00 | 9.94 | 377.43 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7387.28 ± 1.8% | not timed | not timed | 615.24 ± 0.1% | 11.13 ± 0.0% | not timed | not timed | 7495.83 ± 2.1% | | 0.99 | 12.01 | 663.86 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7226.45 ± 2.1% | not timed | not timed | 615.42 ± 0.1% | 9.75 ± 0.0% | not timed | not timed | 7320.42 ± 21.2% | | 0.99 | 11.74 | 740.81 |
| imported/leipzig/tom-river | 2 | 6499.46 ± 3.8% | not timed | not timed | 5147.51 ± 20.2% | 31.01 ± 0.1% | not timed | not timed | 6597.44 ± 1.6% | | 0.99 | 1.26 | 209.61 |
| imported/leipzig/ing | 78424 | 602.49 ± 0.5% | not timed | not timed | 571.56 ± 0.1% | 28.08 ± 3.4% | not timed | not timed | 603.09 ± 0.8% | | 1.00 | 1.05 | 21.46 |
| imported/leipzig/ing-whitespace | 55248 | 1936.34 ± 1.4% | not timed | not timed | 2081.52 ± 1.0% | 20.55 ± 2.9% | not timed | not timed | 1941.79 ± 0.5% | | 1.00 | 0.93 | 94.21 |
| imported/leipzig/awyer-inn | 209 | 6359.45 ± 1.2% | not timed | not timed | 4281.73 ± 0.1% | 22.75 ± 0.0% | not timed | not timed | 6436.86 ± 1.0% | | 0.99 | 1.49 | 279.58 |
| imported/leipzig/quotes-bounded | 8886 | 2395.45 ± 0.9% | not timed | not timed | 3028.64 ± 0.2% | 38.29 ± 0.1% | not timed | not timed | 2410.30 ± 1.0% | | 0.99 | 0.79 | 62.56 |
| imported/leipzig/non-ascii-alternate | 2 | 12850.71 ± 2.6% | not timed | not timed | 5668.11 ± 0.2% | 51.03 ± 0.1% | not timed | not timed | 13096.21 ± 2.4% | | 0.98 | 2.27 | 251.83 |
| imported/leipzig/math-symbols | 69 | 1978.38 ± 1.2% | not timed | not timed | 619.32 ± 0.1% | 36.49 ± 0.5% | not timed | not timed | 1980.00 ± 0.6% | | 1.00 | 3.19 | 54.22 |
| imported/leipzig/bounded-strings-ending-z | 0 | 576.40 ± 0.2% | not timed | not timed | 617.90 ± 0.1% | 22.54 ± 0.2% | not timed | not timed | 574.02 ± 0.1% | | 1.00 | 0.93 | 25.57 |
| imported/lh3lh3-reb/uri | 17549 | 918.67 ± 0.1% | not timed | not timed | 1067.74 ± 0.1% | 28.14 ± 2.3% | not timed | not timed | 920.22 ± 0.3% | | 1.00 | 0.86 | 32.65 |
| imported/lh3lh3-reb/email | 15057 | 1327.52 ± 0.2% | not timed | not timed | 1158.38 ± 0.2% | 30.97 ± 0.9% | not timed | not timed | 1329.69 ± 0.1% | | 1.00 | 1.15 | 42.87 |
| imported/lh3lh3-reb/date | 668 | 1105.03 ± 0.4% | not timed | not timed | 1031.60 ± 0.1% | 51.18 ± 3.8% | not timed | not timed | 1106.64 ± 0.2% | | 1.00 | 1.07 | 21.59 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 660.20 ± 0.2% | not timed | not timed | 422.18 ± 0.1% | 15.77 ± 0.5% | not timed | not timed | 659.22 ± 0.1% | | 1.00 | 1.56 | 41.87 |
| imported/mariomka/email | 92 | 23635.19 ± 0.8% | not timed | not timed | 29515.82 ± 0.8% | 32.85 ± 0.1% | not timed | not timed | 23593.54 ± 0.9% | | 1.00 | 0.80 | 719.50 |
| imported/mariomka/uri | 5301 | 5586.38 ± 0.9% | not timed | not timed | 6118.51 ± 0.4% | 32.83 ± 0.8% | not timed | not timed | 5450.41 ± 1.2% | | 1.02 | 0.91 | 170.15 |
| imported/mariomka/ip | 5 | 2569.22 ± 2.8% | not timed | not timed | 2967.40 ± 0.4% | 21.04 ± 0.3% | not timed | not timed | 2566.79 ± 3.5% | | 1.00 | 0.87 | 122.14 |
| imported/rsc/no-exponential | 0 | 607.12 ± 0.5% | not timed | not timed | 319.22 ± 0.1% | 23.83 ± 0.3% | not timed | not timed | 605.17 ± 0.4% | | 1.00 | 1.90 | 25.48 |
| imported/rsc/literal | 1 | 2419.98 ± 8.3% | not timed | not timed | 1634.72 ± 3.9% | 191.36 ± 20.2% | not timed | not timed | 2421.51 ± 8.4% | | 1.00 | 1.48 | 12.65 |
| imported/rsc/not-literal | 2 | 880.86 ± 2.0% | not timed | not timed | 721.19 ± 0.2% | 46.41 ± 7.9% | not timed | not timed | 881.73 ± 0.2% | | 1.00 | 1.22 | 18.98 |
| imported/rsc/match-class | 1 | 1721.02 ± 0.2% | not timed | not timed | 1593.40 ± 0.4% | 58.74 ± 13.3% | not timed | not timed | 1725.00 ± 2.5% | | 1.00 | 1.08 | 29.30 |
| imported/rsc/match-class-in-range | 1 | 1721.76 ± 11.2% | not timed | not timed | 2317.10 ± 6.4% | 59.88 ± 1.2% | not timed | not timed | 1715.16 ± 0.3% | | 1.00 | 0.74 | 28.76 |
| imported/rsc/match-class-unicode | 1 | 552.34 ± 1.8% | not timed | not timed | 513.66 ± 0.1% | 72.24 ± 7.9% | not timed | not timed | 552.73 ± 0.3% | | 1.00 | 1.08 | 7.65 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1444.75 ± 0.2% | not timed | not timed | 950.04 ± 0.0% | 228.27 ± 0.4% | not timed | not timed | 1449.61 ± 0.1% | | 1.00 | 1.52 | 6.33 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21570.30 ± 0.1% | not timed | not timed | 14020.96 ± 0.1% | 3427.17 ± 0.6% | not timed | not timed | 21689.01 ± 0.1% | | 0.99 | 1.54 | 6.29 |
| imported/rsc/anchored-literal-short-match | 4 | 716.54 ± 1.3% | not timed | not timed | 481.89 ± 0.5% | 83.61 ± 9.1% | not timed | not timed | 718.82 ± 1.9% | | 1.00 | 1.49 | 8.57 |
| imported/rsc/anchored-literal-long-match | 4 | 10518.89 ± 2.7% | not timed | not timed | 7284.04 ± 0.3% | 1227.64 ± 9.9% | not timed | not timed | 10774.55 ± 2.7% | | 0.98 | 1.44 | 8.57 |
| imported/rsc/one-pass-short | 17 | 426.34 ± 7.2% | not timed | not timed | 212.90 ± 0.2% | 31.67 ± 16.3% | not timed | not timed | 427.14 ± 1.9% | | 1.00 | 2.00 | 13.46 |
| imported/rsc/one-pass-short-not | 17 | 276.48 ± 2.4% | not timed | not timed | 224.69 ± 0.1% | 29.60 ± 11.1% | not timed | not timed | 280.83 ± 0.1% | | 0.98 | 1.23 | 9.34 |
| imported/rsc/one-pass-long-prefix | 26 | 380.82 ± 1.8% | not timed | not timed | 279.53 ± 0.3% | 96.86 ± 13.4% | not timed | not timed | 384.51 ± 2.0% | | 0.99 | 1.36 | 3.93 |
| imported/rsc/one-pass-long-prefix-not | 26 | 374.95 ± 8.4% | not timed | not timed | 280.27 ± 0.5% | 65.44 ± 16.3% | not timed | not timed | 385.78 ± 0.5% | | 0.97 | 1.34 | 5.73 |
| imported/rsc/long-needle1 | 31 | 21859.77 ± 0.4% | not timed | not timed | 20096.53 ± 0.2% | 3.76 ± 0.2% | not timed | not timed | 21871.89 ± 0.1% | | 1.00 | 1.09 | 5812.19 |
| imported/rsc/long-needle2 | 31 | 22047.78 ± 0.2% | not timed | not timed | 216.68 ± 0.1% | 3.76 ± 0.1% | not timed | not timed | 22053.53 ± 0.2% | | 1.00 | 101.75 | 5863.59 |
| imported/rsc/easy0-32 | 26 | 1409.30 ± 1.9% | not timed | not timed | 1645.52 ± 0.1% | 148.50 ± 18.3% | not timed | not timed | 1405.16 ± 0.2% | | 1.00 | 0.86 | 9.49 |
| imported/rsc/easy0-1k | 26 | 12961.03 ± 1.9% | not timed | not timed | 12734.45 ± 0.4% | 2315.66 ± 16.6% | not timed | not timed | 12962.00 ± 0.1% | | 1.00 | 1.02 | 5.60 |
| imported/rsc/easy0-32k | 26 | 22693.43 ± 1.8% | not timed | not timed | 20415.97 ± 0.1% | 18849.98 ± 18.7% | not timed | not timed | 22700.25 ± 0.1% | | 1.00 | 1.11 | 1.20 |
| imported/rsc/easy0-1mb | 26 | 21159.98 ± 2.7% | not timed | not timed | 19376.87 ± 0.7% | 35100.81 ± 4.8% | not timed | not timed | 20963.43 ± 2.1% | | 1.01 | 1.09 | 0.60 |
| imported/rsc/easy1-32 | 19 | 805.18 ± 8.9% | not timed | not timed | 638.24 ± 0.7% | 138.78 ± 21.2% | not timed | not timed | 813.32 ± 1.9% | | 0.99 | 1.26 | 5.80 |
| imported/rsc/easy1-1k | 19 | 16497.04 ± 3.1% | not timed | not timed | 12998.22 ± 0.4% | 2479.32 ± 16.7% | not timed | not timed | 16625.12 ± 2.0% | | 0.99 | 1.27 | 6.65 |
| imported/rsc/easy1-32k | 19 | 516829.29 ± 2.6% | not timed | not timed | 406172.35 ± 0.1% | 20611.04 ± 32.6% | not timed | not timed | 522435.16 ± 0.0% | | 0.99 | 1.27 | 25.08 |
| imported/rsc/easy1-1mb | 19 | 16578576.26 ± 0.1% | not timed | not timed | 13035704.30 ± 0.1% | 37749.02 ± 2.4% | not timed | not timed | 16709199.64 ± 0.1% | | 0.99 | 1.27 | 439.18 |
| imported/rsc/medium-32 | 27 | 784.60 ± 1.7% | not timed | not timed | 621.11 ± 0.1% | 69.93 ± 10.3% | not timed | not timed | 774.55 ± 0.2% | | 1.01 | 1.26 | 11.22 |
| imported/rsc/medium-1k | 27 | 13978.30 ± 0.5% | not timed | not timed | 11293.23 ± 0.5% | 72.37 ± 0.1% | not timed | not timed | 13811.71 ± 0.4% | | 1.01 | 1.24 | 193.14 |
| imported/rsc/medium-32k | 27 | 432891.78 ± 0.1% | not timed | not timed | 349178.86 ± 0.1% | 48.52 ± 0.1% | not timed | not timed | 431399.10 ± 0.4% | | 1.00 | 1.24 | 8922.16 |
| imported/rsc/medium-1mb | 27 | 13990598.15 ± 0.4% | not timed | not timed | 11253208.93 ± 0.7% | 48.35 ± 0.1% | not timed | not timed | 13913610.34 ± 0.1% | | 1.01 | 1.24 | 289336.06 |
| imported/rsc/hard-32 | 58 | 421.52 ± 1.8% | not timed | not timed | 368.10 ± 0.2% | 49.70 ± 7.6% | not timed | not timed | 424.55 ± 0.1% | | 0.99 | 1.15 | 8.48 |
| imported/rsc/hard-1k | 27 | 13527.44 ± 0.5% | not timed | not timed | 11584.79 ± 0.1% | 40.82 ± 0.1% | not timed | not timed | 13604.02 ± 0.3% | | 0.99 | 1.17 | 331.41 |
| imported/rsc/hard-32k | 27 | 423909.19 ± 0.3% | not timed | not timed | 360250.29 ± 0.7% | 29.38 ± 0.1% | not timed | not timed | 424738.14 ± 0.2% | | 1.00 | 1.18 | 14430.25 |
| imported/rsc/hard-1mb | 51 | 8414878.73 ± 0.3% | not timed | not timed | 7233377.92 ± 0.1% | 29.42 ± 0.1% | not timed | not timed | 8463089.91 ± 0.2% | | 0.99 | 1.16 | 286024.69 |
| imported/rsc/reallyhard0-32 | 58 | 267.07 ± 2.3% | not timed | not timed | 222.17 ± 0.1% | 49.72 ± 7.2% | not timed | not timed | 268.27 ± 0.1% | | 1.00 | 1.20 | 5.37 |
| imported/rsc/reallyhard0-1k | 27 | 585.56 ± 0.4% | not timed | not timed | 581.71 ± 0.0% | 40.72 ± 0.3% | not timed | not timed | 582.33 ± 0.4% | | 1.01 | 1.01 | 14.38 |
| imported/rsc/reallyhard0-32k | 27 | 604.69 ± 0.3% | not timed | not timed | 616.98 ± 0.1% | 29.41 ± 0.1% | not timed | not timed | 600.97 ± 0.3% | | 1.01 | 0.98 | 20.56 |
| imported/rsc/reallyhard0-1mb | 51 | 576.21 ± 0.2% | not timed | not timed | 612.93 ± 0.1% | 29.40 ± 0.2% | not timed | not timed | 571.23 ± 0.8% | | 1.01 | 0.94 | 19.60 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.96 ± 5.7% | not timed | not timed | 195.80 ± 0.1% | 61.10 ± 6.8% | not timed | not timed | 292.32 ± 1.9% | | 1.00 | 1.49 | 4.78 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6959.54 ± 0.3% | not timed | not timed | 5946.24 ± 0.1% | 34.47 ± 2.3% | not timed | not timed | 6979.87 ± 0.2% | | 1.00 | 1.17 | 201.88 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21747.24 ± 0.1% | not timed | not timed | 19273.17 ± 0.1% | 25.00 ± 0.4% | not timed | not timed | 21757.46 ± 0.1% | | 1.00 | 1.13 | 869.76 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21415.59 ± 1.6% | not timed | not timed | 19698.73 ± 2.5% | 25.07 ± 0.3% | not timed | not timed | 21433.37 ± 0.4% | | 1.00 | 1.09 | 854.23 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 285.14 ± 1.9% | not timed | not timed | 214.17 ± 0.4% | 61.07 ± 15.4% | not timed | not timed | 285.02 ± 1.7% | | 1.00 | 1.33 | 4.67 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5886.22 ± 0.2% | not timed | not timed | 6196.72 ± 0.2% | 34.44 ± 1.9% | not timed | not timed | 5882.02 ± 0.1% | | 1.00 | 0.95 | 170.91 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21070.13 ± 0.1% | not timed | not timed | 19270.25 ± 0.1% | 25.03 ± 0.1% | not timed | not timed | 21085.42 ± 0.1% | | 1.00 | 1.09 | 841.91 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20592.45 ± 1.1% | not timed | not timed | 19047.18 ± 1.1% | 24.58 ± 2.7% | not timed | not timed | 20653.77 ± 0.4% | | 1.00 | 1.08 | 837.64 |
| imported/sherlock/name-sherlock | 776 | 19285.31 ± 2.4% | not timed | not timed | 18166.37 ± 1.0% | 9958.70 ± 24.7% | not timed | not timed | 19251.51 ± 1.8% | | 1.00 | 1.06 | 1.94 |
| imported/sherlock/name-holmes | 2766 | 14446.59 ± 1.4% | not timed | not timed | 15280.59 ± 0.7% | 3088.86 ± 19.4% | not timed | not timed | 14630.19 ± 2.0% | | 0.99 | 0.95 | 4.68 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19295.19 ± 2.0% | not timed | not timed | 18126.73 ± 0.4% | 7969.88 ± 18.8% | not timed | not timed | 19268.40 ± 2.3% | | 1.00 | 1.06 | 2.42 |
| imported/sherlock/name-sherlock-casei | 816 | 15238.77 ± 0.5% | not timed | not timed | 4015.05 ± 0.1% | 32.55 ± 0.5% | not timed | not timed | 15267.34 ± 0.4% | | 1.00 | 3.80 | 468.14 |
| imported/sherlock/name-holmes-casei | 2802 | 9357.43 ± 4.9% | not timed | not timed | 3309.99 ± 0.1% | 37.70 ± 0.3% | not timed | not timed | 9346.24 ± 1.6% | | 1.00 | 2.83 | 248.21 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12198.14 ± 1.0% | not timed | not timed | 3945.99 ± 0.3% | 32.55 ± 0.8% | not timed | not timed | 12213.07 ± 0.3% | | 1.00 | 3.09 | 374.73 |
| imported/sherlock/name-whitespace | 1461 | 15111.29 ± 7.4% | not timed | not timed | 14257.11 ± 1.1% | 7052.39 ± 29.2% | not timed | not timed | 15179.87 ± 6.1% | | 1.00 | 1.06 | 2.14 |
| imported/sherlock/name-alt1 | 1142 | 11523.17 ± 1.5% | not timed | not timed | 15958.63 ± 1.1% | 4145.20 ± 20.7% | not timed | not timed | 11449.48 ± 2.8% | | 1.01 | 0.72 | 2.78 |
| imported/sherlock/name-alt2 | 3542 | 8803.06 ± 1.0% | not timed | not timed | 3828.22 ± 0.2% | 31.15 ± 0.2% | not timed | not timed | 8770.23 ± 0.7% | | 1.00 | 2.30 | 282.59 |
| imported/sherlock/name-alt3 | 4507 | 5525.95 ± 0.2% | not timed | not timed | 3626.35 ± 0.2% | 9.94 ± 0.3% | not timed | not timed | 5543.20 ± 0.6% | | 1.00 | 1.52 | 555.81 |
| imported/sherlock/name-alt3-casei | 4593 | 1529.03 ± 2.5% | not timed | not timed | 284.04 ± 0.2% | 6.46 ± 0.2% | not timed | not timed | 1534.51 ± 1.9% | | 1.00 | 5.38 | 236.55 |
| imported/sherlock/name-alt4 | 3686 | 6390.44 ± 0.5% | not timed | not timed | 3786.02 ± 0.3% | 31.33 ± 0.2% | not timed | not timed | 6380.39 ± 0.2% | | 1.00 | 1.69 | 203.98 |
| imported/sherlock/name-alt4-casei | 4254 | 2796.82 ± 2.5% | not timed | not timed | 2573.28 ± 0.3% | 19.87 ± 0.1% | not timed | not timed | 2804.94 ± 1.6% | | 1.00 | 1.09 | 140.74 |
| imported/sherlock/name-alt5 | 4028 | 6338.67 ± 0.6% | not timed | not timed | 3745.93 ± 0.1% | 21.63 ± 0.1% | not timed | not timed | 6340.09 ± 0.3% | | 1.00 | 1.69 | 293.09 |
| imported/sherlock/name-alt5-casei | 4104 | 3519.64 ± 2.4% | not timed | not timed | 2226.30 ± 0.1% | 14.35 ± 0.1% | not timed | not timed | 3514.93 ± 0.9% | | 1.00 | 1.58 | 245.26 |
| imported/sherlock/no-match-uncommon | 0 | 21178.15 ± 1.1% | not timed | not timed | 19116.60 ± 1.2% | 34724.17 ± 0.4% | not timed | not timed | 21209.95 ± 1.0% | | 1.00 | 1.11 | 0.61 |
| imported/sherlock/no-match-common | 0 | 19220.69 ± 0.4% | not timed | not timed | 18986.89 ± 0.9% | 1295.08 ± 0.3% | not timed | not timed | 19200.80 ± 1.0% | | 1.00 | 1.01 | 14.84 |
| imported/sherlock/no-match-really-common | 0 | 15100.92 ± 0.4% | not timed | not timed | 18239.59 ± 1.3% | 1279.91 ± 0.8% | not timed | not timed | 15099.91 ± 0.4% | | 1.00 | 0.83 | 11.80 |
| imported/sherlock/the-lower | 21654 | 2225.43 ± 1.2% | not timed | not timed | 2330.44 ± 0.4% | 245.71 ± 16.9% | not timed | not timed | 2236.26 ± 7.9% | | 1.00 | 0.95 | 9.06 |
| imported/sherlock/the-upper | 2223 | 12121.51 ± 0.8% | not timed | not timed | 13417.03 ± 0.7% | 2712.66 ± 17.2% | not timed | not timed | 12188.03 ± 1.9% | | 0.99 | 0.90 | 4.47 |
| imported/sherlock/the-casei | 23961 | 1933.87 ± 0.4% | not timed | not timed | 1316.67 ± 0.4% | 34.80 ± 28.9% | not timed | not timed | 1935.86 ± 1.5% | | 1.00 | 1.47 | 55.56 |
| imported/sherlock/everything-greedy | 581881 | 279.25 ± 1.1% | not timed | not timed | 165.32 ± 0.2% | 28.74 ± 34.3% | not timed | not timed | 279.70 ± 1.0% | | 1.00 | 1.69 | 9.72 |
| imported/sherlock/everything-greedy-nl | 594933 | 491.67 ± 0.1% | not timed | not timed | 212.80 ± 0.1% | 33.04 ± 0.1% | not timed | not timed | 489.74 ± 0.2% | | 1.00 | 2.31 | 14.88 |
| imported/sherlock/letters | 447175 | 60.19 ± 0.4% | not timed | not timed | 32.91 ± 0.1% | 5.99 ± 13.9% | not timed | not timed | 60.30 ± 0.8% | | 1.00 | 1.83 | 10.04 |
| imported/sherlock/letters-upper | 14180 | 442.62 ± 4.1% | not timed | not timed | 370.81 ± 0.1% | 29.37 ± 21.8% | not timed | not timed | 445.93 ± 0.2% | | 0.99 | 1.19 | 15.07 |
| imported/sherlock/letters-lower | 432995 | 61.13 ± 0.6% | not timed | not timed | 33.90 ± 0.2% | 4.89 ± 32.5% | not timed | not timed | 61.38 ± 0.6% | | 1.00 | 1.80 | 12.50 |
| imported/sherlock/words | 447639 | 112.75 ± 1.2% | not timed | not timed | 82.59 ± 0.1% | 14.08 ± 10.8% | not timed | not timed | 112.70 ± 0.9% | | 1.00 | 1.37 | 8.01 |
| imported/sherlock/before-holmes | 4073 | 10240.51 ± 0.5% | not timed | not timed | 8398.08 ± 0.4% | 24.15 ± 1.3% | not timed | not timed | 10243.51 ± 0.2% | | 1.00 | 1.22 | 423.98 |
| imported/sherlock/before-after-holmes | 2593 | 9632.78 ± 0.6% | not timed | not timed | 9422.55 ± 0.3% | 24.01 ± 2.7% | not timed | not timed | 9633.59 ± 0.6% | | 1.00 | 1.02 | 401.26 |
| imported/sherlock/holmes-cochar-watson | 150 | 5227.88 ± 0.1% | not timed | not timed | 3426.80 ± 0.2% | 31.05 ± 0.0% | not timed | not timed | 5235.96 ± 0.3% | | 1.00 | 1.53 | 168.37 |
| imported/sherlock/holmes-coword-watson | 14309 | 1257.38 ± 5.5% | not timed | not timed | 1125.01 ± 0.2% | 6.76 ± 0.4% | not timed | not timed | 1273.46 ± 4.9% | | 0.99 | 1.12 | 185.99 |
| imported/sherlock/quotes | 14437 | 1462.75 ± 0.3% | not timed | not timed | 1754.81 ± 0.3% | 35.09 ± 0.1% | not timed | not timed | 1471.25 ± 0.2% | | 0.99 | 0.83 | 41.69 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16949.08 ± 0.3% | not timed | not timed | 15796.27 ± 0.5% | 36.83 ± 0.3% | not timed | not timed | 16996.99 ± 0.4% | | 1.00 | 1.07 | 460.20 |
| imported/sherlock/word-ending-n | 35297 | 475.74 ± 3.3% | not timed | not timed | 410.51 ± 0.2% | 23.56 ± 25.4% | not timed | not timed | 474.39 ± 0.2% | | 1.00 | 1.16 | 20.19 |
| imported/sherlock/repeated-class-negation | 2130 | 12321.64 ± 0.6% | not timed | not timed | 10779.21 ± 1.6% | 11.60 ± 0.3% | not timed | not timed | 12308.69 ± 0.5% | | 1.00 | 1.14 | 1062.60 |
| imported/sherlock/ing-suffix | 20547 | 559.47 ± 0.3% | not timed | not timed | 516.95 ± 0.1% | 28.85 ± 0.2% | not timed | not timed | 560.44 ± 0.3% | | 1.00 | 1.08 | 19.39 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1661.46 ± 0.3% | not timed | not timed | 2096.54 ± 0.5% | 20.52 ± 0.1% | not timed | not timed | 1656.18 ± 0.2% | | 1.00 | 0.79 | 80.98 |
| opt/accelerate/whole-line | 239963 | 459.27 ± 0.3% | not timed | not timed | 372.07 ± 1.1% | 92.21 ± 14.7% | not timed | not timed | 458.50 ± 0.2% | | 1.00 | 1.23 | 4.98 |
| opt/accelerate/non-dna | 16745 | 426.60 ± 0.6% | not timed | not timed | 399.48 ± 0.1% | 29.50 ± 66.2% | not timed | not timed | 429.58 ± 0.7% | | 0.99 | 1.07 | 14.46 |
| opt/backtrack/words-english | 40536 | 130.13 ± 1.8% | not timed | not timed | 94.66 ± 0.1% | 19.63 ± 8.2% | not timed | not timed | 130.27 ± 1.9% | | 1.00 | 1.37 | 6.63 |
| opt/fixed-length/too-small-ascii | 0 | 1331.09 ± 0.8% | not timed | not timed | 692.53 ± 1.1% | 79.86 ± 0.6% | not timed | not timed | 1334.40 ± 1.5% | | 1.00 | 1.92 | 16.67 |
| opt/fixed-length/too-big-ascii | 0 | 10469.09 ± 0.6% | not timed | not timed | 5764.18 ± 0.1% | 125.08 ± 0.4% | not timed | not timed | 10410.67 ± 1.7% | | 1.01 | 1.82 | 83.70 |
| opt/fixed-length/go33484-1 | 0 | 2004801.12 ± 0.6% | not timed | not timed | 1106096.87 ± 0.1% | 61163.18 ± 0.2% | not timed | not timed | 1993996.31 ± 0.7% | | 1.01 | 1.81 | 32.78 |
| opt/fixed-length/go33484-2 | 0 | 1996595.20 ± 0.6% | not timed | not timed | 1101326.01 ± 0.1% | 32352.91 ± 0.6% | not timed | not timed | 1985500.85 ± 0.9% | | 1.01 | 1.81 | 61.71 |
| opt/fixed-length/go33484-3 | 0 | 200301.34 ± 0.8% | not timed | not timed | 111129.00 ± 0.6% | 749.96 ± 0.1% | not timed | not timed | 198703.75 ± 1.2% | | 1.01 | 1.80 | 267.08 |
| opt/literal-alt/one-pattern | 1 | 559.17 ± 11.1% | not timed | not timed | 541.89 ± 0.1% | 0.40 ± 0.2% | not timed | not timed | 561.05 ± 1.8% | | 1.00 | 1.03 | 1411.57 |
| opt/onepass/fn-predicate | 916 | 379.37 ± 0.7% | not timed | not timed | 335.30 ± 0.1% | 201.60 ± 14.2% | not timed | not timed | 377.39 ± 0.8% | | 1.01 | 1.13 | 1.88 |
| opt/onepass/first-three-words-english | 35128 | 179.04 ± 8.7% | not timed | not timed | 199.88 ± 0.1% | 80.81 ± 11.2% | not timed | not timed | 183.49 ± 2.2% | | 0.98 | 0.90 | 2.22 |
| opt/prefilter/literal-english | 1 | 19204.42 ± 0.4% | not timed | not timed | 19796.13 ± 0.4% | 17412.79 ± 0.7% | not timed | not timed | 19230.99 ± 0.6% | | 1.00 | 0.97 | 1.10 |
| opt/prefilter/literal-casei-english | 1 | 13378.35 ± 0.1% | not timed | not timed | 4309.13 ± 0.1% | 32.69 ± 0.3% | not timed | not timed | 13389.53 ± 0.4% | | 1.00 | 3.10 | 409.26 |
| opt/prefilter/literal-russian | 1 | 21360.32 ± 0.3% | not timed | not timed | 19938.54 ± 0.5% | 3323.87 ± 0.2% | not timed | not timed | 21400.86 ± 0.3% | | 1.00 | 1.07 | 6.43 |
| opt/prefilter/literal-casei-russian | 1 | 8529.33 ± 0.3% | not timed | not timed | 3892.95 ± 0.2% | 31.81 ± 0.3% | not timed | not timed | 8560.61 ± 0.3% | | 1.00 | 2.19 | 268.10 |
| opt/prefilter/rust-functions | 948 | 6770.11 ± 0.8% | not timed | not timed | 8911.02 ± 0.7% | 1870.43 ± 0.4% | not timed | not timed | 6772.84 ± 0.5% | | 1.00 | 0.76 | 3.62 |
| opt/reverse-anchored/word-end | 1 | 29667703.64 ± 0.3% | not timed | not timed | 21284671.92 ± 0.2% | 50.18 ± 0.1% | not timed | not timed | 29677733.21 ± 0.1% | | 1.00 | 1.39 | 591210.66 |
| opt/reverse-inner/holmes | 2593 | 9615.70 ± 0.4% | not timed | not timed | 9448.19 ± 0.3% | 23.78 ± 1.5% | not timed | not timed | 9620.49 ± 0.8% | | 1.00 | 1.02 | 404.32 |
| opt/reverse-inner/email | 47 | 34425.36 ± 1.5% | not timed | not timed | 42804.47 ± 2.0% | 32.12 ± 0.6% | not timed | not timed | 34823.18 ± 3.3% | | 0.99 | 0.80 | 1071.77 |
| opt/reverse-inner/factored-prefix | 3542 | 593.88 ± 0.5% | not timed | not timed | 597.12 ± 0.1% | 12.57 ± 0.1% | not timed | not timed | 594.63 ± 0.4% | | 1.00 | 0.99 | 47.26 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20356.26 ± 0.1% | not timed | not timed | 614.22 ± 0.5% | 75.22 ± 0.1% | not timed | not timed | 20468.67 ± 0.2% | | 0.99 | 33.14 | 270.61 |
| opt/reverse-inner/no-quadratic-forward | 0 | 647.50 ± 5.6% | not timed | not timed | 288.01 ± 0.1% | 24.78 ± 0.1% | not timed | not timed | 649.41 ± 4.8% | | 1.00 | 2.25 | 26.13 |
| opt/reverse-suffix/holmes | 4073 | 10214.46 ± 0.5% | not timed | not timed | 8368.29 ± 0.3% | 24.22 ± 0.3% | not timed | not timed | 10222.42 ± 0.4% | | 1.00 | 1.22 | 421.77 |
| opt/reverse-suffix/no-quadratic | 0 | 20481.51 ± 0.1% | not timed | not timed | 612.69 ± 0.3% | 75.20 ± 0.2% | not timed | not timed | 20603.76 ± 0.1% | | 0.99 | 33.43 | 272.35 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.76 ± 2.5% | not timed | not timed | 132.50 ± 0.5% | 13.00 ± 15.2% | not timed | not timed | 155.34 ± 3.7% | | 1.03 | 1.21 | 12.37 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 161.51 ± 4.3% | not timed | not timed | 130.80 ± 0.1% | 12.79 ± 14.9% | not timed | not timed | 160.21 ± 2.9% | | 1.01 | 1.23 | 12.62 |
| reported/i1095-word-repetition/unicode-search | 512 | 205.00 ± 23.8% | not timed | not timed | 0.54 ± 0.4% | 113.29 ± 0.3% | not timed | not timed | 204.36 ± 25.7% | | 1.00 | 376.59 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 322.12 ± 0.3% | not timed | not timed | 291.80 ± 0.0% | 104.20 ± 2.3% | not timed | not timed | 316.77 ± 0.5% | | 1.02 | 1.10 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 10224.91 ± 1.2% | not timed | not timed | 4501.45 ± 2.1% | 11.54 ± 0.2% | not timed | not timed | 10306.43 ± 2.2% | | 0.99 | 2.27 | 886.40 |
| reported/i13-subset-regex/original-unicode | 4094 | 10237.99 ± 5.2% | not timed | not timed | 252.05 ± 3.2% | 11.54 ± 1.1% | not timed | not timed | 10228.80 ± 1.2% | | 1.00 | 40.62 | 887.07 |
| reported/i13-subset-regex/big-ascii | 1955 | 9763.25 ± 1.9% | not timed | not timed | 67.81 ± 3.8% | 9.86 ± 0.2% | not timed | not timed | 9737.21 ± 2.1% | | 1.00 | 143.98 | 990.04 |
| reported/i13-subset-regex/big-unicode | 1955 | 9689.11 ± 14.9% | not timed | not timed | 12.27 ± 54.9% | 9.87 ± 0.1% | not timed | not timed | 9788.67 ± 2.3% | | 0.99 | 789.59 | 981.97 |
| reported/i13-subset-regex/huge-ascii | 55 | 9253.56 ± 2.8% | not timed | not timed | 11.04 ± 0.0% | 8.78 ± 0.1% | not timed | not timed | 9281.31 ± 2.4% | | 1.00 | 837.82 | 1054.04 |
| reported/i13-subset-regex/huge-unicode | 55 | 9216.66 ± 2.4% | not timed | not timed | 11.03 ± 0.3% | 8.74 ± 0.2% | not timed | not timed | 9250.70 ± 2.6% | | 1.00 | 835.32 | 1054.59 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.04 ± 0.2% | 8.78 ± 1.0% | not timed | not timed | 5.89 ± 0.1% | | 1.00 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.1% | not timed | not timed | 11.04 ± 0.3% | 8.75 ± 0.3% | not timed | not timed | 5.88 ± 0.0% | | 1.00 | 0.53 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 482.00 ± 0.5% | not timed | not timed | 104.27 ± 0.2% | 6.52 ± 0.4% | not timed | not timed | 481.33 ± 0.3% | | 1.00 | 4.62 | 73.96 |
| reported/i787-keywords/opt-ascii | 5674 | 482.50 ± 0.3% | not timed | not timed | 273.02 ± 0.3% | 10.27 ± 0.2% | not timed | not timed | 435.31 ± 0.4% | | 1.11 | 1.77 | 46.96 |
| slow/quadratic-regex-1x | 100 | 7.18 ± 0.1% | not timed | not timed | 4.96 ± 0.1% | 0.05 ± 0.2% | not timed | not timed | 7.16 ± 0.3% | | 1.00 | 1.45 | 145.52 |
| slow/quadratic-regex-2x | 199 | 3.44 ± 0.2% | not timed | not timed | 2.75 ± 0.1% | 0.01 ± 0.4% | not timed | not timed | 3.44 ± 0.2% | | 1.00 | 1.25 | 270.90 |
| slow/quadratic-haystack-1x | 100 | 22.26 ± 6.9% | not timed | not timed | 10.04 ± 0.3% | 1.01 ± 13.4% | not timed | not timed | 22.33 ± 2.3% | | 1.00 | 2.22 | 22.06 |
| slow/quadratic-haystack-2x | 200 | 19.93 ± 0.8% | not timed | not timed | 5.54 ± 0.3% | 0.55 ± 1.0% | not timed | not timed | 19.89 ± 7.1% | | 1.00 | 3.59 | 36.49 |
| unicode/codepoints/any-one | 1112064 | 292.76 ± 0.4% | not timed | not timed | 173.43 ± 0.1% | 18.35 ± 35.1% | not timed | not timed | 294.56 ± 17.1% | | 0.99 | 1.69 | 15.96 |
| unicode/codepoints/any-all | 4382592 | 291.67 ± 0.7% | not timed | not timed | 247.01 ± 0.3% | 117.36 ± 0.2% | not timed | not timed | 292.22 ± 0.5% | | 1.00 | 1.18 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.70 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 605.13 ± 0.6% | not timed | not timed | 616.30 ± 0.4% | 135.13 ± 0.3% | not timed | not timed | 603.87 ± 0.7% | | 1.00 | 0.98 | 4.48 |
| unicode/overlapping-words/ascii | 6156 | 44.65 ± 0.2% | not timed | not timed | 38.91 ± 0.1% | 3.94 ± 1.5% | not timed | not timed | 44.63 ± 0.2% | | 1.00 | 1.15 | 11.35 |
| unicode/overlapping-words/english | 6156 | 18.14 ± 0.2% | not timed | not timed | 4.10 ± 0.2% | 2.37 ± 0.2% | not timed | not timed | 17.36 ± 0.4% | | 1.04 | 4.42 | 7.67 |
| unicode/overlapping-words/russian | 5710 | 8.93 ± 10.5% | not timed | not timed | 4.13 ± 0.6% | 6.28 ± 9.1% | not timed | not timed | 6.80 ± 1.4% | | 1.31 | 2.16 | 1.42 |
| unicode/word/boundary-any-english | 450561 | 125.93 ± 7.6% | not timed | not timed | 83.27 ± 0.1% | 11.11 ± 26.8% | not timed | not timed | 126.49 ± 0.5% | | 1.00 | 1.51 | 11.33 |
| unicode/word/boundary-long-english | 3466 | 608.57 ± 0.9% | not timed | not timed | 603.97 ± 0.1% | 32.15 ± 0.8% | not timed | not timed | 607.09 ± 0.4% | | 1.00 | 1.01 | 18.93 |
| unicode/word/around-holmes-english | 27 | 18081.31 ± 0.6% | not timed | not timed | 19323.29 ± 0.4% | 22.08 ± 1.0% | not timed | not timed | 18030.61 ± 0.6% | | 1.00 | 0.94 | 818.87 |
| wild/bibleref/long | 874 | 568.68 ± 0.3% | not timed | not timed | 584.22 ± 0.2% | 6.48 ± 0.1% | not timed | not timed | 568.24 ± 0.4% | | 1.00 | 0.97 | 87.71 |
| wild/bibleref/short | 30 | 28.78 ± 4.9% | not timed | not timed | 30.91 ± 0.6% | 14.17 ± 11.9% | not timed | not timed | 28.63 ± 2.9% | | 1.01 | 0.93 | 2.03 |
| wild/bibleref/line | 874 | 393.91 ± 0.3% | not timed | not timed | 212.87 ± 0.2% | 9.21 ± 0.4% | not timed | not timed | 393.04 ± 0.3% | | 1.00 | 1.85 | 42.77 |
| wild/caddy/caddy | 6 | 394.64 ± 8.7% | not timed | not timed | 247.01 ± 0.5% | 68.36 ± 13.1% | not timed | not timed | 414.78 ± 0.3% | | 0.95 | 1.60 | 5.77 |
| wild/dot-star-capture/rust-src-tools | 6 | 1057.97 ± 0.8% | not timed | not timed | 348.00 ± 0.3% | 13.49 ± 0.1% | not timed | not timed | 1057.79 ± 0.6% | | 1.00 | 3.04 | 78.40 |
| wild/ruff/noqa | 84 | 440.96 ± 0.1% | not timed | not timed | 461.95 ± 0.0% | 19.77 ± 1.7% | not timed | not timed | 440.06 ± 0.3% | | 1.00 | 0.95 | 22.30 |
| wild/ruff/unnecessary-coding-comment | 16 | 983.52 ± 0.5% | not timed | not timed | 699.44 ± 0.4% | 136.79 ± 11.2% | not timed | not timed | 980.82 ± 0.4% | | 1.00 | 1.41 | 7.19 |
| wild/ruff/string-quote-prefix | 2972 | 1425.24 ± 0.9% | not timed | not timed | 437.04 ± 0.1% | 315.23 ± 25.4% | not timed | not timed | 1427.79 ± 0.7% | | 1.00 | 3.26 | 4.52 |
| wild/ruff/space-around-operator | 1224378 | 222.63 ± 1.9% | not timed | not timed | 186.54 ± 0.1% | 17.79 ± 1.8% | not timed | not timed | 223.04 ± 1.9% | | 1.00 | 1.19 | 12.52 |
| wild/ruff/shebang | 282 | 1020.88 ± 0.5% | not timed | not timed | 330.11 ± 0.1% | 112.27 ± 11.6% | not timed | not timed | 1021.06 ± 0.4% | | 1.00 | 3.09 | 9.09 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13544.64 ± 0.4% | not timed | not timed | 13801.34 ± 0.4% | 6899.05 ± 0.3% | not timed | not timed | 13524.88 ± 0.4% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12868.96 ± 0.3% | not timed | not timed | 13457.30 ± 0.4% | 6426.02 ± 0.7% | not timed | not timed | 12844.00 ± 0.3% | | 1.00 | 0.96 | 2.00 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12707.22 ± 0.3% | not timed | not timed | 13739.62 ± 0.7% | 6631.31 ± 1.1% | not timed | not timed | 12735.61 ± 0.5% | | 1.00 | 0.92 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9774.92 ± 0.2% | not timed | not timed | 13625.86 ± 0.3% | 6738.29 ± 0.7% | not timed | not timed | 9714.32 ± 0.2% | | 1.01 | 0.72 | 1.45 |
| wild/url/search | 234965 | 466.14 ± 0.5% | not timed | not timed | 65.75 ± 0.9% | 2.21 ± 0.7% | not timed | not timed | 465.56 ± 1.0% | | 1.00 | 7.09 | 211.01 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.5% | not timed | not timed | 0.01 ± 1.2% | 0.01 ± 19.7% | not timed | not timed | 0.03 ± 39.3% | | 0.99 | 3.02 | 3.76 |
| dictionary/compile/english-15 | 1 | 0.35 ± 24.2% | not timed | not timed | 0.07 ± 0.8% | 0.10 ± 5.3% | not timed | not timed | 0.35 ± 0.7% | | 1.00 | 4.93 | 3.32 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 5.8% | not timed | not timed | 0.02 ± 0.6% | 35.85 ± 14.0% | not timed | not timed | 0.22 ± 3.4% | | 1.00 | 11.74 | 0.0062 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.12 ± 20.5% | not timed | not timed | 11.60 ± 0.2% | 62.74 ± 23.5% | not timed | not timed | 46.17 ± 1.7% | | 1.00 | 3.97 | 0.74 |
| reported/i787-keywords/compile | 1 | 36.23 ± 5.4% | not timed | not timed | 2.12 ± 0.4% | 17.00 ± 36.7% | not timed | not timed | 36.34 ± 2.6% | | 1.00 | 17.08 | 2.13 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 347.71 ± 2.3% | not timed | not timed | 125.71 ± 0.3% | 569.18 ± 24.1% | not timed | not timed | 347.93 ± 3.0% | | 1.00 | 2.77 | 0.61 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.29 ± 1.5% | not timed | not timed | 4.12 ± 0.7% | 43.98 ± 11.9% | not timed | not timed | 45.81 ± 3.1% | | 0.99 | 11.00 | 1.03 |
| unicode/compile/one-letter | 53 | 6.59 ± 2.6% | not timed | not timed | 4.53 ± 0.2% | 66.58 ± 5.5% | not timed | not timed | 6.61 ± 13.2% | | 1.00 | 1.46 | 0.0990 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 15.5% | not timed | not timed | 0.10 ± 0.8% | 66.70 ± 10.8% | not timed | not timed | 1.04 ± 16.7% | | 0.97 | 10.27 | 0.0152 |
| unicode/compile/fifty-letters-ascii | 1 | 215.18 ± 7.9% | not timed | not timed | 52.87 ± 0.2% | 195.67 ± 8.3% | not timed | not timed | 217.52 ± 6.8% | | 0.99 | 4.07 | 1.10 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 346.19 ± 18.8% | not timed | not timed | 46.77 ± 0.6% | 682.44 ± 9.7% | not timed | not timed | 340.99 ± 5.2% | | 1.02 | 7.40 | 0.51 |
| unicode/compile/match-every-line-ascii | 4 | 604.77 ± 3.2% | not timed | not timed | 145.57 ± 0.1% | 682.07 ± 24.1% | not timed | not timed | 593.66 ± 13.4% | | 1.02 | 4.15 | 0.89 |
| unicode/compile/negated-class-matches-codepoint | 1 | 287.61 ± 2.1% | not timed | not timed | 50.99 ± 0.3% | 1250.24 ± 2.5% | not timed | not timed | 289.67 ± 2.5% | | 0.99 | 5.64 | 0.23 |
| wild/bibleref/compile | 3 | 5.83 ± 21.1% | not timed | not timed | 1.92 ± 0.8% | 32.01 ± 17.7% | not timed | not timed | 5.86 ± 6.4% | | 0.99 | 3.03 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 14.9% | not timed | not timed | 0.14 ± 0.4% | 0.45 ± 20.9% | not timed | not timed | 0.56 ± 13.6% | | 0.99 | 3.81 | 1.22 |

