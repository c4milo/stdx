# bench-regex

| Field | Value |
|---|---|
| Commit | e80c806c |
| Version | v0.14.0+39 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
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
| literal: a word | 217 | 48908.59 ± 0.2% | 11867.46 ± 1.6% | 36.89 ± 1.6% | 38890.65 ± 1.4% | 12279.80 ± 2.8% | 12.89 ± 0.2% | 104.30 ± 0.2% | 48836.91 ± 0.2% | 4.12 | 1.00 | 1.26 | 3.98 |
| literal: a word that is not there | 0 | 63036.85 ± 0.3% | 11069.97 ± 0.3% | 36.92 ± 1.1% | 45952.92 ± 0.1% | 43290.85 ± 1.2% | 12.65 ± 0.6% | 96.85 ± 2.1% | 63060.80 ± 0.5% | 5.69 | 1.00 | 1.37 | 1.46 |
| literal: one of four words | 661 | 15535.84 ± 0.5% | 1648.17 ± 0.5% | 19.24 ± 0.8% | 11164.39 ± 0.2% | 24.92 ± 0.2% | 4.50 ± 0.1% | 8.03 ± 0.7% | 15545.32 ± 0.8% | 9.43 | 1.00 | 1.39 | 623.49 |
| literal: a word in any case | 217 | 42901.76 ± 0.3% | 1772.95 ± 0.8% | 26.97 ± 0.7% | 11366.65 ± 0.2% | 47.07 ± 1.1% | refused | differs | 42832.63 ± 0.7% | 24.20 | 1.00 | 3.77 | 911.36 |
| literal: an href attribute | 33 | 40876.39 ± 0.4% | 616.04 ± 0.2% | 35.72 ± 1.2% | 34727.25 ± 0.6% | 2922.81 ± 9.7% | 9.69 ± 0.2% | 91.43 ± 0.4% | 40921.96 ± 0.2% | 66.35 | 1.00 | 1.18 | 13.99 |
| literal: a word, second text | 123 | 53926.52 ± 13.8% | 6316.86 ± 9.8% | 36.48 ± 0.6% | 39267.91 ± 1.6% | 11461.10 ± 3.8% | 14.54 ± 0.8% | 87.95 ± 1.1% | 53957.55 ± 0.1% | 8.54 | 1.00 | 1.37 | 4.71 |
| class: two capitalized words | 1331 | 1134.42 ± 0.2% | 612.11 ± 0.1% | 34.48 ± 0.4% | 575.48 ± 0.3% | 40.90 ± 10.9% | 11.02 ± 0.3% | 80.16 ± 0.3% | 1133.34 ± 4.1% | 1.85 | 1.00 | 1.97 | 27.74 |
| class: a word that ends in ing | 3399 | 583.54 ± 0.2% | 585.18 ± 0.5% | 24.24 ± 1.3% | 540.25 ± 0.4% | 32.78 ± 12.3% | 6.21 ± 0.1% | 20.09 ± 1.2% | 583.96 ± 1.6% | 1.00 | 1.00 | 1.08 | 17.80 |
| class: a word in capitals | 2332 | 1582.90 ± 0.6% | 614.68 ± 1.5% | 36.06 ± 0.6% | 566.09 ± 0.6% | 47.43 ± 20.0% | 12.43 ± 0.3% | 101.56 ± 1.1% | 1584.68 ± 0.4% | 2.58 | 1.00 | 2.80 | 33.37 |
| class: a number | 8288 | 3103.97 ± 0.9% | 848.70 ± 0.5% | 36.90 ± 0.4% | 1785.37 ± 0.4% | 47.02 ± 10.9% | 0.39 ± 0.8% | 73.63 ± 0.5% | 3077.69 ± 8.8% | 3.66 | 1.01 | 1.74 | 66.02 |
| class: two capitalized words, second text | 5359 | 521.67 ± 0.3% | 522.80 ± 2.1% | 31.34 ± 0.5% | 478.47 ± 0.1% | 36.99 ± 12.1% | 12.78 ± 0.3% | 74.34 ± 5.8% | 522.22 ± 0.2% | 1.00 | 1.00 | 1.09 | 14.10 |
| other: a word between two words | 6104 | 859.79 ± 0.6% | 604.64 ± 0.2% | 30.98 ± 1.3% | 815.78 ± 0.3% | 120.03 ± 14.5% | 8.54 ± 0.2% | 82.07 ± 0.7% | 861.99 ± 0.7% | 1.42 | 1.00 | 1.05 | 7.16 |
| other: a number before a unit, second text | 1481 | 10683.71 ± 0.9% | 1163.39 ± 0.7% | 34.03 ± 0.6% | 8307.27 ± 0.3% | 44.86 ± 1.1% | 13.35 ± 0.3% | 78.34 ± 0.3% | 10675.81 ± 0.5% | 9.18 | 1.00 | 1.29 | 238.16 |
| other: a heading's start tag | 110 | 24721.07 ± 0.2% | 748.17 ± 0.1% | 37.12 ± 1.2% | 2624.37 ± 3.1% | 2009.13 ± 9.4% | 11.84 ± 0.5% | 107.11 ± 1.6% | 24736.78 ± 0.8% | 33.04 | 1.00 | 9.42 | 12.30 |
| other: a whole word | 217 | 31129.77 ± 2.9% | 608.33 ± 0.5% | 35.60 ± 1.1% | 28365.47 ± 0.4% | 53.91 ± 0.5% | 11.08 ± 0.2% | 62.22 ± 0.5% | 31197.56 ± 1.0% | 51.17 | 1.00 | 1.10 | 577.40 |
| other: a line's first word, second text | 3716 | 3040.10 ± 2.6% | 597.90 ± 0.3% | 38.55 ± 0.5% | 2393.07 ± 2.8% | 71.02 ± 4.0% | refused | refused | 3027.70 ± 1.5% | 5.08 | 1.00 | 1.27 | 42.80 |
| other: fourteen octets before an x | 87 | 34881.09 ± 6.3% | 262.26 ± 1.4% | 9.54 ± 0.2% | 3460.79 ± 0.2% | 11.52 ± 2.1% | differs | 21.93 ± 1.7% | 34631.04 ± 0.6% | 133.00 | 1.01 | 10.08 | 3027.77 |
| other: a Greek word | 21815 | 566.09 ± 6.3% | 434.42 ± 0.2% | 46.38 ± 0.4% | 305.58 ± 0.4% | 56.92 ± 13.0% | differs | refused | 566.44 ± 0.4% | 1.30 | 1.00 | 1.85 | 9.94 |

## Match short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 32862 | 31.33 ± 2.4% | 31.24 ± 0.2% | 1.15 ± 0.3% | 19.72 ± 1.9% | 2.69 ± 0.3% | differs | 4.01 ± 3.4% | 31.27 ± 1.2% | 1.00 | 1.00 | 1.59 | 11.67 |
| a UUID | 32895 | 27.82 ± 0.3% | 27.50 ± 0.7% | 0.92 ± 6.6% | 15.10 ± 5.8% | 3.06 ± 2.1% | 0.54 ± 0.3% | 3.78 ± 0.1% | 27.65 ± 1.0% | 1.01 | 1.01 | 1.84 | 9.09 |
| an IPv4 address | 33176 | 40.32 ± 4.6% | 40.16 ± 2.2% | 2.48 ± 0.6% | 28.39 ± 0.2% | 6.96 ± 10.2% | differs | 4.29 ± 0.7% | 40.23 ± 0.8% | 1.00 | 1.00 | 1.42 | 5.79 |
| a date and time | 32954 | 37.80 ± 1.0% | 38.20 ± 0.3% | 1.89 ± 0.7% | 21.62 ± 0.2% | 8.23 ± 1.9% | 0.95 ± 0.2% | 7.86 ± 1.7% | 38.05 ± 0.9% | 0.99 | 0.99 | 1.75 | 4.59 |
| a field path | 32606 | 34.12 ± 1.4% | 34.16 ± 0.4% | 1.24 ± 25.1% | 22.91 ± 0.2% | 3.56 ± 2.4% | differs | 2.97 ± 1.1% | 34.00 ± 1.6% | 1.00 | 1.00 | 1.49 | 9.59 |

## Capture groups of short texts, millions of texts a second

| Pattern | Texts that match | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| a date and time, six groups | 32995 | 11.16 ± 2.1% | 11.10 ± 0.1% | 11.15 ± 0.5% | 13.73 ± 0.4% | 5.88 ± 2.2% | 0.79 ± 0.7% | none | 11.15 ± 0.5% | 1.01 | 1.00 | 0.81 | 1.90 |

## Compile, thousands of patterns a second

