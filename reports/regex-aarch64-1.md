# bench-regex

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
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
| literal: a word | 217 | 19080.92 ± 4.0% | 10661.03 ± 0.6% | 29.21 ± 0.2% | 17666.61 ± 3.7% | 9287.95 ± 6.1% | 17.58 ± 1.4% | 86.00 ± 0.4% | 19003.00 ± 1.8% | 1.79 | 1.00 | 1.08 | 2.05 |
| literal: a word that is not there | 0 | 21232.07 ± 5.8% | 9782.02 ± 0.5% | 29.34 ± 0.5% | 19438.84 ± 4.1% | 27540.01 ± 3.0% | 17.39 ± 0.2% | 81.80 ± 0.1% | 21292.70 ± 5.2% | 2.17 | 1.00 | 1.09 | 0.77 |
| literal: one of four words | 661 | 6444.58 ± 0.4% | 1772.59 ± 0.5% | 15.64 ± 0.6% | 3948.44 ± 0.2% | 21.89 ± 0.1% | 5.30 ± 0.1% | 6.74 ± 0.3% | 6448.39 ± 0.3% | 3.64 | 1.00 | 1.63 | 294.37 |
| literal: a word in any case | 217 | 14259.06 ± 0.6% | 1899.89 ± 0.3% | 21.90 ± 0.2% | 3966.83 ± 0.1% | 38.05 ± 0.6% | refused | differs | 14302.28 ± 0.4% | 7.51 | 1.00 | 3.59 | 374.73 |
| literal: an href attribute | 33 | 15559.56 ± 0.7% | 611.33 ± 0.6% | 27.28 ± 0.3% | 16895.07 ± 2.8% | 2250.25 ± 0.7% | 13.40 ± 0.2% | 75.09 ± 0.2% | 15705.03 ± 2.1% | 25.45 | 0.99 | 0.92 | 6.91 |
| literal: a word, second text | 123 | 19134.96 ± 4.0% | 4524.53 ± 0.2% | 28.86 ± 0.3% | 17813.20 ± 2.3% | 7597.99 ± 4.7% | 19.67 ± 0.4% | 68.88 ± 0.1% | 19005.33 ± 3.1% | 4.23 | 1.01 | 1.07 | 2.52 |
| class: two capitalized words | 1331 | 1150.21 ± 0.5% | 601.08 ± 0.2% | 27.25 ± 0.2% | 585.25 ± 0.1% | 40.69 ± 0.1% | 15.00 ± 0.1% | 68.24 ± 0.2% | 1149.85 ± 0.5% | 1.91 | 1.00 | 1.97 | 28.27 |
| class: a word that ends in ing | 3399 | 575.63 ± 0.4% | 575.38 ± 0.4% | 18.47 ± 0.2% | 548.11 ± 0.2% | 29.63 ± 9.7% | 8.25 ± 0.1% | 18.20 ± 0.4% | 577.35 ± 0.2% | 1.00 | 1.00 | 1.05 | 19.43 |
| class: a word in capitals | 2332 | 1537.46 ± 0.4% | 606.17 ± 0.5% | 28.73 ± 0.3% | 572.63 ± 0.1% | 43.48 ± 3.3% | 17.22 ± 0.2% | 83.26 ± 0.4% | 1536.17 ± 0.4% | 2.54 | 1.00 | 2.68 | 35.36 |
| class: a number | 8288 | 2590.58 ± 0.8% | 847.05 ± 0.1% | 28.42 ± 0.3% | 1727.67 ± 0.3% | 41.07 ± 13.4% | 0.56 ± 0.5% | 56.60 ± 0.6% | 2590.25 ± 0.7% | 3.06 | 1.00 | 1.50 | 63.07 |
| class: two capitalized words, second text | 5359 | 521.71 ± 0.4% | 527.40 ± 0.2% | 24.61 ± 0.1% | 485.35 ± 0.1% | 35.17 ± 4.0% | 16.71 ± 0.2% | 63.48 ± 0.9% | 521.31 ± 0.4% | 0.99 | 1.00 | 1.07 | 14.83 |
| other: a word between two words | 6104 | 780.54 ± 0.4% | 600.66 ± 0.3% | 24.63 ± 0.2% | 736.86 ± 0.1% | 109.25 ± 16.7% | 11.33 ± 0.2% | 69.31 ± 0.1% | 780.20 ± 0.2% | 1.30 | 1.00 | 1.06 | 7.14 |
| other: a number before a unit, second text | 1481 | 6125.95 ± 0.9% | 1133.35 ± 0.2% | 27.50 ± 0.3% | 5624.21 ± 1.1% | 40.79 ± 0.2% | 17.80 ± 0.1% | 66.87 ± 0.2% | 6115.41 ± 0.9% | 5.41 | 1.00 | 1.09 | 150.17 |
| other: a heading's start tag | 110 | 14082.53 ± 2.8% | 741.12 ± 0.5% | 28.36 ± 0.2% | 1711.09 ± 0.3% | 1567.95 ± 5.9% | 16.31 ± 0.2% | 88.24 ± 0.4% | 14027.19 ± 2.9% | 19.00 | 1.00 | 8.23 | 8.98 |
| other: a whole word | 217 | 15881.37 ± 2.8% | 600.86 ± 1.1% | 29.34 ± 0.3% | 14301.69 ± 2.0% | 49.36 ± 0.2% | 13.76 ± 0.2% | 55.44 ± 0.2% | 15768.70 ± 2.5% | 26.43 | 1.01 | 1.11 | 321.74 |
| other: a line's first word, second text | 3716 | 2548.81 ± 0.9% | 592.44 ± 0.2% | 31.41 ± 0.2% | 1716.17 ± 0.5% | 62.47 ± 8.3% | refused | refused | 2608.54 ± 0.9% | 4.30 | 0.98 | 1.49 | 40.80 |
| other: fourteen octets before an x | 87 | 21837.31 ± 5.9% | 235.80 ± 0.3% | 7.55 ± 0.1% | 4041.31 ± 1.2% | 10.63 ± 0.2% | differs | 17.68 ± 0.3% | 20744.84 ± 8.0% | 92.61 | 1.05 | 5.40 | 2053.89 |
| other: a Greek word | 21815 | 529.72 ± 0.3% | 424.93 ± 0.1% | 39.00 ± 0.4% | 289.18 ± 0.3% | 49.60 ± 8.0% | differs | refused | 529.37 ± 0.4% | 1.25 | 1.00 | 1.83 | 10.68 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 29.65 ± 0.2% | 29.66 ± 0.1% | 1.01 ± 0.1% | 19.76 ± 0.4% | 2.77 ± 0.4% | differs | 4.00 ± 0.4% | 29.67 ± 0.2% | 1.00 | 1.00 | 1.50 | 10.72 |
| a UUID | 32895 | 24.84 ± 0.3% | 24.64 ± 0.0% | 0.83 ± 0.3% | 15.05 ± 0.3% | 3.10 ± 0.1% | 0.72 ± 0.2% | 3.58 ± 0.6% | 24.68 ± 0.2% | 1.01 | 1.01 | 1.65 | 8.03 |
| an IPv4 address | 33176 | 39.07 ± 0.3% | 39.08 ± 0.2% | 2.31 ± 0.2% | 29.27 ± 0.6% | 6.67 ± 0.1% | differs | 4.16 ± 0.1% | 39.03 ± 0.3% | 1.00 | 1.00 | 1.34 | 5.85 |
| a date and time | 32954 | 34.12 ± 0.2% | 34.33 ± 0.2% | 1.61 ± 0.2% | 21.47 ± 0.6% | 7.05 ± 0.2% | 1.19 ± 0.3% | 7.04 ± 0.2% | 34.14 ± 0.1% | 0.99 | 1.00 | 1.59 | 4.84 |
| a field path | 32606 | 33.01 ± 0.2% | 33.04 ± 0.2% | 1.14 ± 0.2% | 23.08 ± 0.5% | 3.50 ± 1.7% | differs | 2.90 ± 0.3% | 33.03 ± 0.2% | 1.00 | 1.00 | 1.43 | 9.44 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.10 ± 0.1% | 11.17 ± 0.2% | 11.11 ± 0.4% | 11.36 ± 0.2% | 5.00 ± 1.7% | 0.91 ± 0.3% | none | 11.17 ± 0.3% | 0.99 | 0.99 | 0.98 | 2.22 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 222.78 ± 1.2% | 222.66 ± 1.6% | 268.76 ± 1.9% | 86.80 ± 0.5% | 223.81 ± 0.7% | 478.27 ± 0.3% | 3749.60 ± 0.4% | 220.91 ± 0.8% | 1.00 | 1.01 | 2.57 | 1.00 |
| a UUID | 62 | 152.82 ± 2.2% | 151.76 ± 1.6% | 174.59 ± 1.3% | 45.87 ± 0.8% | 99.92 ± 1.0% | 184.55 ± 2.3% | 4488.84 ± 0.6% | 150.75 ± 1.1% | 1.01 | 1.01 | 3.33 | 1.53 |
| an IPv4 address | 29 | 398.86 ± 0.2% | 398.99 ± 0.1% | 578.45 ± 0.6% | 79.15 ± 0.6% | 132.28 ± 1.4% | 302.31 ± 0.5% | 7634.22 ± 0.3% | 398.94 ± 0.2% | 1.00 | 1.00 | 5.04 | 3.02 |
| a date and time | 56 | 273.94 ± 0.3% | 274.05 ± 0.1% | 348.72 ± 0.0% | 73.26 ± 0.2% | 138.53 ± 1.9% | 327.45 ± 2.3% | 4942.06 ± 0.4% | 274.23 ± 0.2% | 1.00 | 1.00 | 3.74 | 1.98 |
| a field path | 39 | 226.59 ± 1.6% | 226.61 ± 1.8% | 276.87 ± 0.9% | 78.54 ± 2.1% | 207.11 ± 0.8% | 495.68 ± 2.5% | 4815.53 ± 0.3% | 223.24 ± 1.0% | 1.00 | 1.02 | 2.89 | 1.09 |
| literal: a word | 7 | 537.59 ± 0.5% | 572.90 ± 0.6% | 1034.07 ± 0.2% | 496.42 ± 1.1% | 629.75 ± 4.7% | 960.05 ± 0.5% | 29557.71 ± 0.1% | 538.64 ± 0.4% | 0.94 | 1.00 | 1.08 | 0.85 |
| literal: a word that is not there | 8 | 512.71 ± 0.1% | 548.29 ± 0.4% | 962.85 ± 0.1% | 458.10 ± 0.4% | 609.64 ± 2.0% | 904.66 ± 0.2% | 28420.38 ± 0.1% | 512.86 ± 0.5% | 0.94 | 1.00 | 1.12 | 0.84 |
| literal: one of four words | 26 | 220.28 ± 0.3% | 336.34 ± 0.5% | 461.53 ± 0.1% | 50.81 ± 0.5% | 244.10 ± 3.5% | 368.98 ± 0.4% | 15441.42 ± 0.2% | 220.68 ± 0.2% | 0.65 | 1.00 | 4.34 | 0.90 |
| literal: a word in any case | 11 | 413.69 ± 0.2% | 439.81 ± 0.2% | 667.59 ± 0.1% | 15.39 ± 0.6% | 663.70 ± 1.9% | refused | 23347.57 ± 0.2% | 414.07 ± 0.1% | 0.94 | 1.00 | 26.88 | 0.62 |
| literal: an href attribute | 12 | 290.45 ± 0.3% | 299.40 ± 0.1% | 392.51 ± 0.4% | 46.08 ± 0.3% | 502.87 ± 0.6% | 792.84 ± 0.4% | 21511.07 ± 0.1% | 290.93 ± 0.3% | 0.97 | 1.00 | 6.30 | 0.58 |
| literal: a word, second text | 10 | 469.38 ± 0.2% | 507.96 ± 0.4% | 847.87 ± 0.5% | 409.76 ± 0.1% | 541.27 ± 1.2% | 819.59 ± 0.5% | 26426.84 ± 0.5% | 470.13 ± 0.4% | 0.92 | 1.00 | 1.15 | 0.87 |
| class: two capitalized words | 23 | 406.14 ± 0.5% | 435.66 ± 0.3% | 655.40 ± 0.4% | 104.25 ± 1.2% | 509.16 ± 7.0% | 773.67 ± 1.2% | 6339.30 ± 0.1% | 406.21 ± 0.6% | 0.93 | 1.00 | 3.90 | 0.80 |
| class: a word that ends in ing | 9 | 491.96 ± 0.2% | 555.84 ± 0.1% | 1005.48 ± 0.2% | 135.11 ± 0.4% | 761.05 ± 1.3% | 1120.70 ± 0.8% | 15700.71 ± 0.1% | 492.62 ± 0.3% | 0.89 | 1.00 | 3.64 | 0.65 |
| class: a word in capitals | 16 | 461.41 ± 0.2% | 503.63 ± 0.2% | 865.18 ± 0.2% | 138.52 ± 1.3% | 756.17 ± 1.1% | 1013.84 ± 2.3% | 8323.81 ± 0.2% | 460.82 ± 0.1% | 0.92 | 1.00 | 3.33 | 0.61 |
| class: a number | 6 | 578.78 ± 0.1% | 644.38 ± 0.6% | 1319.19 ± 0.1% | 41.83 ± 1.8% | 1401.11 ± 1.2% | 1922.09 ± 0.4% | 22408.75 ± 0.1% | 578.63 ± 0.4% | 0.90 | 1.00 | 13.84 | 0.41 |
| class: two capitalized words, second text | 23 | 405.96 ± 0.4% | 435.47 ± 0.4% | 655.03 ± 0.4% | 103.49 ± 1.6% | 503.26 ± 0.8% | 755.33 ± 0.2% | 6338.18 ± 0.1% | 406.55 ± 0.4% | 0.93 | 1.00 | 3.92 | 0.81 |
| other: a word between two words | 13 | 466.22 ± 0.1% | 482.38 ± 0.6% | 768.06 ± 0.4% | 134.36 ± 0.4% | 502.49 ± 1.7% | 800.10 ± 0.3% | 14560.14 ± 0.1% | 467.26 ± 0.2% | 0.97 | 1.00 | 3.47 | 0.93 |
| other: a number before a unit, second text | 15 | 373.40 ± 0.9% | 413.55 ± 1.1% | 625.27 ± 1.2% | 39.59 ± 0.5% | 638.84 ± 1.1% | 881.36 ± 3.7% | 15135.26 ± 0.1% | 370.83 ± 0.7% | 0.90 | 1.01 | 9.43 | 0.58 |
| other: a heading's start tag | 13 | 305.94 ± 0.4% | 311.13 ± 0.4% | 413.53 ± 0.6% | 44.16 ± 0.2% | 636.40 ± 1.5% | 839.78 ± 0.4% | 17910.77 ± 0.1% | 306.51 ± 0.1% | 0.98 | 1.00 | 6.93 | 0.48 |
| other: a whole word | 11 | 486.47 ± 0.1% | 514.46 ± 0.3% | 855.81 ± 0.1% | 118.46 ± 0.5% | 568.55 ± 1.3% | 815.62 ± 0.3% | 26452.14 ± 0.3% | 486.30 ± 0.2% | 0.95 | 1.00 | 4.11 | 0.86 |
| other: a line's first word, second text | 17 | 473.16 ± 0.4% | 503.46 ± 0.1% | 845.96 ± 0.2% | 130.52 ± 0.2% | 716.68 ± 3.0% | refused | refused | 473.84 ± 0.1% | 0.94 | 1.00 | 3.63 | 0.66 |
| other: fourteen octets before an x | 16 | 100.11 ± 0.2% | 142.67 ± 0.5% | 164.56 ± 0.6% | 15.13 ± 0.1% | 457.41 ± 1.2% | 415.35 ± 0.4% | 12752.73 ± 0.2% | 100.13 ± 0.6% | 0.70 | 1.00 | 6.62 | 0.22 |
| other: a Greek word | 8 | 406.33 ± 0.3% | 545.15 ± 0.4% | 1018.04 ± 0.9% | 58.85 ± 0.4% | 1383.05 ± 1.0% | 1787.29 ± 2.1% | refused | 406.46 ± 0.2% | 0.75 | 1.00 | 6.90 | 0.29 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 17222.72 ± 1.6% | not timed | not timed | 16072.43 ± 1.9% | 1885.14 ± 21.6% | not timed | not timed | 17236.36 ± 0.8% | | 1.00 | 1.07 | 9.14 |
| 01-literal/sherlock-casei-en | 522 | 11862.03 ± 3.5% | not timed | not timed | 3594.97 ± 0.3% | 32.39 ± 0.2% | not timed | not timed | 11841.25 ± 0.8% | | 1.00 | 3.30 | 366.23 |
| 01-literal/sherlock-ru | 724 | 17976.47 ± 0.3% | not timed | not timed | 17187.83 ± 1.0% | 1509.06 ± 8.7% | not timed | not timed | 17974.64 ± 0.3% | | 1.00 | 1.05 | 11.91 |
| 01-literal/sherlock-casei-ru | 746 | 6164.15 ± 0.2% | not timed | not timed | 3336.77 ± 0.2% | 31.61 ± 1.0% | not timed | not timed | 6164.40 ± 0.2% | | 1.00 | 1.85 | 195.03 |
| 01-literal/sherlock-zh | 30 | 18272.79 ± 0.7% | not timed | not timed | 18719.11 ± 1.4% | 2775.50 ± 15.2% | not timed | not timed | 18297.58 ± 0.4% | | 1.00 | 0.98 | 6.58 |
| 02-literal-alternate/sherlock-en | 714 | 6127.26 ± 0.2% | not timed | not timed | 3925.26 ± 0.1% | 16.61 ± 0.2% | not timed | not timed | 6123.86 ± 0.5% | | 1.00 | 1.56 | 368.83 |
| 02-literal-alternate/sherlock-casei-en | 725 | 1975.41 ± 1.2% | not timed | not timed | 699.17 ± 0.2% | 11.04 ± 0.2% | not timed | not timed | 1977.06 ± 1.4% | | 1.00 | 2.83 | 178.98 |
| 02-literal-alternate/sherlock-ru | 899 | 5553.62 ± 0.5% | not timed | not timed | 3246.97 ± 0.1% | 22.66 ± 22.3% | not timed | not timed | 5556.08 ± 0.3% | | 1.00 | 1.71 | 245.09 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2055.15 ± 0.7% | not timed | not timed | 1232.89 ± 0.1% | 9.14 ± 0.3% | not timed | not timed | 2058.63 ± 0.4% | | 1.00 | 1.67 | 224.79 |
| 02-literal-alternate/sherlock-zh | 207 | 7340.03 ± 0.1% | not timed | not timed | 4156.75 ± 0.3% | 31.51 ± 0.1% | not timed | not timed | 7340.18 ± 0.6% | | 1.00 | 1.77 | 232.97 |
| 03-date/ascii | 111817 | 132.48 ± 0.8% | not timed | not timed | 96.36 ± 0.1% | 0.20 ± 2.0% | not timed | not timed | 133.26 ± 0.9% | | 0.99 | 1.37 | 654.01 |
| 04-ruff-noqa/real | 84 | 444.45 ± 0.2% | not timed | not timed | 464.66 ± 0.1% | 19.48 ± 1.0% | not timed | not timed | 444.57 ± 0.2% | | 1.00 | 0.96 | 22.82 |
| 04-ruff-noqa/tweaked | 44 | 842.96 ± 0.2% | not timed | not timed | 455.88 ± 0.2% | 365.26 ± 0.3% | not timed | not timed | 842.14 ± 0.1% | | 1.00 | 1.85 | 2.31 |
| 05-lexer-veryl/single | 124800 | 5.54 ± 0.5% | not timed | not timed | 4.93 ± 0.2% | 0.21 ± 3.3% | not timed | not timed | 5.54 ± 0.4% | | 1.00 | 1.12 | 26.94 |
| 06-cloud-flare-redos/original | 107 | 445.21 ± 0.1% | not timed | not timed | 215.17 ± 0.1% | 24.98 ± 0.3% | not timed | not timed | 445.53 ± 0.1% | | 1.00 | 2.07 | 17.82 |
| 06-cloud-flare-redos/simplified-short | 102 | 446.20 ± 0.2% | not timed | not timed | 229.72 ± 0.4% | 26.73 ± 0.2% | not timed | not timed | 445.77 ± 0.1% | | 1.00 | 1.94 | 16.69 |
| 06-cloud-flare-redos/simplified-long | 10000 | 622.64 ± 0.1% | not timed | not timed | 257.43 ± 0.0% | 28.92 ± 0.2% | not timed | not timed | 622.47 ± 0.1% | | 1.00 | 2.42 | 21.53 |
| 07-unicode-character-data/parse-line | 558784 | 237.02 ± 0.5% | not timed | not timed | 170.74 ± 0.2% | 43.30 ± 0.4% | not timed | not timed | 237.67 ± 0.4% | | 1.00 | 1.39 | 5.47 |
| 08-words/all-english | 56691 | 124.70 ± 0.7% | not timed | not timed | 82.46 ± 0.2% | 13.04 ± 5.5% | not timed | not timed | 125.49 ± 0.4% | | 0.99 | 1.51 | 9.57 |
| 08-words/long-english | 839 | 617.59 ± 2.0% | not timed | not timed | 593.51 ± 0.1% | 32.46 ± 0.7% | not timed | not timed | 618.28 ± 0.5% | | 1.00 | 1.04 | 19.03 |
| 09-aws-keys/full | 0 | 1002.08 ± 0.1% | not timed | not timed | 462.00 ± 0.2% | 64.51 ± 0.1% | not timed | not timed | 1003.23 ± 0.2% | | 1.00 | 2.17 | 15.53 |
| 09-aws-keys/quick | 0 | 960.31 ± 0.2% | not timed | not timed | 984.44 ± 0.3% | 424.07 ± 1.4% | not timed | not timed | 960.82 ± 0.1% | | 1.00 | 0.98 | 2.26 |
| 10-bounded-repeat/letters-en | 1833 | 583.92 ± 2.7% | not timed | not timed | 518.32 ± 0.7% | 19.59 ± 0.3% | not timed | not timed | 582.12 ± 1.9% | | 1.00 | 1.13 | 29.80 |
| 10-bounded-repeat/letters-ru | 3475 | 504.32 ± 0.4% | not timed | not timed | 480.32 ± 0.3% | 21.46 ± 12.5% | not timed | not timed | 508.16 ± 1.0% | | 0.99 | 1.05 | 23.50 |
| 10-bounded-repeat/context | 53 | 107.18 ± 2.3% | not timed | not timed | 65.92 ± 0.4% | 19.81 ± 0.2% | not timed | not timed | 108.26 ± 1.5% | | 0.99 | 1.63 | 5.41 |
| 10-bounded-repeat/capitals | 11 | 635.46 ± 8.6% | not timed | not timed | 618.29 ± 0.1% | 36.67 ± 0.1% | not timed | not timed | 636.95 ± 8.2% | | 1.00 | 1.03 | 17.33 |
| 11-unstructured-to-json/extract | 600 | 89.32 ± 0.3% | not timed | not timed | 77.70 ± 0.3% | 49.03 ± 0.0% | not timed | not timed | 89.82 ± 0.1% | | 0.99 | 1.15 | 1.82 |
| 12-dictionary/single | 1 | 560.28 ± 1.3% | not timed | not timed | 561.20 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 560.20 ± 1.9% | | 1.00 | 1.00 | 1383.46 |
| 14-quadratic/1x | 100 | 22.45 ± 0.7% | not timed | not timed | 10.01 ± 0.4% | 0.96 ± 3.1% | not timed | not timed | 22.57 ± 1.6% | | 0.99 | 2.24 | 23.43 |
| 14-quadratic/2x | 200 | 20.07 ± 1.1% | not timed | not timed | 5.54 ± 0.3% | 0.52 ± 1.4% | not timed | not timed | 20.15 ± 0.8% | | 1.00 | 3.62 | 38.42 |
| 14-quadratic/10x | 1000 | 12.43 ± 0.6% | not timed | not timed | 1.21 ± 0.1% | 0.12 ± 1.5% | not timed | not timed | 12.44 ± 0.3% | | 1.00 | 10.26 | 107.62 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.12 ± 1.4% | not timed | not timed | 0.34 ± 0.3% | 0.55 ± 2.1% | not timed | not timed | 1.11 ± 1.7% | | 1.00 | 3.26 | 2.03 |
| 04-ruff-noqa/compile-real | 1 | 104.48 ± 0.6% | not timed | not timed | 13.81 ± 0.4% | 138.67 ± 1.9% | not timed | not timed | 104.57 ± 1.2% | | 1.00 | 7.56 | 0.75 |
| 05-lexer-veryl/compile-single | 1 | 14.69 ± 1.2% | not timed | not timed | 2.54 ± 1.1% | 6.41 ± 2.4% | not timed | not timed | 14.60 ± 2.2% | | 1.01 | 5.79 | 2.29 |
| 07-unicode-character-data/compile | 1 | 116.62 ± 1.7% | not timed | not timed | 26.10 ± 0.4% | 36.48 ± 1.4% | not timed | not timed | 116.79 ± 1.1% | | 1.00 | 4.47 | 3.20 |
| 09-aws-keys/compile-full | 1 | 54.24 ± 1.1% | not timed | not timed | 8.32 ± 0.5% | 23.30 ± 1.8% | not timed | not timed | 54.19 ± 0.5% | | 1.00 | 6.52 | 2.33 |
| 09-aws-keys/compile-quick | 1 | 183.31 ± 1.4% | not timed | not timed | 47.51 ± 0.3% | 132.23 ± 3.7% | not timed | not timed | 183.86 ± 0.4% | | 1.00 | 3.86 | 1.39 |
| 10-bounded-repeat/compile-context | 1 | 63.66 ± 1.8% | not timed | not timed | 11.22 ± 0.3% | 16.01 ± 2.7% | not timed | not timed | 63.92 ± 0.5% | | 1.00 | 5.67 | 3.98 |
| 10-bounded-repeat/compile-capitals | 1 | 78.43 ± 1.2% | not timed | not timed | 8.09 ± 0.3% | 23.55 ± 1.8% | not timed | not timed | 78.53 ± 2.5% | | 1.00 | 9.69 | 3.33 |
| 11-unstructured-to-json/compile | 1 | 181.15 ± 1.0% | not timed | not timed | 41.18 ± 0.3% | 68.25 ± 3.8% | not timed | not timed | 181.63 ± 0.5% | | 1.00 | 4.40 | 2.65 |
| 12-dictionary/compile-single | 1 | 0.35 ± 1.5% | not timed | not timed | 0.07 ± 1.1% | 0.09 ± 26.4% | not timed | not timed | 0.35 ± 0.6% | | 1.00 | 5.01 | 3.70 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.64 ± 5.9% | not timed | not timed | 6.45 ± 0.3% | 0.59 ± 22.7% | not timed | not timed | 7.65 ± 0.4% | | 1.00 | 1.18 | 13.00 |
| dictionary/search/english-10 | 690 | 421.64 ± 7.4% | not timed | not timed | 165.24 ± 0.8% | 0.00 ± 0.2% | not timed | not timed | 394.08 ± 6.9% | | 1.07 | 2.55 | 153274.13 |
| dictionary/search/english-15 | 15 | 558.48 ± 1.0% | not timed | not timed | 557.49 ± 0.1% | 0.37 ± 0.2% | not timed | not timed | 561.02 ± 1.9% | | 1.00 | 1.00 | 1519.16 |
| folly/awyer-inn-busted | 1 | 21095.57 ± 0.1% | not timed | not timed | 142.52 ± 0.1% | 43.85 ± 0.2% | not timed | not timed | 21170.54 ± 0.1% | | 1.00 | 148.02 | 481.09 |
| folly/literal-never-match-rare | 0 | 21120.34 ± 0.8% | not timed | not timed | 19920.37 ± 0.2% | 40946.94 ± 0.5% | not timed | not timed | 21135.01 ± 0.1% | | 1.00 | 1.06 | 0.52 |
| folly/literal-never-match-frequent | 0 | 12810.95 ± 3.0% | not timed | not timed | 19858.50 ± 0.4% | 2195.16 ± 0.6% | not timed | not timed | 12782.88 ± 2.9% | | 1.00 | 0.65 | 5.84 |
| folly/literal-never-match-tricksy | 1 | 8934.53 ± 0.4% | not timed | not timed | 4411.69 ± 0.1% | 3052.55 ± 2.0% | not timed | not timed | 8958.33 ± 0.2% | | 1.00 | 2.03 | 2.93 |
| grep/every-line | 239963 | 1310.03 ± 0.6% | not timed | not timed | 950.23 ± 0.4% | 389.12 ± 17.9% | not timed | not timed | 1313.02 ± 0.4% | | 1.00 | 1.38 | 3.37 |
| grep/long-words-ascii | 5073 | 525.78 ± 0.1% | not timed | not timed | 465.59 ± 0.2% | 46.05 ± 7.7% | not timed | not timed | 526.35 ± 0.4% | | 1.00 | 1.13 | 11.42 |
| imported/leipzig/twain | 811 | 19006.52 ± 2.0% | not timed | not timed | 19548.14 ± 0.7% | 11789.39 ± 11.1% | not timed | not timed | 19049.66 ± 0.9% | | 1.00 | 0.97 | 1.61 |
| imported/leipzig/twain-insensitive | 965 | 9671.39 ± 1.8% | not timed | not timed | 4250.62 ± 0.5% | 37.58 ± 0.3% | not timed | not timed | 9773.70 ± 1.5% | | 0.99 | 2.28 | 257.35 |
| imported/leipzig/shing | 1540 | 14359.65 ± 3.2% | not timed | not timed | 13499.04 ± 0.2% | 33.42 ± 0.1% | not timed | not timed | 14768.96 ± 3.0% | | 0.97 | 1.06 | 429.61 |
| imported/leipzig/huck-saw | 262 | 8273.50 ± 3.9% | not timed | not timed | 5604.62 ± 0.0% | 31.74 ± 0.1% | not timed | not timed | 8465.87 ± 2.7% | | 0.98 | 1.48 | 260.63 |
| imported/leipzig/word-ending-nn | 262 | 603.66 ± 0.3% | not timed | not timed | 616.97 ± 0.2% | 24.60 ± 0.1% | not timed | not timed | 604.05 ± 0.2% | | 1.00 | 0.98 | 24.54 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 10229.50 ± 1.0% | not timed | not timed | 4501.86 ± 0.4% | 11.50 ± 0.1% | not timed | not timed | 10284.99 ± 1.0% | | 0.99 | 2.27 | 889.70 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7868.97 ± 1.3% | not timed | not timed | 5492.07 ± 0.1% | 16.71 ± 0.2% | not timed | not timed | 7954.62 ± 1.5% | | 0.99 | 1.43 | 470.95 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4191.39 ± 0.3% | not timed | not timed | 408.29 ± 2.5% | 11.09 ± 0.0% | not timed | not timed | 4206.74 ± 1.0% | | 1.00 | 10.27 | 377.93 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7387.32 ± 2.2% | not timed | not timed | 615.20 ± 0.1% | 11.01 ± 0.1% | not timed | not timed | 7506.66 ± 2.1% | | 0.98 | 12.01 | 671.13 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 7226.49 ± 2.7% | not timed | not timed | 615.26 ± 0.0% | 9.65 ± 0.0% | not timed | not timed | 7299.56 ± 2.0% | | 0.99 | 11.75 | 749.06 |
| imported/leipzig/tom-river | 2 | 6516.08 ± 1.5% | not timed | not timed | 5147.44 ± 0.1% | 30.89 ± 0.1% | not timed | not timed | 6615.96 ± 2.2% | | 0.98 | 1.27 | 210.95 |
| imported/leipzig/ing | 78424 | 602.95 ± 0.6% | not timed | not timed | 572.30 ± 0.4% | 28.09 ± 3.4% | not timed | not timed | 601.31 ± 0.5% | | 1.00 | 1.05 | 21.47 |
| imported/leipzig/ing-whitespace | 55248 | 1934.40 ± 1.4% | not timed | not timed | 2076.87 ± 0.2% | 20.56 ± 2.9% | not timed | not timed | 1945.52 ± 0.6% | | 0.99 | 0.93 | 94.08 |
| imported/leipzig/awyer-inn | 209 | 6342.23 ± 2.2% | not timed | not timed | 4282.28 ± 0.8% | 22.63 ± 0.1% | not timed | not timed | 6377.43 ± 1.6% | | 0.99 | 1.48 | 280.32 |
| imported/leipzig/quotes-bounded | 8886 | 2376.96 ± 1.7% | not timed | not timed | 2955.79 ± 3.4% | 38.26 ± 0.1% | not timed | not timed | 2374.84 ± 1.3% | | 1.00 | 0.80 | 62.13 |
| imported/leipzig/non-ascii-alternate | 2 | 12756.32 ± 2.3% | not timed | not timed | 5650.84 ± 0.7% | 50.69 ± 0.2% | not timed | not timed | 12802.29 ± 2.4% | | 1.00 | 2.26 | 251.65 |
| imported/leipzig/math-symbols | 69 | 1986.53 ± 0.4% | not timed | not timed | 614.40 ± 0.0% | 36.50 ± 0.5% | not timed | not timed | 1983.71 ± 0.3% | | 1.00 | 3.23 | 54.43 |
| imported/leipzig/bounded-strings-ending-z | 0 | 572.77 ± 0.1% | not timed | not timed | 617.58 ± 0.1% | 22.38 ± 0.3% | not timed | not timed | 570.14 ± 0.2% | | 1.00 | 0.93 | 25.59 |
| imported/lh3lh3-reb/uri | 17549 | 917.01 ± 0.1% | not timed | not timed | 1063.45 ± 0.5% | 28.30 ± 2.1% | not timed | not timed | 918.59 ± 0.2% | | 1.00 | 0.86 | 32.41 |
| imported/lh3lh3-reb/email | 15057 | 1319.58 ± 0.1% | not timed | not timed | 1157.87 ± 0.3% | 30.89 ± 2.4% | not timed | not timed | 1323.16 ± 0.1% | | 1.00 | 1.14 | 42.71 |
| imported/lh3lh3-reb/date | 668 | 1099.71 ± 0.3% | not timed | not timed | 1034.55 ± 0.2% | 50.08 ± 3.9% | not timed | not timed | 1102.84 ± 0.3% | | 1.00 | 1.06 | 21.96 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 657.93 ± 0.1% | not timed | not timed | 422.53 ± 0.1% | 15.76 ± 1.2% | not timed | not timed | 657.21 ± 0.1% | | 1.00 | 1.56 | 41.74 |
| imported/mariomka/email | 92 | 23501.63 ± 1.2% | not timed | not timed | 29456.50 ± 0.7% | 32.85 ± 0.1% | not timed | not timed | 23702.99 ± 1.3% | | 0.99 | 0.80 | 715.50 |
| imported/mariomka/uri | 5301 | 5573.57 ± 0.7% | not timed | not timed | 6082.67 ± 0.4% | 32.77 ± 0.2% | not timed | not timed | 5620.34 ± 0.7% | | 0.99 | 0.92 | 170.06 |
| imported/mariomka/ip | 5 | 2572.47 ± 2.9% | not timed | not timed | 2965.10 ± 0.1% | 20.97 ± 0.2% | not timed | not timed | 2570.36 ± 3.2% | | 1.00 | 0.87 | 122.67 |
| imported/rsc/no-exponential | 0 | 602.19 ± 0.1% | not timed | not timed | 321.83 ± 0.3% | 23.84 ± 0.3% | not timed | not timed | 606.53 ± 0.1% | | 0.99 | 1.87 | 25.26 |
| imported/rsc/literal | 1 | 2233.12 ± 18.9% | not timed | not timed | 1591.04 ± 5.9% | 214.86 ± 30.7% | not timed | not timed | 2413.32 ± 8.5% | | 0.93 | 1.40 | 10.39 |
| imported/rsc/not-literal | 2 | 876.04 ± 0.1% | not timed | not timed | 723.76 ± 0.2% | 46.48 ± 0.6% | not timed | not timed | 878.76 ± 9.4% | | 1.00 | 1.21 | 18.85 |
| imported/rsc/match-class | 1 | 1720.28 ± 3.4% | not timed | not timed | 1610.21 ± 0.2% | 58.42 ± 13.5% | not timed | not timed | 1726.91 ± 0.2% | | 1.00 | 1.07 | 29.45 |
| imported/rsc/match-class-in-range | 1 | 1722.23 ± 0.3% | not timed | not timed | 2314.02 ± 6.5% | 59.92 ± 0.4% | not timed | not timed | 1721.34 ± 0.2% | | 1.00 | 0.74 | 28.74 |
| imported/rsc/match-class-unicode | 1 | 552.11 ± 0.6% | not timed | not timed | 512.87 ± 0.1% | 72.47 ± 8.0% | not timed | not timed | 549.63 ± 2.2% | | 1.00 | 1.08 | 7.62 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1449.34 ± 0.1% | not timed | not timed | 950.73 ± 0.1% | 228.18 ± 0.6% | not timed | not timed | 1450.51 ± 0.2% | | 1.00 | 1.52 | 6.35 |
| imported/rsc/anchored-literal-long-non-match | 0 | 21618.16 ± 0.2% | not timed | not timed | 14369.74 ± 0.1% | 3442.07 ± 0.4% | not timed | not timed | 21730.95 ± 0.2% | | 0.99 | 1.50 | 6.28 |
| imported/rsc/anchored-literal-short-match | 4 | 716.35 ± 0.6% | not timed | not timed | 487.02 ± 0.2% | 82.12 ± 7.4% | not timed | not timed | 720.87 ± 1.6% | | 0.99 | 1.47 | 8.72 |
| imported/rsc/anchored-literal-long-match | 4 | 10785.63 ± 0.6% | not timed | not timed | 7260.08 ± 0.1% | 1216.53 ± 1.7% | not timed | not timed | 10822.41 ± 1.0% | | 1.00 | 1.49 | 8.87 |
| imported/rsc/one-pass-short | 17 | 428.24 ± 6.8% | not timed | not timed | 215.63 ± 0.3% | 29.96 ± 14.8% | not timed | not timed | 432.20 ± 1.7% | | 0.99 | 1.99 | 14.29 |
| imported/rsc/one-pass-short-not | 17 | 280.91 ± 2.2% | not timed | not timed | 224.33 ± 0.2% | 29.95 ± 10.5% | not timed | not timed | 279.96 ± 0.1% | | 1.00 | 1.25 | 9.38 |
| imported/rsc/one-pass-long-prefix | 26 | 377.10 ± 1.1% | not timed | not timed | 283.36 ± 0.3% | 96.14 ± 16.8% | not timed | not timed | 386.51 ± 2.5% | | 0.98 | 1.33 | 3.92 |
| imported/rsc/one-pass-long-prefix-not | 26 | 379.40 ± 6.1% | not timed | not timed | 273.01 ± 0.1% | 64.25 ± 15.8% | not timed | not timed | 380.83 ± 2.0% | | 1.00 | 1.39 | 5.91 |
| imported/rsc/long-needle1 | 31 | 21904.01 ± 0.1% | not timed | not timed | 20124.17 ± 0.1% | 3.77 ± 0.3% | not timed | not timed | 21897.16 ± 0.2% | | 1.00 | 1.09 | 5815.14 |
| imported/rsc/long-needle2 | 31 | 22072.51 ± 0.1% | not timed | not timed | 216.37 ± 0.4% | 3.76 ± 0.1% | not timed | not timed | 22084.40 ± 0.2% | | 1.00 | 102.01 | 5875.93 |
| imported/rsc/easy0-32 | 26 | 1404.77 ± 1.9% | not timed | not timed | 1604.39 ± 3.9% | 148.18 ± 19.9% | not timed | not timed | 1400.83 ± 0.8% | | 1.00 | 0.88 | 9.48 |
| imported/rsc/easy0-1k | 26 | 12941.91 ± 0.4% | not timed | not timed | 12636.91 ± 1.6% | 2289.82 ± 16.0% | not timed | not timed | 12892.30 ± 2.0% | | 1.00 | 1.02 | 5.65 |
| imported/rsc/easy0-32k | 26 | 22760.07 ± 1.5% | not timed | not timed | 20333.19 ± 0.2% | 18863.37 ± 30.2% | not timed | not timed | 22697.52 ± 0.1% | | 1.00 | 1.12 | 1.21 |
| imported/rsc/easy0-1mb | 26 | 20913.20 ± 3.1% | not timed | not timed | 19328.62 ± 1.2% | 33939.98 ± 4.6% | not timed | not timed | 20998.53 ± 3.7% | | 1.00 | 1.08 | 0.62 |
| imported/rsc/easy1-32 | 19 | 810.17 ± 2.2% | not timed | not timed | 637.53 ± 0.3% | 127.32 ± 16.6% | not timed | not timed | 812.95 ± 2.1% | | 1.00 | 1.27 | 6.36 |
| imported/rsc/easy1-1k | 19 | 16586.14 ± 2.1% | not timed | not timed | 12945.15 ± 0.7% | 2490.14 ± 16.5% | not timed | not timed | 16650.49 ± 0.1% | | 1.00 | 1.28 | 6.66 |
| imported/rsc/easy1-32k | 19 | 521117.35 ± 0.1% | not timed | not timed | 406832.74 ± 0.1% | 20583.14 ± 0.1% | not timed | not timed | 522538.35 ± 0.1% | | 1.00 | 1.28 | 25.32 |
| imported/rsc/easy1-1mb | 19 | 16690638.36 ± 0.1% | not timed | not timed | 12991306.65 ± 0.2% | 36619.92 ± 4.0% | not timed | not timed | 16736293.02 ± 0.1% | | 1.00 | 1.28 | 455.78 |
| imported/rsc/medium-32 | 27 | 785.60 ± 2.1% | not timed | not timed | 640.28 ± 0.2% | 70.12 ± 12.3% | not timed | not timed | 786.46 ± 0.2% | | 1.00 | 1.23 | 11.20 |
| imported/rsc/medium-1k | 27 | 13999.11 ± 0.1% | not timed | not timed | 11312.28 ± 0.1% | 72.20 ± 0.1% | not timed | not timed | 14024.24 ± 0.4% | | 1.00 | 1.24 | 193.89 |
| imported/rsc/medium-32k | 27 | 434678.61 ± 0.1% | not timed | not timed | 353888.53 ± 0.1% | 48.82 ± 0.1% | not timed | not timed | 436980.02 ± 0.4% | | 0.99 | 1.23 | 8903.48 |
| imported/rsc/medium-1mb | 27 | 13951881.46 ± 0.1% | not timed | not timed | 11283565.76 ± 0.7% | 48.76 ± 0.2% | not timed | not timed | 13964320.28 ± 0.3% | | 1.00 | 1.24 | 286144.39 |
| imported/rsc/hard-32 | 58 | 423.41 ± 1.9% | not timed | not timed | 365.94 ± 0.1% | 49.73 ± 8.9% | not timed | not timed | 421.34 ± 0.2% | | 1.00 | 1.16 | 8.51 |
| imported/rsc/hard-1k | 27 | 13598.77 ± 0.1% | not timed | not timed | 11644.72 ± 0.6% | 40.54 ± 0.1% | not timed | not timed | 13528.83 ± 0.4% | | 1.01 | 1.17 | 335.41 |
| imported/rsc/hard-32k | 27 | 424162.99 ± 0.2% | not timed | not timed | 360340.49 ± 0.2% | 29.37 ± 0.1% | not timed | not timed | 421772.75 ± 0.2% | | 1.01 | 1.18 | 14443.83 |
| imported/rsc/hard-1mb | 51 | 8458464.49 ± 0.2% | not timed | not timed | 7135174.47 ± 0.2% | 29.44 ± 0.1% | not timed | not timed | 8446284.51 ± 0.3% | | 1.00 | 1.19 | 287269.95 |
| imported/rsc/reallyhard0-32 | 58 | 268.01 ± 2.5% | not timed | not timed | 222.84 ± 0.2% | 49.67 ± 8.4% | not timed | not timed | 268.00 ± 0.5% | | 1.00 | 1.20 | 5.40 |
| imported/rsc/reallyhard0-1k | 27 | 582.57 ± 0.5% | not timed | not timed | 583.90 ± 0.2% | 40.88 ± 0.1% | not timed | not timed | 578.04 ± 0.5% | | 1.01 | 1.00 | 14.25 |
| imported/rsc/reallyhard0-32k | 27 | 601.45 ± 0.6% | not timed | not timed | 616.99 ± 0.1% | 29.35 ± 0.4% | not timed | not timed | 599.45 ± 0.7% | | 1.00 | 0.97 | 20.50 |
| imported/rsc/reallyhard0-1mb | 51 | 574.71 ± 0.6% | not timed | not timed | 616.63 ± 0.2% | 29.40 ± 0.2% | not timed | not timed | 570.31 ± 0.5% | | 1.01 | 0.93 | 19.55 |
| imported/rsc/reallyreallyhard0-32 | 47 | 292.03 ± 2.0% | not timed | not timed | 194.06 ± 0.3% | 61.41 ± 17.5% | not timed | not timed | 292.28 ± 2.1% | | 1.00 | 1.50 | 4.76 |
| imported/rsc/reallyreallyhard0-1k | 16 | 6919.60 ± 0.0% | not timed | not timed | 5914.08 ± 0.4% | 34.16 ± 2.4% | not timed | not timed | 6959.66 ± 0.1% | | 0.99 | 1.17 | 202.55 |
| imported/rsc/reallyreallyhard0-32k | 16 | 21748.61 ± 0.0% | not timed | not timed | 19226.22 ± 0.1% | 25.02 ± 0.4% | not timed | not timed | 21758.28 ± 0.0% | | 1.00 | 1.13 | 869.16 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 21549.09 ± 1.6% | not timed | not timed | 19767.36 ± 0.9% | 25.04 ± 1.2% | not timed | not timed | 21616.78 ± 1.2% | | 1.00 | 1.09 | 860.69 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 284.70 ± 2.0% | not timed | not timed | 213.69 ± 0.1% | 60.87 ± 12.1% | not timed | not timed | 285.60 ± 1.8% | | 1.00 | 1.33 | 4.68 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 5868.51 ± 0.2% | not timed | not timed | 6228.46 ± 0.2% | 34.45 ± 1.3% | not timed | not timed | 5873.79 ± 0.1% | | 1.00 | 0.94 | 170.34 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 21205.30 ± 0.2% | not timed | not timed | 19275.07 ± 0.1% | 24.43 ± 2.7% | not timed | not timed | 21157.94 ± 0.2% | | 1.00 | 1.10 | 868.14 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 21602.45 ± 1.1% | not timed | not timed | 19820.75 ± 1.1% | 24.69 ± 0.3% | not timed | not timed | 21596.54 ± 1.3% | | 1.00 | 1.09 | 874.93 |
| imported/sherlock/name-sherlock | 776 | 19588.62 ± 6.6% | not timed | not timed | 18502.54 ± 0.8% | 10171.34 ± 16.1% | not timed | not timed | 19585.90 ± 2.2% | | 1.00 | 1.06 | 1.93 |
| imported/sherlock/name-holmes | 2766 | 14646.52 ± 1.9% | not timed | not timed | 15565.52 ± 0.7% | 3177.49 ± 14.2% | not timed | not timed | 14742.66 ± 1.3% | | 0.99 | 0.94 | 4.61 |
| imported/sherlock/name-sherlock-holmes | 1365 | 19579.44 ± 1.3% | not timed | not timed | 18493.50 ± 0.5% | 8115.03 ± 50.8% | not timed | not timed | 19592.54 ± 2.1% | | 1.00 | 1.06 | 2.41 |
| imported/sherlock/name-sherlock-casei | 816 | 15349.54 ± 0.2% | not timed | not timed | 4020.12 ± 0.3% | 32.48 ± 0.1% | not timed | not timed | 15342.46 ± 0.2% | | 1.00 | 3.82 | 472.63 |
| imported/sherlock/name-holmes-casei | 2802 | 9300.09 ± 4.7% | not timed | not timed | 3317.92 ± 0.2% | 37.10 ± 1.8% | not timed | not timed | 9289.63 ± 1.9% | | 1.00 | 2.80 | 250.68 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12212.85 ± 0.1% | not timed | not timed | 3956.49 ± 0.2% | 32.44 ± 0.2% | not timed | not timed | 12221.96 ± 0.3% | | 1.00 | 3.09 | 376.43 |
| imported/sherlock/name-whitespace | 1461 | 15310.91 ± 1.5% | not timed | not timed | 14435.86 ± 0.3% | 6600.64 ± 21.4% | not timed | not timed | 15299.78 ± 1.5% | | 1.00 | 1.06 | 2.32 |
| imported/sherlock/name-alt1 | 1142 | 11526.30 ± 0.3% | not timed | not timed | 16435.25 ± 0.5% | 4107.30 ± 25.6% | not timed | not timed | 11521.25 ± 2.4% | | 1.00 | 0.70 | 2.81 |
| imported/sherlock/name-alt2 | 3542 | 8815.62 ± 0.3% | not timed | not timed | 3825.88 ± 0.1% | 31.24 ± 0.3% | not timed | not timed | 8812.44 ± 0.1% | | 1.00 | 2.30 | 282.18 |
| imported/sherlock/name-alt3 | 4507 | 5531.22 ± 0.8% | not timed | not timed | 3628.74 ± 0.2% | 9.96 ± 5.0% | not timed | not timed | 5542.89 ± 0.5% | | 1.00 | 1.52 | 555.50 |
| imported/sherlock/name-alt3-casei | 4593 | 1524.04 ± 2.2% | not timed | not timed | 285.34 ± 0.2% | 6.42 ± 0.2% | not timed | not timed | 1525.73 ± 1.0% | | 1.00 | 5.34 | 237.25 |
| imported/sherlock/name-alt4 | 3686 | 6393.74 ± 0.2% | not timed | not timed | 3788.71 ± 0.1% | 31.35 ± 0.1% | not timed | not timed | 6400.11 ± 0.2% | | 1.00 | 1.69 | 203.93 |
| imported/sherlock/name-alt4-casei | 4254 | 2795.83 ± 2.6% | not timed | not timed | 2575.05 ± 0.2% | 19.81 ± 0.3% | not timed | not timed | 2803.27 ± 0.9% | | 1.00 | 1.09 | 141.11 |
| imported/sherlock/name-alt5 | 4028 | 6318.02 ± 0.4% | not timed | not timed | 3748.10 ± 0.3% | 21.84 ± 0.1% | not timed | not timed | 6313.82 ± 0.3% | | 1.00 | 1.69 | 289.27 |
| imported/sherlock/name-alt5-casei | 4104 | 3486.22 ± 1.8% | not timed | not timed | 2223.93 ± 0.1% | 14.33 ± 0.3% | not timed | not timed | 3481.80 ± 0.7% | | 1.00 | 1.57 | 243.34 |
| imported/sherlock/no-match-uncommon | 0 | 21599.95 ± 0.2% | not timed | not timed | 19565.06 ± 0.6% | 36467.26 ± 0.7% | not timed | not timed | 21581.02 ± 0.5% | | 1.00 | 1.10 | 0.59 |
| imported/sherlock/no-match-common | 0 | 19452.34 ± 0.3% | not timed | not timed | 19468.06 ± 0.4% | 1237.19 ± 0.6% | not timed | not timed | 19441.12 ± 0.3% | | 1.00 | 1.00 | 15.72 |
| imported/sherlock/no-match-really-common | 0 | 15224.29 ± 0.4% | not timed | not timed | 18673.56 ± 0.7% | 1236.45 ± 0.4% | not timed | not timed | 15208.90 ± 0.3% | | 1.00 | 0.82 | 12.31 |
| imported/sherlock/the-lower | 21654 | 2219.78 ± 0.9% | not timed | not timed | 2336.84 ± 0.4% | 234.93 ± 20.6% | not timed | not timed | 2227.78 ± 1.7% | | 1.00 | 0.95 | 9.45 |
| imported/sherlock/the-upper | 2223 | 12134.18 ± 9.7% | not timed | not timed | 13524.31 ± 0.4% | 2802.63 ± 22.7% | not timed | not timed | 12195.78 ± 2.0% | | 0.99 | 0.90 | 4.33 |
| imported/sherlock/the-casei | 23961 | 1933.04 ± 0.7% | not timed | not timed | 1320.27 ± 0.3% | 34.76 ± 32.2% | not timed | not timed | 1929.31 ± 1.4% | | 1.00 | 1.46 | 55.61 |
| imported/sherlock/everything-greedy | 581881 | 279.27 ± 0.9% | not timed | not timed | 166.21 ± 0.3% | 28.87 ± 35.8% | not timed | not timed | 279.32 ± 0.7% | | 1.00 | 1.68 | 9.67 |
| imported/sherlock/everything-greedy-nl | 594933 | 492.06 ± 0.2% | not timed | not timed | 212.93 ± 0.2% | 32.99 ± 0.1% | not timed | not timed | 491.05 ± 0.2% | | 1.00 | 2.31 | 14.92 |
| imported/sherlock/letters | 447175 | 60.05 ± 0.2% | not timed | not timed | 32.95 ± 0.1% | 6.56 ± 4.9% | not timed | not timed | 60.31 ± 0.3% | | 1.00 | 1.82 | 9.15 |
| imported/sherlock/letters-upper | 14180 | 443.15 ± 1.2% | not timed | not timed | 371.68 ± 0.0% | 29.51 ± 21.8% | not timed | not timed | 445.90 ± 0.2% | | 0.99 | 1.19 | 15.02 |
| imported/sherlock/letters-lower | 432995 | 61.17 ± 0.5% | not timed | not timed | 33.90 ± 0.2% | 5.28 ± 30.5% | not timed | not timed | 61.38 ± 0.8% | | 1.00 | 1.80 | 11.58 |
| imported/sherlock/words | 447639 | 112.99 ± 1.0% | not timed | not timed | 82.37 ± 0.3% | 13.91 ± 7.8% | not timed | not timed | 112.93 ± 0.8% | | 1.00 | 1.37 | 8.12 |
| imported/sherlock/before-holmes | 4073 | 10227.34 ± 0.5% | not timed | not timed | 8454.37 ± 0.3% | 23.99 ± 1.8% | not timed | not timed | 10243.94 ± 0.4% | | 1.00 | 1.21 | 426.36 |
| imported/sherlock/before-after-holmes | 2593 | 9610.22 ± 0.9% | not timed | not timed | 9546.91 ± 0.3% | 24.12 ± 0.5% | not timed | not timed | 9679.39 ± 0.8% | | 0.99 | 1.01 | 398.49 |
| imported/sherlock/holmes-cochar-watson | 150 | 5228.52 ± 1.1% | not timed | not timed | 3429.49 ± 0.1% | 30.93 ± 0.2% | not timed | not timed | 5253.78 ± 1.2% | | 1.00 | 1.52 | 169.04 |
| imported/sherlock/holmes-coword-watson | 14309 | 1263.88 ± 0.7% | not timed | not timed | 1124.14 ± 0.3% | 6.78 ± 0.2% | not timed | not timed | 1266.18 ± 0.8% | | 1.00 | 1.12 | 186.50 |
| imported/sherlock/quotes | 14437 | 1458.44 ± 0.2% | not timed | not timed | 1752.46 ± 0.5% | 35.07 ± 0.3% | not timed | not timed | 1455.22 ± 0.2% | | 1.00 | 0.83 | 41.58 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 17243.45 ± 0.2% | not timed | not timed | 16065.15 ± 0.3% | 36.75 ± 0.4% | not timed | not timed | 17258.72 ± 0.5% | | 1.00 | 1.07 | 469.18 |
| imported/sherlock/word-ending-n | 35297 | 472.03 ± 0.2% | not timed | not timed | 410.22 ± 0.1% | 23.58 ± 0.4% | not timed | not timed | 473.40 ± 0.1% | | 1.00 | 1.15 | 20.02 |
| imported/sherlock/repeated-class-negation | 2130 | 12427.99 ± 0.5% | not timed | not timed | 10752.15 ± 0.4% | 11.56 ± 24.9% | not timed | not timed | 12461.42 ± 0.7% | | 1.00 | 1.16 | 1074.70 |
| imported/sherlock/ing-suffix | 20547 | 559.43 ± 0.4% | not timed | not timed | 517.88 ± 0.1% | 28.89 ± 0.1% | not timed | not timed | 559.45 ± 0.5% | | 1.00 | 1.08 | 19.36 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1656.97 ± 0.7% | not timed | not timed | 2082.52 ± 0.4% | 20.52 ± 0.3% | not timed | not timed | 1656.84 ± 0.4% | | 1.00 | 0.80 | 80.75 |
| opt/accelerate/whole-line | 239963 | 457.86 ± 0.3% | not timed | not timed | 372.45 ± 0.1% | 92.63 ± 18.4% | not timed | not timed | 457.45 ± 0.4% | | 1.00 | 1.23 | 4.94 |
| opt/accelerate/non-dna | 16745 | 428.23 ± 0.6% | not timed | not timed | 400.64 ± 0.2% | 29.44 ± 45.8% | not timed | not timed | 430.01 ± 1.8% | | 1.00 | 1.07 | 14.55 |
| opt/backtrack/words-english | 40536 | 130.72 ± 1.4% | not timed | not timed | 92.30 ± 0.1% | 19.86 ± 8.3% | not timed | not timed | 130.77 ± 2.0% | | 1.00 | 1.42 | 6.58 |
| opt/fixed-length/too-small-ascii | 0 | 1315.32 ± 0.8% | not timed | not timed | 681.96 ± 0.9% | 80.46 ± 0.7% | not timed | not timed | 1332.78 ± 0.7% | | 0.99 | 1.93 | 16.35 |
| opt/fixed-length/too-big-ascii | 0 | 10322.67 ± 0.7% | not timed | not timed | 5747.07 ± 0.2% | 125.16 ± 1.5% | not timed | not timed | 10342.20 ± 0.3% | | 1.00 | 1.80 | 82.47 |
| opt/fixed-length/go33484-1 | 0 | 1986491.89 ± 0.3% | not timed | not timed | 1090175.17 ± 0.5% | 61461.10 ± 0.3% | not timed | not timed | 1978472.72 ± 1.0% | | 1.00 | 1.82 | 32.32 |
| opt/fixed-length/go33484-2 | 0 | 1982518.42 ± 0.5% | not timed | not timed | 1104884.21 ± 0.6% | 33038.47 ± 3.0% | not timed | not timed | 1977963.11 ± 0.5% | | 1.00 | 1.79 | 60.01 |
| opt/fixed-length/go33484-3 | 0 | 198578.43 ± 0.8% | not timed | not timed | 109416.09 ± 0.8% | 764.09 ± 0.3% | not timed | not timed | 197850.56 ± 1.4% | | 1.00 | 1.81 | 259.89 |
| opt/literal-alt/one-pattern | 1 | 561.63 ± 1.4% | not timed | not timed | 541.03 ± 0.2% | 0.40 ± 0.1% | not timed | not timed | 562.30 ± 1.3% | | 1.00 | 1.04 | 1418.35 |
| opt/onepass/fn-predicate | 916 | 375.97 ± 0.6% | not timed | not timed | 333.44 ± 0.4% | 201.35 ± 13.9% | not timed | not timed | 377.20 ± 0.3% | | 1.00 | 1.13 | 1.87 |
| opt/onepass/first-three-words-english | 35128 | 181.79 ± 9.4% | not timed | not timed | 203.28 ± 0.1% | 80.79 ± 13.3% | not timed | not timed | 184.05 ± 1.2% | | 0.99 | 0.89 | 2.25 |
| opt/prefilter/literal-english | 1 | 19436.59 ± 0.3% | not timed | not timed | 19675.70 ± 0.3% | 17430.22 ± 0.8% | not timed | not timed | 19444.46 ± 0.4% | | 1.00 | 0.99 | 1.12 |
| opt/prefilter/literal-casei-english | 1 | 13521.50 ± 0.2% | not timed | not timed | 4313.90 ± 0.1% | 32.46 ± 0.2% | not timed | not timed | 13508.31 ± 0.2% | | 1.00 | 3.13 | 416.55 |
| opt/prefilter/literal-russian | 1 | 20489.85 ± 0.6% | not timed | not timed | 19297.14 ± 0.9% | 3328.35 ± 0.4% | not timed | not timed | 20540.70 ± 0.5% | | 1.00 | 1.06 | 6.16 |
| opt/prefilter/literal-casei-russian | 1 | 8577.52 ± 0.4% | not timed | not timed | 3894.94 ± 0.2% | 31.77 ± 0.3% | not timed | not timed | 8571.98 ± 0.3% | | 1.00 | 2.20 | 270.03 |
| opt/prefilter/rust-functions | 948 | 6814.92 ± 0.3% | not timed | not timed | 8906.57 ± 0.4% | 1864.72 ± 0.4% | not timed | not timed | 6808.53 ± 0.3% | | 1.00 | 0.77 | 3.65 |
| opt/reverse-anchored/word-end | 1 | 29667937.41 ± 0.0% | not timed | not timed | 21324206.91 ± 0.5% | 50.23 ± 0.1% | not timed | not timed | 29502432.12 ± 0.1% | | 1.01 | 1.39 | 590675.85 |
| opt/reverse-inner/holmes | 2593 | 9609.31 ± 0.7% | not timed | not timed | 9543.16 ± 0.3% | 24.11 ± 0.6% | not timed | not timed | 9682.65 ± 0.3% | | 0.99 | 1.01 | 398.52 |
| opt/reverse-inner/email | 47 | 35678.99 ± 2.2% | not timed | not timed | 45000.71 ± 0.5% | 32.37 ± 0.1% | not timed | not timed | 36305.49 ± 2.9% | | 0.98 | 0.79 | 1102.32 |
| opt/reverse-inner/factored-prefix | 3542 | 593.95 ± 1.9% | not timed | not timed | 596.50 ± 0.1% | 12.44 ± 0.2% | not timed | not timed | 593.68 ± 1.9% | | 1.00 | 1.00 | 47.75 |
| opt/reverse-inner/no-quadratic-backward | 0 | 20352.25 ± 0.1% | not timed | not timed | 613.10 ± 0.1% | 75.05 ± 0.1% | not timed | not timed | 20589.18 ± 0.1% | | 0.99 | 33.20 | 271.18 |
| opt/reverse-inner/no-quadratic-forward | 0 | 599.78 ± 6.6% | not timed | not timed | 288.29 ± 0.3% | 24.88 ± 0.3% | not timed | not timed | 669.73 ± 5.0% | | 0.90 | 2.08 | 24.11 |
| opt/reverse-suffix/holmes | 4073 | 10222.99 ± 0.4% | not timed | not timed | 8480.77 ± 0.2% | 23.61 ± 1.6% | not timed | not timed | 10237.56 ± 0.3% | | 1.00 | 1.21 | 433.00 |
| opt/reverse-suffix/no-quadratic | 0 | 20519.03 ± 0.2% | not timed | not timed | 613.25 ± 0.5% | 74.83 ± 0.2% | not timed | not timed | 20590.35 ± 0.1% | | 1.00 | 33.46 | 274.20 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 159.75 ± 2.9% | not timed | not timed | 131.03 ± 0.1% | 13.13 ± 15.4% | not timed | not timed | 158.52 ± 3.5% | | 1.01 | 1.22 | 12.16 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 159.47 ± 3.8% | not timed | not timed | 132.24 ± 0.2% | 13.02 ± 13.6% | not timed | not timed | 160.51 ± 2.6% | | 0.99 | 1.21 | 12.24 |
| reported/i1095-word-repetition/unicode-search | 512 | 207.16 ± 23.0% | not timed | not timed | 0.56 ± 0.3% | 113.18 ± 0.6% | not timed | not timed | 207.78 ± 24.5% | | 1.00 | 371.51 | 1.83 |
| reported/i1095-word-repetition/ascii-search | 256 | 321.82 ± 0.3% | not timed | not timed | 293.03 ± 0.2% | 103.45 ± 0.1% | not timed | not timed | 322.11 ± 0.2% | | 1.00 | 1.10 | 3.11 |
| reported/i13-subset-regex/original-ascii | 4094 | 10238.24 ± 0.4% | not timed | not timed | 4495.05 ± 0.6% | 11.52 ± 0.1% | not timed | not timed | 10277.39 ± 1.3% | | 1.00 | 2.28 | 888.56 |
| reported/i13-subset-regex/original-unicode | 4094 | 10201.83 ± 1.3% | not timed | not timed | 252.95 ± 3.1% | 11.51 ± 1.5% | not timed | not timed | 10254.87 ± 5.0% | | 0.99 | 40.33 | 886.41 |
| reported/i13-subset-regex/big-ascii | 1955 | 9704.27 ± 2.0% | not timed | not timed | 68.04 ± 3.5% | 9.87 ± 0.3% | not timed | not timed | 9669.30 ± 2.6% | | 1.00 | 142.62 | 983.38 |
| reported/i13-subset-regex/big-unicode | 1955 | 9713.16 ± 1.8% | not timed | not timed | 12.26 ± 55.0% | 9.88 ± 0.1% | not timed | not timed | 9770.89 ± 1.8% | | 0.99 | 792.43 | 983.45 |
| reported/i13-subset-regex/huge-ascii | 55 | 9270.45 ± 2.5% | not timed | not timed | 11.06 ± 0.0% | 8.79 ± 0.1% | not timed | not timed | 9280.52 ± 2.2% | | 1.00 | 838.09 | 1055.08 |
| reported/i13-subset-regex/huge-unicode | 55 | 9184.63 ± 2.4% | not timed | not timed | 11.03 ± 0.3% | 8.71 ± 0.1% | not timed | not timed | 9257.87 ± 1.9% | | 0.99 | 832.84 | 1054.99 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 5.88 ± 0.1% | not timed | not timed | 11.03 ± 0.1% | 8.77 ± 1.2% | not timed | not timed | 5.82 ± 0.0% | | 1.01 | 0.53 | 0.67 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 5.88 ± 0.0% | not timed | not timed | 10.97 ± 0.4% | 8.79 ± 0.1% | not timed | not timed | 5.86 ± 0.0% | | 1.00 | 0.54 | 0.67 |
| reported/i787-keywords/ascii | 5674 | 481.52 ± 0.5% | not timed | not timed | 104.81 ± 0.1% | 6.61 ± 0.2% | not timed | not timed | 480.57 ± 0.4% | | 1.00 | 4.59 | 72.88 |
| reported/i787-keywords/opt-ascii | 5674 | 481.66 ± 0.3% | not timed | not timed | 274.42 ± 0.1% | 10.26 ± 0.5% | not timed | not timed | 481.75 ± 0.2% | | 1.00 | 1.76 | 46.93 |
| slow/quadratic-regex-1x | 100 | 7.17 ± 0.1% | not timed | not timed | 4.96 ± 0.2% | 0.05 ± 0.2% | not timed | not timed | 7.09 ± 0.1% | | 1.01 | 1.45 | 145.78 |
| slow/quadratic-regex-2x | 199 | 3.43 ± 0.2% | not timed | not timed | 2.75 ± 0.1% | 0.01 ± 0.2% | not timed | not timed | 3.35 ± 0.2% | | 1.02 | 1.25 | 269.52 |
| slow/quadratic-haystack-1x | 100 | 22.61 ± 6.7% | not timed | not timed | 10.07 ± 0.3% | 1.01 ± 14.2% | not timed | not timed | 22.62 ± 2.0% | | 1.00 | 2.25 | 22.31 |
| slow/quadratic-haystack-2x | 200 | 20.17 ± 1.4% | not timed | not timed | 5.55 ± 0.2% | 0.54 ± 1.0% | not timed | not timed | 20.13 ± 7.3% | | 1.00 | 3.63 | 37.04 |
| unicode/codepoints/any-one | 1112064 | 293.51 ± 0.4% | not timed | not timed | 173.92 ± 0.4% | 18.58 ± 2.9% | not timed | not timed | 293.20 ± 0.4% | | 1.00 | 1.69 | 15.80 |
| unicode/codepoints/any-all | 4382592 | 291.82 ± 0.2% | not timed | not timed | 247.03 ± 0.2% | 117.55 ± 0.1% | not timed | not timed | 292.00 ± 0.4% | | 1.00 | 1.18 | 2.48 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 8.68 ± 1.1% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 604.42 ± 0.3% | not timed | not timed | 616.06 ± 0.3% | 135.41 ± 0.2% | not timed | not timed | 603.51 ± 0.3% | | 1.00 | 0.98 | 4.46 |
| unicode/overlapping-words/ascii | 6156 | 44.56 ± 0.3% | not timed | not timed | 38.99 ± 0.2% | 3.94 ± 1.0% | not timed | not timed | 44.68 ± 0.5% | | 1.00 | 1.14 | 11.31 |
| unicode/overlapping-words/english | 6156 | 18.08 ± 0.2% | not timed | not timed | 4.11 ± 0.2% | 2.34 ± 0.1% | not timed | not timed | 17.24 ± 0.2% | | 1.05 | 4.39 | 7.74 |
| unicode/overlapping-words/russian | 5710 | 8.95 ± 10.0% | not timed | not timed | 4.11 ± 0.4% | 6.34 ± 9.4% | not timed | not timed | 6.82 ± 1.2% | | 1.31 | 2.18 | 1.41 |
| unicode/word/boundary-any-english | 450561 | 125.15 ± 3.2% | not timed | not timed | 82.54 ± 0.2% | 11.92 ± 12.1% | not timed | not timed | 126.28 ± 1.2% | | 0.99 | 1.52 | 10.50 |
| unicode/word/boundary-long-english | 3466 | 608.11 ± 0.3% | not timed | not timed | 606.83 ± 0.1% | 31.44 ± 0.5% | not timed | not timed | 607.77 ± 0.3% | | 1.00 | 1.00 | 19.34 |
| unicode/word/around-holmes-english | 27 | 17749.28 ± 0.5% | not timed | not timed | 19393.39 ± 0.8% | 22.29 ± 0.6% | not timed | not timed | 17758.10 ± 0.4% | | 1.00 | 0.92 | 796.16 |
| wild/bibleref/long | 874 | 568.36 ± 0.5% | not timed | not timed | 583.35 ± 0.1% | 6.80 ± 0.2% | not timed | not timed | 566.85 ± 0.2% | | 1.00 | 0.97 | 83.62 |
| wild/bibleref/short | 30 | 29.00 ± 3.8% | not timed | not timed | 30.67 ± 0.3% | 13.96 ± 8.6% | not timed | not timed | 28.84 ± 7.2% | | 1.01 | 0.95 | 2.08 |
| wild/bibleref/line | 874 | 396.29 ± 0.2% | not timed | not timed | 213.23 ± 0.1% | 9.29 ± 0.2% | not timed | not timed | 396.05 ± 0.2% | | 1.00 | 1.86 | 42.65 |
| wild/caddy/caddy | 6 | 415.54 ± 2.5% | not timed | not timed | 246.74 ± 0.2% | 66.75 ± 13.3% | not timed | not timed | 415.53 ± 0.3% | | 1.00 | 1.68 | 6.23 |
| wild/dot-star-capture/rust-src-tools | 6 | 1060.81 ± 0.6% | not timed | not timed | 344.16 ± 0.6% | 13.51 ± 0.3% | not timed | not timed | 1058.13 ± 0.7% | | 1.00 | 3.08 | 78.51 |
| wild/ruff/noqa | 84 | 443.96 ± 0.2% | not timed | not timed | 458.30 ± 0.1% | 19.65 ± 2.2% | not timed | not timed | 443.92 ± 0.1% | | 1.00 | 0.97 | 22.60 |
| wild/ruff/unnecessary-coding-comment | 16 | 979.79 ± 0.5% | not timed | not timed | 700.94 ± 0.1% | 135.77 ± 11.2% | not timed | not timed | 978.69 ± 0.4% | | 1.00 | 1.40 | 7.22 |
| wild/ruff/string-quote-prefix | 2972 | 1421.18 ± 0.6% | not timed | not timed | 439.82 ± 0.6% | 315.10 ± 25.1% | not timed | not timed | 1421.74 ± 0.6% | | 1.00 | 3.23 | 4.51 |
| wild/ruff/space-around-operator | 1224378 | 222.26 ± 1.8% | not timed | not timed | 187.12 ± 0.1% | 18.45 ± 1.8% | not timed | not timed | 222.64 ± 1.8% | | 1.00 | 1.19 | 12.04 |
| wild/ruff/shebang | 282 | 1021.12 ± 0.4% | not timed | not timed | 330.12 ± 0.1% | 111.88 ± 9.2% | not timed | not timed | 1023.12 ± 0.5% | | 1.00 | 3.09 | 9.13 |
| wild/rustsec-cargo-audit/original-unix | 471 | 13536.37 ± 0.3% | not timed | not timed | 13813.20 ± 0.7% | 6913.85 ± 0.5% | not timed | not timed | 13537.01 ± 0.1% | | 1.00 | 0.98 | 1.96 |
| wild/rustsec-cargo-audit/original-windows | 462 | 12867.24 ± 0.2% | not timed | not timed | 13474.93 ± 0.6% | 6411.37 ± 0.9% | not timed | not timed | 12872.98 ± 0.3% | | 1.00 | 0.95 | 2.01 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 12669.33 ± 0.3% | not timed | not timed | 13668.07 ± 0.6% | 6593.21 ± 0.6% | not timed | not timed | 12674.08 ± 0.6% | | 1.00 | 0.93 | 1.92 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9743.09 ± 0.5% | not timed | not timed | 13565.52 ± 0.6% | 6724.75 ± 1.0% | not timed | not timed | 9736.86 ± 0.3% | | 1.00 | 0.72 | 1.45 |
| wild/url/search | 234965 | 458.83 ± 0.4% | not timed | not timed | 65.74 ± 0.6% | 2.20 ± 0.6% | not timed | not timed | 464.50 ± 0.9% | | 0.99 | 6.98 | 208.40 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 46.1% | not timed | not timed | 0.01 ± 0.8% | 0.01 ± 31.7% | not timed | not timed | 0.03 ± 3.4% | | 1.01 | 3.07 | 3.91 |
| dictionary/compile/english-15 | 1 | 0.35 ± 22.7% | not timed | not timed | 0.07 ± 0.5% | 0.11 ± 10.6% | not timed | not timed | 0.35 ± 2.7% | | 1.00 | 5.01 | 3.29 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.22 ± 15.1% | not timed | not timed | 0.02 ± 0.7% | 35.33 ± 4.1% | not timed | not timed | 0.22 ± 4.2% | | 0.99 | 11.67 | 0.0063 |
| reported/i1095-word-repetition/ascii-compile | 1 | 46.19 ± 2.0% | not timed | not timed | 11.53 ± 0.5% | 59.89 ± 16.6% | not timed | not timed | 46.30 ± 19.1% | | 1.00 | 4.00 | 0.77 |
| reported/i787-keywords/compile | 1 | 36.45 ± 16.6% | not timed | not timed | 2.14 ± 0.5% | 16.76 ± 26.4% | not timed | not timed | 36.31 ± 3.6% | | 1.00 | 17.07 | 2.18 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 346.76 ± 2.2% | not timed | not timed | 119.25 ± 0.2% | 559.93 ± 25.5% | not timed | not timed | 352.40 ± 3.5% | | 0.98 | 2.91 | 0.62 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 45.62 ± 17.0% | not timed | not timed | 4.13 ± 0.6% | 43.05 ± 16.3% | not timed | not timed | 45.97 ± 2.3% | | 0.99 | 11.04 | 1.06 |
| unicode/compile/one-letter | 53 | 6.59 ± 3.5% | not timed | not timed | 4.52 ± 0.7% | 66.25 ± 7.3% | not timed | not timed | 6.60 ± 12.1% | | 1.00 | 1.46 | 0.0995 |
| unicode/compile/fifty-letters | 1 | 1.01 ± 4.0% | not timed | not timed | 0.10 ± 0.6% | 68.06 ± 16.6% | not timed | not timed | 1.04 ± 17.3% | | 0.97 | 10.14 | 0.0148 |
| unicode/compile/fifty-letters-ascii | 1 | 216.35 ± 1.8% | not timed | not timed | 52.37 ± 0.3% | 186.05 ± 16.9% | not timed | not timed | 218.87 ± 3.6% | | 0.99 | 4.13 | 1.16 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 341.97 ± 17.5% | not timed | not timed | 47.20 ± 0.5% | 679.73 ± 19.3% | not timed | not timed | 345.45 ± 15.9% | | 0.99 | 7.24 | 0.50 |
| unicode/compile/match-every-line-ascii | 4 | 595.18 ± 15.2% | not timed | not timed | 145.13 ± 0.2% | 639.53 ± 13.8% | not timed | not timed | 609.53 ± 13.7% | | 0.98 | 4.10 | 0.93 |
| unicode/compile/negated-class-matches-codepoint | 1 | 285.67 ± 3.5% | not timed | not timed | 51.26 ± 0.1% | 1239.93 ± 7.8% | not timed | not timed | 294.54 ± 4.0% | | 0.97 | 5.57 | 0.23 |
| wild/bibleref/compile | 3 | 5.78 ± 15.2% | not timed | not timed | 1.93 ± 0.6% | 31.76 ± 16.0% | not timed | not timed | 5.83 ± 18.7% | | 0.99 | 2.99 | 0.18 |
| wild/url/compile | 1 | 0.55 ± 16.0% | not timed | not timed | 0.15 ± 0.4% | 0.46 ± 31.4% | not timed | not timed | 0.56 ± 16.4% | | 0.98 | 3.76 | 1.19 |

