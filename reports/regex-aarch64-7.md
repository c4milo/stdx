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
| literal: a word | 217 | 18756.91 ± 1.7% | 10541.70 ± 0.6% | 29.12 ± 0.8% | 17856.11 ± 1.6% | 9185.46 ± 7.3% | 17.41 ± 0.4% | 86.03 ± 0.1% | 18923.16 ± 2.9% | 1.78 | 0.99 | 1.05 | 2.04 |
| literal: a word that is not there | 0 | 21101.29 ± 3.3% | 9736.83 ± 0.7% | 28.44 ± 0.3% | 19334.78 ± 1.6% | 27708.04 ± 0.9% | 17.25 ± 0.2% | 82.07 ± 0.1% | 20953.87 ± 1.9% | 2.17 | 1.01 | 1.09 | 0.76 |
| literal: one of four words | 661 | 6387.74 ± 0.8% | 1775.14 ± 0.2% | 15.62 ± 0.2% | 3935.05 ± 0.1% | 21.83 ± 0.1% | 5.22 ± 0.1% | 6.73 ± 0.3% | 6404.18 ± 0.6% | 3.60 | 1.00 | 1.62 | 292.58 |
| literal: a word in any case | 217 | 14009.23 ± 0.7% | 1899.42 ± 0.3% | 21.84 ± 0.2% | 3958.32 ± 0.2% | 37.93 ± 3.1% | refused | differs | 14089.30 ± 0.8% | 7.38 | 0.99 | 3.54 | 369.32 |
| literal: an href attribute | 33 | 15540.70 ± 1.4% | 607.96 ± 0.4% | 27.04 ± 0.3% | 16934.84 ± 0.8% | 2247.49 ± 0.4% | 13.24 ± 0.4% | 75.38 ± 0.2% | 15570.11 ± 0.9% | 25.56 | 1.00 | 0.92 | 6.91 |
| literal: a word, second text | 123 | 19690.76 ± 1.8% | 4529.14 ± 0.6% | 28.70 ± 0.1% | 18297.40 ± 2.0% | 7693.69 ± 5.5% | 19.52 ± 0.4% | 69.46 ± 0.2% | 19695.88 ± 1.3% | 4.35 | 1.00 | 1.08 | 2.56 |
| class: two capitalized words | 1331 | 1149.13 ± 0.1% | 601.22 ± 0.5% | 27.16 ± 0.3% | 584.24 ± 0.2% | 40.33 ± 2.6% | 14.76 ± 0.3% | 68.44 ± 0.4% | 1149.24 ± 0.5% | 1.91 | 1.00 | 1.97 | 28.49 |
| class: a word that ends in ing | 3399 | 575.58 ± 0.5% | 574.75 ± 0.5% | 18.65 ± 0.1% | 547.44 ± 0.1% | 29.54 ± 4.9% | 8.15 ± 0.1% | 18.17 ± 0.4% | 575.36 ± 0.3% | 1.00 | 1.00 | 1.05 | 19.48 |
| class: a word in capitals | 2332 | 1527.24 ± 0.3% | 606.07 ± 0.3% | 28.53 ± 0.5% | 570.94 ± 0.2% | 43.36 ± 0.5% | 17.10 ± 0.2% | 83.29 ± 0.4% | 1531.82 ± 0.3% | 2.52 | 1.00 | 2.67 | 35.23 |
| class: a number | 8288 | 2580.22 ± 0.6% | 848.62 ± 0.2% | 28.01 ± 0.5% | 1726.24 ± 0.3% | 42.70 ± 16.8% | 0.56 ± 0.2% | 56.54 ± 0.3% | 2585.84 ± 0.6% | 3.04 | 1.00 | 1.49 | 60.43 |
| class: two capitalized words, second text | 5359 | 521.32 ± 0.2% | 527.75 ± 0.2% | 24.58 ± 0.1% | 485.57 ± 0.1% | 35.32 ± 13.7% | 16.62 ± 0.2% | 63.73 ± 0.3% | 519.16 ± 0.3% | 0.99 | 1.00 | 1.07 | 14.76 |
| other: a word between two words | 6104 | 783.68 ± 0.0% | 598.93 ± 0.2% | 24.56 ± 0.2% | 732.49 ± 0.3% | 111.28 ± 22.6% | 11.26 ± 0.1% | 69.61 ± 0.2% | 784.07 ± 0.1% | 1.31 | 1.00 | 1.07 | 7.04 |
| other: a number before a unit, second text | 1481 | 6175.70 ± 0.7% | 1130.54 ± 0.3% | 27.41 ± 0.2% | 5665.19 ± 0.7% | 40.59 ± 0.3% | 17.77 ± 0.2% | 66.83 ± 0.2% | 6163.70 ± 0.4% | 5.46 | 1.00 | 1.09 | 152.14 |
| other: a heading's start tag | 110 | 14006.67 ± 2.4% | 743.31 ± 0.2% | 28.25 ± 0.3% | 1706.42 ± 0.6% | 1579.10 ± 4.6% | 16.16 ± 0.5% | 88.42 ± 0.4% | 14070.54 ± 1.2% | 18.84 | 1.00 | 8.21 | 8.87 |
| other: a whole word | 217 | 15880.61 ± 0.6% | 600.72 ± 1.1% | 29.07 ± 0.2% | 14430.72 ± 0.8% | 49.36 ± 0.2% | 13.46 ± 0.6% | 55.87 ± 0.1% | 15981.11 ± 2.8% | 26.44 | 0.99 | 1.10 | 321.72 |
| other: a line's first word, second text | 3716 | 2584.40 ± 0.6% | 591.13 ± 0.2% | 30.65 ± 0.3% | 1714.28 ± 1.0% | 62.71 ± 6.4% | refused | refused | 2586.05 ± 1.4% | 4.37 | 1.00 | 1.51 | 41.21 |
| other: fourteen octets before an x | 87 | 21774.90 ± 7.2% | 224.39 ± 4.3% | 7.59 ± 0.1% | 3975.77 ± 0.8% | 10.60 ± 0.4% | differs | 17.52 ± 0.0% | 21459.93 ± 8.1% | 97.04 | 1.01 | 5.48 | 2053.57 |
| other: a Greek word | 21815 | 529.07 ± 0.3% | 422.64 ± 0.6% | 38.73 ± 0.1% | 289.01 ± 0.4% | 47.56 ± 11.1% | differs | refused | 531.35 ± 1.1% | 1.25 | 1.00 | 1.83 | 11.12 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.63 ± 0.1% | 29.59 ± 0.2% | 0.99 ± 0.5% | 19.71 ± 0.2% | 2.77 ± 0.8% | differs | 3.98 ± 0.3% | 29.58 ± 0.1% | 1.00 | 1.00 | 1.50 | 10.71 |
| a UUID | 32895 | 24.24 ± 0.2% | 24.28 ± 0.4% | 0.82 ± 0.3% | 15.17 ± 0.2% | 3.09 ± 0.5% | 0.72 ± 0.2% | 3.59 ± 0.3% | 24.26 ± 0.2% | 1.00 | 1.00 | 1.60 | 7.84 |
| an IPv4 address | 33176 | 39.00 ± 0.2% | 39.03 ± 0.3% | 2.26 ± 0.1% | 28.82 ± 0.3% | 6.64 ± 0.1% | differs | 4.12 ± 0.1% | 38.97 ± 0.4% | 1.00 | 1.00 | 1.35 | 5.87 |
| a date and time | 32954 | 34.39 ± 0.2% | 34.29 ± 0.3% | 1.59 ± 0.2% | 21.12 ± 0.6% | 7.03 ± 0.1% | 1.20 ± 0.4% | 7.08 ± 0.3% | 34.30 ± 0.1% | 1.00 | 1.00 | 1.63 | 4.89 |
| a field path | 32606 | 33.05 ± 0.2% | 33.01 ± 0.4% | 1.13 ± 0.4% | 22.95 ± 0.4% | 3.49 ± 0.9% | differs | 2.89 ± 0.2% | 33.00 ± 0.4% | 1.00 | 1.00 | 1.44 | 9.47 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.10 ± 0.3% | 11.09 ± 0.4% | 11.09 ± 0.2% | 11.21 ± 0.1% | 4.99 ± 2.1% | 0.90 ± 0.5% | none | 11.09 ± 0.6% | 1.00 | 1.00 | 0.99 | 2.23 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 214.74 ± 0.3% | 214.84 ± 0.1% | 256.39 ± 0.4% | 86.45 ± 0.1% | 220.02 ± 1.0% | 486.50 ± 1.1% | 3772.10 ± 0.8% | 214.82 ± 0.1% | 1.00 | 1.00 | 2.48 | 0.98 |
| a UUID | 62 | 148.44 ± 0.2% | 148.68 ± 0.4% | 167.43 ± 0.3% | 45.93 ± 0.8% | 98.81 ± 1.9% | 181.48 ± 0.9% | 4484.78 ± 0.9% | 148.60 ± 0.3% | 1.00 | 1.00 | 3.23 | 1.50 |
| an IPv4 address | 29 | 398.98 ± 0.5% | 401.10 ± 0.6% | 574.84 ± 0.1% | 76.29 ± 0.8% | 131.09 ± 1.4% | 292.14 ± 0.2% | 7635.31 ± 0.2% | 400.44 ± 0.4% | 0.99 | 1.00 | 5.23 | 3.04 |
| a date and time | 56 | 276.52 ± 0.3% | 276.72 ± 0.3% | 348.97 ± 0.1% | 72.78 ± 1.0% | 136.40 ± 0.6% | 322.45 ± 2.4% | 4941.60 ± 0.6% | 276.72 ± 0.2% | 1.00 | 1.00 | 3.80 | 2.03 |
| a field path | 39 | 216.01 ± 0.1% | 216.51 ± 0.2% | 258.15 ± 0.3% | 79.33 ± 0.4% | 204.91 ± 1.8% | 483.83 ± 1.1% | 4834.91 ± 0.6% | 216.11 ± 0.2% | 1.00 | 1.00 | 2.72 | 1.05 |
| literal: a word | 7 | 545.15 ± 0.5% | 581.56 ± 0.5% | 1033.97 ± 0.4% | 499.39 ± 1.1% | 627.97 ± 1.8% | 918.51 ± 0.3% | 30414.31 ± 0.0% | 545.82 ± 0.4% | 0.94 | 1.00 | 1.09 | 0.87 |
| literal: a word that is not there | 8 | 517.79 ± 0.4% | 555.16 ± 0.4% | 963.71 ± 0.5% | 459.46 ± 0.2% | 601.91 ± 1.6% | 869.16 ± 0.2% | 29066.07 ± 0.1% | 518.10 ± 0.4% | 0.93 | 1.00 | 1.13 | 0.86 |
| literal: one of four words | 26 | 221.63 ± 0.3% | 341.38 ± 0.2% | 462.58 ± 0.3% | 49.25 ± 0.2% | 242.26 ± 1.0% | 358.50 ± 0.4% | 15491.14 ± 0.2% | 221.55 ± 0.2% | 0.65 | 1.00 | 4.50 | 0.91 |
| literal: a word in any case | 11 | 416.60 ± 0.3% | 442.34 ± 0.2% | 663.55 ± 0.2% | 15.64 ± 1.1% | 648.77 ± 0.8% | refused | 23452.11 ± 0.3% | 417.25 ± 0.4% | 0.94 | 1.00 | 26.64 | 0.64 |
| literal: an href attribute | 12 | 290.77 ± 0.6% | 299.47 ± 0.1% | 388.07 ± 0.5% | 44.94 ± 0.6% | 497.49 ± 0.6% | 748.18 ± 0.8% | 21624.68 ± 0.1% | 290.84 ± 0.5% | 0.97 | 1.00 | 6.47 | 0.58 |
| literal: a word, second text | 10 | 476.61 ± 0.5% | 516.61 ± 0.5% | 851.55 ± 0.5% | 417.52 ± 2.1% | 533.41 ± 9.3% | 777.77 ± 0.6% | 27080.72 ± 0.1% | 477.17 ± 0.6% | 0.92 | 1.00 | 1.14 | 0.89 |
| class: two capitalized words | 23 | 416.96 ± 0.3% | 443.84 ± 0.5% | 662.01 ± 0.5% | 100.31 ± 1.4% | 502.84 ± 0.7% | 762.30 ± 0.7% | 6346.00 ± 0.1% | 417.68 ± 0.3% | 0.94 | 1.00 | 4.16 | 0.83 |
| class: a word that ends in ing | 9 | 508.79 ± 0.3% | 565.83 ± 0.3% | 998.91 ± 0.3% | 132.29 ± 0.6% | 755.60 ± 1.3% | 1085.12 ± 0.3% | 15772.48 ± 0.1% | 508.86 ± 0.4% | 0.90 | 1.00 | 3.85 | 0.67 |
| class: a word in capitals | 16 | 478.89 ± 0.3% | 515.53 ± 0.3% | 862.38 ± 0.3% | 133.82 ± 0.6% | 751.01 ± 1.1% | 1002.14 ± 0.8% | 8335.73 ± 0.2% | 478.47 ± 0.5% | 0.93 | 1.00 | 3.58 | 0.64 |
| class: a number | 6 | 602.83 ± 0.5% | 661.05 ± 0.4% | 1309.72 ± 0.2% | 42.06 ± 0.8% | 1395.07 ± 1.3% | 1899.93 ± 0.6% | 22682.78 ± 0.1% | 602.54 ± 0.5% | 0.91 | 1.00 | 14.33 | 0.43 |
| class: two capitalized words, second text | 23 | 417.05 ± 0.2% | 444.09 ± 0.2% | 662.44 ± 0.4% | 101.31 ± 3.5% | 498.12 ± 1.3% | 756.27 ± 0.7% | 6348.08 ± 0.1% | 417.57 ± 0.2% | 0.94 | 1.00 | 4.12 | 0.84 |
| other: a word between two words | 13 | 472.30 ± 0.1% | 488.61 ± 0.3% | 769.48 ± 0.5% | 134.64 ± 0.9% | 501.70 ± 1.6% | 818.69 ± 0.5% | 14643.27 ± 0.1% | 472.70 ± 0.5% | 0.97 | 1.00 | 3.51 | 0.94 |
| other: a number before a unit, second text | 15 | 377.73 ± 0.8% | 411.60 ± 0.5% | 603.07 ± 0.5% | 39.37 ± 0.1% | 632.57 ± 0.5% | 883.81 ± 0.3% | 15211.60 ± 0.1% | 377.36 ± 0.2% | 0.92 | 1.00 | 9.59 | 0.60 |
| other: a heading's start tag | 13 | 307.31 ± 0.4% | 312.67 ± 0.5% | 410.97 ± 0.1% | 42.94 ± 0.6% | 628.50 ± 0.5% | 863.05 ± 1.1% | 18056.75 ± 0.1% | 307.60 ± 0.4% | 0.98 | 1.00 | 7.16 | 0.49 |
| other: a whole word | 11 | 492.41 ± 0.3% | 520.09 ± 0.2% | 853.46 ± 0.3% | 120.24 ± 0.5% | 567.37 ± 1.6% | 830.23 ± 1.4% | 26526.31 ± 0.5% | 492.72 ± 0.2% | 0.95 | 1.00 | 4.10 | 0.87 |
| other: a line's first word, second text | 17 | 482.55 ± 0.5% | 512.32 ± 0.5% | 841.36 ± 0.6% | 129.06 ± 0.3% | 706.65 ± 0.8% | refused | refused | 483.49 ± 1.2% | 0.94 | 1.00 | 3.74 | 0.68 |
| other: fourteen octets before an x | 16 | 100.80 ± 1.1% | 142.96 ± 0.7% | 163.39 ± 0.6% | 15.01 ± 0.1% | 450.23 ± 1.0% | 409.90 ± 0.4% | 12666.59 ± 0.2% | 100.78 ± 0.3% | 0.71 | 1.00 | 6.72 | 0.22 |
| other: a Greek word | 8 | 409.82 ± 0.6% | 559.97 ± 0.6% | 1000.31 ± 0.9% | 58.71 ± 0.4% | 1378.26 ± 1.4% | 1832.72 ± 0.1% | refused | 410.86 ± 0.1% | 0.73 | 1.00 | 6.98 | 0.30 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17097.68 ± 1.8% | not timed | not timed | 15991.58 ± 2.1% | 1998.22 ± 14.7% | not timed | not timed | 17091.44 ± 1.9% | | 1.00 | 1.07 | 8.56 |
| 01-literal/sherlock-casei-en | 522 | 11831.63 ± 1.8% | not timed | not timed | 3585.79 ± 0.2% | 32.47 ± 0.2% | not timed | not timed | 11893.76 ± 0.7% | | 0.99 | 3.30 | 364.42 |
| 01-literal/sherlock-ru | 724 | 17910.38 ± 0.6% | not timed | not timed | 17188.56 ± 0.8% | 1556.68 ± 12.4% | not timed | not timed | 17933.87 ± 0.9% | | 1.00 | 1.04 | 11.51 |
| 01-literal/sherlock-casei-ru | 746 | 6138.05 ± 0.3% | not timed | not timed | 3324.81 ± 0.1% | 31.72 ± 0.3% | not timed | not timed | 6143.66 ± 0.2% | | 1.00 | 1.85 | 193.54 |
| 01-literal/sherlock-zh | 30 | 18171.33 ± 0.8% | not timed | not timed | 18371.01 ± 0.7% | 2579.55 ± 17.0% | not timed | not timed | 18199.67 ± 0.6% | | 1.00 | 0.99 | 7.04 |
| 02-literal-alternate/sherlock-en | 714 | 6097.34 ± 0.7% | not timed | not timed | 3923.74 ± 0.2% | 16.59 ± 0.1% | not timed | not timed | 6091.04 ± 0.1% | | 1.00 | 1.55 | 367.59 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1961.32 ± 1.2% | not timed | not timed | 695.81 ± 0.4% | 11.08 ± 0.3% | not timed | not timed | 1973.90 ± 1.1% | | 0.99 | 2.82 | 176.98 |
| 02-literal-alternate/sherlock-ru | 899 | 5535.41 ± 0.5% | not timed | not timed | 3242.81 ± 0.1% | 22.58 ± 0.2% | not timed | not timed | 5538.91 ± 0.4% | | 1.00 | 1.71 | 245.11 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2046.62 ± 0.6% | not timed | not timed | 1226.62 ± 0.4% | 9.13 ± 0.1% | not timed | not timed | 2050.02 ± 0.5% | | 1.00 | 1.67 | 224.24 |
| 02-literal-alternate/sherlock-zh | 207 | 7298.60 ± 0.6% | not timed | not timed | 4148.46 ± 0.2% | 31.36 ± 0.0% | not timed | not timed | 7306.10 ± 0.8% | | 1.00 | 1.76 | 232.74 |
| 03-date/ascii | 111817 | 131.68 ± 0.8% | not timed | not timed | 96.49 ± 0.1% | 0.20 ± 3.5% | not timed | not timed | 132.01 ± 0.9% | | 1.00 | 1.36 | 650.41 |
| 04-ruff-noqa/real | 84 | 440.96 ± 0.1% | not timed | not timed | 457.78 ± 0.2% | 19.53 ± 1.3% | not timed | not timed | 441.08 ± 0.1% | | 1.00 | 0.96 | 22.58 |
| 04-ruff-noqa/tweaked | 44 | 833.59 ± 0.1% | not timed | not timed | 453.87 ± 0.1% | 362.65 ± 0.6% | not timed | not timed | 831.70 ± 0.2% | | 1.00 | 1.84 | 2.30 |
| 05-lexer-veryl/single | 124800 | 5.47 ± 0.8% | not timed | not timed | 5.11 ± 0.3% | 0.20 ± 1.3% | not timed | not timed | 5.50 ± 1.3% | | 0.99 | 1.07 | 27.14 |
| 06-cloud-flare-redos/original | 107 | 444.18 ± 0.1% | not timed | not timed | 215.02 ± 0.1% | 24.90 ± 0.2% | not timed | not timed | 444.17 ± 0.1% | | 1.00 | 2.07 | 17.84 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.56 ± 0.2% | not timed | not timed | 227.05 ± 0.1% | 26.73 ± 0.2% | not timed | not timed | 446.94 ± 0.1% | | 1.00 | 1.97 | 16.71 |
| 06-cloud-flare-redos/simplified-long | 10000 | 625.96 ± 0.4% | not timed | not timed | 254.51 ± 0.1% | 28.79 ± 0.1% | not timed | not timed | 626.99 ± 0.3% | | 1.00 | 2.46 | 21.74 |
| 07-unicode-character-data/parse-line | 558784 | 234.69 ± 2.6% | not timed | not timed | 170.51 ± 0.1% | 42.64 ± 5.1% | not timed | not timed | 234.93 ± 0.9% | | 1.00 | 1.38 | 5.50 |
| 08-words/all-english | 56691 | 124.62 ± 1.0% | not timed | not timed | 83.17 ± 0.2% | 11.75 ± 4.7% | not timed | not timed | 125.28 ± 0.6% | | 0.99 | 1.50 | 10.61 |
| 08-words/long-english | 839 | 614.30 ± 0.3% | not timed | not timed | 595.64 ± 0.1% | 32.48 ± 0.3% | not timed | not timed | 616.19 ± 0.4% | | 1.00 | 1.03 | 18.91 |
| 09-aws-keys/full | 0 | 994.49 ± 0.2% | not timed | not timed | 461.03 ± 0.3% | 64.42 ± 3.4% | not timed | not timed | 993.19 ± 0.1% | | 1.00 | 2.16 | 15.44 |
| 09-aws-keys/quick | 0 | 959.72 ± 0.3% | not timed | not timed | 985.58 ± 0.5% | 417.82 ± 1.5% | not timed | not timed | 960.72 ± 0.2% | | 1.00 | 0.97 | 2.30 |
| 10-bounded-repeat/letters-en | 1833 | 582.16 ± 1.9% | not timed | not timed | 514.83 ± 0.6% | 19.48 ± 0.5% | not timed | not timed | 578.96 ± 1.8% | | 1.01 | 1.13 | 29.88 |
| 10-bounded-repeat/letters-ru | 3475 | 503.60 ± 1.3% | not timed | not timed | 478.13 ± 0.1% | 21.76 ± 18.5% | not timed | not timed | 504.52 ± 0.6% | | 1.00 | 1.05 | 23.14 |
| 10-bounded-repeat/context | 53 | 105.97 ± 2.0% | not timed | not timed | 65.81 ± 0.3% | 19.79 ± 0.2% | not timed | not timed | 107.08 ± 2.0% | | 0.99 | 1.61 | 5.35 |
| 10-bounded-repeat/capitals | 11 | 634.88 ± 8.2% | not timed | not timed | 615.95 ± 0.1% | 36.11 ± 0.2% | not timed | not timed | 639.05 ± 8.4% | | 0.99 | 1.03 | 17.58 |
| 11-unstructured-to-json/extract | 600 | 89.46 ± 0.5% | not timed | not timed | 77.38 ± 0.2% | 48.88 ± 1.3% | not timed | not timed | 89.47 ± 0.6% | | 1.00 | 1.16 | 1.83 |
| 12-dictionary/single | 1 | 560.97 ± 2.0% | not timed | not timed | 560.94 ± 0.1% | 0.40 ± 0.1% | not timed | not timed | 560.17 ± 1.8% | | 1.00 | 1.00 | 1395.22 |
| 14-quadratic/1x | 100 | 22.36 ± 2.0% | not timed | not timed | 10.00 ± 0.1% | 0.96 ± 3.2% | not timed | not timed | 22.30 ± 1.9% | | 1.00 | 2.24 | 23.20 |
| 14-quadratic/2x | 200 | 19.94 ± 1.1% | not timed | not timed | 5.54 ± 0.1% | 0.53 ± 1.9% | not timed | not timed | 19.93 ± 0.7% | | 1.00 | 3.60 | 37.59 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.3% | not timed | not timed | 1.21 ± 0.0% | 0.12 ± 2.1% | not timed | not timed | 12.42 ± 1.3% | | 1.00 | 10.26 | 107.69 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.10 ± 2.0% | not timed | not timed | 0.34 ± 0.8% | 0.55 ± 1.4% | not timed | not timed | 1.11 ± 0.6% | | 1.00 | 3.24 | 2.02 |
| 04-ruff-noqa/compile-real | 1 | 104.27 ± 1.6% | not timed | not timed | 13.67 ± 0.7% | 139.87 ± 1.8% | not timed | not timed | 104.47 ± 1.7% | | 1.00 | 7.63 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 14.57 ± 0.4% | not timed | not timed | 2.52 ± 0.4% | 6.39 ± 2.1% | not timed | not timed | 14.57 ± 0.9% | | 1.00 | 5.77 | 2.28 |
| 07-unicode-character-data/compile | 1 | 115.48 ± 1.7% | not timed | not timed | 25.79 ± 0.4% | 36.52 ± 3.2% | not timed | not timed | 116.26 ± 1.1% | | 0.99 | 4.48 | 3.16 |
| 09-aws-keys/compile-full | 1 | 53.95 ± 1.6% | not timed | not timed | 8.26 ± 0.3% | 23.28 ± 1.2% | not timed | not timed | 54.01 ± 2.6% | | 1.00 | 6.53 | 2.32 |
| 09-aws-keys/compile-quick | 1 | 182.89 ± 0.3% | not timed | not timed | 46.96 ± 0.3% | 133.19 ± 3.4% | not timed | not timed | 182.76 ± 0.3% | | 1.00 | 3.89 | 1.37 |
| 10-bounded-repeat/compile-context | 1 | 63.80 ± 1.6% | not timed | not timed | 11.07 ± 0.2% | 16.14 ± 3.4% | not timed | not timed | 63.94 ± 0.5% | | 1.00 | 5.76 | 3.95 |
| 10-bounded-repeat/compile-capitals | 1 | 78.02 ± 0.8% | not timed | not timed | 8.06 ± 0.3% | 23.70 ± 2.7% | not timed | not timed | 77.61 ± 0.4% | | 1.01 | 9.68 | 3.29 |
| 11-unstructured-to-json/compile | 1 | 179.59 ± 0.3% | not timed | not timed | 40.62 ± 0.3% | 68.17 ± 2.9% | not timed | not timed | 178.89 ± 0.2% | | 1.00 | 4.42 | 2.63 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.8% | not timed | not timed | 0.07 ± 18.4% | 0.10 ± 21.7% | not timed | not timed | 0.35 ± 1.6% | | 1.00 | 4.98 | 3.63 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.52 ± 5.2% | not timed | not timed | 6.46 ± 0.2% | 0.55 ± 21.4% | not timed | not timed | 7.63 ± 2.4% | | 0.99 | 1.16 | 13.56 |
| dictionary/search/english-10 | 690 | 420.78 ± 7.7% | not timed | not timed | 165.28 ± 1.7% | 0.00 ± 0.8% | not timed | not timed | 417.48 ± 7.1% | | 1.01 | 2.55 | 148028.79 |
| dictionary/search/english-15 | 15 | 557.26 ± 1.9% | not timed | not timed | 561.55 ± 0.1% | 0.37 ± 0.5% | not timed | not timed | 558.53 ± 1.5% | | 1.00 | 0.99 | 1506.04 |
| folly/awyer-inn-busted | 1 | 21139.34 ± 0.1% | not timed | not timed | 135.69 ± 0.1% | 43.96 ± 0.2% | not timed | not timed | 21127.18 ± 0.1% | | 1.00 | 155.79 | 480.90 |
| folly/literal-never-match-rare | 0 | 21100.74 ± 1.0% | not timed | not timed | 19900.64 ± 0.3% | 40799.07 ± 0.8% | not timed | not timed | 21104.11 ± 0.3% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12877.19 ± 3.1% | not timed | not timed | 19827.19 ± 0.3% | 2184.92 ± 0.9% | not timed | not timed | 12880.93 ± 2.8% | | 1.00 | 0.65 | 5.89 |
| folly/literal-never-match-tricksy | 1 | 8905.01 ± 0.5% | not timed | not timed | 4348.60 ± 1.4% | 3045.86 ± 0.1% | not timed | not timed | 8908.60 ± 0.2% | | 1.00 | 2.05 | 2.92 |
| grep/every-line | 239963 | 1305.17 ± 0.7% | not timed | not timed | 957.13 ± 0.3% | 374.86 ± 17.3% | not timed | not timed | 1311.98 ± 0.4% | | 0.99 | 1.36 | 3.48 |
| grep/long-words-ascii | 5073 | 526.83 ± 0.5% | not timed | not timed | 469.61 ± 0.2% | 45.94 ± 6.3% | not timed | not timed | 527.00 ± 0.1% | | 1.00 | 1.12 | 11.47 |
| imported/leipzig/twain | 811 | 18936.64 ± 1.2% | not timed | not timed | 19581.24 ± 0.6% | 11982.65 ± 9.4% | not timed | not timed | 18996.91 ± 0.7% | | 1.00 | 0.97 | 1.58 |
| imported/leipzig/twain-insensitive | 965 | 9638.23 ± 1.9% | not timed | not timed | 4239.98 ± 0.5% | 37.71 ± 0.4% | not timed | not timed | 9763.71 ± 2.1% | | 0.99 | 2.27 | 255.56 |
| imported/leipzig/shing | 1540 | 14344.52 ± 3.6% | not timed | not timed | 13493.09 ± 0.3% | 34.02 ± 0.0% | not timed | not timed | 14743.62 ± 3.2% | | 0.97 | 1.06 | 421.64 |
| imported/leipzig/huck-saw | 262 | 8261.39 ± 2.5% | not timed | not timed | 5590.02 ± 0.1% | 31.66 ± 0.1% | not timed | not timed | 8452.25 ± 2.9% | | 0.98 | 1.48 | 260.95 |
| imported/leipzig/word-ending-nn | 262 | 602.54 ± 0.3% | not timed | not timed | 617.15 ± 0.1% | 24.85 ± 0.2% | not timed | not timed | 603.09 ± 0.5% | | 1.00 | 0.98 | 24.24 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10200.87 ± 0.6% | not timed | not timed | 4515.69 ± 0.7% | 11.49 ± 1.1% | not timed | not timed | 10261.57 ± 1.7% | | 0.99 | 2.26 | 887.82 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7845.95 ± 1.7% | not timed | not timed | 5472.38 ± 0.1% | 16.78 ± 0.1% | not timed | not timed | 7931.25 ± 1.6% | | 0.99 | 1.43 | 467.58 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4168.71 ± 1.0% | not timed | not timed | 419.63 ± 0.2% | 11.08 ± 0.0% | not timed | not timed | 4183.07 ± 1.2% | | 1.00 | 9.93 | 376.20 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7359.85 ± 2.9% | not timed | not timed | 614.03 ± 0.1% | 11.13 ± 0.2% | not timed | not timed | 7404.55 ± 2.9% | | 0.99 | 11.99 | 661.20 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7144.97 ± 3.0% | not timed | not timed | 615.07 ± 0.3% | 9.72 ± 0.1% | not timed | not timed | 7334.34 ± 2.8% | | 0.97 | 11.62 | 734.79 |
| imported/leipzig/tom-river | 2 | 6482.95 ± 2.5% | not timed | not timed | 5129.37 ± 0.4% | 30.92 ± 0.1% | not timed | not timed | 6580.35 ± 2.4% | | 0.99 | 1.26 | 209.65 |
| imported/leipzig/ing | 78424 | 601.24 ± 1.0% | not timed | not timed | 569.36 ± 0.1% | 28.26 ± 4.4% | not timed | not timed | 601.96 ± 0.9% | | 1.00 | 1.06 | 21.28 |
| imported/leipzig/ing-whitespace | 55248 | 1911.56 ± 2.3% | not timed | not timed | 1978.23 ± 3.4% | 19.77 ± 2.5% | not timed | not timed | 1920.98 ± 2.1% | | 1.00 | 0.97 | 96.67 |
| imported/leipzig/awyer-inn | 209 | 6369.58 ± 1.4% | not timed | not timed | 4264.55 ± 0.3% | 22.69 ± 0.1% | not timed | not timed | 6387.39 ± 1.2% | | 1.00 | 1.49 | 280.67 |
| imported/leipzig/quotes-bounded | 8886 | 2383.81 ± 1.0% | not timed | not timed | 2986.90 ± 0.3% | 38.13 ± 0.1% | not timed | not timed | 2379.07 ± 1.0% | | 1.00 | 0.80 | 62.52 |
| imported/leipzig/non-ascii-alternate | 2 | 12863.43 ± 1.9% | not timed | not timed | 5645.06 ± 0.3% | 50.43 ± 0.1% | not timed | not timed | 12875.85 ± 2.9% | | 1.00 | 2.28 | 255.09 |
| imported/leipzig/math-symbols | 69 | 1986.06 ± 0.3% | not timed | not timed | 613.29 ± 0.1% | 36.38 ± 0.1% | not timed | not timed | 1985.82 ± 0.5% | | 1.00 | 3.24 | 54.59 |
| imported/leipzig/bounded-strings-ending-z | 0 | 570.26 ± 0.1% | not timed | not timed | 615.36 ± 0.0% | 22.48 ± 0.1% | not timed | not timed | 571.64 ± 0.1% | | 1.00 | 0.93 | 25.37 |
| imported/lh3lh3-reb/uri | 17549 | 915.62 ± 0.2% | not timed | not timed | 1071.80 ± 0.1% | 28.38 ± 2.3% | not timed | not timed | 915.03 ± 0.2% | | 1.00 | 0.85 | 32.26 |
| imported/lh3lh3-reb/email | 15057 | 1319.76 ± 0.2% | not timed | not timed | 1161.92 ± 0.2% | 30.97 ± 2.3% | not timed | not timed | 1320.77 ± 0.1% | | 1.00 | 1.14 | 42.61 |
| imported/lh3lh3-reb/date | 668 | 1100.17 ± 0.3% | not timed | not timed | 1039.67 ± 0.1% | 49.98 ± 3.8% | not timed | not timed | 1100.63 ± 0.3% | | 1.00 | 1.06 | 22.01 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 658.97 ± 0.1% | not timed | not timed | 422.36 ± 0.3% | 15.78 ± 1.2% | not timed | not timed | 658.34 ± 0.1% | | 1.00 | 1.56 | 41.75 |
| imported/mariomka/email | 92 | 23386.85 ± 0.4% | not timed | not timed | 28723.05 ± 1.3% | 32.78 ± 0.1% | not timed | not timed | 23365.43 ± 1.1% | | 1.00 | 0.81 | 713.35 |
| imported/mariomka/uri | 5301 | 5487.83 ± 0.9% | not timed | not timed | 6003.75 ± 0.2% | 32.72 ± 0.4% | not timed | not timed | 5457.58 ± 1.9% | | 1.01 | 0.91 | 167.74 |
| imported/mariomka/ip | 5 | 2562.09 ± 2.8% | not timed | not timed | 2959.27 ± 0.3% | 20.97 ± 0.3% | not timed | not timed | 2560.39 ± 3.2% | | 1.00 | 0.87 | 122.19 |
| imported/rsc/no-exponential | 0 | 606.76 ± 0.2% | not timed | not timed | 326.64 ± 0.1% | 23.76 ± 0.3% | not timed | not timed | 606.95 ± 0.1% | | 1.00 | 1.86 | 25.54 |
| imported/rsc/literal | 1 | 2122.98 ± 13.7% | not timed | not timed | 1646.11 ± 5.2% | 211.99 ± 13.7% | not timed | not timed | 2388.35 ± 12.7% | | 0.89 | 1.29 | 10.01 |
| imported/rsc/not-literal | 2 | 880.41 ± 0.3% | not timed | not timed | 734.69 ± 0.1% | 46.15 ± 0.9% | not timed | not timed | 881.52 ± 9.2% | | 1.00 | 1.20 | 19.08 |
| imported/rsc/match-class | 1 | 1725.23 ± 3.3% | not timed | not timed | 1642.43 ± 0.2% | 58.62 ± 13.8% | not timed | not timed | 1720.78 ± 0.3% | | 1.00 | 1.05 | 29.43 |
| imported/rsc/match-class-in-range | 1 | 1724.52 ± 0.4% | not timed | not timed | 2295.76 ± 5.2% | 60.03 ± 0.3% | not timed | not timed | 1725.88 ± 0.4% | | 1.00 | 0.75 | 28.73 |
| imported/rsc/match-class-unicode | 1 | 552.97 ± 0.4% | not timed | not timed | 510.18 ± 0.1% | 72.09 ± 7.7% | not timed | not timed | 552.37 ± 2.6% | | 1.00 | 1.08 | 7.67 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1446.06 ± 0.2% | not timed | not timed | 950.89 ± 0.1% | 227.68 ± 0.8% | not timed | not timed | 1442.10 ± 0.1% | | 1.00 | 1.52 | 6.35 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21635.62 ± 0.2% | not timed | not timed | 14384.03 ± 0.3% | 3407.69 ± 0.7% | not timed | not timed | 21663.26 ± 0.1% | | 1.00 | 1.50 | 6.35 |
| imported/rsc/anchored-literal-short-match | 4 | 716.69 ± 2.6% | not timed | not timed | 487.28 ± 0.4% | 81.61 ± 12.4% | not timed | not timed | 717.36 ± 5.2% | | 1.00 | 1.47 | 8.78 |
| imported/rsc/anchored-literal-long-match | 4 | 10773.42 ± 2.0% | not timed | not timed | 7422.50 ± 0.1% | 1231.56 ± 6.2% | not timed | not timed | 10774.78 ± 2.7% | | 1.00 | 1.45 | 8.75 |
| imported/rsc/one-pass-short | 17 | 422.59 ± 1.9% | not timed | not timed | 219.11 ± 0.3% | 31.73 ± 10.3% | not timed | not timed | 422.35 ± 7.2% | | 1.00 | 1.93 | 13.32 |
| imported/rsc/one-pass-short-not | 17 | 278.29 ± 2.5% | not timed | not timed | 225.62 ± 0.3% | 29.93 ± 14.7% | not timed | not timed | 280.39 ± 2.2% | | 0.99 | 1.23 | 9.30 |
| imported/rsc/one-pass-long-prefix | 26 | 377.94 ± 8.7% | not timed | not timed | 282.62 ± 0.1% | 97.55 ± 14.9% | not timed | not timed | 383.63 ± 2.2% | | 0.99 | 1.34 | 3.87 |
| imported/rsc/one-pass-long-prefix-not | 26 | 376.60 ± 2.1% | not timed | not timed | 281.16 ± 1.0% | 66.31 ± 14.8% | not timed | not timed | 386.29 ± 2.2% | | 0.97 | 1.34 | 5.68 |
| imported/rsc/long-needle1 | 31 | 21877.39 ± 0.2% | not timed | not timed | 20100.97 ± 0.2% | 3.75 ± 0.2% | not timed | not timed | 21879.54 ± 0.2% | | 1.00 | 1.09 | 5829.10 |
| imported/rsc/long-needle2 | 31 | 22028.97 ± 0.2% | not timed | not timed | 216.25 ± 0.3% | 3.72 ± 0.3% | not timed | not timed | 22042.20 ± 0.2% | | 1.00 | 101.87 | 5914.92 |
| imported/rsc/easy0-32 | 26 | 1397.22 ± 0.3% | not timed | not timed | 1640.51 ± 0.8% | 148.34 ± 22.9% | not timed | not timed | 1398.17 ± 0.1% | | 1.00 | 0.85 | 9.42 |
| imported/rsc/easy0-1k | 26 | 12835.98 ± 1.8% | not timed | not timed | 12746.68 ± 0.8% | 2297.85 ± 14.1% | not timed | not timed | 12810.33 ± 1.8% | | 1.00 | 1.01 | 5.59 |
| imported/rsc/easy0-32k | 26 | 22639.21 ± 1.6% | not timed | not timed | 20474.32 ± 0.1% | 18694.56 ± 25.0% | not timed | not timed | 22661.55 ± 0.1% | | 1.00 | 1.11 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 21120.93 ± 2.6% | not timed | not timed | 19553.98 ± 1.9% | 37059.93 ± 5.5% | not timed | not timed | 21270.55 ± 4.0% | | 0.99 | 1.08 | 0.57 |
| imported/rsc/easy1-32 | 19 | 798.26 ± 8.4% | not timed | not timed | 643.02 ± 0.3% | 137.69 ± 17.0% | not timed | not timed | 801.46 ± 2.9% | | 1.00 | 1.24 | 5.80 |
| imported/rsc/easy1-1k | 19 | 16437.22 ± 2.3% | not timed | not timed | 12944.21 ± 0.2% | 2479.79 ± 16.9% | not timed | not timed | 16438.63 ± 2.2% | | 1.00 | 1.27 | 6.63 |
| imported/rsc/easy1-32k | 19 | 513239.61 ± 2.5% | not timed | not timed | 412212.84 ± 0.3% | 20486.22 ± 24.4% | not timed | not timed | 517321.86 ± 0.5% | | 0.99 | 1.25 | 25.05 |
| imported/rsc/easy1-1mb | 19 | 16505235.12 ± 0.2% | not timed | not timed | 13186196.91 ± 0.2% | 38348.99 ± 2.5% | not timed | not timed | 16504842.67 ± 0.1% | | 1.00 | 1.25 | 430.40 |
| imported/rsc/medium-32 | 27 | 774.04 ± 7.4% | not timed | not timed | 647.94 ± 0.6% | 69.63 ± 2.7% | not timed | not timed | 767.68 ± 0.7% | | 1.01 | 1.19 | 11.12 |
| imported/rsc/medium-1k | 27 | 13832.66 ± 0.2% | not timed | not timed | 11351.16 ± 0.2% | 72.08 ± 0.1% | not timed | not timed | 13673.80 ± 0.2% | | 1.01 | 1.22 | 191.91 |
| imported/rsc/medium-32k | 27 | 430485.75 ± 0.5% | not timed | not timed | 354929.85 ± 0.5% | 48.27 ± 0.1% | not timed | not timed | 426067.90 ± 0.2% | | 1.01 | 1.21 | 8918.20 |
| imported/rsc/medium-1mb | 27 | 13762036.12 ± 0.4% | not timed | not timed | 11425368.48 ± 0.8% | 48.32 ± 0.3% | not timed | not timed | 13632249.93 ± 0.3% | | 1.01 | 1.20 | 284813.85 |
| imported/rsc/hard-32 | 58 | 421.63 ± 0.4% | not timed | not timed | 370.58 ± 0.1% | 49.66 ± 9.4% | not timed | not timed | 421.23 ± 0.3% | | 1.00 | 1.14 | 8.49 |
| imported/rsc/hard-1k | 27 | 13362.12 ± 0.5% | not timed | not timed | 11500.43 ± 0.2% | 40.53 ± 0.2% | not timed | not timed | 13301.89 ± 0.2% | | 1.00 | 1.16 | 329.69 |
| imported/rsc/hard-32k | 27 | 418710.09 ± 0.3% | not timed | not timed | 364729.70 ± 0.1% | 29.37 ± 0.2% | not timed | not timed | 415387.99 ± 0.1% | | 1.01 | 1.15 | 14257.34 |
| imported/rsc/hard-1mb | 51 | 8398176.57 ± 0.3% | not timed | not timed | 7284990.54 ± 0.1% | 29.41 ± 0.2% | not timed | not timed | 8371528.87 ± 0.5% | | 1.00 | 1.15 | 285548.06 |
| imported/rsc/reallyhard0-32 | 58 | 267.47 ± 2.4% | not timed | not timed | 222.43 ± 0.1% | 49.47 ± 6.8% | not timed | not timed | 267.12 ± 0.1% | | 1.00 | 1.20 | 5.41 |
| imported/rsc/reallyhard0-1k | 27 | 583.16 ± 0.2% | not timed | not timed | 583.65 ± 0.1% | 40.74 ± 0.1% | not timed | not timed | 577.06 ± 0.3% | | 1.01 | 1.00 | 14.32 |
| imported/rsc/reallyhard0-32k | 27 | 602.57 ± 0.4% | not timed | not timed | 617.00 ± 0.1% | 29.38 ± 0.2% | not timed | not timed | 599.81 ± 0.3% | | 1.00 | 0.98 | 20.51 |
| imported/rsc/reallyhard0-1mb | 51 | 573.24 ± 0.2% | not timed | not timed | 611.39 ± 0.3% | 29.36 ± 0.1% | not timed | not timed | 560.45 ± 0.2% | | 1.02 | 0.94 | 19.53 |
| imported/rsc/reallyreallyhard0-32 | 47 | 291.70 ± 5.9% | not timed | not timed | 197.80 ± 0.7% | 60.72 ± 4.7% | not timed | not timed | 291.62 ± 2.0% | | 1.00 | 1.47 | 4.80 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6944.00 ± 0.2% | not timed | not timed | 5959.57 ± 0.1% | 34.18 ± 0.5% | not timed | not timed | 6958.11 ± 0.1% | | 1.00 | 1.17 | 203.16 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21705.91 ± 0.1% | not timed | not timed | 19232.89 ± 0.1% | 24.02 ± 0.6% | not timed | not timed | 21719.56 ± 0.1% | | 1.00 | 1.13 | 903.53 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21083.70 ± 2.7% | not timed | not timed | 19483.70 ± 2.0% | 24.52 ± 2.0% | not timed | not timed | 20984.80 ± 1.7% | | 1.00 | 1.08 | 859.81 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.36 ± 1.7% | not timed | not timed | 210.68 ± 0.4% | 60.13 ± 12.6% | not timed | not timed | 284.15 ± 1.7% | | 1.00 | 1.35 | 4.73 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5693.75 ± 0.2% | not timed | not timed | 5977.21 ± 0.2% | 34.23 ± 1.6% | not timed | not timed | 5662.07 ± 0.3% | | 1.01 | 0.95 | 166.33 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21017.77 ± 0.2% | not timed | not timed | 19394.27 ± 0.2% | 24.93 ± 0.2% | not timed | not timed | 21102.43 ± 0.1% | | 1.00 | 1.08 | 843.21 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 20771.92 ± 1.9% | not timed | not timed | 19131.70 ± 1.5% | 24.83 ± 1.4% | not timed | not timed | 20562.34 ± 0.8% | | 1.01 | 1.09 | 836.46 |
| imported/sherlock/name-sherlock | 776 | 19222.36 ± 2.1% | not timed | not timed | 18197.70 ± 0.7% | 9858.23 ± 25.7% | not timed | not timed | 19241.70 ± 1.9% | | 1.00 | 1.06 | 1.95 |
| imported/sherlock/name-holmes | 2766 | 14375.76 ± 1.8% | not timed | not timed | 15308.12 ± 0.7% | 3062.21 ± 17.3% | not timed | not timed | 14586.93 ± 1.9% | | 0.99 | 0.94 | 4.69 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19296.38 ± 1.8% | not timed | not timed | 18181.68 ± 1.0% | 7902.95 ± 22.4% | not timed | not timed | 19339.25 ± 2.0% | | 1.00 | 1.06 | 2.44 |
| imported/sherlock/name-sherlock-casei | 816 | 15227.68 ± 0.1% | not timed | not timed | 3991.40 ± 0.1% | 32.47 ± 0.3% | not timed | not timed | 15208.98 ± 0.3% | | 1.00 | 3.82 | 469.02 |
| imported/sherlock/name-holmes-casei | 2802 | 9270.38 ± 3.4% | not timed | not timed | 3290.82 ± 0.1% | 37.50 ± 0.3% | not timed | not timed | 9284.35 ± 3.3% | | 1.00 | 2.82 | 247.21 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12155.39 ± 0.6% | not timed | not timed | 3925.60 ± 0.1% | 32.45 ± 0.2% | not timed | not timed | 12158.87 ± 0.5% | | 1.00 | 3.10 | 374.58 |
| imported/sherlock/name-whitespace | 1461 | 15061.75 ± 7.4% | not timed | not timed | 14263.02 ± 0.3% | 6920.23 ± 42.3% | not timed | not timed | 15119.62 ± 1.9% | | 1.00 | 1.06 | 2.18 |
| imported/sherlock/name-alt1 | 1142 | 11496.01 ± 0.6% | not timed | not timed | 16067.99 ± 1.1% | 4109.64 ± 23.1% | not timed | not timed | 11504.67 ± 2.6% | | 1.00 | 0.72 | 2.80 |
| imported/sherlock/name-alt2 | 3542 | 8802.86 ± 0.1% | not timed | not timed | 3799.38 ± 0.2% | 31.31 ± 0.1% | not timed | not timed | 8783.80 ± 0.3% | | 1.00 | 2.32 | 281.16 |
| imported/sherlock/name-alt3 | 4507 | 5508.51 ± 0.4% | not timed | not timed | 3594.89 ± 0.1% | 9.93 ± 0.1% | not timed | not timed | 5518.79 ± 0.3% | | 1.00 | 1.53 | 554.79 |
| imported/sherlock/name-alt3-casei | 4593 | 1505.81 ± 1.6% | not timed | not timed | 284.69 ± 0.3% | 6.46 ± 0.1% | not timed | not timed | 1507.93 ± 0.8% | | 1.00 | 5.29 | 233.19 |
| imported/sherlock/name-alt4 | 3686 | 6351.24 ± 0.3% | not timed | not timed | 3759.59 ± 0.1% | 31.27 ± 0.2% | not timed | not timed | 6352.41 ± 0.2% | | 1.00 | 1.69 | 203.12 |
| imported/sherlock/name-alt4-casei | 4254 | 2777.53 ± 2.6% | not timed | not timed | 2564.34 ± 0.3% | 19.81 ± 0.2% | not timed | not timed | 2795.45 ± 1.5% | | 0.99 | 1.08 | 140.23 |
| imported/sherlock/name-alt5 | 4028 | 6324.48 ± 0.4% | not timed | not timed | 3714.78 ± 0.1% | 21.69 ± 0.1% | not timed | not timed | 6314.35 ± 0.3% | | 1.00 | 1.70 | 291.62 |
| imported/sherlock/name-alt5-casei | 4104 | 3497.97 ± 2.3% | not timed | not timed | 2207.13 ± 0.2% | 14.37 ± 0.1% | not timed | not timed | 3507.08 ± 1.2% | | 1.00 | 1.58 | 243.35 |
| imported/sherlock/no-match-uncommon | 0 | 21223.22 ± 0.6% | not timed | not timed | 19181.69 ± 1.1% | 33878.20 ± 0.2% | not timed | not timed | 21201.45 ± 0.3% | | 1.00 | 1.11 | 0.63 |
| imported/sherlock/no-match-common | 0 | 19037.48 ± 0.9% | not timed | not timed | 19149.12 ± 0.9% | 1280.56 ± 1.2% | not timed | not timed | 19101.09 ± 0.5% | | 1.00 | 0.99 | 14.87 |
| imported/sherlock/no-match-really-common | 0 | 15015.27 ± 0.4% | not timed | not timed | 18356.61 ± 0.5% | 1273.01 ± 0.7% | not timed | not timed | 15041.06 ± 0.3% | | 1.00 | 0.82 | 11.80 |
| imported/sherlock/the-lower | 21654 | 2199.77 ± 1.0% | not timed | not timed | 2327.42 ± 0.5% | 241.81 ± 10.8% | not timed | not timed | 2217.69 ± 8.0% | | 0.99 | 0.95 | 9.10 |
| imported/sherlock/the-upper | 2223 | 11933.04 ± 2.1% | not timed | not timed | 13421.86 ± 0.5% | 2673.08 ± 17.1% | not timed | not timed | 12106.96 ± 1.5% | | 0.99 | 0.89 | 4.46 |
| imported/sherlock/the-casei | 23961 | 1925.46 ± 0.7% | not timed | not timed | 1275.68 ± 0.3% | 34.66 ± 0.1% | not timed | not timed | 1929.05 ± 0.4% | | 1.00 | 1.51 | 55.56 |
| imported/sherlock/everything-greedy | 581881 | 278.71 ± 1.2% | not timed | not timed | 165.49 ± 0.1% | 28.73 ± 32.0% | not timed | not timed | 279.16 ± 0.9% | | 1.00 | 1.68 | 9.70 |
| imported/sherlock/everything-greedy-nl | 594933 | 490.51 ± 0.1% | not timed | not timed | 212.09 ± 0.3% | 32.85 ± 0.1% | not timed | not timed | 488.43 ± 0.2% | | 1.00 | 2.31 | 14.93 |
| imported/sherlock/letters | 447175 | 59.99 ± 0.8% | not timed | not timed | 32.85 ± 0.1% | 6.51 ± 30.4% | not timed | not timed | 59.91 ± 1.2% | | 1.00 | 1.83 | 9.21 |
| imported/sherlock/letters-upper | 14180 | 441.03 ± 1.9% | not timed | not timed | 370.60 ± 0.2% | 29.33 ± 22.7% | not timed | not timed | 444.58 ± 0.4% | | 0.99 | 1.19 | 15.03 |
| imported/sherlock/letters-lower | 432995 | 61.07 ± 1.0% | not timed | not timed | 33.66 ± 0.2% | 6.36 ± 13.1% | not timed | not timed | 61.18 ± 0.4% | | 1.00 | 1.81 | 9.60 |
| imported/sherlock/words | 447639 | 112.00 ± 1.2% | not timed | not timed | 79.54 ± 0.2% | 13.69 ± 19.1% | not timed | not timed | 111.82 ± 1.1% | | 1.00 | 1.41 | 8.18 |
| imported/sherlock/before-holmes | 4073 | 10203.38 ± 0.7% | not timed | not timed | 8438.45 ± 0.5% | 23.84 ± 2.2% | not timed | not timed | 10193.46 ± 0.7% | | 1.00 | 1.21 | 428.06 |
| imported/sherlock/before-after-holmes | 2593 | 9555.04 ± 0.7% | not timed | not timed | 9416.82 ± 0.4% | 23.97 ± 0.9% | not timed | not timed | 9529.86 ± 0.3% | | 1.00 | 1.01 | 398.60 |
| imported/sherlock/holmes-cochar-watson | 150 | 5196.12 ± 0.3% | not timed | not timed | 3414.38 ± 0.2% | 30.83 ± 0.3% | not timed | not timed | 5206.31 ± 0.4% | | 1.00 | 1.52 | 168.57 |
| imported/sherlock/holmes-coword-watson | 14309 | 1251.04 ± 6.9% | not timed | not timed | 1118.86 ± 0.1% | 6.67 ± 0.1% | not timed | not timed | 1263.79 ± 6.5% | | 0.99 | 1.12 | 187.53 |
| imported/sherlock/quotes | 14437 | 1462.42 ± 0.2% | not timed | not timed | 1751.69 ± 0.7% | 35.04 ± 0.2% | not timed | not timed | 1466.69 ± 0.2% | | 1.00 | 0.83 | 41.74 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 16992.31 ± 0.3% | not timed | not timed | 15556.95 ± 0.5% | 36.67 ± 0.1% | not timed | not timed | 16958.78 ± 0.2% | | 1.00 | 1.09 | 463.39 |
| imported/sherlock/word-ending-n | 35297 | 473.81 ± 1.2% | not timed | not timed | 409.00 ± 0.1% | 23.47 ± 20.4% | not timed | not timed | 473.18 ± 0.2% | | 1.00 | 1.16 | 20.19 |
| imported/sherlock/repeated-class-negation | 2130 | 12295.99 ± 0.7% | not timed | not timed | 10813.94 ± 0.2% | 11.55 ± 0.1% | not timed | not timed | 12268.65 ± 0.4% | | 1.00 | 1.14 | 1064.86 |
| imported/sherlock/ing-suffix | 20547 | 558.35 ± 0.4% | not timed | not timed | 516.13 ± 0.1% | 28.78 ± 0.1% | not timed | not timed | 558.27 ± 0.2% | | 1.00 | 1.08 | 19.40 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1654.32 ± 0.4% | not timed | not timed | 2095.26 ± 0.7% | 20.47 ± 0.2% | not timed | not timed | 1659.97 ± 0.2% | | 1.00 | 0.79 | 80.81 |
| opt/accelerate/whole-line | 239963 | 457.85 ± 0.1% | not timed | not timed | 372.34 ± 0.4% | 92.44 ± 17.2% | not timed | not timed | 458.19 ± 0.5% | | 1.00 | 1.23 | 4.95 |
| opt/accelerate/non-dna | 16745 | 424.74 ± 0.9% | not timed | not timed | 398.19 ± 0.1% | 29.30 ± 20.6% | not timed | not timed | 428.28 ± 0.3% | | 0.99 | 1.07 | 14.50 |
| opt/backtrack/words-english | 40536 | 129.09 ± 0.3% | not timed | not timed | 94.46 ± 0.1% | 19.73 ± 7.9% | not timed | not timed | 129.72 ± 2.2% | | 1.00 | 1.37 | 6.54 |
| opt/fixed-length/too-small-ascii | 0 | 1346.14 ± 0.7% | not timed | not timed | 702.77 ± 0.4% | 79.64 ± 0.7% | not timed | not timed | 1346.19 ± 0.5% | | 1.00 | 1.92 | 16.90 |
| opt/fixed-length/too-big-ascii | 0 | 10514.39 ± 0.9% | not timed | not timed | 5726.10 ± 0.4% | 125.16 ± 0.1% | not timed | not timed | 10571.08 ± 0.9% | | 0.99 | 1.84 | 84.01 |
| opt/fixed-length/go33484-1 | 0 | 2028025.30 ± 0.4% | not timed | not timed | 1113079.48 ± 0.4% | 61687.63 ± 0.3% | not timed | not timed | 2006910.28 ± 0.7% | | 1.01 | 1.82 | 32.88 |
| opt/fixed-length/go33484-2 | 0 | 2026342.63 ± 0.7% | not timed | not timed | 1105453.03 ± 0.6% | 32227.23 ± 1.4% | not timed | not timed | 2007498.48 ± 0.8% | | 1.01 | 1.83 | 62.88 |
| opt/fixed-length/go33484-3 | 0 | 202954.56 ± 1.7% | not timed | not timed | 110690.99 ± 0.3% | 765.84 ± 0.4% | not timed | not timed | 200075.98 ± 1.1% | | 1.01 | 1.83 | 265.01 |
| opt/literal-alt/one-pattern | 1 | 558.07 ± 5.1% | not timed | not timed | 543.66 ± 0.4% | 0.40 ± 0.2% | not timed | not timed | 559.46 ± 1.6% | | 1.00 | 1.03 | 1391.72 |
| opt/onepass/fn-predicate | 916 | 358.46 ± 0.8% | not timed | not timed | 329.14 ± 0.0% | 201.39 ± 15.0% | not timed | not timed | 376.67 ± 1.1% | | 0.95 | 1.09 | 1.78 |
| opt/onepass/first-three-words-english | 35128 | 177.60 ± 10.7% | not timed | not timed | 195.42 ± 0.1% | 82.21 ± 6.6% | not timed | not timed | 182.61 ± 10.6% | | 0.97 | 0.91 | 2.16 |
| opt/prefilter/literal-english | 1 | 19433.50 ± 0.4% | not timed | not timed | 19712.33 ± 0.6% | 17364.11 ± 0.7% | not timed | not timed | 19432.26 ± 0.5% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13490.85 ± 0.2% | not timed | not timed | 4306.84 ± 0.2% | 32.70 ± 0.1% | not timed | not timed | 13503.76 ± 0.1% | | 1.00 | 3.13 | 412.59 |
| opt/prefilter/literal-russian | 1 | 21568.01 ± 0.3% | not timed | not timed | 20085.01 ± 0.2% | 3317.73 ± 0.2% | not timed | not timed | 21606.10 ± 0.1% | | 1.00 | 1.07 | 6.50 |
| opt/prefilter/literal-casei-russian | 1 | 8556.69 ± 0.4% | not timed | not timed | 3882.06 ± 0.1% | 31.70 ± 0.3% | not timed | not timed | 8568.63 ± 0.3% | | 1.00 | 2.20 | 269.96 |
| opt/prefilter/rust-functions | 948 | 6782.31 ± 0.5% | not timed | not timed | 8917.49 ± 0.3% | 1857.12 ± 0.2% | not timed | not timed | 6791.48 ± 0.4% | | 1.00 | 0.76 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29370829.58 ± 0.1% | not timed | not timed | 21559249.48 ± 0.3% | 50.11 ± 0.2% | not timed | not timed | 29361925.10 ± 0.1% | | 1.00 | 1.36 | 586148.04 |
| opt/reverse-inner/holmes | 2593 | 9536.88 ± 0.7% | not timed | not timed | 9412.73 ± 0.4% | 23.84 ± 1.8% | not timed | not timed | 9535.82 ± 0.8% | | 1.00 | 1.01 | 400.11 |
| opt/reverse-inner/email | 47 | 35630.68 ± 2.2% | not timed | not timed | 44714.93 ± 0.9% | 32.35 ± 0.1% | not timed | not timed | 36167.72 ± 2.5% | | 0.99 | 0.80 | 1101.56 |
| opt/reverse-inner/factored-prefix | 3542 | 593.31 ± 0.3% | not timed | not timed | 594.06 ± 0.1% | 12.03 ± 0.1% | not timed | not timed | 592.70 ± 0.4% | | 1.00 | 1.00 | 49.34 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20279.87 ± 0.1% | not timed | not timed | 612.93 ± 0.4% | 74.96 ± 0.1% | not timed | not timed | 20411.51 ± 0.1% | | 0.99 | 33.09 | 270.55 |
| opt/reverse-inner/no-quadratic-forward | 0 | 673.58 ± 4.7% | not timed | not timed | 286.88 ± 0.2% | 24.80 ± 0.1% | not timed | not timed | 666.33 ± 4.9% | | 1.01 | 2.35 | 27.16 |
| opt/reverse-suffix/holmes | 4073 | 10196.41 ± 0.5% | not timed | not timed | 8429.24 ± 0.4% | 23.94 ± 1.2% | not timed | not timed | 10202.73 ± 0.3% | | 1.00 | 1.21 | 425.84 |
| opt/reverse-suffix/no-quadratic | 0 | 20416.33 ± 0.4% | not timed | not timed | 618.38 ± 0.6% | 75.02 ± 0.2% | not timed | not timed | 20532.73 ± 0.1% | | 0.99 | 33.02 | 272.14 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 160.46 ± 2.5% | not timed | not timed | 132.49 ± 0.1% | 13.60 ± 16.2% | not timed | not timed | 160.95 ± 10.2% | | 1.00 | 1.21 | 11.80 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 160.48 ± 3.5% | not timed | not timed | 132.42 ± 0.1% | 13.02 ± 14.2% | not timed | not timed | 161.49 ± 0.3% | | 0.99 | 1.21 | 12.33 |
| reported/i1095-word-repetition/unicode-search | 512 | 197.45 ± 25.7% | not timed | not timed | 0.55 ± 0.3% | 110.40 ± 2.2% | not timed | not timed | 204.76 ± 22.9% | | 0.96 | 361.91 | 1.79 |
| reported/i1095-word-repetition/ascii-search | 256 | 320.36 ± 0.2% | not timed | not timed | 294.30 ± 0.1% | 103.68 ± 0.1% | not timed | not timed | 316.47 ± 0.4% | | 1.01 | 1.09 | 3.09 |
| reported/i13-subset-regex/original-ascii | 4094 | 10193.25 ± 1.1% | not timed | not timed | 4489.86 ± 0.7% | 11.51 ± 0.1% | not timed | not timed | 10247.57 ± 1.1% | | 0.99 | 2.27 | 885.49 |
| reported/i13-subset-regex/original-unicode | 4094 | 10172.23 ± 5.1% | not timed | not timed | 250.01 ± 3.5% | 11.51 ± 1.5% | not timed | not timed | 10123.34 ± 1.3% | | 1.00 | 40.69 | 883.63 |
| reported/i13-subset-regex/big-ascii | 1955 | 9696.81 ± 2.1% | not timed | not timed | 67.65 ± 3.6% | 9.84 ± 0.1% | not timed | not timed | 9639.54 ± 2.7% | | 1.01 | 143.33 | 985.72 |
| reported/i13-subset-regex/big-unicode | 1955 | 9670.63 ± 2.4% | not timed | not timed | 12.26 ± 54.9% | 9.84 ± 0.1% | not timed | not timed | 9739.46 ± 2.4% | | 0.99 | 788.48 | 982.54 |
| reported/i13-subset-regex/huge-ascii | 55 | 9165.17 ± 2.7% | not timed | not timed | 11.01 ± 0.0% | 8.75 ± 0.1% | not timed | not timed | 9183.26 ± 2.8% | | 1.00 | 832.32 | 1047.57 |
| reported/i13-subset-regex/huge-unicode | 55 | 9171.82 ± 2.4% | not timed | not timed | 11.03 ± 0.4% | 8.75 ± 0.1% | not timed | not timed | 9204.51 ± 2.5% | | 1.00 | 831.44 | 1047.74 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 10.99 ± 0.1% | 8.74 ± 1.5% | not timed | not timed | 5.85 ± 0.1% | | 1.01 | 0.54 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.87 ± 0.0% | not timed | not timed | 10.86 ± 0.5% | 8.75 ± 0.2% | not timed | not timed | 5.87 ± 0.0% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.20 ± 0.6% | not timed | not timed | 104.22 ± 0.1% | 6.62 ± 0.1% | not timed | not timed | 481.49 ± 0.3% | | 1.00 | 4.62 | 72.70 |
| reported/i787-keywords/opt-ascii | 5674 | 482.09 ± 0.2% | not timed | not timed | 274.86 ± 0.2% | 10.27 ± 0.5% | not timed | not timed | 481.16 ± 0.4% | | 1.00 | 1.75 | 46.95 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.1% | not timed | not timed | 4.95 ± 0.3% | 0.05 ± 0.2% | not timed | not timed | 7.17 ± 0.2% | | 1.00 | 1.45 | 145.62 |
| slow/quadratic-regex-2x | 199 | 3.43 ± 0.2% | not timed | not timed | 2.75 ± 0.2% | 0.01 ± 0.1% | not timed | not timed | 3.43 ± 0.2% | | 1.00 | 1.25 | 269.84 |
| slow/quadratic-haystack-1x | 100 | 22.17 ± 6.6% | not timed | not timed | 10.03 ± 0.2% | 1.01 ± 13.5% | not timed | not timed | 22.34 ± 2.0% | | 0.99 | 2.21 | 21.91 |
| slow/quadratic-haystack-2x | 200 | 19.91 ± 0.8% | not timed | not timed | 5.54 ± 0.1% | 0.55 ± 0.6% | not timed | not timed | 19.92 ± 7.4% | | 1.00 | 3.60 | 36.47 |
| unicode/codepoints/any-one | 1112064 | 293.04 ± 0.7% | not timed | not timed | 175.74 ± 0.1% | 18.40 ± 17.3% | not timed | not timed | 293.65 ± 0.6% | | 1.00 | 1.67 | 15.93 |
| unicode/codepoints/any-all | 4382592 | 291.79 ± 0.4% | not timed | not timed | 245.57 ± 0.1% | 116.95 ± 0.1% | not timed | not timed | 291.19 ± 0.4% | | 1.00 | 1.19 | 2.49 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.71 ± 1.2% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 603.91 ± 0.3% | not timed | not timed | 615.13 ± 0.1% | 135.07 ± 0.3% | not timed | not timed | 603.79 ± 0.3% | | 1.00 | 0.98 | 4.47 |
| unicode/overlapping-words/ascii | 6156 | 44.53 ± 0.1% | not timed | not timed | 38.49 ± 0.2% | 3.94 ± 1.6% | not timed | not timed | 44.54 ± 0.2% | | 1.00 | 1.16 | 11.30 |
| unicode/overlapping-words/english | 6156 | 16.31 ± 0.3% | not timed | not timed | 4.11 ± 0.2% | 2.34 ± 0.6% | not timed | not timed | 14.80 ± 0.3% | | 1.10 | 3.97 | 6.97 |
| unicode/overlapping-words/russian | 5710 | 7.94 ± 9.8% | not timed | not timed | 3.83 ± 0.2% | 6.21 ± 10.0% | not timed | not timed | 6.63 ± 0.2% | | 1.20 | 2.07 | 1.28 |
| unicode/word/boundary-any-english | 450561 | 125.12 ± 2.5% | not timed | not timed | 82.80 ± 0.5% | 12.38 ± 18.5% | not timed | not timed | 125.40 ± 0.9% | | 1.00 | 1.51 | 10.11 |
| unicode/word/boundary-long-english | 3466 | 607.49 ± 0.1% | not timed | not timed | 605.74 ± 0.1% | 32.49 ± 0.2% | not timed | not timed | 606.11 ± 0.6% | | 1.00 | 1.00 | 18.70 |
| unicode/word/around-holmes-english | 27 | 17980.28 ± 0.3% | not timed | not timed | 19563.62 ± 0.4% | 22.22 ± 1.3% | not timed | not timed | 18067.60 ± 0.4% | | 1.00 | 0.92 | 809.26 |
| wild/bibleref/long | 874 | 567.26 ± 0.2% | not timed | not timed | 582.25 ± 0.1% | 6.49 ± 0.1% | not timed | not timed | 567.37 ± 0.3% | | 1.00 | 0.97 | 87.42 |
| wild/bibleref/short | 30 | 28.81 ± 3.7% | not timed | not timed | 30.94 ± 0.5% | 14.19 ± 9.6% | not timed | not timed | 28.68 ± 4.2% | | 1.00 | 0.93 | 2.03 |
| wild/bibleref/line | 874 | 392.43 ± 0.1% | not timed | not timed | 210.41 ± 0.1% | 9.18 ± 8.0% | not timed | not timed | 391.39 ± 3.3% | | 1.00 | 1.87 | 42.75 |
| wild/caddy/caddy | 6 | 413.66 ± 5.6% | not timed | not timed | 248.84 ± 0.1% | 68.25 ± 11.5% | not timed | not timed | 414.44 ± 0.3% | | 1.00 | 1.66 | 6.06 |
| wild/dot-star-capture/rust-src-tools | 6 | 1057.32 ± 0.9% | not timed | not timed | 348.38 ± 0.0% | 13.43 ± 0.3% | not timed | not timed | 1057.67 ± 0.3% | | 1.00 | 3.03 | 78.70 |
| wild/ruff/noqa | 84 | 440.46 ± 0.1% | not timed | not timed | 455.87 ± 0.0% | 19.53 ± 2.2% | not timed | not timed | 440.34 ± 0.6% | | 1.00 | 0.97 | 22.55 |
| wild/ruff/unnecessary-coding-comment | 16 | 979.42 ± 0.5% | not timed | not timed | 702.00 ± 0.1% | 136.36 ± 11.0% | not timed | not timed | 979.95 ± 0.4% | | 1.00 | 1.40 | 7.18 |
| wild/ruff/string-quote-prefix | 2972 | 1416.64 ± 0.7% | not timed | not timed | 397.49 ± 0.1% | 313.66 ± 25.2% | not timed | not timed | 1416.58 ± 0.7% | | 1.00 | 3.56 | 4.52 |
| wild/ruff/space-around-operator | 1224378 | 221.24 ± 2.0% | not timed | not timed | 183.55 ± 0.0% | 18.17 ± 2.1% | not timed | not timed | 222.09 ± 1.4% | | 1.00 | 1.21 | 12.17 |
| wild/ruff/shebang | 282 | 1018.01 ± 0.5% | not timed | not timed | 330.33 ± 0.0% | 120.11 ± 9.8% | not timed | not timed | 1017.71 ± 0.6% | | 1.00 | 3.08 | 8.48 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13413.07 ± 0.5% | not timed | not timed | 13735.98 ± 0.3% | 6867.54 ± 0.7% | not timed | not timed | 13430.32 ± 0.6% | | 1.00 | 0.98 | 1.95 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12782.86 ± 0.2% | not timed | not timed | 13429.78 ± 0.7% | 6340.60 ± 0.6% | not timed | not timed | 12763.08 ± 0.5% | | 1.00 | 0.95 | 2.02 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12535.46 ± 8.2% | not timed | not timed | 13636.80 ± 1.6% | 6586.41 ± 36.1% | not timed | not timed | 12480.07 ± 9.2% | | 1.00 | 0.92 | 1.90 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9725.67 ± 8.5% | not timed | not timed | 13438.63 ± 10.3% | 6734.14 ± 4.7% | not timed | not timed | 9732.09 ± 3.0% | | 1.00 | 0.72 | 1.44 |
| wild/url/search | 234965 | 461.58 ± 0.7% | not timed | not timed | 65.38 ± 0.2% | 2.24 ± 0.8% | not timed | not timed | 462.54 ± 1.0% | | 1.00 | 7.06 | 206.49 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 1.7% | not timed | not timed | 0.01 ± 0.9% | 0.01 ± 19.7% | not timed | not timed | 0.03 ± 68.8% | | 1.00 | 3.06 | 4.14 |
| dictionary/compile/english-15 | 1 | 0.34 ± 22.2% | not timed | not timed | 0.07 ± 0.5% | 0.10 ± 12.6% | not timed | not timed | 0.35 ± 0.5% | | 0.98 | 4.87 | 3.34 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 15.5% | not timed | not timed | 0.02 ± 1.6% | 35.01 ± 14.1% | not timed | not timed | 0.22 ± 14.9% | | 1.01 | 11.89 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.25 ± 2.2% | not timed | not timed | 11.60 ± 0.5% | 58.72 ± 23.0% | not timed | not timed | 46.50 ± 3.0% | | 0.99 | 3.99 | 0.79 |
| reported/i787-keywords/compile | 1 | 36.03 ± 5.4% | not timed | not timed | 2.10 ± 0.9% | 17.06 ± 38.3% | not timed | not timed | 36.09 ± 2.4% | | 1.00 | 17.13 | 2.11 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 341.50 ± 7.0% | not timed | not timed | 120.87 ± 0.1% | 567.40 ± 33.1% | not timed | not timed | 345.06 ± 8.2% | | 0.99 | 2.83 | 0.60 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.62 ± 2.3% | not timed | not timed | 4.06 ± 0.6% | 43.73 ± 15.8% | not timed | not timed | 45.99 ± 2.7% | | 0.99 | 11.24 | 1.04 |
| unicode/compile/one-letter | 53 | 6.56 ± 11.0% | not timed | not timed | 4.49 ± 0.4% | 64.61 ± 2.5% | not timed | not timed | 6.62 ± 14.7% | | 0.99 | 1.46 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.00 ± 15.4% | not timed | not timed | 0.10 ± 0.9% | 64.59 ± 7.4% | not timed | not timed | 1.03 ± 16.4% | | 0.98 | 10.18 | 0.0155 |
| unicode/compile/fifty-letters-ascii | 1 | 215.95 ± 9.3% | not timed | not timed | 53.19 ± 0.2% | 190.18 ± 25.6% | not timed | not timed | 217.84 ± 7.5% | | 0.99 | 4.06 | 1.14 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 340.95 ± 7.9% | not timed | not timed | 47.18 ± 0.6% | 676.17 ± 27.7% | not timed | not timed | 338.59 ± 5.4% | | 1.01 | 7.23 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 577.76 ± 2.8% | not timed | not timed | 145.05 ± 0.2% | 660.62 ± 29.8% | not timed | not timed | 580.13 ± 7.9% | | 1.00 | 3.98 | 0.87 |
| unicode/compile/negated-class-matches-codepoint | 1 | 285.13 ± 4.1% | not timed | not timed | 50.94 ± 21.3% | 1229.29 ± 5.2% | not timed | not timed | 291.71 ± 4.6% | | 0.98 | 5.60 | 0.23 |
| wild/bibleref/compile | 3 | 5.67 ± 23.0% | not timed | not timed | 1.91 ± 0.4% | 30.76 ± 18.1% | not timed | not timed | 5.85 ± 5.1% | | 0.97 | 2.97 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 14.5% | not timed | not timed | 0.14 ± 0.2% | 0.45 ± 25.1% | not timed | not timed | 0.56 ± 16.4% | | 0.99 | 3.85 | 1.25 |