| Pattern | Octets | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| an email address | 48 | 267.68 ± 0.7% | 267.43 ± 5.4% | 310.39 ± 10.0% | 103.09 ± 1.1% | 246.64 ± 15.2% | 754.88 ± 1.7% | 4959.55 ± 0.6% | 267.15 ± 1.0% | 1.00 | 1.00 | 2.60 | 1.09 |
| a UUID | 62 | 179.34 ± 0.3% | 179.45 ± 0.3% | 198.84 ± 2.1% | 57.92 ± 1.6% | 118.65 ± 1.9% | 272.88 ± 1.3% | 5580.54 ± 0.3% | 179.47 ± 0.4% | 1.00 | 1.00 | 3.10 | 1.51 |
| an IPv4 address | 29 | 476.75 ± 0.1% | 475.62 ± 0.5% | 634.40 ± 0.4% | 87.51 ± 1.3% | 149.57 ± 2.0% | 447.56 ± 2.1% | 8930.56 ± 1.7% | 477.39 ± 0.4% | 1.00 | 1.00 | 5.45 | 3.19 |
| a date and time | 56 | 338.47 ± 1.4% | 338.38 ± 10.2% | 409.68 ± 0.6% | 85.49 ± 9.4% | 161.77 ± 2.0% | 508.60 ± 3.6% | 5760.51 ± 0.3% | 338.71 ± 0.2% | 1.00 | 1.00 | 3.96 | 2.09 |
| a field path | 39 | 276.10 ± 0.6% | 276.99 ± 0.7% | 324.30 ± 0.2% | 96.17 ± 1.9% | 230.19 ± 6.8% | 798.08 ± 6.6% | 6097.21 ± 1.1% | 276.48 ± 3.4% | 1.00 | 1.00 | 2.87 | 1.20 |
| literal: a word | 7 | 726.97 ± 11.5% | 789.57 ± 0.5% | 1324.82 ± 0.2% | 653.25 ± 1.5% | 785.13 ± 3.5% | 1693.74 ± 0.7% | 34728.62 ± 22.7% | 730.91 ± 0.8% | 0.92 | 0.99 | 1.11 | 0.93 |
| literal: a word that is not there | 8 | 703.72 ± 0.4% | 762.61 ± 0.3% | 1241.27 ± 0.4% | 596.36 ± 0.9% | 739.97 ± 4.6% | 1559.82 ± 4.6% | 34086.43 ± 13.4% | 704.63 ± 12.0% | 0.92 | 1.00 | 1.18 | 0.95 |
| literal: one of four words | 26 | 275.88 ± 1.1% | 439.65 ± 0.7% | 569.68 ± 0.3% | 53.35 ± 0.5% | 292.61 ± 1.4% | 613.04 ± 1.1% | 21094.44 ± 1.9% | 275.07 ± 0.8% | 0.63 | 1.00 | 5.17 | 0.94 |
| literal: a word in any case | 11 | 514.27 ± 0.7% | 547.62 ± 0.4% | 773.92 ± 0.4% | 18.94 ± 1.0% | 835.60 ± 1.5% | refused | 27943.28 ± 3.2% | 514.82 ± 1.1% | 0.94 | 1.00 | 27.16 | 0.62 |
| literal: an href attribute | 12 | 393.06 ± 1.8% | 409.79 ± 0.6% | 530.27 ± 0.2% | 49.02 ± 0.8% | 563.76 ± 0.9% | 1332.37 ± 0.9% | 24267.65 ± 3.6% | 393.56 ± 0.6% | 0.96 | 1.00 | 8.02 | 0.70 |
| literal: a word, second text | 10 | 650.05 ± 1.3% | 711.71 ± 0.5% | 1117.71 ± 1.2% | 536.62 ± 0.6% | 645.82 ± 2.8% | 1396.80 ± 0.6% | 32471.16 ± 0.8% | 649.46 ± 0.8% | 0.91 | 1.00 | 1.21 | 1.01 |
| class: two capitalized words | 23 | 505.35 ± 1.4% | 546.69 ± 1.5% | 744.00 ± 3.0% | 122.66 ± 0.6% | 588.63 ± 13.9% | 1309.41 ± 0.8% | 8159.02 ± 0.9% | 503.50 ± 1.4% | 0.92 | 1.00 | 4.12 | 0.86 |
| class: a word that ends in ing | 9 | 646.56 ± 0.4% | 740.19 ± 11.1% | 1182.30 ± 0.6% | 150.47 ± 1.7% | 860.36 ± 7.9% | 1902.59 ± 1.4% | 19412.14 ± 23.2% | 645.93 ± 0.2% | 0.87 | 1.00 | 4.30 | 0.75 |
| class: a word in capitals | 16 | 580.92 ± 16.2% | 636.10 ± 1.0% | 937.73 ± 0.5% | 156.30 ± 1.9% | 890.67 ± 3.4% | 1796.39 ± 0.6% | 10651.23 ± 26.5% | 585.70 ± 0.6% | 0.91 | 0.99 | 3.72 | 0.65 |
| class: a number | 6 | 744.28 ± 6.1% | 831.51 ± 1.5% | 1421.74 ± 0.7% | 46.91 ± 1.3% | 1628.07 ± 3.7% | 3119.07 ± 2.5% | 25936.22 ± 0.3% | 745.97 ± 0.3% | 0.90 | 1.00 | 15.87 | 0.46 |
| class: two capitalized words, second text | 23 | 505.79 ± 1.1% | 542.09 ± 1.3% | 743.31 ± 1.1% | 122.48 ± 1.0% | 593.70 ± 22.1% | 1350.68 ± 0.7% | 8145.89 ± 0.7% | 505.72 ± 1.3% | 0.93 | 1.00 | 4.13 | 0.85 |
| other: a word between two words | 13 | 611.15 ± 0.4% | 638.56 ± 0.3% | 954.20 ± 0.7% | 158.86 ± 0.9% | 577.20 ± 12.2% | 1421.79 ± 0.7% | 18019.40 ± 0.3% | 612.05 ± 0.2% | 0.96 | 1.00 | 3.85 | 1.06 |
| other: a number before a unit, second text | 15 | 474.38 ± 0.2% | 534.74 ± 1.5% | 743.67 ± 0.3% | 44.24 ± 0.4% | 714.51 ± 2.7% | 1589.80 ± 0.1% | 17974.65 ± 0.4% | 474.16 ± 12.9% | 0.89 | 1.00 | 10.72 | 0.66 |
| other: a heading's start tag | 13 | 403.96 ± 0.2% | 415.06 ± 0.7% | 531.57 ± 0.4% | 48.62 ± 0.4% | 700.06 ± 18.6% | 1445.42 ± 0.6% | 20556.98 ± 0.5% | 403.61 ± 11.6% | 0.97 | 1.00 | 8.31 | 0.58 |
| other: a whole word | 11 | 646.01 ± 0.4% | 691.45 ± 0.2% | 1050.09 ± 0.5% | 143.04 ± 1.3% | 677.00 ± 7.0% | 1423.14 ± 0.8% | 32131.62 ± 0.4% | 648.11 ± 0.5% | 0.93 | 1.00 | 4.52 | 0.95 |
| other: a line's first word, second text | 17 | 593.02 ± 3.8% | 645.41 ± 0.3% | 963.29 ± 0.4% | 148.82 ± 0.6% | 792.22 ± 8.5% | refused | refused | 595.84 ± 0.6% | 0.92 | 1.00 | 3.98 | 0.75 |
| other: fourteen octets before an x | 16 | 112.15 ± 0.4% | 160.24 ± 1.3% | 181.77 ± 0.6% | 18.19 ± 0.3% | 518.53 ± 3.6% | 621.50 ± 0.7% | 15730.81 ± 0.6% | 111.83 ± 1.5% | 0.70 | 1.00 | 6.16 | 0.22 |
| other: a Greek word | 8 | 506.08 ± 0.7% | 689.86 ± 0.3% | 1087.88 ± 0.6% | 63.20 ± 1.2% | 1605.21 ± 5.2% | 3037.52 ± 0.8% | refused | 506.57 ± 0.1% | 0.73 | 1.00 | 8.01 | 0.32 |

rebar's benchmarks, at commit 463d00f31887e84c38467805b9e3122c314b9521: each one whose engines name Go's regexp or RE2 and whose model this benchmark runs. rebar's author chose their patterns and haystacks. The curated set's are tuned: design §8 part 22n tuned stdx on them. The other benchmarks' are not: no change to stdx was judged on their speed, and one, a mode of bytes, was made for one of their answers. A candidate's answer is held to the count rebar's definition gives its engine: Go's regexp's, Rust's crate's, and RE2's for stdx, which runs in bytes where the benchmark leaves `unicode` off, as Rust's crate does. A candidate that refuses a pattern or answers otherwise is named so and not timed. zig-regex and mvzr are not timed on them: the tables above time them at a hundredth to a four-thousandth of stdx's speed, and the haystacks hold up to 40 MB.

