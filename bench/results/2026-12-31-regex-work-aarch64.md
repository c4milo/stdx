# bench-regex

| Field | Value |
|---|---|
| Commit | 2d4888da |
| Version | v0.14.0+40 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/52969244507 |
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
| literal: a word | 217 | 21737.28 ± 0.1% | 12527.23 ± 0.1% | 41.28 ± 0.3% | 19141.78 ± 0.1% | 12274.28 ± 1.3% | 21.16 ± 0.0% | 127.43 ± 0.1% | 21736.04 ± 0.1% | 1.74 | 1.00 | 1.14 | 1.77 |
| literal: a word that is not there | 0 | 24657.68 ± 0.0% | 11769.65 ± 0.8% | 40.81 ± 0.4% | 20366.09 ± 0.1% | 28740.58 ± 0.2% | 20.98 ± 0.1% | 122.20 ± 0.9% | 24658.43 ± 0.1% | 2.10 | 1.00 | 1.21 | 0.86 |
| literal: one of four words | 661 | 7087.78 ± 0.7% | 2161.49 ± 0.9% | 19.56 ± 0.5% | 3844.16 ± 0.1% | 29.63 ± 4.1% | 6.26 ± 0.1% | 10.09 ± 0.4% | 7073.60 ± 0.7% | 3.28 | 1.00 | 1.84 | 239.20 |
| literal: a word in any case | 217 | 14225.62 ± 0.0% | 2326.46 ± 2.4% | 28.95 ± 0.4% | 3841.12 ± 0.1% | 55.69 ± 2.1% | refused | differs | 14230.34 ± 0.1% | 6.11 | 1.00 | 3.70 | 255.45 |
| literal: an href attribute | 33 | 19064.06 ± 0.6% | 629.10 ± 0.2% | 38.51 ± 0.5% | 18068.01 ± 0.4% | 2272.46 ± 2.6% | 16.23 ± 0.3% | 112.87 ± 0.3% | 19019.28 ± 0.6% | 30.30 | 1.00 | 1.06 | 8.39 |
| literal: a word, second text | 123 | 22713.18 ± 0.0% | 6542.56 ± 1.2% | 40.58 ± 0.1% | 18925.52 ± 0.1% | 9645.92 ± 4.9% | 24.15 ± 0.1% | 108.86 ± 0.9% | 22717.35 ± 0.0% | 3.47 | 1.00 | 1.20 | 2.35 |
| class: two capitalized words | 1331 | 1270.96 ± 1.0% | 624.39 ± 0.3% | 38.25 ± 0.1% | 567.10 ± 0.2% | 49.61 ± 1.9% | 17.71 ± 0.3% | 97.47 ± 0.2% | 1278.00 ± 0.9% | 2.04 | 0.99 | 2.24 | 25.62 |
| class: a word that ends in ing | 3399 | 591.50 ± 0.2% | 589.39 ± 0.1% | 26.18 ± 0.3% | 532.25 ± 0.1% | 37.53 ± 14.8% | 9.65 ± 0.2% | 28.23 ± 0.5% | 592.48 ± 0.3% | 1.00 | 1.00 | 1.11 | 15.76 |
| class: a word in capitals | 2332 | 1796.34 ± 0.8% | 620.66 ± 0.1% | 40.39 ± 0.3% | 557.55 ± 0.2% | 55.18 ± 9.4% | 20.12 ± 0.2% | 121.34 ± 0.5% | 1802.55 ± 2.1% | 2.89 | 1.00 | 3.22 | 32.55 |
| class: a number | 8288 | 3545.56 ± 0.4% | 831.94 ± 0.2% | 40.33 ± 0.1% | 1963.96 ± 0.1% | 52.36 ± 18.2% | 0.67 ± 0.0% | 83.45 ± 0.7% | 3547.50 ± 1.0% | 4.26 | 1.00 | 1.81 | 67.72 |
| class: two capitalized words, second text | 5359 | 537.67 ± 0.8% | 540.33 ± 0.4% | 34.32 ± 0.3% | 476.35 ± 0.3% | 45.40 ± 17.2% | 20.16 ± 0.3% | 90.07 ± 0.3% | 536.50 ± 0.9% | 1.00 | 1.00 | 1.13 | 11.84 |
| other: a word between two words | 6104 | 797.79 ± 0.2% | 622.99 ± 0.2% | 34.45 ± 0.5% | 783.08 ± 0.5% | 142.31 ± 12.0% | 13.67 ± 0.1% | 100.42 ± 0.2% | 799.32 ± 0.9% | 1.28 | 1.00 | 1.02 | 5.61 |
| other: a number before a unit, second text | 1481 | 7773.59 ± 0.4% | 1382.86 ± 0.6% | 38.51 ± 0.1% | 7550.05 ± 0.2% | 52.68 ± 2.5% | 21.70 ± 0.2% | 95.08 ± 0.2% | 7761.21 ± 1.0% | 5.62 | 1.00 | 1.03 | 147.56 |
| other: a heading's start tag | 110 | 16137.58 ± 0.1% | 752.44 ± 0.4% | 40.65 ± 0.3% | 1781.10 ± 0.6% | 1670.63 ± 5.7% | 19.64 ± 0.5% | 128.46 ± 1.1% | 16110.34 ± 0.1% | 21.45 | 1.00 | 9.06 | 9.66 |
| other: a whole word | 217 | 18850.51 ± 0.2% | 615.42 ± 0.4% | 39.30 ± 0.1% | 16233.11 ± 0.3% | 65.51 ± 0.4% | 18.04 ± 0.3% | 76.68 ± 0.1% | 18761.11 ± 0.2% | 30.63 | 1.00 | 1.16 | 287.74 |
| other: a line's first word, second text | 3716 | 3438.49 ± 4.4% | 617.62 ± 0.3% | 43.46 ± 0.3% | 2239.57 ± 0.3% | 83.67 ± 5.3% | refused | refused | 3492.56 ± 7.4% | 5.57 | 0.98 | 1.54 | 41.10 |
| other: fourteen octets before an x | 87 | 28622.32 ± 0.6% | 334.91 ± 0.3% | 10.62 ± 0.3% | 4432.50 ± 0.1% | 13.23 ± 0.3% | differs | 26.07 ± 0.3% | 28614.86 ± 0.1% | 85.46 | 1.00 | 6.46 | 2163.93 |
| other: a Greek word | 21815 | 544.16 ± 0.1% | 411.93 ± 0.1% | 50.98 ± 0.2% | 300.95 ± 0.1% | 54.64 ± 2.6% | differs | refused | 544.83 ± 0.3% | 1.32 | 1.00 | 1.81 | 9.96 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 33.13 ± 0.2% | 33.03 ± 0.2% | 1.29 ± 0.3% | 18.86 ± 0.4% | 3.44 ± 0.1% | differs | 5.72 ± 0.4% | 33.22 ± 0.4% | 1.00 | 1.00 | 1.76 | 9.62 |
| a UUID | 32895 | 28.11 ± 0.1% | 27.99 ± 2.0% | 1.07 ± 0.1% | 14.39 ± 0.3% | 3.46 ± 0.2% | 0.87 ± 0.3% | 4.70 ± 0.7% | 28.11 ± 5.9% | 1.00 | 1.00 | 1.95 | 8.12 |
| an IPv4 address | 33176 | 43.75 ± 0.3% | 43.97 ± 0.2% | 2.91 ± 0.1% | 28.05 ± 0.1% | 8.33 ± 0.1% | differs | 5.96 ± 0.4% | 43.92 ± 0.5% | 0.99 | 1.00 | 1.56 | 5.25 |
| a date and time | 32954 | 38.56 ± 0.3% | 38.60 ± 0.2% | 2.15 ± 0.3% | 20.81 ± 0.1% | 9.35 ± 0.1% | 1.56 ± 0.1% | 9.75 ± 0.2% | 38.47 ± 0.2% | 1.00 | 1.00 | 1.85 | 4.12 |
| a field path | 32606 | 36.88 ± 0.2% | 37.02 ± 0.1% | 1.47 ± 0.1% | 22.50 ± 0.1% | 4.32 ± 0.2% | differs | 3.97 ± 0.7% | 36.91 ± 0.5% | 1.00 | 1.00 | 1.64 | 8.54 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 13.98 ± 0.4% | 14.00 ± 0.1% | 13.96 ± 0.3% | 13.54 ± 0.1% | 6.64 ± 1.2% | 1.17 ± 0.6% | none | 14.01 ± 0.3% | 1.00 | 1.00 | 1.03 | 2.11 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 296.20 ± 0.4% | 295.16 ± 0.7% | 346.23 ± 0.1% | 111.03 ± 0.5% | 286.01 ± 0.9% | 595.80 ± 0.3% | 4528.86 ± 4.4% | 296.02 ± 0.2% | 1.00 | 1.00 | 2.67 | 1.04 |
| a UUID | 62 | 211.27 ± 0.2% | 211.40 ± 0.3% | 236.19 ± 0.2% | 56.09 ± 1.1% | 133.32 ± 0.5% | 241.47 ± 1.7% | 5752.82 ± 0.4% | 211.05 ± 0.4% | 1.00 | 1.00 | 3.77 | 1.58 |
| an IPv4 address | 29 | 519.54 ± 0.8% | 520.03 ± 0.5% | 693.69 ± 0.2% | 97.52 ± 0.3% | 179.40 ± 1.3% | 401.56 ± 0.5% | 10091.17 ± 2.5% | 518.20 ± 0.7% | 1.00 | 1.00 | 5.33 | 2.90 |
| a date and time | 56 | 326.27 ± 0.7% | 326.80 ± 0.7% | 387.76 ± 0.1% | 92.41 ± 0.8% | 188.41 ± 0.7% | 408.13 ± 0.5% | 6775.08 ± 2.6% | 326.49 ± 0.3% | 1.00 | 1.00 | 3.53 | 1.73 |
| a field path | 39 | 315.98 ± 0.4% | 316.18 ± 0.4% | 372.41 ± 0.1% | 102.45 ± 1.8% | 266.76 ± 3.9% | 662.73 ± 6.0% | 5867.65 ± 0.7% | 315.51 ± 0.3% | 1.00 | 1.00 | 3.08 | 1.18 |
| literal: a word | 7 | 710.95 ± 1.0% | 760.78 ± 0.9% | 1193.27 ± 0.1% | 625.34 ± 0.1% | 840.47 ± 1.7% | 1260.46 ± 0.4% | 34337.93 ± 0.7% | 710.39 ± 0.5% | 0.93 | 1.00 | 1.14 | 0.85 |
| literal: a word that is not there | 8 | 671.69 ± 0.7% | 723.75 ± 0.7% | 1105.70 ± 0.2% | 565.32 ± 0.2% | 800.37 ± 1.1% | 1190.24 ± 0.2% | 33741.59 ± 0.2% | 670.92 ± 0.3% | 0.93 | 1.00 | 1.19 | 0.84 |
| literal: one of four words | 26 | 281.85 ± 0.2% | 426.25 ± 0.1% | 533.77 ± 0.2% | 56.27 ± 0.7% | 321.94 ± 1.2% | 469.98 ± 0.3% | 21935.12 ± 0.2% | 281.98 ± 0.2% | 0.66 | 1.00 | 5.01 | 0.88 |
| literal: a word in any case | 11 | 541.66 ± 0.3% | 574.85 ± 0.9% | 796.44 ± 0.5% | 18.23 ± 1.4% | 879.39 ± 0.8% | refused | 29460.36 ± 0.2% | 541.61 ± 0.3% | 0.94 | 1.00 | 29.71 | 0.62 |
| literal: an href attribute | 12 | 374.88 ± 0.6% | 386.22 ± 0.6% | 474.54 ± 0.1% | 44.07 ± 0.4% | 649.24 ± 0.7% | 1045.69 ± 0.3% | 26872.67 ± 0.2% | 375.65 ± 0.6% | 0.97 | 1.00 | 8.51 | 0.58 |
| literal: a word, second text | 10 | 609.16 ± 0.6% | 660.37 ± 0.9% | 966.07 ± 0.1% | 524.39 ± 0.2% | 704.39 ± 1.8% | 1073.60 ± 0.4% | 32514.22 ± 0.1% | 610.71 ± 1.1% | 0.92 | 1.00 | 1.16 | 0.86 |
| class: two capitalized words | 23 | 539.30 ± 0.5% | 565.39 ± 0.6% | 778.14 ± 0.3% | 128.06 ± 0.1% | 670.02 ± 4.3% | 1001.81 ± 0.7% | 7801.52 ± 1.0% | 539.52 ± 0.1% | 0.95 | 1.00 | 4.21 | 0.80 |
| class: a word that ends in ing | 9 | 692.85 ± 0.2% | 767.89 ± 0.3% | 1210.61 ± 0.1% | 170.65 ± 1.0% | 987.27 ± 0.8% | 1537.22 ± 0.2% | 20407.68 ± 0.5% | 692.95 ± 0.1% | 0.90 | 1.00 | 4.06 | 0.70 |
| class: a word in capitals | 16 | 652.44 ± 0.3% | 691.13 ± 0.3% | 1038.97 ± 0.6% | 175.38 ± 0.7% | 982.54 ± 1.1% | 1377.82 ± 0.4% | 10320.59 ± 3.0% | 653.14 ± 0.1% | 0.94 | 1.00 | 3.72 | 0.66 |
| class: a number | 6 | 848.99 ± 0.2% | 917.01 ± 0.7% | 1635.26 ± 0.2% | 47.34 ± 0.7% | 1802.19 ± 0.9% | 2527.91 ± 0.9% | 29452.64 ± 0.5% | 848.83 ± 0.2% | 0.93 | 1.00 | 17.94 | 0.47 |
| class: two capitalized words, second text | 23 | 538.43 ± 0.1% | 562.89 ± 0.7% | 775.79 ± 0.2% | 126.56 ± 1.4% | 670.90 ± 0.7% | 958.07 ± 0.4% | 7811.51 ± 3.7% | 538.43 ± 0.1% | 0.96 | 1.00 | 4.25 | 0.80 |
| other: a word between two words | 13 | 608.03 ± 0.8% | 630.17 ± 0.3% | 900.32 ± 0.2% | 168.19 ± 0.9% | 652.83 ± 1.1% | 1046.24 ± 1.7% | 18249.87 ± 2.1% | 606.98 ± 0.8% | 0.96 | 1.00 | 3.62 | 0.93 |
| other: a number before a unit, second text | 15 | 533.25 ± 0.1% | 582.21 ± 0.3% | 806.58 ± 0.0% | 45.44 ± 0.7% | 837.79 ± 3.0% | 1189.97 ± 0.3% | 20005.88 ± 0.3% | 533.51 ± 0.1% | 0.92 | 1.00 | 11.74 | 0.64 |
| other: a heading's start tag | 13 | 394.74 ± 0.3% | 401.80 ± 0.4% | 499.66 ± 0.1% | 42.58 ± 3.1% | 811.55 ± 0.8% | 1150.68 ± 0.3% | 23563.34 ± 0.5% | 394.46 ± 0.6% | 0.98 | 1.00 | 9.27 | 0.49 |
| other: a whole word | 11 | 640.64 ± 0.2% | 678.32 ± 0.7% | 999.09 ± 0.3% | 150.66 ± 0.3% | 742.08 ± 2.5% | 1087.15 ± 0.2% | 33990.22 ± 1.2% | 641.29 ± 0.5% | 0.94 | 1.00 | 4.25 | 0.86 |
| other: a line's first word, second text | 17 | 646.79 ± 0.4% | 690.75 ± 0.9% | 1036.08 ± 0.3% | 165.28 ± 0.2% | 913.04 ± 1.6% | refused | refused | 648.12 ± 0.2% | 0.94 | 1.00 | 3.91 | 0.71 |
| other: fourteen octets before an x | 16 | 131.83 ± 0.3% | 181.34 ± 0.2% | 201.21 ± 0.1% | 16.07 ± 0.2% | 589.45 ± 1.5% | 538.82 ± 1.1% | 16640.78 ± 2.9% | 131.92 ± 0.1% | 0.73 | 1.00 | 8.20 | 0.22 |
| other: a Greek word | 8 | 621.95 ± 0.6% | 786.06 ± 0.7% | 1275.90 ± 1.1% | 53.82 ± 2.6% | 1783.40 ± 2.2% | 2268.74 ± 0.5% | refused | 622.74 ± 0.6% | 0.79 | 1.00 | 11.56 | 0.35 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 22291.74 ± 0.3% | not timed | not timed | 17721.09 ± 0.1% | 3080.64 ± 20.6% | not timed | not timed | 22315.40 ± 0.1% | | 1.00 | 1.26 | 7.24 |
| 01-literal/sherlock-casei-en | 522 | 14017.86 ± 0.2% | not timed | not timed | 3605.87 ± 0.0% | 41.85 ± 0.4% | not timed | not timed | 14022.47 ± 0.1% | | 1.00 | 3.89 | 334.94 |
| 01-literal/sherlock-ru | 724 | 22347.57 ± 0.3% | not timed | not timed | 17945.79 ± 0.1% | 1911.32 ± 6.8% | not timed | not timed | 22355.00 ± 0.3% | | 1.00 | 1.25 | 11.69 |
| 01-literal/sherlock-casei-ru | 746 | 6182.88 ± 0.6% | not timed | not timed | 3389.40 ± 0.3% | 42.45 ± 0.1% | not timed | not timed | 6183.66 ± 0.2% | | 1.00 | 1.82 | 145.65 |
| 01-literal/sherlock-zh | 30 | 22946.51 ± 0.2% | not timed | not timed | 19804.58 ± 0.0% | 3053.64 ± 0.3% | not timed | not timed | 22962.30 ± 0.0% | | 1.00 | 1.16 | 7.51 |
| 02-literal-alternate/sherlock-en | 714 | 6892.79 ± 1.1% | not timed | not timed | 3805.93 ± 0.0% | 22.56 ± 0.7% | not timed | not timed | 6893.80 ± 0.3% | | 1.00 | 1.81 | 305.54 |
| 02-literal-alternate/sherlock-casei-en | 725 | 2556.75 ± 11.2% | not timed | not timed | 797.44 ± 0.1% | 14.28 ± 0.6% | not timed | not timed | 2556.52 ± 5.6% | | 1.00 | 3.21 | 179.06 |
| 02-literal-alternate/sherlock-ru | 899 | 5812.48 ± 0.8% | not timed | not timed | 3198.62 ± 1.0% | 29.72 ± 0.2% | not timed | not timed | 5818.30 ± 0.4% | | 1.00 | 1.82 | 195.55 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2198.10 ± 5.9% | not timed | not timed | 1271.02 ± 0.8% | 11.95 ± 0.7% | not timed | not timed | 2214.50 ± 3.5% | | 0.99 | 1.73 | 183.89 |
| 02-literal-alternate/sherlock-zh | 207 | 7621.50 ± 0.4% | not timed | not timed | 3966.18 ± 0.0% | 41.85 ± 24.8% | not timed | not timed | 7621.95 ± 0.3% | | 1.00 | 1.92 | 182.11 |
| 03-date/ascii | 111817 | 142.17 ± 1.8% | not timed | not timed | 106.57 ± 0.3% | 0.30 ± 0.8% | not timed | not timed | 142.45 ± 1.6% | | 1.00 | 1.33 | 478.30 |
| 04-ruff-noqa/real | 84 | 546.66 ± 0.1% | not timed | not timed | 514.61 ± 0.2% | 23.74 ± 0.6% | not timed | not timed | 547.24 ± 0.2% | | 1.00 | 1.06 | 23.03 |
| 04-ruff-noqa/tweaked | 44 | 1041.62 ± 0.3% | not timed | not timed | 525.85 ± 0.1% | 469.27 ± 2.7% | not timed | not timed | 1042.74 ± 0.2% | | 1.00 | 1.98 | 2.22 |
| 05-lexer-veryl/single | 124800 | 7.22 ± 6.3% | not timed | not timed | 6.95 ± 0.6% | 0.30 ± 5.2% | not timed | not timed | 7.28 ± 1.5% | | 0.99 | 1.04 | 23.72 |
| 06-cloud-flare-redos/original | 107 | 466.74 ± 0.2% | not timed | not timed | 233.47 ± 0.1% | 29.08 ± 0.2% | not timed | not timed | 466.58 ± 0.2% | | 1.00 | 2.00 | 16.05 |
| 06-cloud-flare-redos/simplified-short | 102 | 465.27 ± 0.6% | not timed | not timed | 238.57 ± 0.1% | 31.10 ± 0.5% | not timed | not timed | 464.09 ± 0.5% | | 1.00 | 1.95 | 14.96 |
| 06-cloud-flare-redos/simplified-long | 10000 | 559.47 ± 2.5% | not timed | not timed | 265.30 ± 0.2% | 32.86 ± 0.1% | not timed | not timed | 557.88 ± 3.2% | | 1.00 | 2.11 | 17.03 |
| 07-unicode-character-data/parse-line | 558784 | 288.72 ± 1.3% | not timed | not timed | 206.08 ± 0.1% | 57.33 ± 5.2% | not timed | not timed | 288.06 ± 1.7% | | 1.00 | 1.40 | 5.04 |
| 08-words/all-english | 56691 | 143.56 ± 1.0% | not timed | not timed | 86.62 ± 0.4% | 17.70 ± 11.4% | not timed | not timed | 143.33 ± 1.2% | | 1.00 | 1.66 | 8.11 |
| 08-words/long-english | 839 | 637.87 ± 0.2% | not timed | not timed | 578.88 ± 0.3% | 42.18 ± 0.7% | not timed | not timed | 637.23 ± 0.5% | | 1.00 | 1.10 | 15.12 |
| 09-aws-keys/full | 0 | 1090.22 ± 0.2% | not timed | not timed | 558.71 ± 0.5% | 77.16 ± 0.3% | not timed | not timed | 1090.55 ± 0.1% | | 1.00 | 1.95 | 14.13 |
| 09-aws-keys/quick | 0 | 1250.45 ± 0.3% | not timed | not timed | 1065.78 ± 0.6% | 542.37 ± 2.9% | not timed | not timed | 1250.44 ± 0.3% | | 1.00 | 1.17 | 2.31 |
| 10-bounded-repeat/letters-en | 1833 | 684.67 ± 2.4% | not timed | not timed | 578.12 ± 0.8% | 26.82 ± 0.7% | not timed | not timed | 685.75 ± 1.2% | | 1.00 | 1.18 | 25.53 |
| 10-bounded-repeat/letters-ru | 3475 | 566.61 ± 4.3% | not timed | not timed | 523.76 ± 6.9% | 28.58 ± 10.7% | not timed | not timed | 559.80 ± 3.3% | | 1.01 | 1.08 | 19.83 |
| 10-bounded-repeat/context | 53 | 138.13 ± 2.3% | not timed | not timed | 79.86 ± 0.9% | 26.42 ± 0.4% | not timed | not timed | 136.10 ± 3.5% | | 1.01 | 1.73 | 5.23 |
| 10-bounded-repeat/capitals | 11 | 648.21 ± 7.9% | not timed | not timed | 588.59 ± 0.8% | 46.20 ± 0.5% | not timed | not timed | 647.32 ± 6.7% | | 1.00 | 1.10 | 14.03 |
| 11-unstructured-to-json/extract | 600 | 111.36 ± 0.7% | not timed | not timed | 87.60 ± 0.2% | 58.60 ± 0.8% | not timed | not timed | 111.32 ± 1.0% | | 1.00 | 1.27 | 1.90 |
| 12-dictionary/single | 1 | 577.44 ± 1.5% | not timed | not timed | 546.86 ± 0.2% | 0.59 ± 0.1% | not timed | not timed | 584.27 ± 1.9% | | 0.99 | 1.06 | 976.99 |
| 14-quadratic/1x | 100 | 32.78 ± 0.3% | not timed | not timed | 12.36 ± 0.1% | 1.17 ± 0.8% | not timed | not timed | 32.82 ± 1.8% | | 1.00 | 2.65 | 27.93 |
| 14-quadratic/2x | 200 | 30.17 ± 0.5% | not timed | not timed | 6.15 ± 0.0% | 0.64 ± 0.9% | not timed | not timed | 30.23 ± 0.4% | | 1.00 | 4.91 | 47.44 |
| 14-quadratic/10x | 1000 | 17.56 ± 0.3% | not timed | not timed | 1.21 ± 0.0% | 0.13 ± 2.0% | not timed | not timed | 17.58 ± 0.2% | | 1.00 | 14.51 | 130.60 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.38 ± 0.7% | not timed | not timed | 0.39 ± 0.5% | 0.74 ± 3.4% | not timed | not timed | 1.38 ± 0.8% | | 1.00 | 3.54 | 1.86 |
| 04-ruff-noqa/compile-real | 1 | 133.21 ± 1.2% | not timed | not timed | 16.06 ± 0.4% | 190.87 ± 1.6% | not timed | not timed | 133.16 ± 0.6% | | 1.00 | 8.30 | 0.70 |
| 05-lexer-veryl/compile-single | 1 | 16.90 ± 1.1% | not timed | not timed | 3.10 ± 0.7% | 9.01 ± 1.6% | not timed | not timed | 16.94 ± 1.3% | | 1.00 | 5.45 | 1.88 |
| 07-unicode-character-data/compile | 1 | 136.23 ± 1.3% | not timed | not timed | 32.26 ± 0.5% | 49.75 ± 1.0% | not timed | not timed | 136.07 ± 0.4% | | 1.00 | 4.22 | 2.74 |
| 09-aws-keys/compile-full | 1 | 68.63 ± 1.1% | not timed | not timed | 9.64 ± 0.7% | 31.83 ± 1.6% | not timed | not timed | 68.70 ± 0.4% | | 1.00 | 7.12 | 2.16 |
| 09-aws-keys/compile-quick | 1 | 234.56 ± 0.4% | not timed | not timed | 57.52 ± 0.3% | 181.23 ± 1.1% | not timed | not timed | 234.72 ± 0.4% | | 1.00 | 4.08 | 1.29 |
| 10-bounded-repeat/compile-context | 1 | 89.52 ± 1.1% | not timed | not timed | 12.60 ± 0.2% | 21.46 ± 3.0% | not timed | not timed | 89.66 ± 0.2% | | 1.00 | 7.10 | 4.17 |
| 10-bounded-repeat/compile-capitals | 1 | 105.72 ± 0.6% | not timed | not timed | 9.24 ± 0.4% | 31.68 ± 1.8% | not timed | not timed | 105.68 ± 0.4% | | 1.00 | 11.45 | 3.34 |
| 11-unstructured-to-json/compile | 1 | 210.86 ± 0.3% | not timed | not timed | 51.63 ± 0.3% | 94.40 ± 1.3% | not timed | not timed | 210.99 ± 0.3% | | 1.00 | 4.08 | 2.23 |
| 12-dictionary/compile-single | 1 | 0.41 ± 0.8% | not timed | not timed | 0.08 ± 0.4% | 0.13 ± 23.5% | not timed | not timed | 0.41 ± 1.5% | | 1.00 | 5.24 | 3.20 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 10.22 ± 0.9% | not timed | not timed | 7.70 ± 0.1% | 0.83 ± 19.2% | not timed | not timed | 10.26 ± 1.4% | | 1.00 | 1.33 | 12.37 |
| dictionary/search/english-10 | 690 | 476.16 ± 6.8% | not timed | not timed | 194.56 ± 1.6% | 0.01 ± 0.2% | not timed | not timed | 479.57 ± 7.0% | | 0.99 | 2.45 | 43768.63 |
| dictionary/search/english-15 | 15 | 574.83 ± 2.1% | not timed | not timed | 539.03 ± 0.1% | 0.56 ± 0.3% | not timed | not timed | 581.84 ± 1.0% | | 0.99 | 1.07 | 1031.50 |
| folly/awyer-inn-busted | 1 | 33029.31 ± 0.2% | not timed | not timed | 149.00 ± 0.1% | 58.62 ± 0.2% | not timed | not timed | 32957.86 ± 0.2% | | 1.00 | 221.67 | 563.47 |
| folly/literal-never-match-rare | 0 | 24639.70 ± 1.0% | not timed | not timed | 20357.44 ± 0.2% | 38891.70 ± 0.4% | not timed | not timed | 24648.28 ± 0.6% | | 1.00 | 1.21 | 0.63 |
| folly/literal-never-match-frequent | 0 | 14903.06 ± 9.9% | not timed | not timed | 20299.84 ± 0.1% | 2013.31 ± 0.6% | not timed | not timed | 15159.20 ± 8.6% | | 0.98 | 0.73 | 7.40 |
| folly/literal-never-match-tricksy | 1 | 11203.20 ± 0.1% | not timed | not timed | 5870.64 ± 0.4% | 2899.62 ± 0.3% | not timed | not timed | 11204.56 ± 0.1% | | 1.00 | 1.91 | 3.86 |
| grep/every-line | 239963 | 1463.11 ± 1.7% | not timed | not timed | 1031.96 ± 0.1% | 431.20 ± 14.8% | not timed | not timed | 1467.05 ± 2.1% | | 1.00 | 1.42 | 3.39 |
| grep/long-words-ascii | 5073 | 582.61 ± 0.3% | not timed | not timed | 492.18 ± 1.1% | 59.75 ± 6.9% | not timed | not timed | 582.04 ± 1.0% | | 1.00 | 1.18 | 9.75 |
| imported/leipzig/twain | 811 | 22611.96 ± 1.0% | not timed | not timed | 19837.24 ± 0.6% | 12308.67 ± 3.7% | not timed | not timed | 22669.72 ± 4.3% | | 1.00 | 1.14 | 1.84 |
| imported/leipzig/twain-insensitive | 965 | 10164.15 ± 4.3% | not timed | not timed | 4003.82 ± 1.4% | 52.05 ± 0.3% | not timed | not timed | 10274.60 ± 2.1% | | 0.99 | 2.54 | 195.29 |
| imported/leipzig/shing | 1540 | 17053.94 ± 5.2% | not timed | not timed | 14389.29 ± 0.6% | 44.36 ± 3.0% | not timed | not timed | 17636.70 ± 5.7% | | 0.97 | 1.19 | 384.49 |
| imported/leipzig/huck-saw | 262 | 7771.11 ± 3.4% | not timed | not timed | 5304.38 ± 0.6% | 43.22 ± 7.7% | not timed | not timed | 8036.08 ± 3.4% | | 0.97 | 1.47 | 179.81 |
| imported/leipzig/word-ending-nn | 262 | 603.05 ± 0.3% | not timed | not timed | 580.02 ± 1.2% | 33.56 ± 0.1% | not timed | not timed | 603.56 ± 0.5% | | 1.00 | 1.04 | 17.97 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11587.53 ± 2.7% | not timed | not timed | 4691.09 ± 0.1% | 14.30 ± 0.2% | not timed | not timed | 11643.96 ± 1.0% | | 1.00 | 2.47 | 810.42 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 7422.03 ± 3.1% | not timed | not timed | 5191.33 ± 0.7% | 22.61 ± 6.0% | not timed | not timed | 7618.67 ± 4.4% | | 0.97 | 1.43 | 328.31 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 4048.31 ± 1.0% | not timed | not timed | 503.87 ± 0.8% | 14.20 ± 0.0% | not timed | not timed | 4028.20 ± 2.9% | | 1.00 | 8.03 | 285.17 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 7062.02 ± 2.4% | not timed | not timed | 586.49 ± 0.6% | 14.74 ± 0.2% | not timed | not timed | 7172.70 ± 2.4% | | 0.98 | 12.04 | 479.27 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 6923.10 ± 3.5% | not timed | not timed | 586.64 ± 1.1% | 12.21 ± 0.8% | not timed | not timed | 7006.49 ± 3.1% | | 0.99 | 11.80 | 566.95 |
| imported/leipzig/tom-river | 2 | 6241.77 ± 2.8% | not timed | not timed | 4981.19 ± 1.0% | 41.05 ± 0.1% | not timed | not timed | 6400.63 ± 2.4% | | 0.98 | 1.25 | 152.05 |
| imported/leipzig/ing | 78424 | 600.79 ± 1.4% | not timed | not timed | 545.82 ± 0.2% | 35.59 ± 3.8% | not timed | not timed | 604.26 ± 0.7% | | 0.99 | 1.10 | 16.88 |
| imported/leipzig/ing-whitespace | 55248 | 1906.65 ± 1.4% | not timed | not timed | 2250.96 ± 0.1% | 27.22 ± 3.7% | not timed | not timed | 1910.61 ± 0.7% | | 1.00 | 0.85 | 70.03 |
| imported/leipzig/awyer-inn | 209 | 6054.67 ± 1.8% | not timed | not timed | 4020.64 ± 0.8% | 29.82 ± 0.1% | not timed | not timed | 6084.22 ± 0.7% | | 1.00 | 1.51 | 203.03 |
| imported/leipzig/quotes-bounded | 8886 | 2441.34 ± 1.2% | not timed | not timed | 3055.28 ± 2.7% | 48.64 ± 0.7% | not timed | not timed | 2452.17 ± 0.8% | | 1.00 | 0.80 | 50.20 |
| imported/leipzig/non-ascii-alternate | 2 | 12158.49 ± 1.6% | not timed | not timed | 5307.34 ± 0.7% | 64.04 ± 0.3% | not timed | not timed | 12317.89 ± 2.6% | | 0.99 | 2.29 | 189.86 |
| imported/leipzig/math-symbols | 69 | 2790.86 ± 0.8% | not timed | not timed | 587.96 ± 0.7% | 46.49 ± 0.4% | not timed | not timed | 2799.00 ± 2.2% | | 1.00 | 4.75 | 60.03 |
| imported/leipzig/bounded-strings-ending-z | 0 | 608.71 ± 0.6% | not timed | not timed | 581.88 ± 0.5% | 30.84 ± 0.1% | not timed | not timed | 606.71 ± 0.5% | | 1.00 | 1.05 | 19.74 |
| imported/lh3lh3-reb/uri | 17549 | 1190.26 ± 0.4% | not timed | not timed | 1192.52 ± 3.2% | 35.99 ± 2.7% | not timed | not timed | 1189.62 ± 0.4% | | 1.00 | 1.00 | 33.07 |
| imported/lh3lh3-reb/email | 15057 | 1584.68 ± 0.3% | not timed | not timed | 1245.66 ± 0.2% | 39.50 ± 2.5% | not timed | not timed | 1583.02 ± 0.4% | | 1.00 | 1.27 | 40.12 |
| imported/lh3lh3-reb/date | 668 | 1301.96 ± 4.3% | not timed | not timed | 1103.29 ± 0.1% | 59.54 ± 4.0% | not timed | not timed | 1302.32 ± 0.6% | | 1.00 | 1.18 | 21.87 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 762.40 ± 0.2% | not timed | not timed | 438.19 ± 0.2% | 19.87 ± 0.4% | not timed | not timed | 761.25 ± 0.2% | | 1.00 | 1.74 | 38.36 |
| imported/mariomka/email | 92 | 31985.11 ± 1.6% | not timed | not timed | 33368.45 ± 0.6% | 42.31 ± 0.2% | not timed | not timed | 32473.52 ± 2.5% | | 0.98 | 0.96 | 755.93 |
| imported/mariomka/uri | 5301 | 6210.72 ± 0.3% | not timed | not timed | 6417.62 ± 1.5% | 42.61 ± 0.1% | not timed | not timed | 6228.89 ± 0.9% | | 1.00 | 0.97 | 145.74 |
| imported/mariomka/ip | 5 | 2915.29 ± 4.1% | not timed | not timed | 3058.72 ± 0.4% | 27.52 ± 0.2% | not timed | not timed | 2897.82 ± 4.9% | | 1.01 | 0.95 | 105.92 |
| imported/rsc/no-exponential | 0 | 827.55 ± 0.1% | not timed | not timed | 377.00 ± 0.0% | 29.53 ± 0.7% | not timed | not timed | 828.04 ± 0.1% | | 1.00 | 2.20 | 28.02 |
| imported/rsc/literal | 1 | 3118.36 ± 2.1% | not timed | not timed | 1812.93 ± 0.1% | 266.62 ± 5.2% | not timed | not timed | 3154.98 ± 8.9% | | 0.99 | 1.72 | 11.70 |
| imported/rsc/not-literal | 2 | 1177.37 ± 1.4% | not timed | not timed | 928.05 ± 0.3% | 59.39 ± 9.1% | not timed | not timed | 1171.95 ± 0.2% | | 1.00 | 1.27 | 19.82 |
| imported/rsc/match-class | 1 | 2284.96 ± 5.6% | not timed | not timed | 2112.15 ± 0.3% | 77.59 ± 2.3% | not timed | not timed | 2299.00 ± 0.1% | | 0.99 | 1.08 | 29.45 |
| imported/rsc/match-class-in-range | 1 | 2297.00 ± 5.9% | not timed | not timed | 2789.43 ± 0.2% | 79.12 ± 1.9% | not timed | not timed | 2298.20 ± 6.8% | | 1.00 | 0.82 | 29.03 |
| imported/rsc/match-class-unicode | 1 | 591.00 ± 0.2% | not timed | not timed | 512.57 ± 0.0% | 87.81 ± 0.6% | not timed | not timed | 592.74 ± 0.3% | | 1.00 | 1.15 | 6.73 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1888.22 ± 0.2% | not timed | not timed | 1033.49 ± 0.2% | 307.46 ± 0.7% | not timed | not timed | 1889.88 ± 0.1% | | 1.00 | 1.83 | 6.14 |
| imported/rsc/anchored-literal-long-non-match | 0 | 28311.11 ± 0.3% | not timed | not timed | 15525.94 ± 0.2% | 4623.09 ± 0.4% | not timed | not timed | 28314.14 ± 0.2% | | 1.00 | 1.82 | 6.12 |
| imported/rsc/anchored-literal-short-match | 4 | 942.30 ± 6.8% | not timed | not timed | 510.50 ± 0.1% | 105.82 ± 1.8% | not timed | not timed | 952.36 ± 6.8% | | 0.99 | 1.85 | 8.90 |
| imported/rsc/anchored-literal-long-match | 4 | 14104.53 ± 5.4% | not timed | not timed | 7642.99 ± 0.0% | 1587.18 ± 2.8% | not timed | not timed | 14479.57 ± 7.3% | | 0.97 | 1.85 | 8.89 |
| imported/rsc/one-pass-short | 17 | 529.68 ± 7.1% | not timed | not timed | 233.77 ± 0.1% | 40.91 ± 16.3% | not timed | not timed | 533.02 ± 1.8% | | 0.99 | 2.27 | 12.95 |
| imported/rsc/one-pass-short-not | 17 | 328.29 ± 1.3% | not timed | not timed | 253.81 ± 0.2% | 40.48 ± 17.8% | not timed | not timed | 327.27 ± 2.3% | | 1.00 | 1.29 | 8.11 |
| imported/rsc/one-pass-long-prefix | 26 | 480.42 ± 5.9% | not timed | not timed | 291.37 ± 0.3% | 126.83 ± 8.1% | not timed | not timed | 478.55 ± 1.2% | | 1.00 | 1.65 | 3.79 |
| imported/rsc/one-pass-long-prefix-not | 26 | 487.29 ± 6.9% | not timed | not timed | 292.25 ± 0.2% | 88.55 ± 12.5% | not timed | not timed | 486.59 ± 6.1% | | 1.00 | 1.67 | 5.50 |
| imported/rsc/long-needle1 | 31 | 24541.29 ± 0.0% | not timed | not timed | 20287.51 ± 0.0% | 5.09 ± 0.3% | not timed | not timed | 24550.42 ± 0.1% | | 1.00 | 1.21 | 4821.54 |
| imported/rsc/long-needle2 | 31 | 24556.32 ± 0.1% | not timed | not timed | 297.41 ± 0.1% | 5.08 ± 0.6% | not timed | not timed | 24566.57 ± 0.0% | | 1.00 | 82.57 | 4831.12 |
| imported/rsc/easy0-32 | 26 | 1841.62 ± 2.1% | not timed | not timed | 1829.47 ± 0.0% | 177.93 ± 11.2% | not timed | not timed | 1857.32 ± 0.3% | | 0.99 | 1.01 | 10.35 |
| imported/rsc/easy0-1k | 26 | 16071.87 ± 6.6% | not timed | not timed | 13634.04 ± 0.2% | 2799.36 ± 10.3% | not timed | not timed | 16071.11 ± 1.7% | | 1.00 | 1.18 | 5.74 |
| imported/rsc/easy0-32k | 26 | 24318.91 ± 1.3% | not timed | not timed | 20085.75 ± 0.0% | 21799.74 ± 18.8% | not timed | not timed | 24313.44 ± 0.0% | | 1.00 | 1.21 | 1.12 |
| imported/rsc/easy0-1mb | 26 | 24704.98 ± 0.0% | not timed | not timed | 20387.97 ± 0.0% | 39471.62 ± 0.1% | not timed | not timed | 24708.14 ± 0.0% | | 1.00 | 1.21 | 0.63 |
| imported/rsc/easy1-32 | 19 | 937.97 ± 1.8% | not timed | not timed | 695.32 ± 0.0% | 178.50 ± 10.4% | not timed | not timed | 937.82 ± 5.7% | | 1.00 | 1.35 | 5.25 |
| imported/rsc/easy1-1k | 19 | 19173.86 ± 2.0% | not timed | not timed | 14230.37 ± 0.2% | 3065.00 ± 7.6% | not timed | not timed | 19211.51 ± 1.1% | | 1.00 | 1.35 | 6.26 |
| imported/rsc/easy1-32k | 19 | 607301.40 ± 1.9% | not timed | not timed | 446312.65 ± 0.1% | 23582.14 ± 17.1% | not timed | not timed | 606667.15 ± 0.3% | | 1.00 | 1.36 | 25.75 |
| imported/rsc/easy1-1mb | 19 | 19347057.85 ± 0.3% | not timed | not timed | 14186172.41 ± 0.1% | 39600.28 ± 0.3% | not timed | not timed | 19339679.21 ± 0.4% | | 1.00 | 1.36 | 488.56 |
| imported/rsc/medium-32 | 27 | 862.78 ± 0.9% | not timed | not timed | 681.43 ± 0.1% | 91.39 ± 8.4% | not timed | not timed | 857.04 ± 2.2% | | 1.01 | 1.27 | 9.44 |
| imported/rsc/medium-1k | 27 | 15265.22 ± 1.5% | not timed | not timed | 12078.67 ± 0.1% | 92.00 ± 0.2% | not timed | not timed | 15201.84 ± 1.7% | | 1.00 | 1.26 | 165.93 |
| imported/rsc/medium-32k | 27 | 479196.48 ± 0.3% | not timed | not timed | 375090.51 ± 0.1% | 64.35 ± 0.1% | not timed | not timed | 479084.92 ± 0.4% | | 1.00 | 1.28 | 7446.67 |
| imported/rsc/medium-1mb | 27 | 15368460.53 ± 0.6% | not timed | not timed | 12036007.69 ± 0.1% | 64.48 ± 0.2% | not timed | not timed | 15376844.54 ± 0.3% | | 1.00 | 1.28 | 238329.18 |
| imported/rsc/hard-32 | 58 | 447.56 ± 3.6% | not timed | not timed | 406.94 ± 0.1% | 63.47 ± 8.2% | not timed | not timed | 445.12 ± 0.4% | | 1.01 | 1.10 | 7.05 |
| imported/rsc/hard-1k | 27 | 14845.39 ± 0.7% | not timed | not timed | 12065.61 ± 0.1% | 52.06 ± 0.1% | not timed | not timed | 14747.60 ± 0.2% | | 1.01 | 1.23 | 285.18 |
| imported/rsc/hard-32k | 27 | 465579.62 ± 0.3% | not timed | not timed | 378240.28 ± 0.2% | 39.13 ± 0.2% | not timed | not timed | 461028.34 ± 0.2% | | 1.01 | 1.23 | 11898.06 |
| imported/rsc/hard-1mb | 51 | 8918900.40 ± 0.4% | not timed | not timed | 8060953.18 ± 0.1% | 39.18 ± 0.2% | not timed | not timed | 8912081.25 ± 0.5% | | 1.00 | 1.11 | 227653.21 |
| imported/rsc/reallyhard0-32 | 58 | 299.10 ± 2.6% | not timed | not timed | 254.99 ± 0.3% | 63.40 ± 8.5% | not timed | not timed | 297.41 ± 0.2% | | 1.01 | 1.17 | 4.72 |
| imported/rsc/reallyhard0-1k | 27 | 609.59 ± 0.1% | not timed | not timed | 576.14 ± 0.0% | 52.42 ± 0.2% | not timed | not timed | 593.53 ± 0.1% | | 1.03 | 1.06 | 11.63 |
| imported/rsc/reallyhard0-32k | 27 | 614.00 ± 0.4% | not timed | not timed | 592.32 ± 0.3% | 39.23 ± 0.2% | not timed | not timed | 616.44 ± 0.2% | | 1.00 | 1.04 | 15.65 |
| imported/rsc/reallyhard0-1mb | 51 | 624.15 ± 0.1% | not timed | not timed | 591.11 ± 0.1% | 39.23 ± 0.2% | not timed | not timed | 614.26 ± 0.1% | | 1.02 | 1.06 | 15.91 |
| imported/rsc/reallyreallyhard0-32 | 47 | 340.76 ± 1.7% | not timed | not timed | 215.46 ± 0.1% | 80.87 ± 7.5% | not timed | not timed | 340.45 ± 3.2% | | 1.00 | 1.58 | 4.21 |
| imported/rsc/reallyreallyhard0-1k | 16 | 8115.74 ± 0.1% | not timed | not timed | 6753.57 ± 0.1% | 44.33 ± 0.1% | not timed | not timed | 8110.95 ± 0.1% | | 1.00 | 1.20 | 183.09 |
| imported/rsc/reallyreallyhard0-32k | 16 | 23164.62 ± 0.1% | not timed | not timed | 19180.69 ± 0.1% | 33.40 ± 0.1% | not timed | not timed | 23228.60 ± 0.1% | | 1.00 | 1.21 | 693.51 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 24645.80 ± 0.1% | not timed | not timed | 20314.55 ± 0.0% | 33.47 ± 0.1% | not timed | not timed | 24647.70 ± 0.0% | | 1.00 | 1.21 | 736.42 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 327.98 ± 1.4% | not timed | not timed | 240.88 ± 0.1% | 79.68 ± 8.2% | not timed | not timed | 331.92 ± 1.4% | | 0.99 | 1.36 | 4.12 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6947.37 ± 0.1% | not timed | not timed | 7237.47 ± 0.0% | 44.61 ± 0.1% | not timed | not timed | 6947.53 ± 0.0% | | 1.00 | 0.96 | 155.73 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 22852.76 ± 0.0% | not timed | not timed | 19226.70 ± 0.0% | 33.43 ± 0.0% | not timed | not timed | 22869.54 ± 0.1% | | 1.00 | 1.19 | 683.69 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 24597.82 ± 0.0% | not timed | not timed | 20314.80 ± 0.0% | 33.46 ± 0.1% | not timed | not timed | 24603.18 ± 0.0% | | 1.00 | 1.21 | 735.20 |
| imported/sherlock/name-sherlock | 776 | 22014.90 ± 1.9% | not timed | not timed | 19075.18 ± 0.1% | 11743.05 ± 4.8% | not timed | not timed | 22382.57 ± 1.9% | | 0.98 | 1.15 | 1.87 |
| imported/sherlock/name-holmes | 2766 | 16376.22 ± 1.2% | not timed | not timed | 16576.49 ± 0.2% | 4124.10 ± 2.7% | not timed | not timed | 16550.38 ± 1.3% | | 0.99 | 0.99 | 3.97 |
| imported/sherlock/name-sherlock-holmes | 1365 | 22495.10 ± 1.9% | not timed | not timed | 19158.55 ± 0.1% | 10234.47 ± 29.4% | not timed | not timed | 22497.32 ± 2.3% | | 1.00 | 1.17 | 2.20 |
| imported/sherlock/name-sherlock-casei | 816 | 15179.10 ± 0.1% | not timed | not timed | 3862.32 ± 0.1% | 42.00 ± 0.1% | not timed | not timed | 15180.82 ± 0.0% | | 1.00 | 3.93 | 361.43 |
| imported/sherlock/name-holmes-casei | 2802 | 10741.56 ± 0.1% | not timed | not timed | 3294.99 ± 0.1% | 52.41 ± 0.6% | not timed | not timed | 10744.77 ± 0.1% | | 1.00 | 3.26 | 204.96 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 12929.38 ± 0.0% | not timed | not timed | 3828.04 ± 0.0% | 41.89 ± 0.1% | not timed | not timed | 12931.02 ± 0.0% | | 1.00 | 3.38 | 308.62 |
| imported/sherlock/name-whitespace | 1461 | 18019.62 ± 1.8% | not timed | not timed | 15972.97 ± 0.2% | 8250.40 ± 22.4% | not timed | not timed | 18067.43 ± 1.6% | | 1.00 | 1.13 | 2.18 |
| imported/sherlock/name-alt1 | 1142 | 11452.39 ± 0.4% | not timed | not timed | 19755.72 ± 0.6% | 5673.04 ± 29.2% | not timed | not timed | 11454.34 ± 2.3% | | 1.00 | 0.58 | 2.02 |
| imported/sherlock/name-alt2 | 3542 | 9679.80 ± 0.1% | not timed | not timed | 3700.01 ± 0.0% | 40.97 ± 4.6% | not timed | not timed | 9679.67 ± 0.1% | | 1.00 | 2.62 | 236.27 |
| imported/sherlock/name-alt3 | 4507 | 6498.29 ± 0.3% | not timed | not timed | 3604.42 ± 0.1% | 13.40 ± 0.2% | not timed | not timed | 6497.08 ± 0.1% | | 1.00 | 1.80 | 484.98 |
| imported/sherlock/name-alt3-casei | 4593 | 2095.14 ± 10.4% | not timed | not timed | 331.37 ± 0.4% | 8.54 ± 3.3% | not timed | not timed | 2052.52 ± 6.9% | | 1.02 | 6.32 | 245.43 |
| imported/sherlock/name-alt4 | 3686 | 7270.52 ± 0.2% | not timed | not timed | 3920.62 ± 0.1% | 42.69 ± 5.2% | not timed | not timed | 7269.30 ± 0.3% | | 1.00 | 1.85 | 170.30 |
| imported/sherlock/name-alt4-casei | 4254 | 4090.29 ± 2.1% | not timed | not timed | 2867.52 ± 0.1% | 25.26 ± 0.1% | not timed | not timed | 4109.41 ± 1.8% | | 1.00 | 1.43 | 161.93 |
| imported/sherlock/name-alt5 | 4028 | 6810.53 ± 0.1% | not timed | not timed | 3662.44 ± 0.1% | 28.08 ± 5.6% | not timed | not timed | 6811.44 ± 0.0% | | 1.00 | 1.86 | 242.55 |
| imported/sherlock/name-alt5-casei | 4104 | 5025.29 ± 1.7% | not timed | not timed | 2406.13 ± 0.4% | 18.31 ± 0.1% | not timed | not timed | 5025.34 ± 0.5% | | 1.00 | 2.09 | 274.46 |
| imported/sherlock/no-match-uncommon | 0 | 24694.20 ± 0.0% | not timed | not timed | 20379.29 ± 0.0% | 36091.63 ± 0.0% | not timed | not timed | 24696.00 ± 0.0% | | 1.00 | 1.21 | 0.68 |
| imported/sherlock/no-match-common | 0 | 23255.78 ± 0.1% | not timed | not timed | 20385.52 ± 0.0% | 1208.87 ± 0.8% | not timed | not timed | 23264.02 ± 0.0% | | 1.00 | 1.14 | 19.24 |
| imported/sherlock/no-match-really-common | 0 | 18777.03 ± 0.1% | not timed | not timed | 19853.55 ± 2.0% | 1208.26 ± 1.5% | not timed | not timed | 18780.92 ± 0.0% | | 1.00 | 0.95 | 15.54 |
| imported/sherlock/the-lower | 21654 | 2432.29 ± 7.3% | not timed | not timed | 2951.99 ± 8.4% | 278.80 ± 22.1% | not timed | not timed | 2501.96 ± 5.8% | | 0.97 | 0.82 | 8.72 |
| imported/sherlock/the-upper | 2223 | 13675.39 ± 1.0% | not timed | not timed | 15195.54 ± 2.8% | 3176.21 ± 15.8% | not timed | not timed | 13757.18 ± 0.3% | | 0.99 | 0.90 | 4.31 |
| imported/sherlock/the-casei | 23961 | 2018.65 ± 3.7% | not timed | not timed | 1372.95 ± 0.2% | 48.15 ± 20.7% | not timed | not timed | 2057.89 ± 4.8% | | 0.98 | 1.47 | 41.92 |
| imported/sherlock/everything-greedy | 581881 | 313.80 ± 0.6% | not timed | not timed | 191.24 ± 0.1% | 33.84 ± 25.1% | not timed | not timed | 311.71 ± 0.5% | | 1.01 | 1.64 | 9.27 |
| imported/sherlock/everything-greedy-nl | 594933 | 506.73 ± 0.1% | not timed | not timed | 244.02 ± 0.1% | 45.00 ± 0.2% | not timed | not timed | 507.86 ± 0.3% | | 1.00 | 2.08 | 11.26 |
| imported/sherlock/letters | 447175 | 66.90 ± 7.2% | not timed | not timed | 36.64 ± 0.4% | 8.23 ± 49.5% | not timed | not timed | 66.79 ± 0.7% | | 1.00 | 1.83 | 8.13 |
| imported/sherlock/letters-upper | 14180 | 471.96 ± 1.6% | not timed | not timed | 366.85 ± 0.4% | 35.50 ± 23.0% | not timed | not timed | 473.51 ± 1.3% | | 1.00 | 1.29 | 13.29 |
| imported/sherlock/letters-lower | 432995 | 67.87 ± 0.9% | not timed | not timed | 37.47 ± 0.1% | 8.45 ± 44.3% | not timed | not timed | 68.06 ± 0.8% | | 1.00 | 1.81 | 8.03 |
| imported/sherlock/words | 447639 | 110.20 ± 5.4% | not timed | not timed | 88.71 ± 0.1% | 19.13 ± 16.6% | not timed | not timed | 110.77 ± 1.6% | | 0.99 | 1.24 | 5.76 |
| imported/sherlock/before-holmes | 4073 | 12043.52 ± 0.2% | not timed | not timed | 10690.74 ± 0.1% | 31.14 ± 0.2% | not timed | not timed | 12044.12 ± 0.1% | | 1.00 | 1.13 | 386.77 |
| imported/sherlock/before-after-holmes | 2593 | 11969.06 ± 0.2% | not timed | not timed | 11785.10 ± 0.2% | 31.26 ± 0.3% | not timed | not timed | 12025.56 ± 0.1% | | 1.00 | 1.02 | 382.83 |
| imported/sherlock/holmes-cochar-watson | 150 | 5861.65 ± 0.3% | not timed | not timed | 3488.44 ± 0.1% | 42.02 ± 0.3% | not timed | not timed | 5896.86 ± 0.6% | | 0.99 | 1.68 | 139.49 |
| imported/sherlock/holmes-coword-watson | 14309 | 1146.92 ± 0.0% | not timed | not timed | 1112.73 ± 0.5% | 9.03 ± 0.5% | not timed | not timed | 1154.49 ± 0.3% | | 0.99 | 1.03 | 127.05 |
| imported/sherlock/quotes | 14437 | 1729.50 ± 3.7% | not timed | not timed | 1916.45 ± 2.2% | 45.15 ± 0.3% | not timed | not timed | 1731.62 ± 4.6% | | 1.00 | 0.90 | 38.31 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 20179.51 ± 0.1% | not timed | not timed | 17320.78 ± 0.1% | 49.91 ± 0.1% | not timed | not timed | 20180.87 ± 0.2% | | 1.00 | 1.17 | 404.30 |
| imported/sherlock/word-ending-n | 35297 | 502.68 ± 1.7% | not timed | not timed | 406.87 ± 0.8% | 31.99 ± 34.1% | not timed | not timed | 504.62 ± 2.4% | | 1.00 | 1.24 | 15.71 |
| imported/sherlock/repeated-class-negation | 2130 | 15754.48 ± 0.1% | not timed | not timed | 13910.39 ± 0.2% | 14.36 ± 0.4% | not timed | not timed | 15743.00 ± 0.1% | | 1.00 | 1.13 | 1096.75 |
| imported/sherlock/ing-suffix | 20547 | 577.64 ± 1.5% | not timed | not timed | 507.59 ± 0.2% | 36.66 ± 16.9% | not timed | not timed | 578.69 ± 0.9% | | 1.00 | 1.14 | 15.76 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1872.20 ± 2.6% | not timed | not timed | 3109.15 ± 0.7% | 26.99 ± 0.2% | not timed | not timed | 1865.71 ± 2.7% | | 1.00 | 0.60 | 69.36 |
| opt/accelerate/whole-line | 239963 | 531.49 ± 0.8% | not timed | not timed | 400.86 ± 0.2% | 103.86 ± 15.6% | not timed | not timed | 531.99 ± 0.4% | | 1.00 | 1.33 | 5.12 |
| opt/accelerate/non-dna | 16745 | 434.81 ± 5.6% | not timed | not timed | 409.51 ± 0.1% | 39.79 ± 16.5% | not timed | not timed | 435.01 ± 0.4% | | 1.00 | 1.06 | 10.93 |
| opt/backtrack/words-english | 40536 | 196.68 ± 1.2% | not timed | not timed | 124.28 ± 0.1% | 26.76 ± 7.6% | not timed | not timed | 197.04 ± 1.5% | | 1.00 | 1.58 | 7.35 |
| opt/fixed-length/too-small-ascii | 0 | 1519.14 ± 11.2% | not timed | not timed | 679.28 ± 0.7% | 98.51 ± 0.7% | not timed | not timed | 1519.57 ± 10.5% | | 1.00 | 2.24 | 15.42 |
| opt/fixed-length/too-big-ascii | 0 | 13167.68 ± 2.0% | not timed | not timed | 5778.35 ± 0.5% | 167.49 ± 0.1% | not timed | not timed | 13151.90 ± 2.5% | | 1.00 | 2.28 | 78.62 |
| opt/fixed-length/go33484-1 | 0 | 2537297.79 ± 1.6% | not timed | not timed | 1135046.43 ± 0.7% | 83498.98 ± 0.5% | not timed | not timed | 2539943.10 ± 2.4% | | 1.00 | 2.24 | 30.39 |
| opt/fixed-length/go33484-2 | 0 | 2530747.74 ± 1.3% | not timed | not timed | 1128252.21 ± 0.5% | 39383.40 ± 1.3% | not timed | not timed | 2530604.96 ± 0.0% | | 1.00 | 2.24 | 64.26 |
| opt/fixed-length/go33484-3 | 0 | 253006.01 ± 0.6% | not timed | not timed | 111939.45 ± 0.7% | 976.21 ± 0.4% | not timed | not timed | 253051.60 ± 1.6% | | 1.00 | 2.26 | 259.17 |
| opt/literal-alt/one-pattern | 1 | 639.10 ± 2.0% | not timed | not timed | 564.63 ± 0.1% | 0.57 ± 0.3% | not timed | not timed | 642.68 ± 1.6% | | 0.99 | 1.13 | 1114.73 |
| opt/onepass/fn-predicate | 916 | 498.09 ± 0.2% | not timed | not timed | 399.71 ± 0.1% | 252.54 ± 15.5% | not timed | not timed | 498.12 ± 0.6% | | 1.00 | 1.25 | 1.97 |
| opt/onepass/first-three-words-english | 35128 | 254.61 ± 2.7% | not timed | not timed | 251.47 ± 0.2% | 101.56 ± 12.1% | not timed | not timed | 257.52 ± 1.8% | | 0.99 | 1.01 | 2.51 |
| opt/prefilter/literal-english | 1 | 23782.72 ± 0.2% | not timed | not timed | 20374.23 ± 0.1% | 17524.77 ± 0.1% | not timed | not timed | 23794.93 ± 0.1% | | 1.00 | 1.17 | 1.36 |
| opt/prefilter/literal-casei-english | 1 | 13990.46 ± 0.0% | not timed | not timed | 4078.01 ± 0.1% | 42.29 ± 0.2% | not timed | not timed | 13990.10 ± 0.1% | | 1.00 | 3.43 | 330.81 |
| opt/prefilter/literal-russian | 1 | 24657.08 ± 0.2% | not timed | not timed | 20365.95 ± 0.0% | 3166.39 ± 0.2% | not timed | not timed | 24666.07 ± 0.1% | | 1.00 | 1.21 | 7.79 |
| opt/prefilter/literal-casei-russian | 1 | 8126.05 ± 0.0% | not timed | not timed | 3803.78 ± 0.0% | 42.48 ± 0.2% | not timed | not timed | 8126.79 ± 0.1% | | 1.00 | 2.14 | 191.30 |
| opt/prefilter/rust-functions | 948 | 6927.19 ± 1.0% | not timed | not timed | 10119.32 ± 0.4% | 2136.29 ± 0.7% | not timed | not timed | 6934.61 ± 0.5% | | 1.00 | 0.68 | 3.24 |
| opt/reverse-anchored/word-end | 1 | 39103648.28 ± 0.2% | not timed | not timed | 24421184.46 ± 1.2% | 66.82 ± 0.3% | not timed | not timed | 39072010.74 ± 0.3% | | 1.00 | 1.60 | 585166.15 |
| opt/reverse-inner/holmes | 2593 | 11964.65 ± 0.3% | not timed | not timed | 11841.66 ± 0.5% | 31.06 ± 0.3% | not timed | not timed | 12023.27 ± 0.3% | | 1.00 | 1.01 | 385.17 |
| opt/reverse-inner/email | 47 | 45120.13 ± 0.9% | not timed | not timed | 43735.67 ± 1.1% | 41.35 ± 0.1% | not timed | not timed | 45451.95 ± 1.4% | | 0.99 | 1.03 | 1091.19 |
| opt/reverse-inner/factored-prefix | 3542 | 541.86 ± 0.8% | not timed | not timed | 573.02 ± 0.1% | 16.67 ± 0.3% | not timed | not timed | 608.88 ± 0.1% | | 0.89 | 0.95 | 32.50 |
| opt/reverse-inner/no-quadratic-backward | 0 | 31366.99 ± 0.0% | not timed | not timed | 598.05 ± 0.1% | 97.54 ± 0.2% | not timed | not timed | 31373.76 ± 0.1% | | 1.00 | 52.45 | 321.57 |
| opt/reverse-inner/no-quadratic-forward | 0 | 627.24 ± 5.3% | not timed | not timed | 277.12 ± 0.0% | 31.07 ± 0.2% | not timed | not timed | 710.45 ± 2.3% | | 0.88 | 2.26 | 20.19 |
| opt/reverse-suffix/holmes | 4073 | 12035.79 ± 0.2% | not timed | not timed | 10594.37 ± 0.4% | 31.13 ± 0.3% | not timed | not timed | 12047.61 ± 0.1% | | 1.00 | 1.14 | 386.67 |
| opt/reverse-suffix/no-quadratic | 0 | 31372.99 ± 0.0% | not timed | not timed | 597.98 ± 0.1% | 97.40 ± 0.1% | not timed | not timed | 31349.10 ± 0.1% | | 1.00 | 52.47 | 322.10 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 213.37 ± 2.2% | not timed | not timed | 195.39 ± 0.3% | 17.94 ± 18.4% | not timed | not timed | 213.64 ± 9.1% | | 1.00 | 1.09 | 11.90 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 213.32 ± 1.5% | not timed | not timed | 195.17 ± 0.1% | 18.74 ± 12.9% | not timed | not timed | 210.46 ± 6.8% | | 1.01 | 1.09 | 11.38 |
| reported/i1095-word-repetition/unicode-search | 512 | 255.45 ± 24.6% | not timed | not timed | 0.76 ± 0.5% | 140.90 ± 3.9% | not timed | not timed | 246.52 ± 24.5% | | 1.04 | 335.74 | 1.81 |
| reported/i1095-word-repetition/ascii-search | 256 | 310.71 ± 0.3% | not timed | not timed | 292.75 ± 0.1% | 133.14 ± 0.4% | not timed | not timed | 310.56 ± 0.1% | | 1.00 | 1.06 | 2.33 |
| reported/i13-subset-regex/original-ascii | 4094 | 11553.98 ± 1.3% | not timed | not timed | 4691.82 ± 0.9% | 14.24 ± 0.1% | not timed | not timed | 11621.57 ± 1.2% | | 0.99 | 2.46 | 811.48 |
| reported/i13-subset-regex/original-unicode | 4094 | 11485.69 ± 1.9% | not timed | not timed | 322.63 ± 3.4% | 14.27 ± 0.2% | not timed | not timed | 11526.07 ± 1.1% | | 1.00 | 35.60 | 805.09 |
| reported/i13-subset-regex/big-ascii | 1955 | 10893.93 ± 0.6% | not timed | not timed | 87.90 ± 3.6% | 12.26 ± 0.1% | not timed | not timed | 10901.82 ± 1.8% | | 1.00 | 123.94 | 888.48 |
| reported/i13-subset-regex/big-unicode | 1955 | 10906.41 ± 3.6% | not timed | not timed | 15.97 ± 54.9% | 12.24 ± 1.6% | not timed | not timed | 10950.47 ± 1.5% | | 1.00 | 682.99 | 890.72 |
| reported/i13-subset-regex/huge-ascii | 55 | 10277.12 ± 0.7% | not timed | not timed | 14.66 ± 0.0% | 11.24 ± 0.1% | not timed | not timed | 10255.68 ± 1.5% | | 1.00 | 700.91 | 914.14 |
| reported/i13-subset-regex/huge-unicode | 55 | 10246.65 ± 0.6% | not timed | not timed | 14.87 ± 0.3% | 11.24 ± 0.1% | not timed | not timed | 10289.16 ± 1.4% | | 1.00 | 688.85 | 911.41 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 8.29 ± 0.2% | not timed | not timed | 15.18 ± 0.0% | 11.26 ± 0.1% | not timed | not timed | 8.21 ± 0.2% | | 1.01 | 0.55 | 0.74 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 8.20 ± 0.1% | not timed | not timed | 14.98 ± 0.5% | 11.27 ± 1.3% | not timed | not timed | 8.25 ± 0.1% | | 0.99 | 0.55 | 0.73 |
| reported/i787-keywords/ascii | 5674 | 581.90 ± 2.3% | not timed | not timed | 124.62 ± 0.3% | 8.91 ± 0.2% | not timed | not timed | 581.36 ± 1.5% | | 1.00 | 4.67 | 65.32 |
| reported/i787-keywords/opt-ascii | 5674 | 581.55 ± 10.9% | not timed | not timed | 302.70 ± 0.5% | 14.64 ± 7.3% | not timed | not timed | 584.97 ± 2.4% | | 0.99 | 1.92 | 39.72 |
| slow/quadratic-regex-1x | 100 | 8.28 ± 0.7% | not timed | not timed | 6.08 ± 0.2% | 0.06 ± 2.3% | not timed | not timed | 8.32 ± 0.3% | | 1.00 | 1.36 | 140.66 |
| slow/quadratic-regex-2x | 199 | 3.76 ± 0.3% | not timed | not timed | 3.06 ± 0.0% | 0.02 ± 0.5% | not timed | not timed | 3.72 ± 0.2% | | 1.01 | 1.23 | 246.92 |
| slow/quadratic-haystack-1x | 100 | 32.55 ± 2.0% | not timed | not timed | 12.30 ± 0.3% | 1.22 ± 7.1% | not timed | not timed | 32.62 ± 0.3% | | 1.00 | 2.65 | 26.59 |
| slow/quadratic-haystack-2x | 200 | 30.20 ± 2.8% | not timed | not timed | 6.15 ± 0.1% | 0.65 ± 7.1% | not timed | not timed | 30.21 ± 0.2% | | 1.00 | 4.91 | 46.63 |
| unicode/codepoints/any-one | 1112064 | 398.97 ± 1.3% | not timed | not timed | 245.18 ± 0.1% | 23.81 ± 9.3% | not timed | not timed | 400.16 ± 0.4% | | 1.00 | 1.63 | 16.76 |
| unicode/codepoints/any-all | 4382592 | 279.68 ± 0.6% | not timed | not timed | 258.90 ± 0.2% | 163.67 ± 0.4% | not timed | not timed | 280.21 ± 0.4% | | 1.00 | 1.08 | 1.71 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 11.62 ± 0.0% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 616.80 ± 0.8% | not timed | not timed | 589.12 ± 0.4% | 178.03 ± 0.9% | not timed | not timed | 618.67 ± 1.0% | | 1.00 | 1.05 | 3.46 |
| unicode/overlapping-words/ascii | 6156 | 65.40 ± 0.3% | not timed | not timed | 48.92 ± 0.5% | 5.24 ± 1.2% | not timed | not timed | 65.51 ± 0.5% | | 1.00 | 1.34 | 12.48 |
| unicode/overlapping-words/english | 6156 | 33.24 ± 3.7% | not timed | not timed | 7.11 ± 0.7% | 3.15 ± 0.2% | not timed | not timed | 33.26 ± 4.0% | | 1.00 | 4.68 | 10.55 |
| unicode/overlapping-words/russian | 5710 | 13.84 ± 0.1% | not timed | not timed | 6.06 ± 0.1% | 8.19 ± 0.3% | not timed | not timed | 13.75 ± 0.3% | | 1.01 | 2.28 | 1.69 |
| unicode/word/boundary-any-english | 450561 | 142.45 ± 5.6% | not timed | not timed | 86.56 ± 0.3% | 14.52 ± 8.3% | not timed | not timed | 143.32 ± 1.2% | | 0.99 | 1.65 | 9.81 |
| unicode/word/boundary-long-english | 3466 | 624.91 ± 0.1% | not timed | not timed | 581.14 ± 0.5% | 42.75 ± 0.1% | not timed | not timed | 622.73 ± 0.1% | | 1.00 | 1.08 | 14.62 |
| unicode/word/around-holmes-english | 27 | 22411.87 ± 0.3% | not timed | not timed | 20158.76 ± 0.1% | 29.04 ± 0.2% | not timed | not timed | 22418.71 ± 0.1% | | 1.00 | 1.11 | 771.70 |
| wild/bibleref/long | 874 | 592.54 ± 0.5% | not timed | not timed | 568.40 ± 0.6% | 9.21 ± 0.3% | not timed | not timed | 592.16 ± 0.6% | | 1.00 | 1.04 | 64.31 |
| wild/bibleref/short | 30 | 36.04 ± 6.4% | not timed | not timed | 38.15 ± 0.3% | 18.26 ± 11.2% | not timed | not timed | 36.29 ± 6.9% | | 0.99 | 0.94 | 1.97 |
| wild/bibleref/line | 874 | 554.87 ± 0.5% | not timed | not timed | 262.98 ± 0.1% | 11.02 ± 0.2% | not timed | not timed | 554.76 ± 0.3% | | 1.00 | 2.11 | 50.36 |
| wild/caddy/caddy | 6 | 545.95 ± 6.6% | not timed | not timed | 287.55 ± 0.6% | 82.09 ± 8.9% | not timed | not timed | 553.62 ± 2.0% | | 0.99 | 1.90 | 6.65 |
| wild/dot-star-capture/rust-src-tools | 6 | 1445.21 ± 4.2% | not timed | not timed | 386.96 ± 0.1% | 17.77 ± 0.3% | not timed | not timed | 1475.64 ± 2.2% | | 0.98 | 3.73 | 81.33 |
| wild/ruff/noqa | 84 | 545.78 ± 0.1% | not timed | not timed | 514.42 ± 0.2% | 22.26 ± 2.0% | not timed | not timed | 547.00 ± 0.2% | | 1.00 | 1.06 | 24.52 |
| wild/ruff/unnecessary-coding-comment | 16 | 1101.92 ± 0.6% | not timed | not timed | 741.35 ± 0.3% | 171.78 ± 11.9% | not timed | not timed | 1097.17 ± 0.5% | | 1.00 | 1.49 | 6.41 |
| wild/ruff/string-quote-prefix | 2972 | 1687.03 ± 0.5% | not timed | not timed | 553.65 ± 0.8% | 368.27 ± 25.8% | not timed | not timed | 1687.56 ± 6.2% | | 1.00 | 3.05 | 4.58 |
| wild/ruff/space-around-operator | 1224378 | 292.89 ± 1.9% | not timed | not timed | 233.32 ± 0.0% | 22.94 ± 1.7% | not timed | not timed | 293.15 ± 2.0% | | 1.00 | 1.26 | 12.77 |
| wild/ruff/shebang | 282 | 1175.42 ± 5.4% | not timed | not timed | 403.86 ± 0.2% | 135.69 ± 11.4% | not timed | not timed | 1175.47 ± 0.3% | | 1.00 | 2.91 | 8.66 |
| wild/rustsec-cargo-audit/original-unix | 471 | 15786.45 ± 0.4% | not timed | not timed | 14507.75 ± 0.2% | 8399.69 ± 1.2% | not timed | not timed | 15783.03 ± 0.4% | | 1.00 | 1.09 | 1.88 |
| wild/rustsec-cargo-audit/original-windows | 462 | 15148.89 ± 0.4% | not timed | not timed | 14061.98 ± 0.2% | 8056.81 ± 1.5% | not timed | not timed | 15171.95 ± 0.3% | | 1.00 | 1.08 | 1.88 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 15291.85 ± 0.5% | not timed | not timed | 14394.95 ± 0.1% | 8150.75 ± 1.4% | not timed | not timed | 15287.17 ± 0.5% | | 1.00 | 1.06 | 1.88 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 9741.71 ± 5.8% | not timed | not timed | 14409.18 ± 0.3% | 8193.54 ± 19.5% | not timed | not timed | 9740.05 ± 0.3% | | 1.00 | 0.68 | 1.19 |
| wild/url/search | 234965 | 486.15 ± 1.8% | not timed | not timed | 76.85 ± 0.2% | 3.01 ± 0.8% | not timed | not timed | 486.70 ± 0.7% | | 1.00 | 6.33 | 161.65 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 12.3% | not timed | not timed | 0.01 ± 2.1% | 0.01 ± 22.5% | not timed | not timed | 0.03 ± 2.9% | | 0.98 | 3.20 | 3.67 |
| dictionary/compile/english-15 | 1 | 0.41 ± 9.3% | not timed | not timed | 0.08 ± 0.7% | 0.13 ± 10.3% | not timed | not timed | 0.41 ± 7.9% | | 0.99 | 5.19 | 3.11 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.28 ± 8.3% | not timed | not timed | 0.02 ± 0.7% | 44.45 ± 14.1% | not timed | not timed | 0.29 ± 13.3% | | 0.97 | 13.00 | 0.0064 |
| reported/i1095-word-repetition/ascii-compile | 1 | 63.26 ± 13.6% | not timed | not timed | 12.58 ± 0.3% | 69.45 ± 9.7% | not timed | not timed | 64.56 ± 2.5% | | 0.98 | 5.03 | 0.91 |
| reported/i787-keywords/compile | 1 | 40.72 ± 14.7% | not timed | not timed | 2.63 ± 0.6% | 20.37 ± 14.7% | not timed | not timed | 41.05 ± 2.5% | | 0.99 | 15.46 | 2.00 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 493.29 ± 4.8% | not timed | not timed | 150.22 ± 0.4% | 702.77 ± 12.1% | not timed | not timed | 503.53 ± 3.4% | | 0.98 | 3.28 | 0.70 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 56.91 ± 9.7% | not timed | not timed | 4.91 ± 0.9% | 54.30 ± 6.0% | not timed | not timed | 56.97 ± 3.5% | | 1.00 | 11.60 | 1.05 |
| unicode/compile/one-letter | 53 | 8.01 ± 13.6% | not timed | not timed | 5.56 ± 0.7% | 82.31 ± 4.8% | not timed | not timed | 8.15 ± 3.5% | | 0.98 | 1.44 | 0.0973 |
| unicode/compile/fifty-letters | 1 | 1.33 ± 2.6% | not timed | not timed | 0.11 ± 2.5% | 79.30 ± 19.1% | not timed | not timed | 1.34 ± 18.7% | | 1.00 | 11.71 | 0.0168 |
| unicode/compile/fifty-letters-ascii | 1 | 297.11 ± 4.4% | not timed | not timed | 60.18 ± 0.1% | 229.83 ± 18.1% | not timed | not timed | 297.54 ± 10.9% | | 1.00 | 4.94 | 1.29 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 455.68 ± 7.8% | not timed | not timed | 45.68 ± 5.7% | 778.84 ± 14.0% | not timed | not timed | 456.17 ± 4.1% | | 1.00 | 9.98 | 0.59 |
| unicode/compile/match-every-line-ascii | 4 | 813.17 ± 8.0% | not timed | not timed | 180.24 ± 0.4% | 781.93 ± 7.6% | not timed | not timed | 829.08 ± 3.6% | | 0.98 | 4.51 | 1.04 |
| unicode/compile/negated-class-matches-codepoint | 1 | 401.28 ± 3.7% | not timed | not timed | 47.64 ± 1.8% | 1469.80 ± 6.2% | not timed | not timed | 408.63 ± 3.5% | | 0.98 | 8.42 | 0.27 |
| wild/bibleref/compile | 3 | 7.28 ± 7.1% | not timed | not timed | 2.47 ± 0.6% | 39.23 ± 13.6% | not timed | not timed | 7.33 ± 3.9% | | 0.99 | 2.95 | 0.19 |
| wild/url/compile | 1 | 0.70 ± 5.5% | not timed | not timed | 0.16 ± 0.4% | 0.50 ± 33.8% | not timed | not timed | 0.70 ± 1.4% | | 1.00 | 4.44 | 1.41 |