## Held-out search, rebar's curated set, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 01-literal/sherlock-en | 513 | 53775.58 ± 0.6% | not timed | not timed | 33831.95 ± 0.8% | 2935.69 ± 13.7% | not timed | not timed | 53867.36 ± 0.9% | | 1.00 | 1.59 | 18.32 |
| 01-literal/sherlock-casei-en | 522 | 44737.05 ± 0.3% | not timed | not timed | 9018.52 ± 11.4% | 34.03 ± 20.5% | not timed | not timed | 44709.54 ± 0.6% | | 1.00 | 4.96 | 1314.81 |
| 01-literal/sherlock-ru | 724 | 55893.28 ± 0.7% | not timed | not timed | 33998.75 ± 1.1% | 1289.72 ± 4.9% | not timed | not timed | 55927.73 ± 0.4% | | 1.00 | 1.64 | 43.34 |
| 01-literal/sherlock-casei-ru | 746 | 12092.50 ± 1.7% | not timed | not timed | 7818.96 ± 11.2% | 37.42 ± 4.1% | not timed | not timed | 12143.68 ± 0.6% | | 1.00 | 1.55 | 323.13 |
| 01-literal/sherlock-zh | 30 | 58723.50 ± 0.6% | not timed | not timed | 42984.93 ± 0.8% | 1667.96 ± 5.0% | not timed | not timed | 58840.32 ± 0.5% | | 1.00 | 1.37 | 35.21 |
| 02-literal-alternate/sherlock-en | 714 | 14038.23 ± 0.3% | not timed | not timed | 10911.43 ± 0.2% | 19.07 ± 2.1% | not timed | not timed | 14071.19 ± 0.2% | | 1.00 | 1.29 | 736.14 |
| 02-literal-alternate/sherlock-casei-en | 725 | 5066.92 ± 5.9% | not timed | not timed | 2312.60 ± 0.6% | 12.21 ± 4.9% | not timed | not timed | 5036.07 ± 5.1% | | 1.01 | 2.19 | 414.95 |
| 02-literal-alternate/sherlock-ru | 899 | 10636.43 ± 1.0% | not timed | not timed | 9783.63 ± 0.4% | 25.30 ± 0.7% | not timed | not timed | 10669.13 ± 0.8% | | 1.00 | 1.09 | 420.40 |
| 02-literal-alternate/sherlock-casei-ru | 971 | 2509.86 ± 3.3% | not timed | not timed | 1198.66 ± 0.6% | 10.58 ± 1.8% | not timed | not timed | 2506.27 ± 4.3% | | 1.00 | 2.09 | 237.18 |
| 02-literal-alternate/sherlock-zh | 207 | 19873.10 ± 0.8% | not timed | not timed | 12624.10 ± 0.3% | 35.40 ± 0.6% | not timed | not timed | 19987.28 ± 0.3% | | 0.99 | 1.57 | 561.33 |
| 03-date/ascii | 111817 | 143.57 ± 1.5% | not timed | not timed | 100.30 ± 0.6% | 0.23 ± 3.0% | not timed | not timed | 144.32 ± 1.2% | | 0.99 | 1.43 | 622.64 |
| 04-ruff-noqa/real | 84 | 505.96 ± 2.2% | not timed | not timed | 511.58 ± 1.2% | 20.69 ± 1.3% | not timed | not timed | 506.31 ± 0.5% | | 1.00 | 0.99 | 24.45 |
| 04-ruff-noqa/tweaked | 44 | 914.60 ± 0.6% | not timed | not timed | 504.59 ± 0.2% | 367.97 ± 0.3% | not timed | not timed | 914.52 ± 0.1% | | 1.00 | 1.81 | 2.49 |
| 05-lexer-veryl/single | 124800 | 5.21 ± 4.2% | not timed | not timed | 5.66 ± 1.5% | 0.26 ± 4.5% | not timed | not timed | 5.13 ± 3.6% | | 1.02 | 0.92 | 20.25 |
| 06-cloud-flare-redos/original | 107 | 458.35 ± 0.3% | not timed | not timed | 227.53 ± 1.1% | 25.60 ± 0.8% | not timed | not timed | 458.51 ± 0.8% | | 1.00 | 2.01 | 17.91 |
| 06-cloud-flare-redos/simplified-short | 102 | 448.13 ± 0.3% | not timed | not timed | 235.04 ± 0.7% | 27.46 ± 0.6% | not timed | not timed | 458.05 ± 0.6% | | 0.98 | 1.91 | 16.32 |
| 06-cloud-flare-redos/simplified-long | 10000 | 583.72 ± 0.3% | not timed | not timed | 259.29 ± 0.5% | 29.86 ± 0.5% | not timed | not timed | 584.22 ± 0.2% | | 1.00 | 2.25 | 19.55 |
| 07-unicode-character-data/parse-line | 558784 | 259.15 ± 2.5% | not timed | not timed | 206.89 ± 0.1% | 46.57 ± 40.2% | not timed | not timed | 260.55 ± 2.2% | | 0.99 | 1.25 | 5.56 |
| 08-words/all-english | 56691 | 131.17 ± 0.7% | not timed | not timed | 82.37 ± 1.4% | 13.07 ± 13.8% | not timed | not timed | 127.68 ± 0.9% | | 1.03 | 1.59 | 10.03 |
| 08-words/long-english | 839 | 619.44 ± 1.3% | not timed | not timed | 584.22 ± 0.3% | 34.84 ± 2.4% | not timed | not timed | 619.33 ± 0.7% | | 1.00 | 1.06 | 17.78 |
| 09-aws-keys/full | 0 | 1085.49 ± 1.0% | not timed | not timed | 563.42 ± 6.8% | 66.42 ± 3.1% | not timed | not timed | 1084.90 ± 0.4% | | 1.00 | 1.93 | 16.34 |
| 09-aws-keys/quick | 0 | 1218.18 ± 0.2% | not timed | not timed | 956.23 ± 1.0% | 404.94 ± 0.5% | not timed | not timed | 1218.73 ± 0.6% | | 1.00 | 1.27 | 3.01 |
| 10-bounded-repeat/letters-en | 1833 | 680.00 ± 1.0% | not timed | not timed | 555.16 ± 0.6% | 22.70 ± 0.6% | not timed | not timed | 680.43 ± 1.0% | | 1.00 | 1.22 | 29.95 |
| 10-bounded-repeat/letters-ru | 3475 | 522.13 ± 0.8% | not timed | not timed | 480.19 ± 5.8% | 24.17 ± 24.2% | not timed | not timed | 521.61 ± 2.9% | | 1.00 | 1.09 | 21.60 |
| 10-bounded-repeat/context | 53 | 111.48 ± 1.7% | not timed | not timed | 70.79 ± 0.8% | 22.55 ± 0.5% | not timed | not timed | 112.40 ± 2.9% | | 0.99 | 1.57 | 4.94 |
| 10-bounded-repeat/capitals | 11 | 639.14 ± 9.9% | not timed | not timed | 603.87 ± 1.7% | 39.64 ± 2.5% | not timed | not timed | 640.49 ± 8.1% | | 1.00 | 1.06 | 16.12 |
| 11-unstructured-to-json/extract | 600 | 73.77 ± 3.9% | not timed | not timed | 81.31 ± 1.2% | 49.74 ± 0.6% | not timed | not timed | 75.37 ± 4.6% | | 0.98 | 0.91 | 1.48 |
| 12-dictionary/single | 1 | 511.59 ± 1.3% | not timed | not timed | 481.20 ± 0.1% | 0.39 ± 4.1% | not timed | not timed | 509.10 ± 1.4% | | 1.00 | 1.06 | 1315.32 |
| 14-quadratic/1x | 100 | 27.96 ± 1.4% | not timed | not timed | 12.14 ± 0.5% | 0.98 ± 1.6% | not timed | not timed | 27.96 ± 0.6% | | 1.00 | 2.30 | 28.54 |
| 14-quadratic/2x | 200 | 25.12 ± 1.0% | not timed | not timed | 6.12 ± 0.2% | 0.53 ± 0.9% | not timed | not timed | 25.09 ± 1.0% | | 1.00 | 4.10 | 47.24 |
| 14-quadratic/10x | 1000 | 14.86 ± 0.9% | not timed | not timed | 1.22 ± 0.1% | 0.11 ± 2.1% | not timed | not timed | 14.93 ± 1.1% | | 0.99 | 12.22 | 129.67 |

## Held-out compile, rebar's curated set, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 03-date/compile-ascii | 5 | 1.27 ± 1.2% | not timed | not timed | 0.47 ± 1.0% | 0.64 ± 8.3% | not timed | not timed | 1.25 ± 2.7% | | 1.01 | 2.67 | 1.97 |
| 04-ruff-noqa/compile-real | 1 | 129.98 ± 1.3% | not timed | not timed | 17.31 ± 0.5% | 168.32 ± 6.4% | not timed | not timed | 129.37 ± 0.7% | | 1.00 | 7.51 | 0.77 |
| 05-lexer-veryl/compile-single | 1 | 15.85 ± 1.6% | not timed | not timed | 3.00 ± 0.5% | 7.69 ± 2.3% | not timed | not timed | 15.68 ± 0.3% | | 1.01 | 5.29 | 2.06 |
| 07-unicode-character-data/compile | 1 | 128.76 ± 1.5% | not timed | not timed | 30.08 ± 0.5% | 44.17 ± 3.2% | not timed | not timed | 128.10 ± 0.6% | | 1.01 | 4.28 | 2.91 |
| 09-aws-keys/compile-full | 1 | 55.72 ± 1.2% | not timed | not timed | 9.87 ± 0.8% | 27.89 ± 1.4% | not timed | not timed | 55.85 ± 0.7% | | 1.00 | 5.64 | 2.00 |
| 09-aws-keys/compile-quick | 1 | 204.50 ± 1.2% | not timed | not timed | 57.65 ± 1.2% | 156.43 ± 3.5% | not timed | not timed | 203.86 ± 1.1% | | 1.00 | 3.55 | 1.31 |
| 10-bounded-repeat/compile-context | 1 | 60.13 ± 0.9% | not timed | not timed | 14.56 ± 6.5% | 19.88 ± 19.8% | not timed | not timed | 60.61 ± 0.8% | | 0.99 | 4.13 | 3.03 |
| 10-bounded-repeat/compile-capitals | 1 | 89.56 ± 0.8% | not timed | not timed | 10.52 ± 0.4% | 29.18 ± 1.9% | not timed | not timed | 89.51 ± 1.2% | | 1.00 | 8.51 | 3.07 |
| 11-unstructured-to-json/compile | 1 | 197.47 ± 0.9% | not timed | not timed | 47.94 ± 0.7% | 80.02 ± 2.1% | not timed | not timed | 197.80 ± 5.1% | | 1.00 | 4.12 | 2.47 |
| 12-dictionary/compile-single | 1 | 0.34 ± 1.2% | not timed | not timed | 0.09 ± 70.9% | 0.10 ± 23.8% | not timed | not timed | 0.34 ± 2.6% | | 0.99 | 3.99 | 3.28 |

## Search, rebar's other benchmarks, MB/s

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| captures/contiguous-letters | 81494 | 7.28 ± 2.3% | not timed | not timed | 7.07 ± 0.4% | 0.62 ± 18.0% | not timed | not timed | 7.27 ± 4.5% | | 1.00 | 1.03 | 11.76 |
| dictionary/search/english-10 | 690 | 370.15 ± 5.9% | not timed | not timed | 153.21 ± 2.0% | 0.01 ± 0.4% | not timed | not timed | 370.76 ± 6.4% | | 1.00 | 2.42 | 53887.01 |
| dictionary/search/english-15 | 15 | 511.74 ± 1.3% | not timed | not timed | 480.42 ± 0.1% | 0.35 ± 1.3% | not timed | not timed | 512.62 ± 1.6% | | 1.00 | 1.07 | 1460.30 |
| folly/awyer-inn-busted | 1 | 24122.43 ± 1.1% | not timed | not timed | 124.17 ± 0.8% | 48.18 ± 0.6% | not timed | not timed | 24126.32 ± 0.3% | | 1.00 | 194.28 | 500.63 |
| folly/literal-never-match-rare | 0 | 67657.61 ± 1.0% | not timed | not timed | 46340.60 ± 1.0% | 69268.13 ± 0.6% | not timed | not timed | 67634.28 ± 0.4% | | 1.00 | 1.46 | 0.98 |
| folly/literal-never-match-frequent | 0 | 52759.47 ± 2.3% | not timed | not timed | 46056.31 ± 0.4% | 2584.49 ± 0.8% | not timed | not timed | 53201.00 ± 1.3% | | 0.99 | 1.15 | 20.41 |
| folly/literal-never-match-tricksy | 1 | 26495.69 ± 0.8% | not timed | not timed | 6151.96 ± 0.4% | 1720.96 ± 0.3% | not timed | not timed | 26525.57 ± 0.7% | | 1.00 | 4.31 | 15.40 |
| grep/every-line | 239963 | 1407.05 ± 0.5% | not timed | not timed | 967.99 ± 0.5% | 377.11 ± 20.2% | not timed | not timed | 1406.50 ± 1.5% | | 1.00 | 1.45 | 3.73 |
| grep/long-words-ascii | 5073 | 555.68 ± 0.3% | not timed | not timed | 497.49 ± 0.3% | 50.50 ± 19.0% | not timed | not timed | 555.65 ± 0.2% | | 1.00 | 1.12 | 11.00 |
| imported/leipzig/twain | 811 | 57647.60 ± 1.8% | not timed | not timed | 43612.02 ± 0.6% | 13017.32 ± 10.3% | not timed | not timed | 58408.86 ± 1.4% | | 0.99 | 1.32 | 4.43 |
| imported/leipzig/twain-insensitive | 965 | 16314.00 ± 1.0% | not timed | not timed | 13461.82 ± 0.8% | 44.52 ± 0.7% | not timed | not timed | 16388.65 ± 1.1% | | 1.00 | 1.21 | 366.46 |
| imported/leipzig/shing | 1540 | 29905.24 ± 1.6% | not timed | not timed | 22207.16 ± 8.3% | 38.03 ± 3.9% | not timed | not timed | 29785.64 ± 1.5% | | 1.00 | 1.35 | 786.45 |
| imported/leipzig/huck-saw | 262 | 24894.18 ± 0.5% | not timed | not timed | 18715.46 ± 0.6% | 35.69 ± 4.1% | not timed | not timed | 24948.20 ± 0.4% | | 1.00 | 1.33 | 697.50 |
| imported/leipzig/word-ending-nn | 262 | 609.58 ± 0.1% | not timed | not timed | 603.85 ± 0.4% | 27.57 ± 2.2% | not timed | not timed | 609.76 ± 0.5% | | 1.00 | 1.01 | 22.11 |
| imported/leipzig/certain-long-strings-ending-x | 4094 | 11236.46 ± 3.2% | not timed | not timed | 3929.46 ± 4.3% | 12.26 ± 1.0% | not timed | not timed | 11233.67 ± 0.2% | | 1.00 | 2.86 | 916.42 |
| imported/leipzig/tom-sawyer-huckle-finn | 2598 | 21280.33 ± 1.8% | not timed | not timed | 17618.70 ± 1.0% | 19.32 ± 3.1% | not timed | not timed | 21266.80 ± 23.7% | | 1.00 | 1.21 | 1101.62 |
| imported/leipzig/tom-sawyer-huckle-fin-insensitive | 4152 | 5471.06 ± 0.6% | not timed | not timed | 790.47 ± 1.0% | 12.15 ± 3.8% | not timed | not timed | 5497.76 ± 0.3% | | 1.00 | 6.92 | 450.31 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-short | 2598 | 17953.91 ± 0.2% | not timed | not timed | 601.84 ± 0.6% | 12.36 ± 1.1% | not timed | not timed | 18000.37 ± 2.5% | | 1.00 | 29.83 | 1453.12 |
| imported/leipzig/tom-sawyer-huckle-fin-prefix-long | 1976 | 16938.59 ± 1.3% | not timed | not timed | 602.76 ± 0.3% | 10.50 ± 0.4% | not timed | not timed | 16998.29 ± 0.6% | | 1.00 | 28.10 | 1612.54 |
| imported/leipzig/tom-river | 2 | 12815.61 ± 1.8% | not timed | not timed | 13321.22 ± 3.1% | 34.22 ± 4.3% | not timed | not timed | 12920.33 ± 0.6% | | 0.99 | 0.96 | 374.47 |
| imported/leipzig/ing | 78424 | 597.06 ± 1.1% | not timed | not timed | 561.08 ± 0.2% | 30.70 ± 3.1% | not timed | not timed | 589.81 ± 0.6% | | 1.01 | 1.06 | 19.45 |
| imported/leipzig/ing-whitespace | 55248 | 1900.57 ± 3.8% | not timed | not timed | 2137.66 ± 4.0% | 22.58 ± 2.1% | not timed | not timed | 1874.30 ± 0.5% | | 1.01 | 0.89 | 84.15 |
| imported/leipzig/awyer-inn | 209 | 10922.48 ± 0.2% | not timed | not timed | 13744.34 ± 1.2% | 25.06 ± 0.2% | not timed | not timed | 10907.27 ± 0.6% | | 1.00 | 0.79 | 435.85 |
| imported/leipzig/quotes-bounded | 8886 | 2303.25 ± 0.5% | not timed | not timed | 3290.73 ± 0.2% | 39.59 ± 5.3% | not timed | not timed | 2303.66 ± 0.0% | | 1.00 | 0.70 | 58.18 |
| imported/leipzig/non-ascii-alternate | 2 | 40623.91 ± 0.9% | not timed | not timed | 19558.55 ± 10.6% | 56.13 ± 5.0% | not timed | not timed | 40657.44 ± 0.9% | | 1.00 | 2.08 | 723.75 |
| imported/leipzig/math-symbols | 69 | 2433.73 ± 0.1% | not timed | not timed | 604.31 ± 0.2% | 39.07 ± 3.1% | not timed | not timed | 2429.39 ± 1.8% | | 1.00 | 4.03 | 62.29 |
| imported/leipzig/bounded-strings-ending-z | 0 | 610.10 ± 2.2% | not timed | not timed | 604.47 ± 0.1% | 25.73 ± 0.3% | not timed | not timed | 609.68 ± 0.1% | | 1.00 | 1.01 | 23.71 |
| imported/lh3lh3-reb/uri | 17549 | 982.94 ± 0.4% | not timed | not timed | 1131.86 ± 4.2% | 30.05 ± 3.0% | not timed | not timed | 980.60 ± 0.7% | | 1.00 | 0.87 | 32.71 |
| imported/lh3lh3-reb/email | 15057 | 1494.30 ± 0.3% | not timed | not timed | 1131.89 ± 0.9% | 33.11 ± 3.2% | not timed | not timed | 1485.71 ± 0.2% | | 1.01 | 1.32 | 45.13 |
| imported/lh3lh3-reb/date | 668 | 1202.50 ± 0.9% | not timed | not timed | 1016.23 ± 0.7% | 53.40 ± 5.3% | not timed | not timed | 1199.12 ± 0.6% | | 1.00 | 1.18 | 22.52 |
| imported/lh3lh3-reb/uri-or-email | 32539 | 756.63 ± 0.5% | not timed | not timed | 443.22 ± 0.0% | 16.24 ± 1.6% | not timed | not timed | 754.81 ± 1.4% | | 1.00 | 1.71 | 46.59 |
| imported/mariomka/email | 92 | 39569.66 ± 1.9% | not timed | not timed | 59594.73 ± 1.0% | 35.84 ± 0.7% | not timed | not timed | 39332.65 ± 1.3% | | 1.01 | 0.66 | 1104.18 |
| imported/mariomka/uri | 5301 | 6354.85 ± 1.8% | not timed | not timed | 7889.52 ± 0.7% | 35.86 ± 7.1% | not timed | not timed | 6377.93 ± 1.2% | | 1.00 | 0.81 | 177.23 |
| imported/mariomka/ip | 5 | 2539.49 ± 2.9% | not timed | not timed | 2324.57 ± 2.1% | 23.10 ± 0.5% | not timed | not timed | 2540.61 ± 2.6% | | 1.00 | 1.09 | 109.94 |
| imported/rsc/no-exponential | 0 | 876.36 ± 1.2% | not timed | not timed | 420.83 ± 0.4% | 25.75 ± 0.6% | not timed | not timed | 845.55 ± 0.5% | | 1.04 | 2.08 | 34.04 |
| imported/rsc/literal | 1 | 2691.72 ± 5.8% | not timed | not timed | 2174.64 ± 0.7% | 238.42 ± 13.1% | not timed | not timed | 2699.45 ± 3.5% | | 1.00 | 1.24 | 11.29 |
| imported/rsc/not-literal | 2 | 1061.95 ± 3.5% | not timed | not timed | 825.56 ± 0.3% | 54.47 ± 9.6% | not timed | not timed | 1063.86 ± 0.5% | | 1.00 | 1.29 | 19.50 |
| imported/rsc/match-class | 1 | 2029.31 ± 1.3% | not timed | not timed | 1813.13 ± 0.7% | 67.99 ± 7.1% | not timed | not timed | 2024.58 ± 47.4% | | 1.00 | 1.12 | 29.85 |
| imported/rsc/match-class-in-range | 1 | 2018.59 ± 0.6% | not timed | not timed | 3353.76 ± 1.6% | 70.35 ± 7.5% | not timed | not timed | 2011.63 ± 1.2% | | 1.00 | 0.60 | 28.69 |
| imported/rsc/match-class-unicode | 1 | 572.41 ± 0.3% | not timed | not timed | 521.28 ± 0.2% | 83.01 ± 1.1% | not timed | not timed | 572.44 ± 0.5% | | 1.00 | 1.10 | 6.90 |
| imported/rsc/anchored-literal-short-non-match | 0 | 1611.34 ± 0.5% | not timed | not timed | 1129.26 ± 1.0% | 343.36 ± 1.2% | not timed | not timed | 1613.63 ± 0.3% | | 1.00 | 1.43 | 4.69 |
| imported/rsc/anchored-literal-long-non-match | 0 | 24111.09 ± 4.1% | not timed | not timed | 17002.90 ± 0.3% | 5155.27 ± 2.0% | not timed | not timed | 24190.02 ± 41.9% | | 1.00 | 1.42 | 4.68 |
| imported/rsc/anchored-literal-short-match | 4 | 833.97 ± 2.8% | not timed | not timed | 549.23 ± 0.8% | 107.78 ± 7.3% | not timed | not timed | 832.82 ± 8.2% | | 1.00 | 1.52 | 7.74 |
| imported/rsc/anchored-literal-long-match | 4 | 12444.64 ± 2.3% | not timed | not timed | 8178.64 ± 0.4% | 1639.40 ± 26.1% | not timed | not timed | 12516.78 ± 3.0% | | 0.99 | 1.52 | 7.59 |
| imported/rsc/one-pass-short | 17 | 528.12 ± 14.8% | not timed | not timed | 259.15 ± 0.5% | 39.25 ± 14.3% | not timed | not timed | 513.21 ± 10.2% | | 1.03 | 2.04 | 13.46 |
| imported/rsc/one-pass-short-not | 17 | 326.58 ± 9.7% | not timed | not timed | 271.17 ± 1.8% | 35.11 ± 11.5% | not timed | not timed | 319.98 ± 22.7% | | 1.02 | 1.20 | 9.30 |
| imported/rsc/one-pass-long-prefix | 26 | 450.89 ± 5.7% | not timed | not timed | 316.12 ± 0.3% | 127.65 ± 14.1% | not timed | not timed | 454.80 ± 16.3% | | 0.99 | 1.43 | 3.53 |
| imported/rsc/one-pass-long-prefix-not | 26 | 427.18 ± 2.2% | not timed | not timed | 316.61 ± 0.3% | 84.36 ± 12.5% | not timed | not timed | 462.56 ± 2.0% | | 0.92 | 1.35 | 5.06 |
| imported/rsc/long-needle1 | 31 | 68917.42 ± 18.5% | not timed | not timed | 45890.11 ± 0.1% | 4.18 ± 1.0% | not timed | not timed | 68903.76 ± 0.3% | | 1.00 | 1.50 | 16481.00 |
| imported/rsc/long-needle2 | 31 | 68780.32 ± 30.8% | not timed | not timed | 227.49 ± 0.3% | 4.18 ± 28.5% | not timed | not timed | 68795.39 ± 0.6% | | 1.00 | 302.34 | 16470.49 |
| imported/rsc/easy0-32 | 26 | 1886.10 ± 2.3% | not timed | not timed | 1911.77 ± 1.7% | 159.40 ± 15.6% | not timed | not timed | 1878.38 ± 2.3% | | 1.00 | 0.99 | 11.83 |
| imported/rsc/easy0-1k | 26 | 21071.16 ± 1.5% | not timed | not timed | 20612.96 ± 1.4% | 2621.92 ± 21.5% | not timed | not timed | 21355.48 ± 3.5% | | 0.99 | 1.02 | 8.04 |
| imported/rsc/easy0-32k | 26 | 65546.28 ± 2.2% | not timed | not timed | 43944.98 ± 0.3% | 26401.30 ± 32.1% | not timed | not timed | 65192.35 ± 0.4% | | 1.01 | 1.49 | 2.48 |
| imported/rsc/easy0-1mb | 26 | 74472.08 ± 1.0% | not timed | not timed | 45794.07 ± 0.4% | 68426.34 ± 0.4% | not timed | not timed | 74722.44 ± 1.5% | | 1.00 | 1.63 | 1.09 |
| imported/rsc/easy1-32 | 19 | 915.74 ± 6.6% | not timed | not timed | 765.95 ± 0.7% | 156.52 ± 7.4% | not timed | not timed | 911.45 ± 1.8% | | 1.00 | 1.20 | 5.85 |
| imported/rsc/easy1-1k | 19 | 18732.31 ± 2.0% | not timed | not timed | 15545.09 ± 0.8% | 2654.28 ± 14.4% | not timed | not timed | 18673.58 ± 2.7% | | 1.00 | 1.21 | 7.06 |
| imported/rsc/easy1-32k | 19 | 588492.17 ± 0.8% | not timed | not timed | 489889.33 ± 0.3% | 29168.96 ± 48.3% | not timed | not timed | 586024.94 ± 2.6% | | 1.00 | 1.20 | 20.18 |
| imported/rsc/easy1-1mb | 19 | 18818099.73 ± 1.3% | not timed | not timed | 15747579.48 ± 0.5% | 67366.31 ± 0.3% | not timed | not timed | 18783779.69 ± 0.8% | | 1.00 | 1.19 | 279.34 |
| imported/rsc/medium-32 | 27 | 848.94 ± 1.6% | not timed | not timed | 743.39 ± 0.2% | 81.80 ± 5.1% | not timed | not timed | 847.47 ± 6.3% | | 1.00 | 1.14 | 10.38 |
| imported/rsc/medium-1k | 27 | 15070.23 ± 0.3% | not timed | not timed | 13153.69 ± 0.5% | 82.24 ± 1.0% | not timed | not timed | 14732.16 ± 14.5% | | 1.02 | 1.15 | 183.24 |
| imported/rsc/medium-32k | 27 | 470995.51 ± 14.9% | not timed | not timed | 410639.77 ± 3.0% | 54.11 ± 3.4% | not timed | not timed | 472045.62 ± 4.2% | | 1.00 | 1.15 | 8705.11 |
| imported/rsc/medium-1mb | 27 | 15069498.92 ± 0.4% | not timed | not timed | 13118307.57 ± 9.4% | 54.54 ± 25.9% | not timed | not timed | 15059837.57 ± 0.4% | | 1.00 | 1.15 | 276282.05 |
| imported/rsc/hard-32 | 58 | 438.83 ± 1.5% | not timed | not timed | 393.16 ± 0.4% | 52.81 ± 7.1% | not timed | not timed | 435.02 ± 0.3% | | 1.01 | 1.12 | 8.31 |
| imported/rsc/hard-1k | 27 | 14678.54 ± 1.3% | not timed | not timed | 13027.41 ± 0.4% | 44.41 ± 0.8% | not timed | not timed | 14602.33 ± 1.9% | | 1.01 | 1.13 | 330.53 |
| imported/rsc/hard-32k | 27 | 459659.73 ± 0.6% | not timed | not timed | 403566.79 ± 9.2% | 32.92 ± 0.3% | not timed | not timed | 458216.18 ± 0.6% | | 1.00 | 1.14 | 13961.81 |
| imported/rsc/hard-1mb | 51 | 8937902.04 ± 0.4% | not timed | not timed | 7844171.34 ± 1.5% | 33.06 ± 0.5% | not timed | not timed | 8955895.72 ± 1.1% | | 1.00 | 1.14 | 270359.30 |
| imported/rsc/reallyhard0-32 | 58 | 285.63 ± 2.4% | not timed | not timed | 244.68 ± 0.5% | 52.07 ± 6.9% | not timed | not timed | 286.51 ± 0.2% | | 1.00 | 1.17 | 5.49 |
| imported/rsc/reallyhard0-1k | 27 | 592.16 ± 0.6% | not timed | not timed | 580.24 ± 0.4% | 44.52 ± 0.5% | not timed | not timed | 592.13 ± 0.2% | | 1.00 | 1.02 | 13.30 |
| imported/rsc/reallyhard0-32k | 27 | 608.06 ± 0.3% | not timed | not timed | 602.62 ± 0.1% | 32.75 ± 1.0% | not timed | not timed | 608.53 ± 0.1% | | 1.00 | 1.01 | 18.57 |
| imported/rsc/reallyhard0-1mb | 51 | 608.92 ± 1.0% | not timed | not timed | 603.47 ± 0.3% | 33.02 ± 0.7% | not timed | not timed | 608.75 ± 0.3% | | 1.00 | 1.01 | 18.44 |
| imported/rsc/reallyreallyhard0-32 | 47 | 335.55 ± 1.8% | not timed | not timed | 209.70 ± 1.3% | 65.09 ± 12.1% | not timed | not timed | 340.48 ± 1.9% | | 0.99 | 1.60 | 5.16 |
| imported/rsc/reallyreallyhard0-1k | 16 | 7862.40 ± 0.6% | not timed | not timed | 7730.30 ± 0.2% | 36.58 ± 0.4% | not timed | not timed | 7767.31 ± 1.3% | | 1.01 | 1.02 | 214.91 |
| imported/rsc/reallyreallyhard0-32k | 16 | 52152.51 ± 0.6% | not timed | not timed | 36789.86 ± 0.7% | 26.82 ± 1.3% | not timed | not timed | 51823.21 ± 0.2% | | 1.01 | 1.42 | 1944.81 |
| imported/rsc/reallyreallyhard0-1mb | 40 | 64080.43 ± 0.3% | not timed | not timed | 45543.02 ± 0.4% | 27.15 ± 0.2% | not timed | not timed | 64156.93 ± 8.6% | | 1.00 | 1.41 | 2360.14 |
| imported/rsc/reallyreallyreallyhard0-32 | 51 | 327.99 ± 1.6% | not timed | not timed | 216.29 ± 0.5% | 65.80 ± 23.3% | not timed | not timed | 328.75 ± 5.7% | | 1.00 | 1.52 | 4.98 |
| imported/rsc/reallyreallyreallyhard0-1k | 20 | 6242.87 ± 0.2% | not timed | not timed | 7491.62 ± 0.3% | 36.59 ± 9.9% | not timed | not timed | 6343.21 ± 0.2% | | 0.98 | 0.83 | 170.61 |
| imported/rsc/reallyreallyreallyhard0-32k | 20 | 48226.11 ± 0.2% | not timed | not timed | 37246.56 ± 0.3% | 26.92 ± 11.9% | not timed | not timed | 48004.90 ± 11.9% | | 1.00 | 1.29 | 1791.64 |
| imported/rsc/reallyreallyreallyhard0-1mb | 44 | 63715.05 ± 1.1% | not timed | not timed | 45437.19 ± 0.3% | 27.16 ± 0.3% | not timed | not timed | 64006.93 ± 0.3% | | 1.00 | 1.40 | 2346.04 |
| imported/sherlock/name-sherlock | 776 | 47166.14 ± 8.6% | not timed | not timed | 40077.50 ± 0.6% | 13473.72 ± 15.9% | not timed | not timed | 50986.86 ± 10.3% | | 0.93 | 1.18 | 3.50 |
| imported/sherlock/name-holmes | 2766 | 28876.55 ± 3.6% | not timed | not timed | 30128.04 ± 0.8% | 3937.85 ± 4.0% | not timed | not timed | 29313.09 ± 2.3% | | 0.99 | 0.96 | 7.33 |
| imported/sherlock/name-sherlock-holmes | 1365 | 51478.29 ± 9.1% | not timed | not timed | 40191.03 ± 1.5% | 10616.22 ± 28.4% | not timed | not timed | 51525.32 ± 1.8% | | 1.00 | 1.28 | 4.85 |
| imported/sherlock/name-sherlock-casei | 816 | 45912.59 ± 0.7% | not timed | not timed | 11596.64 ± 0.7% | 33.82 ± 1.2% | not timed | not timed | 45967.15 ± 0.7% | | 1.00 | 3.96 | 1357.73 |
| imported/sherlock/name-holmes-casei | 2802 | 23098.76 ± 1.6% | not timed | not timed | 7666.99 ± 0.1% | 44.46 ± 1.3% | not timed | not timed | 23145.21 ± 0.5% | | 1.00 | 3.01 | 519.49 |
| imported/sherlock/name-sherlock-holmes-casei | 1440 | 36775.99 ± 0.5% | not timed | not timed | 11188.58 ± 0.6% | 34.04 ± 1.7% | not timed | not timed | 36757.55 ± 2.4% | | 1.00 | 3.29 | 1080.48 |
| imported/sherlock/name-whitespace | 1461 | 27748.33 ± 1.2% | not timed | not timed | 27911.40 ± 0.7% | 8398.26 ± 18.5% | not timed | not timed | 27886.02 ± 1.2% | | 1.00 | 0.99 | 3.30 |
| imported/sherlock/name-alt1 | 1142 | 28810.58 ± 0.6% | not timed | not timed | 29577.03 ± 16.2% | 5641.15 ± 31.6% | not timed | not timed | 28846.27 ± 1.1% | | 1.00 | 0.97 | 5.11 |
| imported/sherlock/name-alt2 | 3542 | 17646.10 ± 0.4% | not timed | not timed | 10087.91 ± 0.0% | 35.61 ± 1.8% | not timed | not timed | 17659.48 ± 0.6% | | 1.00 | 1.75 | 495.54 |
| imported/sherlock/name-alt3 | 4507 | 11673.29 ± 0.5% | not timed | not timed | 9197.83 ± 0.5% | 11.07 ± 0.9% | not timed | not timed | 11738.84 ± 0.4% | | 0.99 | 1.27 | 1054.46 |
| imported/sherlock/name-alt3-casei | 4593 | 3539.29 ± 2.8% | not timed | not timed | 1309.32 ± 0.7% | 7.33 ± 0.5% | not timed | not timed | 3566.34 ± 2.0% | | 0.99 | 2.70 | 482.84 |
| imported/sherlock/name-alt4 | 3686 | 9879.77 ± 0.3% | not timed | not timed | 8028.18 ± 9.3% | 35.86 ± 2.3% | not timed | not timed | 9878.00 ± 2.7% | | 1.00 | 1.23 | 275.48 |
| imported/sherlock/name-alt4-casei | 4254 | 5390.68 ± 0.7% | not timed | not timed | 4463.07 ± 0.9% | 20.74 ± 1.2% | not timed | not timed | 5416.98 ± 1.1% | | 1.00 | 1.21 | 259.86 |
| imported/sherlock/name-alt5 | 4028 | 14709.85 ± 30.5% | not timed | not timed | 9675.77 ± 0.4% | 24.92 ± 1.8% | not timed | not timed | 14701.44 ± 3.3% | | 1.00 | 1.52 | 590.34 |
| imported/sherlock/name-alt5-casei | 4104 | 6942.88 ± 0.8% | not timed | not timed | 2982.81 ± 0.3% | 15.51 ± 1.2% | not timed | not timed | 6942.45 ± 0.9% | | 1.00 | 2.33 | 447.62 |
| imported/sherlock/no-match-uncommon | 0 | 65971.49 ± 3.3% | not timed | not timed | 57776.43 ± 0.4% | 56991.26 ± 1.6% | not timed | not timed | 66007.34 ± 0.8% | | 1.00 | 1.14 | 1.16 |
| imported/sherlock/no-match-common | 0 | 64274.77 ± 0.5% | not timed | not timed | 57815.96 ± 48.6% | 2134.98 ± 0.7% | not timed | not timed | 64237.42 ± 0.2% | | 1.00 | 1.11 | 30.11 |
| imported/sherlock/no-match-really-common | 0 | 50296.95 ± 1.0% | not timed | not timed | 49581.21 ± 16.2% | 2144.29 ± 1.7% | not timed | not timed | 50265.39 ± 9.6% | | 1.00 | 1.01 | 23.46 |
| imported/sherlock/the-lower | 21654 | 3299.88 ± 1.3% | not timed | not timed | 4581.98 ± 0.4% | 246.14 ± 18.6% | not timed | not timed | 3304.85 ± 1.0% | | 1.00 | 0.72 | 13.41 |
| imported/sherlock/the-upper | 2223 | 21998.61 ± 1.8% | not timed | not timed | 29060.52 ± 2.6% | 3067.41 ± 14.9% | not timed | not timed | 22001.87 ± 2.6% | | 1.00 | 0.76 | 7.17 |
| imported/sherlock/the-casei | 23961 | 2992.72 ± 0.5% | not timed | not timed | 1362.89 ± 0.4% | 39.87 ± 41.1% | not timed | not timed | 2970.00 ± 2.0% | | 1.01 | 2.20 | 75.06 |
| imported/sherlock/everything-greedy | 581881 | 272.37 ± 0.5% | not timed | not timed | 173.31 ± 0.4% | 30.68 ± 23.7% | not timed | not timed | 272.88 ± 0.8% | | 1.00 | 1.57 | 8.88 |
| imported/sherlock/everything-greedy-nl | 594933 | 510.81 ± 0.1% | not timed | not timed | 223.57 ± 3.3% | 34.31 ± 5.9% | not timed | not timed | 510.87 ± 2.2% | | 1.00 | 2.28 | 14.89 |
| imported/sherlock/letters | 447175 | 66.94 ± 17.0% | not timed | not timed | 33.42 ± 0.6% | 6.66 ± 54.8% | not timed | not timed | 67.21 ± 8.0% | | 1.00 | 2.00 | 10.05 |
| imported/sherlock/letters-upper | 14180 | 451.07 ± 0.9% | not timed | not timed | 368.56 ± 0.2% | 31.07 ± 1.1% | not timed | not timed | 450.97 ± 0.6% | | 1.00 | 1.22 | 14.52 |
| imported/sherlock/letters-lower | 432995 | 68.35 ± 1.0% | not timed | not timed | 34.21 ± 0.2% | 8.23 ± 15.7% | not timed | not timed | 68.75 ± 3.2% | | 0.99 | 2.00 | 8.31 |
| imported/sherlock/words | 447639 | 122.73 ± 50.1% | not timed | not timed | 83.09 ± 0.5% | 16.37 ± 11.3% | not timed | not timed | 123.32 ± 0.6% | | 1.00 | 1.48 | 7.50 |
| imported/sherlock/before-holmes | 4073 | 13601.27 ± 0.2% | not timed | not timed | 13285.09 ± 10.3% | 25.70 ± 0.4% | not timed | not timed | 13643.26 ± 17.2% | | 1.00 | 1.02 | 529.33 |
| imported/sherlock/before-after-holmes | 2593 | 13295.46 ± 0.3% | not timed | not timed | 14966.68 ± 0.4% | 25.86 ± 0.4% | not timed | not timed | 13335.53 ± 23.4% | | 1.00 | 0.89 | 514.12 |
| imported/sherlock/holmes-cochar-watson | 150 | 10001.31 ± 0.5% | not timed | not timed | 7664.98 ± 0.7% | 34.52 ± 0.5% | not timed | not timed | 10034.74 ± 0.3% | | 1.00 | 1.30 | 289.70 |
| imported/sherlock/holmes-coword-watson | 14309 | 1273.42 ± 0.2% | not timed | not timed | 1230.41 ± 0.3% | 7.62 ± 0.4% | not timed | not timed | 1271.60 ± 0.5% | | 1.00 | 1.03 | 167.12 |
| imported/sherlock/quotes | 14437 | 1508.98 ± 2.4% | not timed | not timed | 2287.06 ± 3.4% | 37.48 ± 0.3% | not timed | not timed | 1524.42 ± 0.8% | | 0.99 | 0.66 | 40.26 |
| imported/sherlock/line-boundary-sherlock-holmes | 510 | 34421.96 ± 0.2% | not timed | not timed | 31397.64 ± 1.1% | 40.36 ± 1.4% | not timed | not timed | 34141.07 ± 9.6% | | 1.01 | 1.10 | 852.88 |
| imported/sherlock/word-ending-n | 35297 | 473.23 ± 0.6% | not timed | not timed | 404.38 ± 0.3% | 25.97 ± 1.1% | not timed | not timed | 473.64 ± 0.6% | | 1.00 | 1.17 | 18.22 |
| imported/sherlock/repeated-class-negation | 2130 | 16510.45 ± 0.4% | not timed | not timed | 16486.60 ± 0.8% | 12.38 ± 0.3% | not timed | not timed | 16552.54 ± 0.6% | | 1.00 | 1.00 | 1333.77 |
| imported/sherlock/ing-suffix | 20547 | 572.81 ± 3.2% | not timed | not timed | 513.25 ± 0.2% | 30.07 ± 29.7% | not timed | not timed | 567.19 ± 1.4% | | 1.01 | 1.12 | 19.05 |
| imported/sherlock/ing-suffix-limited-space | 19658 | 1724.83 ± 1.7% | not timed | not timed | 2917.44 ± 1.2% | 22.76 ± 0.9% | not timed | not timed | 1716.17 ± 18.1% | | 1.01 | 0.59 | 75.80 |
| opt/accelerate/whole-line | 239963 | 499.05 ± 0.8% | not timed | not timed | 414.21 ± 16.6% | 92.16 ± 16.5% | not timed | not timed | 499.91 ± 0.2% | | 1.00 | 1.20 | 5.42 |
| opt/accelerate/non-dna | 16745 | 448.41 ± 13.3% | not timed | not timed | 438.19 ± 0.1% | 31.47 ± 25.9% | not timed | not timed | 449.28 ± 0.1% | | 1.00 | 1.02 | 14.25 |
| opt/backtrack/words-english | 40536 | 136.07 ± 2.5% | not timed | not timed | 112.16 ± 15.1% | 21.25 ± 6.4% | not timed | not timed | 136.68 ± 5.4% | | 1.00 | 1.21 | 6.40 |
| opt/fixed-length/too-small-ascii | 0 | 1291.92 ± 66.7% | not timed | not timed | 708.71 ± 0.3% | 123.23 ± 1.3% | not timed | not timed | 1293.02 ± 6.0% | | 1.00 | 1.82 | 10.48 |
| opt/fixed-length/too-big-ascii | 0 | 11199.26 ± 6.2% | not timed | not timed | 6332.43 ± 0.2% | 151.65 ± 0.6% | not timed | not timed | 11174.24 ± 1.4% | | 1.00 | 1.77 | 73.85 |
| opt/fixed-length/go33484-1 | 0 | 2155302.10 ± 0.1% | not timed | not timed | 1221027.35 ± 1.0% | 88521.16 ± 2.7% | not timed | not timed | 2153641.24 ± 0.3% | | 1.00 | 1.77 | 24.35 |
| opt/fixed-length/go33484-2 | 0 | 2148875.25 ± 1.7% | not timed | not timed | 1220640.40 ± 0.2% | 29690.93 ± 1.9% | not timed | not timed | 2155043.21 ± 0.2% | | 1.00 | 1.76 | 72.37 |
| opt/fixed-length/go33484-3 | 0 | 215225.92 ± 0.8% | not timed | not timed | 120644.42 ± 0.1% | 938.77 ± 0.2% | not timed | not timed | 214201.68 ± 1.3% | | 1.00 | 1.78 | 229.26 |
| opt/literal-alt/one-pattern | 1 | 607.56 ± 2.1% | not timed | not timed | 569.63 ± 0.2% | 0.36 ± 12.2% | not timed | not timed | 605.86 ± 2.4% | | 1.00 | 1.07 | 1689.99 |
| opt/onepass/fn-predicate | 916 | 441.38 ± 1.4% | not timed | not timed | 399.02 ± 0.2% | 227.44 ± 97.0% | not timed | not timed | 440.31 ± 0.8% | | 1.00 | 1.11 | 1.94 |
| opt/onepass/first-three-words-english | 35128 | 174.08 ± 2.2% | not timed | not timed | 230.21 ± 0.9% | 85.05 ± 9.7% | not timed | not timed | 175.37 ± 3.8% | | 0.99 | 0.76 | 2.05 |
| opt/prefilter/literal-english | 1 | 67274.20 ± 1.0% | not timed | not timed | 46389.48 ± 0.5% | 26719.20 ± 0.3% | not timed | not timed | 67373.51 ± 0.2% | | 1.00 | 1.45 | 2.52 |
| opt/prefilter/literal-casei-english | 1 | 48680.30 ± 0.3% | not timed | not timed | 14242.96 ± 0.3% | 34.10 ± 1.4% | not timed | not timed | 48604.49 ± 1.8% | | 1.00 | 3.42 | 1427.58 |
| opt/prefilter/literal-russian | 1 | 70152.36 ± 1.0% | not timed | not timed | 46457.49 ± 0.5% | 1802.82 ± 0.3% | not timed | not timed | 70245.13 ± 0.6% | | 1.00 | 1.51 | 38.91 |
| opt/prefilter/literal-casei-russian | 1 | 26159.15 ± 0.4% | not timed | not timed | 11025.66 ± 0.6% | 37.57 ± 1.5% | not timed | not timed | 26163.61 ± 0.4% | | 1.00 | 2.37 | 696.29 |
| opt/prefilter/rust-functions | 948 | 14550.73 ± 1.2% | not timed | not timed | 12915.01 ± 0.7% | 1950.37 ± 3.3% | not timed | not timed | 14508.97 ± 1.0% | | 1.00 | 1.13 | 7.46 |
| opt/reverse-anchored/word-end | 1 | 35487172.38 ± 0.4% | not timed | not timed | 27002440.80 ± 0.5% | 56.54 ± 0.5% | not timed | not timed | 35545283.44 ± 0.9% | | 1.00 | 1.31 | 627665.65 |
| opt/reverse-inner/holmes | 2593 | 13303.36 ± 0.1% | not timed | not timed | 14947.42 ± 0.2% | 25.65 ± 0.9% | not timed | not timed | 13331.90 ± 0.6% | | 1.00 | 0.89 | 518.75 |
| opt/reverse-inner/email | 47 | 83011.63 ± 0.6% | not timed | not timed | 92584.99 ± 0.5% | 35.12 ± 1.7% | not timed | not timed | 83010.26 ± 0.6% | | 1.00 | 0.90 | 2363.42 |
| opt/reverse-inner/factored-prefix | 3542 | 599.92 ± 0.1% | not timed | not timed | 585.87 ± 0.3% | 13.92 ± 1.3% | not timed | not timed | 599.26 ± 0.4% | | 1.00 | 1.02 | 43.08 |
| opt/reverse-inner/no-quadratic-backward | 0 | 23216.19 ± 0.7% | not timed | not timed | 602.80 ± 1.0% | 86.01 ± 23.1% | not timed | not timed | 23224.20 ± 0.4% | | 1.00 | 38.51 | 269.93 |
| opt/reverse-inner/no-quadratic-forward | 0 | 709.07 ± 2.9% | not timed | not timed | 279.04 ± 0.3% | 25.99 ± 2.9% | not timed | not timed | 708.99 ± 1.8% | | 1.00 | 2.54 | 27.28 |
| opt/reverse-suffix/holmes | 4073 | 13612.72 ± 0.3% | not timed | not timed | 13270.24 ± 1.1% | 25.60 ± 0.2% | not timed | not timed | 13648.14 ± 0.5% | | 1.00 | 1.03 | 531.77 |
| opt/reverse-suffix/no-quadratic | 0 | 23202.93 ± 1.0% | not timed | not timed | 604.42 ± 0.1% | 86.27 ± 0.4% | not timed | not timed | 23199.85 ± 0.8% | | 1.00 | 38.39 | 268.95 |
| opt/reverse-suffix/unsound-leftmost-first | 1 | 179.44 ± 5.9% | not timed | not timed | 179.21 ± 4.0% | 16.92 ± 16.6% | not timed | not timed | 178.72 ± 5.7% | | 1.00 | 1.00 | 10.61 |
| opt/reverse-suffix/unsound-start-literal-order-mismatch | 1 | 181.72 ± 36.5% | not timed | not timed | 182.34 ± 0.3% | 16.85 ± 19.5% | not timed | not timed | 180.53 ± 2.2% | | 1.01 | 1.00 | 10.78 |
| reported/i1095-word-repetition/unicode-search | 512 | 146.22 ± 29.8% | not timed | not timed | 0.48 ± 0.4% | 120.05 ± 6.8% | not timed | not timed | 147.71 ± 30.0% | | 0.99 | 305.89 | 1.22 |
| reported/i1095-word-repetition/ascii-search | 256 | 301.13 ± 0.1% | not timed | not timed | 283.85 ± 0.6% | 109.92 ± 1.5% | not timed | not timed | 300.74 ± 0.2% | | 1.00 | 1.06 | 2.74 |
| reported/i13-subset-regex/original-ascii | 4094 | 11195.89 ± 0.5% | not timed | not timed | 3845.32 ± 0.9% | 12.09 ± 1.6% | not timed | not timed | 11230.64 ± 0.4% | | 1.00 | 2.91 | 925.96 |
| reported/i13-subset-regex/original-unicode | 4094 | 11241.83 ± 5.1% | not timed | not timed | 205.00 ± 1.5% | 12.14 ± 2.0% | not timed | not timed | 11233.21 ± 1.1% | | 1.00 | 54.84 | 925.69 |
| reported/i13-subset-regex/big-ascii | 1955 | 10548.30 ± 0.4% | not timed | not timed | 54.25 ± 2.1% | 10.52 ± 1.1% | not timed | not timed | 10542.02 ± 0.6% | | 1.00 | 194.45 | 1003.11 |
| reported/i13-subset-regex/big-unicode | 1955 | 10518.09 ± 0.2% | not timed | not timed | 9.68 ± 55.2% | 10.52 ± 1.0% | not timed | not timed | 10561.79 ± 0.3% | | 1.00 | 1086.14 | 999.59 |
| reported/i13-subset-regex/huge-ascii | 55 | 9767.97 ± 0.3% | not timed | not timed | 9.00 ± 0.3% | 9.51 ± 0.8% | not timed | not timed | 9801.04 ± 1.8% | | 1.00 | 1085.01 | 1026.95 |
| reported/i13-subset-regex/huge-unicode | 55 | 9704.18 ± 1.2% | not timed | not timed | 8.92 ± 0.5% | 9.53 ± 1.0% | not timed | not timed | 9727.62 ± 1.0% | | 1.00 | 1087.60 | 1018.34 |
| reported/i13-subset-regex/huge-ascii-nosuffixlit | 55 | 7.50 ± 0.7% | not timed | not timed | 9.01 ± 1.3% | 9.47 ± 2.6% | not timed | not timed | 7.48 ± 1.1% | | 1.00 | 0.83 | 0.79 |
| reported/i13-subset-regex/huge-unicode-nosuffixlit | 55 | 7.46 ± 0.6% | not timed | not timed | 8.61 ± 0.3% | 9.47 ± 1.5% | not timed | not timed | 7.52 ± 0.8% | | 0.99 | 0.87 | 0.79 |
| reported/i787-keywords/ascii | 5674 | 552.27 ± 0.5% | not timed | not timed | 168.79 ± 0.4% | 7.36 ± 2.4% | not timed | not timed | 556.21 ± 0.9% | | 0.99 | 3.27 | 75.01 |
| reported/i787-keywords/opt-ascii | 5674 | 552.86 ± 0.7% | not timed | not timed | 272.13 ± 1.6% | 12.12 ± 0.2% | not timed | not timed | 554.58 ± 0.8% | | 1.00 | 2.03 | 45.61 |
| slow/quadratic-regex-1x | 100 | 7.97 ± 0.2% | not timed | not timed | 5.90 ± 0.8% | 0.05 ± 1.6% | not timed | not timed | 7.96 ± 0.4% | | 1.00 | 1.35 | 159.89 |
| slow/quadratic-regex-2x | 199 | 3.65 ± 0.3% | not timed | not timed | 3.05 ± 0.3% | 0.01 ± 4.4% | not timed | not timed | 3.64 ± 1.5% | | 1.00 | 1.19 | 271.67 |
| slow/quadratic-haystack-1x | 100 | 27.97 ± 0.3% | not timed | not timed | 12.17 ± 0.5% | 1.01 ± 36.3% | not timed | not timed | 27.97 ± 13.8% | | 1.00 | 2.30 | 27.61 |
| slow/quadratic-haystack-2x | 200 | 25.17 ± 20.8% | not timed | not timed | 6.12 ± 0.2% | 0.54 ± 8.0% | not timed | not timed | 25.17 ± 0.4% | | 1.00 | 4.11 | 46.36 |
| unicode/codepoints/any-one | 1112064 | 323.72 ± 18.4% | not timed | not timed | 240.80 ± 6.7% | 21.20 ± 36.6% | not timed | not timed | 324.99 ± 0.5% | | 1.00 | 1.34 | 15.27 |
| unicode/codepoints/any-all | 4382592 | 286.07 ± 0.4% | not timed | not timed | 264.79 ± 1.6% | 125.31 ± 3.1% | not timed | not timed | 286.12 ± 0.1% | | 1.00 | 1.08 | 2.28 |
| unicode/codepoints/letters-one | Go 1244, Rust 1289, RE2 1250 | differs | not timed | not timed | 7.85 ± 0.6% | differs | not timed | not timed | differs | | | | |
| unicode/codepoints/contiguous-greek | 36 | 610.02 ± 0.5% | not timed | not timed | 604.21 ± 0.1% | 153.61 ± 0.2% | not timed | not timed | 610.39 ± 0.2% | | 1.00 | 1.01 | 3.97 |
| unicode/overlapping-words/ascii | 6156 | 39.81 ± 3.2% | not timed | not timed | 43.56 ± 0.6% | 4.22 ± 3.2% | not timed | not timed | 40.50 ± 3.7% | | 0.98 | 0.91 | 9.43 |
| unicode/overlapping-words/english | 6156 | 18.19 ± 4.9% | not timed | not timed | 3.71 ± 2.7% | 2.82 ± 6.6% | not timed | not timed | 17.95 ± 5.2% | | 1.01 | 4.90 | 6.44 |
| unicode/overlapping-words/russian | 5710 | 8.41 ± 7.4% | not timed | not timed | 3.55 ± 1.2% | 6.72 ± 10.6% | not timed | not timed | 8.31 ± 0.4% | | 1.01 | 2.37 | 1.25 |
| unicode/word/boundary-any-english | 450561 | 132.91 ± 1.8% | not timed | not timed | 85.02 ± 0.5% | 13.44 ± 13.3% | not timed | not timed | 134.38 ± 1.5% | | 0.99 | 1.56 | 9.89 |
| unicode/word/boundary-long-english | 3466 | 612.88 ± 0.3% | not timed | not timed | 594.07 ± 0.1% | 35.24 ± 4.4% | not timed | not timed | 612.23 ± 0.2% | | 1.00 | 1.03 | 17.39 |
| unicode/word/around-holmes-english | 27 | 62339.79 ± 1.1% | not timed | not timed | 44762.17 ± 0.5% | 23.67 ± 0.6% | not timed | not timed | 62237.19 ± 1.3% | | 1.00 | 1.39 | 2633.45 |
| wild/bibleref/long | 874 | 573.17 ± 0.2% | not timed | not timed | 573.82 ± 0.6% | 7.84 ± 0.4% | not timed | not timed | 573.02 ± 0.3% | | 1.00 | 1.00 | 73.07 |
| wild/bibleref/short | 30 | 25.91 ± 10.2% | not timed | not timed | 33.50 ± 1.2% | 16.78 ± 17.1% | not timed | not timed | 26.03 ± 5.0% | | 1.00 | 0.77 | 1.54 |
| wild/bibleref/line | 874 | 497.29 ± 1.1% | not timed | not timed | 279.58 ± 0.5% | 9.81 ± 1.1% | not timed | not timed | 504.68 ± 1.3% | | 0.99 | 1.78 | 50.70 |
| wild/caddy/caddy | 6 | 459.42 ± 69.7% | not timed | not timed | 293.74 ± 0.2% | 77.32 ± 16.2% | not timed | not timed | 463.25 ± 7.8% | | 0.99 | 1.56 | 5.94 |
| wild/dot-star-capture/rust-src-tools | 6 | 1456.03 ± 0.5% | not timed | not timed | 403.72 ± 0.3% | 15.89 ± 3.2% | not timed | not timed | 1454.18 ± 0.6% | | 1.00 | 3.61 | 91.63 |
| wild/ruff/noqa | 84 | 505.72 ± 0.7% | not timed | not timed | 512.86 ± 0.4% | 21.18 ± 2.6% | not timed | not timed | 506.56 ± 0.2% | | 1.00 | 0.99 | 23.88 |
| wild/ruff/unnecessary-coding-comment | 16 | 1079.91 ± 0.8% | not timed | not timed | 725.07 ± 0.7% | 135.73 ± 12.4% | not timed | not timed | 1076.64 ± 0.4% | | 1.00 | 1.49 | 7.96 |
| wild/ruff/string-quote-prefix | 2972 | 1590.92 ± 1.4% | not timed | not timed | 560.34 ± 0.3% | 318.25 ± 29.2% | not timed | not timed | 1597.65 ± 0.7% | | 1.00 | 2.84 | 5.00 |
| wild/ruff/space-around-operator | 1224378 | 236.10 ± 1.8% | not timed | not timed | 224.02 ± 0.5% | 18.78 ± 2.2% | not timed | not timed | 236.30 ± 1.6% | | 1.00 | 1.05 | 12.57 |
| wild/ruff/shebang | 282 | 1117.36 ± 1.0% | not timed | not timed | 389.65 ± 1.1% | 107.88 ± 12.0% | not timed | not timed | 1121.06 ± 0.4% | | 1.00 | 2.87 | 10.36 |
| wild/rustsec-cargo-audit/original-unix | 471 | 23572.80 ± 0.6% | not timed | not timed | 23780.00 ± 0.3% | 8861.23 ± 3.1% | not timed | not timed | 23553.81 ± 0.5% | | 1.00 | 0.99 | 2.66 |
| wild/rustsec-cargo-audit/original-windows | 462 | 21906.38 ± 0.2% | not timed | not timed | 22566.72 ± 0.9% | 8257.60 ± 2.4% | not timed | not timed | 21909.00 ± 0.5% | | 1.00 | 0.97 | 2.65 |
| wild/rustsec-cargo-audit/both-slashes | 471 | 22578.13 ± 4.1% | not timed | not timed | 23514.53 ± 1.0% | 8567.99 ± 3.5% | not timed | not timed | 22487.08 ± 15.3% | | 1.00 | 0.96 | 2.64 |
| wild/rustsec-cargo-audit/both-alternate | 471 | 18739.36 ± 2.8% | not timed | not timed | 23556.28 ± 0.5% | 8601.60 ± 24.0% | not timed | not timed | 18384.69 ± 0.1% | | 1.02 | 0.80 | 2.18 |
| wild/url/search | 234965 | 450.60 ± 3.2% | not timed | not timed | 61.44 ± 5.5% | 2.49 ± 2.0% | not timed | not timed | 451.41 ± 7.0% | | 1.00 | 7.33 | 181.15 |

## Compile, rebar's other benchmarks, thousands of patterns a second

| Benchmark | Answer | stdx | stdx, no skip | stdx, matcher alone | Rust regex | Go regexp | zig-regex | mvzr | stdx, again | stdx / stdx, no skip | stdx / stdx, again | stdx / Rust regex | stdx / Go regexp |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| dictionary/compile/english-10 | 1 | 0.03 ± 8.2% | not timed | not timed | 0.01 ± 1.9% | 0.01 ± 26.1% | not timed | not timed | 0.03 ± 58.6% | | 0.98 | 2.48 | 3.77 |
| dictionary/compile/english-15 | 1 | 0.34 ± 23.1% | not timed | not timed | 0.10 ± 1.5% | 0.12 ± 12.8% | not timed | not timed | 0.34 ± 1.6% | | 1.00 | 3.54 | 2.89 |
| reported/i1095-word-repetition/unicode-compile | 1 | 0.26 ± 1.1% | not timed | not timed | 0.02 ± 2.1% | 37.29 ± 6.9% | not timed | not timed | 0.27 ± 1.7% | | 1.00 | 10.68 | 0.0071 |
| reported/i1095-word-repetition/ascii-compile | 1 | 41.86 ± 10.8% | not timed | not timed | 17.15 ± 0.3% | 59.05 ± 19.4% | not timed | not timed | 45.21 ± 4.4% | | 0.93 | 2.44 | 0.71 |
| reported/i787-keywords/compile | 1 | 38.39 ± 3.6% | not timed | not timed | 2.42 ± 22.6% | 17.95 ± 25.1% | not timed | not timed | 37.97 ± 1.1% | | 1.01 | 15.87 | 2.14 |
| reported/i988-cloudflare-compile/javascript-obfuscation | 1 | 413.05 ± 13.8% | not timed | not timed | 149.83 ± 0.4% | 610.41 ± 33.7% | not timed | not timed | 413.51 ± 2.9% | | 1.00 | 2.76 | 0.68 |
| reported/i988-cloudflare-compile/sql-injection | 1 | 53.75 ± 2.8% | not timed | not timed | 5.59 ± 1.7% | 48.47 ± 7.8% | not timed | not timed | 54.38 ± 2.2% | | 0.99 | 9.62 | 1.11 |
| unicode/compile/one-letter | 53 | 6.51 ± 12.0% | not timed | not timed | 5.73 ± 5.5% | 64.61 ± 7.3% | not timed | not timed | 6.98 ± 3.0% | | 0.93 | 1.14 | 0.10 |
| unicode/compile/fifty-letters | 1 | 1.13 ± 16.5% | not timed | not timed | 0.13 ± 1.2% | 64.45 ± 12.3% | not timed | not timed | 1.18 ± 5.7% | | 0.96 | 8.97 | 0.0176 |
| unicode/compile/fifty-letters-ascii | 1 | 200.97 ± 9.9% | not timed | not timed | 68.77 ± 0.6% | 211.79 ± 3.7% | not timed | not timed | 214.04 ± 10.0% | | 0.94 | 2.92 | 0.95 |
| unicode/compile/match-every-line | Go 4, Rust 3, RE2 3 | 451.25 ± 3.5% | not timed | not timed | 51.20 ± 3.1% | 727.35 ± 14.7% | not timed | not timed | 452.79 ± 47.1% | | 1.00 | 8.81 | 0.62 |
| unicode/compile/match-every-line-ascii | 4 | 743.09 ± 5.1% | not timed | not timed | 169.70 ± 0.6% | 729.42 ± 13.0% | not timed | not timed | 753.31 ± 3.2% | | 0.99 | 4.38 | 1.02 |
| unicode/compile/negated-class-matches-codepoint | 1 | 386.26 ± 2.3% | not timed | not timed | 55.80 ± 0.3% | 1374.89 ± 25.7% | not timed | not timed | 385.50 ± 5.7% | | 1.00 | 6.92 | 0.28 |
| wild/bibleref/compile | 3 | 6.08 ± 5.0% | not timed | not timed | 2.41 ± 0.4% | 34.20 ± 14.1% | not timed | not timed | 6.29 ± 8.5% | | 0.97 | 2.52 | 0.18 |
| wild/url/compile | 1 | 0.65 ± 14.5% | not timed | not timed | 0.20 ± 1.7% | 0.45 ± 21.5% | not timed | not timed | 0.66 ± 0.7% | | 1.00 | 3.21 | 1.45 |

