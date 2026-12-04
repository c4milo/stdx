# bench-brotli

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47290499140 |
| Date | 2026-12-04 |
| Google | 1.2.0 |

## Decoding, quality 11, window 22

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 446.1 ±0.6% | 576.7 ±1.7% | 1.29 |
| silesia/mozilla | 51220480 | 27.5 | 353.5 ±0.5% | 452.1 ±0.6% | 1.28 |
| silesia/mr | 9970564 | 28.3 | 322.0 ±0.8% | 434.9 ±1.1% | 1.35 |
| silesia/nci | 33553445 | 4.8 | 1613.9 ±0.5% | 1898.4 ±1.1% | 1.18 |
| silesia/ooffice | 6152192 | 40.3 | 244.4 ±0.8% | 296.6 ±1.2% | 1.21 |
| silesia/osdb | 10085684 | 28.0 | 386.2 ±1.3% | 552.2 ±4.3% | 1.43 |
| silesia/reymont | 6627202 | 20.2 | 610.5 ±0.8% | 817.0 ±0.3% | 1.34 |
| silesia/samba | 21606400 | 17.7 | 634.1 ±0.8% | 855.1 ±1.1% | 1.35 |
| silesia/sao | 7251944 | 63.3 | 191.5 ±1.5% | 285.7 ±2.1% | 1.49 |
| silesia/webster | 41458703 | 21.2 | 551.1 ±0.8% | 682.6 ±1.9% | 1.24 |
| silesia/x-ray | 8474240 | 55.3 | 164.7 ±23.7% | 199.8 ±4.8% | 1.21 |
| silesia/xml | 5345280 | 8.1 | 1313.0 ±0.8% | 1888.9 ±0.4% | 1.44 |
| canterbury/alice29.txt | 152089 | 30.6 | 385.3 ±0.2% | 562.2 ±0.2% | 1.46 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 328.5 ±0.1% | 478.9 ±0.9% | 1.46 |
| canterbury/cp.html | 24603 | 28.0 | 377.2 ±1.1% | 587.7 ±3.3% | 1.56 |
| canterbury/fields.c | 11150 | 24.4 | 490.4 ±1.2% | 695.3 ±0.2% | 1.42 |
| canterbury/grammar.lsp | 3721 | 30.2 | 348.8 ±0.6% | 470.0 ±0.1% | 1.35 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 620.6 ±0.3% | 886.6 ±0.5% | 1.43 |
| canterbury/lcet10.txt | 426754 | 26.6 | 439.8 ±0.4% | 646.7 ±0.2% | 1.47 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 376.9 ±0.2% | 548.7 ±0.2% | 1.46 |
| canterbury/ptt5 | 513216 | 8.0 | 797.0 ±0.7% | 1436.6 ±0.2% | 1.80 |
| canterbury/sum | 38240 | 26.5 | 315.0 ±0.5% | 414.1 ±0.8% | 1.31 |
| canterbury/xargs.1 | 4227 | 34.6 | 309.5 ±0.4% | 396.6 ±0.1% | 1.28 |
| canterbury-large/E.coli | 4638690 | 24.5 | 401.4 ±0.5% | 493.6 ±0.2% | 1.23 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 608.4 ±0.6% | 848.7 ±0.4% | 1.39 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 589.4 ±0.7% | 784.8 ±0.6% | 1.33 |
| http/html-1kx1024 | 1048576 | 30.3 | 189.2 ±0.1% | 219.3 ±0.3% | 1.16 |
| http/html-16kx64 | 1048576 | 16.8 | 505.6 ±0.3% | 659.6 ±0.2% | 1.30 |
| http/html-1m | 1048576 | 13.0 | 844.5 ±0.4% | 1178.4 ±0.6% | 1.40 |
| http/json-1kx1024 | 1048576 | 18.2 | 235.8 ±0.1% | 258.0 ±0.1% | 1.09 |
| http/json-16kx64 | 1048576 | 8.9 | 770.9 ±0.1% | 1006.7 ±0.2% | 1.31 |
| http/json-1m | 1048576 | 7.7 | 999.7 ±1.1% | 1377.7 ±0.6% | 1.38 |
| http/js-1kx1024 | 1048576 | 35.1 | 171.3 ±0.2% | 204.7 ±0.1% | 1.20 |
| http/js-16kx64 | 1048576 | 20.7 | 425.3 ±0.1% | 563.2 ±0.1% | 1.32 |
| http/js-1m | 1048576 | 14.0 | 786.4 ±0.4% | 1065.2 ±0.2% | 1.35 |
| http/css-1kx1024 | 1048576 | 22.5 | 220.3 ±0.1% | 242.3 ±0.2% | 1.10 |
| http/css-16kx64 | 1048576 | 11.7 | 688.9 ±0.2% | 887.2 ±0.2% | 1.29 |
| http/css-1m | 1048576 | 2.4 | 1398.5 ±0.1% | 4662.9 ±0.5% | 3.33 |
| shuffled/dickens-1m | 1048576 | 56.8 | 333.6 ±0.8% | 384.6 ±0.6% | 1.15 |

## stdx's fast path against its checked path

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 108.9 ±2.7% | 574.6 ±3.6% | 5.28 |
| silesia/mozilla | 51220480 | 27.5 | 108.9 ±0.4% | 451.3 ±7.1% | 4.14 |
| silesia/mr | 9970564 | 28.3 | 104.8 ±1.4% | 425.1 ±2.1% | 4.06 |
| silesia/nci | 33553445 | 4.8 | 211.5 ±0.4% | 1916.9 ±1.0% | 9.06 |
| silesia/ooffice | 6152192 | 40.3 | 81.3 ±0.8% | 297.0 ±1.3% | 3.65 |
| silesia/osdb | 10085684 | 28.0 | 118.7 ±1.0% | 553.0 ±1.6% | 4.66 |
| silesia/reymont | 6627202 | 20.2 | 133.4 ±2.8% | 819.3 ±1.8% | 6.14 |
| silesia/samba | 21606400 | 17.7 | 151.1 ±0.2% | 855.5 ±1.3% | 5.66 |
| silesia/sao | 7251944 | 63.3 | 78.0 ±0.7% | 281.6 ±1.2% | 3.61 |
| silesia/webster | 41458703 | 21.2 | 123.8 ±1.1% | 679.2 ±2.0% | 5.49 |
| silesia/x-ray | 8474240 | 55.3 | 66.8 ±1.3% | 198.6 ±1.8% | 2.97 |
| silesia/xml | 5345280 | 8.1 | 196.5 ±0.3% | 1897.0 ±0.5% | 9.65 |
| canterbury/alice29.txt | 152089 | 30.6 | 109.5 ±0.1% | 559.0 ±0.8% | 5.11 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 100.7 ±0.1% | 480.8 ±0.4% | 4.78 |
| canterbury/cp.html | 24603 | 28.0 | 113.0 ±0.1% | 599.0 ±2.0% | 5.30 |
| canterbury/fields.c | 11150 | 24.4 | 116.5 ±0.1% | 699.3 ±0.3% | 6.00 |
| canterbury/grammar.lsp | 3721 | 30.2 | 99.5 ±0.2% | 471.1 ±0.1% | 4.74 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 130.8 ±0.2% | 888.5 ±0.6% | 6.79 |
| canterbury/lcet10.txt | 426754 | 26.6 | 121.1 ±0.2% | 652.9 ±0.3% | 5.39 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 107.0 ±0.2% | 552.6 ±0.3% | 5.16 |
| canterbury/ptt5 | 513216 | 8.0 | 186.9 ±0.0% | 1446.3 ±0.2% | 7.74 |
| canterbury/sum | 38240 | 26.5 | 97.4 ±0.1% | 422.2 ±1.0% | 4.34 |
| canterbury/xargs.1 | 4227 | 34.6 | 91.4 ±0.0% | 398.6 ±0.3% | 4.36 |
| canterbury-large/E.coli | 4638690 | 24.5 | 109.4 ±0.2% | 494.5 ±0.1% | 4.52 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 134.2 ±0.8% | 859.8 ±0.4% | 6.41 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 141.7 ±1.0% | 792.7 ±0.5% | 5.59 |
| http/html-1kx1024 | 1048576 | 30.3 | 84.3 ±0.1% | 220.3 ±0.1% | 2.61 |
| http/html-16kx64 | 1048576 | 16.8 | 139.2 ±0.1% | 659.8 ±0.1% | 4.74 |
| http/html-1m | 1048576 | 13.0 | 166.9 ±0.2% | 1187.0 ±0.3% | 7.11 |
| http/json-1kx1024 | 1048576 | 18.2 | 99.1 ±0.0% | 257.7 ±0.1% | 2.60 |
| http/json-16kx64 | 1048576 | 8.9 | 160.9 ±0.2% | 1004.0 ±0.5% | 6.24 |
| http/json-1m | 1048576 | 7.7 | 175.4 ±0.1% | 1379.7 ±0.1% | 7.87 |
| http/js-1kx1024 | 1048576 | 35.1 | 78.2 ±0.2% | 205.5 ±0.1% | 2.63 |
| http/js-16kx64 | 1048576 | 20.7 | 124.8 ±0.1% | 562.9 ±0.2% | 4.51 |
| http/js-1m | 1048576 | 14.0 | 158.2 ±0.1% | 1073.8 ±0.3% | 6.79 |
| http/css-1kx1024 | 1048576 | 22.5 | 94.4 ±0.2% | 243.3 ±0.1% | 2.58 |
| http/css-16kx64 | 1048576 | 11.7 | 157.0 ±0.1% | 884.7 ±0.1% | 5.64 |
| http/css-1m | 1048576 | 2.4 | 244.7 ±0.3% | 4733.3 ±0.6% | 19.34 |
| shuffled/dickens-1m | 1048576 | 56.8 | 91.5 ±0.2% | 387.2 ±0.4% | 4.23 |

## The claims, each off against the fast path with all on

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | S1 word refill off | S4 chunk copies off | S5 window once off | unchecked loop off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 594.6 ±1.3% | 0.55 ±1.8% | 0.52 ±1.8% | 0.97 ±0.5% | 0.53 ±2.4% |
| silesia/mozilla | 51220480 | 27.5 | 459.6 ±0.7% | 0.67 ±0.7% | 0.65 ±0.6% | 0.99 ±0.3% | 0.67 ±1.6% |
| silesia/mr | 9970564 | 28.3 | 449.6 ±0.8% | 0.64 ±1.4% | 0.62 ±0.9% | 0.98 ±1.3% | 0.62 ±1.0% |
| silesia/nci | 33553445 | 4.8 | 1997.7 ±3.6% | 0.67 ±1.9% | 0.50 ±1.5% | 0.94 ±3.2% | 0.63 ±2.2% |
| silesia/ooffice | 6152192 | 40.3 | 302.6 ±1.2% | 0.66 ±1.1% | 0.66 ±0.5% | 0.99 ±0.6% | 0.66 ±2.2% |
| silesia/osdb | 10085684 | 28.0 | 571.9 ±1.5% | 0.65 ±5.0% | 0.62 ±38.2% | 0.98 ±9.6% | 0.65 ±38.3% |
| silesia/reymont | 6627202 | 20.2 | 830.7 ±0.7% | 0.55 ±0.9% | 0.50 ±0.5% | 0.97 ±0.8% | 0.53 ±18.0% |
| silesia/samba | 21606400 | 17.7 | 883.8 ±13.0% | 0.63 ±1.8% | 0.58 ±1.2% | 0.97 ±0.9% | 0.62 ±1.1% |
| silesia/sao | 7251944 | 63.3 | 294.3 ±1.2% | 0.66 ±2.1% | 0.71 ±2.0% | 0.99 ±1.5% | 0.65 ±1.1% |
| silesia/webster | 41458703 | 21.2 | 714.3 ±3.0% | 0.56 ±2.3% | 0.52 ±3.5% | 0.97 ±3.5% | 0.55 ±3.9% |
| silesia/x-ray | 8474240 | 55.3 | 207.0 ±0.4% | 0.69 ±1.0% | 0.78 ±0.7% | 0.99 ±0.8% | 0.68 ±0.9% |
| silesia/xml | 5345280 | 8.1 | 1900.6 ±0.6% | 0.59 ±0.6% | 0.46 ±0.6% | 0.94 ±0.7% | 0.57 ±0.4% |
| canterbury/alice29.txt | 152089 | 30.6 | 568.0 ±1.3% | 0.59 ±0.2% | 0.54 ±0.2% | 0.98 ±0.5% | 0.57 ±0.1% |
| canterbury/asyoulik.txt | 125179 | 34.1 | 485.3 ±1.0% | 0.60 ±0.1% | 0.56 ±0.2% | 0.99 ±0.6% | 0.58 ±0.1% |
| canterbury/cp.html | 24603 | 28.0 | 605.1 ±1.8% | 0.59 ±0.4% | 0.57 ±0.7% | 0.98 ±2.2% | 0.56 ±0.5% |
| canterbury/fields.c | 11150 | 24.4 | 696.1 ±0.5% | 0.59 ±0.4% | 0.57 ±0.9% | 0.98 ±0.1% | 0.51 ±0.5% |
| canterbury/grammar.lsp | 3721 | 30.2 | 471.6 ±0.7% | 0.69 ±0.8% | 0.69 ±0.7% | 0.99 ±0.1% | 0.59 ±1.1% |
| canterbury/kennedy.xls | 1029744 | 6.0 | 887.0 ±0.3% | 0.58 ±0.2% | 0.53 ±0.4% | 0.97 ±0.4% | 0.51 ±0.3% |
| canterbury/lcet10.txt | 426754 | 26.6 | 656.8 ±0.4% | 0.59 ±0.2% | 0.54 ±0.1% | 0.97 ±0.3% | 0.58 ±0.3% |
| canterbury/plrabn12.txt | 481861 | 33.9 | 551.7 ±0.5% | 0.58 ±0.2% | 0.53 ±0.4% | 0.98 ±0.2% | 0.56 ±0.3% |
| canterbury/ptt5 | 513216 | 8.0 | 1447.2 ±0.3% | 0.67 ±0.3% | 0.47 ±0.1% | 0.95 ±0.3% | 0.67 ±0.1% |
| canterbury/sum | 38240 | 26.5 | 419.9 ±0.8% | 0.65 ±0.7% | 0.63 ±0.4% | 1.01 ±2.5% | 0.64 ±0.3% |
| canterbury/xargs.1 | 4227 | 34.6 | 395.1 ±0.3% | 0.71 ±1.7% | 0.71 ±0.8% | 0.99 ±0.4% | 0.62 ±0.4% |
| canterbury-large/E.coli | 4638690 | 24.5 | 494.6 ±0.3% | 0.88 ±0.2% | 0.91 ±0.5% | 0.98 ±0.4% | 0.87 ±0.6% |
| canterbury-large/bible.txt | 4047392 | 22.0 | 867.7 ±0.7% | 0.54 ±0.5% | 0.49 ±0.3% | 0.97 ±0.5% | 0.53 ±0.8% |
| canterbury-large/world192.txt | 2473400 | 19.2 | 793.3 ±0.3% | 0.62 ±0.5% | 0.56 ±0.5% | 0.97 ±0.5% | 0.60 ±0.5% |
| http/html-1kx1024 | 1048576 | 30.3 | 219.6 ±0.2% | 0.80 ±0.0% | 0.81 ±0.1% | 0.99 ±0.1% | 0.80 ±0.2% |
| http/html-16kx64 | 1048576 | 16.8 | 660.0 ±0.2% | 0.68 ±0.0% | 0.63 ±0.1% | 0.98 ±0.3% | 0.66 ±0.1% |
| http/html-1m | 1048576 | 13.0 | 1185.8 ±0.3% | 0.59 ±0.1% | 0.50 ±0.3% | 0.96 ±0.7% | 0.57 ±0.2% |
| http/json-1kx1024 | 1048576 | 18.2 | 257.9 ±0.2% | 0.84 ±0.4% | 0.83 ±0.0% | 0.97 ±0.1% | 0.83 ±0.1% |
| http/json-16kx64 | 1048576 | 8.9 | 1005.1 ±0.1% | 0.66 ±0.1% | 0.59 ±0.1% | 0.97 ±0.2% | 0.62 ±0.1% |
| http/json-1m | 1048576 | 7.7 | 1379.4 ±0.4% | 0.60 ±0.3% | 0.52 ±0.5% | 0.95 ±0.7% | 0.56 ±0.1% |
| http/js-1kx1024 | 1048576 | 35.1 | 205.4 ±0.2% | 0.79 ±0.5% | 0.79 ±0.2% | 0.99 ±0.2% | 0.78 ±0.2% |
| http/js-16kx64 | 1048576 | 20.7 | 564.0 ±0.1% | 0.67 ±0.2% | 0.62 ±0.1% | 0.98 ±0.1% | 0.65 ±0.2% |
| http/js-1m | 1048576 | 14.0 | 1074.8 ±0.9% | 0.59 ±0.5% | 0.51 ±0.4% | 0.96 ±0.8% | 0.57 ±0.6% |
| http/css-1kx1024 | 1048576 | 22.5 | 243.3 ±0.2% | 0.82 ±0.1% | 0.81 ±0.1% | 0.98 ±0.3% | 0.81 ±0.4% |
| http/css-16kx64 | 1048576 | 11.7 | 886.0 ±0.1% | 0.65 ±0.1% | 0.57 ±0.1% | 0.98 ±0.1% | 0.64 ±0.1% |
| http/css-1m | 1048576 | 2.4 | 4625.9 ±0.3% | 0.64 ±1.2% | 0.35 ±0.5% | 0.89 ±0.9% | 0.58 ±0.6% |
| shuffled/dickens-1m | 1048576 | 56.8 | 385.8 ±0.5% | 0.88 ±0.3% | 0.94 ±0.5% | 0.99 ±0.3% | 0.87 ±0.3% |

## Encoding speed, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, MB/s | stdx 1, MB/s | stdx 1 checked, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 199.3 ± 0.4% | 174.0 ± 0.3% | 174.3 ± 0.6% | 0.87 |
| silesia/mozilla | 51220480 | 268.4 ± 0.3% | 273.0 ± 0.3% | 273.1 ± 0.3% | 1.02 |
| silesia/mr | 9970564 | 270.5 ± 0.3% | 247.9 ± 0.5% | 247.1 ± 0.4% | 0.92 |
| silesia/nci | 33553445 | 663.9 ± 0.7% | 559.1 ± 1.6% | 557.5 ± 1.5% | 0.84 |
| silesia/ooffice | 6152192 | 205.6 ± 0.6% | 202.2 ± 0.3% | 202.1 ± 0.5% | 0.98 |
| silesia/osdb | 10085684 | 290.6 ± 0.3% | 290.3 ± 1.4% | 289.7 ± 1.2% | 1.00 |
| silesia/reymont | 6627202 | 235.3 ± 0.5% | 235.3 ± 0.9% | 234.9 ± 0.7% | 1.00 |
| silesia/samba | 21606400 | 358.4 ± 0.2% | 339.7 ± 0.4% | 339.1 ± 0.5% | 0.95 |
| silesia/sao | 7251944 | 175.1 ± 0.4% | 181.1 ± 0.7% | 181.1 ± 0.5% | 1.03 |
| silesia/webster | 41458703 | 247.5 ± 0.1% | 221.0 ± 0.2% | 220.9 ± 0.2% | 0.89 |
| silesia/x-ray | 8474240 | 245.6 ± 0.2% | 260.3 ± 0.6% | 259.7 ± 0.8% | 1.06 |
| silesia/xml | 5345280 | 504.9 ± 0.8% | 468.9 ± 0.6% | 466.6 ± 0.5% | 0.93 |
| canterbury/alice29.txt | 152089 | 209.6 ± 0.3% | 184.8 ± 0.1% | 185.1 ± 0.3% | 0.88 |
| canterbury/asyoulik.txt | 125179 | 201.9 ± 0.4% | 168.4 ± 0.2% | 168.4 ± 0.3% | 0.83 |
| canterbury/cp.html | 24603 | 265.7 ± 0.9% | 235.2 ± 0.5% | 243.1 ± 0.6% | 0.89 |
| canterbury/fields.c | 11150 | 283.9 ± 0.6% | 334.5 ± 0.8% | 338.0 ± 0.6% | 1.18 |
| canterbury/grammar.lsp | 3721 | 237.4 ± 0.5% | 251.3 ± 0.9% | 252.3 ± 0.7% | 1.06 |
| canterbury/kennedy.xls | 1029744 | 348.3 ± 0.6% | 433.4 ± 0.3% | 433.2 ± 0.4% | 1.24 |
| canterbury/lcet10.txt | 426754 | 223.2 ± 0.9% | 201.5 ± 0.4% | 201.6 ± 0.4% | 0.90 |
| canterbury/plrabn12.txt | 481861 | 188.0 ± 0.7% | 162.8 ± 0.4% | 162.4 ± 0.2% | 0.87 |
| canterbury/ptt5 | 513216 | 700.1 ± 0.8% | 510.2 ± 0.5% | 507.2 ± 0.6% | 0.73 |
| canterbury/sum | 38240 | 274.1 ± 0.8% | 219.8 ± 0.3% | 221.0 ± 0.2% | 0.80 |
| canterbury/xargs.1 | 4227 | 209.3 ± 0.5% | 230.8 ± 1.1% | 231.1 ± 1.0% | 1.10 |
| canterbury-large/E.coli | 4638690 | 261.9 ± 0.7% | 611.6 ± 0.7% | 613.8 ± 0.4% | 2.34 |
| canterbury-large/bible.txt | 4047392 | 245.8 ± 0.4% | 222.7 ± 0.4% | 223.3 ± 0.4% | 0.91 |
| canterbury-large/world192.txt | 2473400 | 264.8 ± 0.6% | 247.4 ± 0.2% | 247.6 ± 0.5% | 0.93 |
| http/html-1kx1024 | 1048576 | 105.3 ± 0.2% | 121.6 ± 0.1% | 122.2 ± 0.2% | 1.16 |
| http/html-16kx64 | 1048576 | 301.0 ± 0.1% | 295.4 ± 0.1% | 295.8 ± 0.1% | 0.98 |
| http/html-1m | 1048576 | 398.0 ± 0.7% | 350.7 ± 0.2% | 351.5 ± 0.2% | 0.88 |
| http/json-1kx1024 | 1048576 | 137.5 ± 0.2% | 157.0 ± 0.1% | 157.2 ± 0.2% | 1.14 |
| http/json-16kx64 | 1048576 | 447.4 ± 0.2% | 480.3 ± 0.3% | 479.2 ± 0.2% | 1.07 |
| http/json-1m | 1048576 | 556.8 ± 0.5% | 509.0 ± 0.4% | 507.8 ± 0.5% | 0.91 |
| http/js-1kx1024 | 1048576 | 97.5 ± 0.2% | 109.7 ± 0.1% | 110.1 ± 0.3% | 1.13 |
| http/js-16kx64 | 1048576 | 258.9 ± 0.1% | 253.9 ± 0.2% | 254.4 ± 0.2% | 0.98 |
| http/js-1m | 1048576 | 367.2 ± 0.2% | 334.2 ± 0.3% | 334.3 ± 0.2% | 0.91 |
| http/css-1kx1024 | 1048576 | 122.7 ± 0.2% | 139.7 ± 0.2% | 140.5 ± 0.2% | 1.14 |
| http/css-16kx64 | 1048576 | 380.1 ± 0.1% | 399.3 ± 0.2% | 399.9 ± 0.2% | 1.05 |
| http/css-1m | 1048576 | 582.5 ± 0.8% | 622.3 ± 0.5% | 620.8 ± 0.3% | 1.07 |
| shuffled/dickens-1m | 1048576 | 295.5 ± 0.2% | 645.2 ± 0.5% | 644.9 ± 0.5% | 2.18 |

## Encoding ratio, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, ratio | stdx 1, ratio | stdx 1 checked, ratio | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 2.434 | 2.550 | 2.550 | 1.047 |
| silesia/mozilla | 51220480 | 2.465 | 2.660 | 2.660 | 1.079 |
| silesia/mr | 9970564 | 2.625 | 2.783 | 2.783 | 1.060 |
| silesia/nci | 33553445 | 9.253 | 10.255 | 10.255 | 1.108 |
| silesia/ooffice | 6152192 | 1.734 | 1.872 | 1.872 | 1.080 |
| silesia/osdb | 10085684 | 2.631 | 2.832 | 2.832 | 1.076 |
| silesia/reymont | 6627202 | 2.988 | 3.245 | 3.245 | 1.086 |
| silesia/samba | 21606400 | 3.745 | 4.052 | 4.052 | 1.082 |
| silesia/sao | 7251944 | 1.200 | 1.245 | 1.245 | 1.038 |
| silesia/webster | 41458703 | 2.991 | 3.206 | 3.206 | 1.072 |
| silesia/x-ray | 8474240 | 1.252 | 1.301 | 1.301 | 1.039 |
| silesia/xml | 5345280 | 6.493 | 7.377 | 7.377 | 1.136 |
| canterbury/alice29.txt | 152089 | 2.523 | 2.648 | 2.648 | 1.050 |
| canterbury/asyoulik.txt | 125179 | 2.344 | 2.436 | 2.436 | 1.039 |
| canterbury/cp.html | 24603 | 2.682 | 2.909 | 2.909 | 1.085 |
| canterbury/fields.c | 11150 | 2.965 | 3.315 | 3.315 | 1.118 |
| canterbury/grammar.lsp | 3721 | 2.665 | 2.871 | 2.871 | 1.077 |
| canterbury/kennedy.xls | 1029744 | 5.958 | 8.725 | 8.725 | 1.465 |
| canterbury/lcet10.txt | 426754 | 2.693 | 2.858 | 2.858 | 1.061 |
| canterbury/plrabn12.txt | 481861 | 2.298 | 2.366 | 2.366 | 1.030 |
| canterbury/ptt5 | 513216 | 8.738 | 9.019 | 9.019 | 1.032 |
| canterbury/sum | 38240 | 2.673 | 2.835 | 2.835 | 1.060 |
| canterbury/xargs.1 | 4227 | 2.178 | 2.305 | 2.305 | 1.058 |
| canterbury-large/E.coli | 4638690 | 3.275 | 3.989 | 3.989 | 1.218 |
| canterbury-large/bible.txt | 4047392 | 3.037 | 3.280 | 3.280 | 1.080 |
| canterbury-large/world192.txt | 2473400 | 3.090 | 3.401 | 3.401 | 1.101 |
| http/html-1kx1024 | 1048576 | 2.436 | 2.648 | 2.648 | 1.087 |
| http/html-16kx64 | 1048576 | 4.129 | 4.562 | 4.562 | 1.105 |
| http/html-1m | 1048576 | 5.017 | 5.453 | 5.453 | 1.087 |
| http/json-1kx1024 | 1048576 | 4.117 | 4.820 | 4.820 | 1.171 |
| http/json-16kx64 | 1048576 | 6.727 | 7.702 | 7.702 | 1.145 |
| http/json-1m | 1048576 | 7.602 | 7.833 | 7.833 | 1.030 |
| http/js-1kx1024 | 1048576 | 2.143 | 2.332 | 2.332 | 1.088 |
| http/js-16kx64 | 1048576 | 3.416 | 3.844 | 3.844 | 1.125 |
| http/js-1m | 1048576 | 4.521 | 5.045 | 5.045 | 1.116 |
| http/css-1kx1024 | 1048576 | 3.229 | 3.609 | 3.609 | 1.118 |
| http/css-16kx64 | 1048576 | 5.368 | 6.005 | 6.005 | 1.119 |
| http/css-1m | 1048576 | 7.511 | 10.397 | 10.397 | 1.384 |
| shuffled/dickens-1m | 1048576 | 1.760 | 1.759 | 1.759 | 1.000 |

## Encoding speed, level 5 at WBITS 22

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q5, MB/s | stdx 5, MB/s | stdx / Google |
|---|---|---|---|---|
| silesia/dickens | 10192446 | 34.1 ± 8.2% | 48.7 ± 0.2% | 1.43 |
| silesia/mozilla | 51220480 | 55.0 ± 0.3% | 58.5 ± 0.4% | 1.06 |
| silesia/mr | 9970564 | 42.8 ± 17.5% | 55.8 ± 0.9% | 1.30 |
| silesia/nci | 33553445 | 114.7 ± 0.3% | 130.2 ± 0.4% | 1.13 |
| silesia/ooffice | 6152192 | 38.8 ± 0.5% | 46.7 ± 0.5% | 1.20 |
| silesia/osdb | 10085684 | 51.3 ± 0.1% | 69.6 ± 0.6% | 1.36 |
| silesia/reymont | 6627202 | 43.8 ± 0.4% | 56.9 ± 1.1% | 1.30 |
| silesia/samba | 21606400 | 74.0 ± 14.4% | 83.3 ± 0.2% | 1.13 |
| silesia/sao | 7251944 | 31.0 ± 0.3% | 38.8 ± 0.4% | 1.25 |
| silesia/webster | 41458703 | 46.6 ± 0.7% | 61.3 ± 0.3% | 1.32 |
| silesia/x-ray | 8474240 | 33.5 ± 1.0% | 40.8 ± 0.6% | 1.22 |
| silesia/xml | 5345280 | 110.1 ± 0.6% | 131.0 ± 1.0% | 1.19 |
| canterbury/alice29.txt | 152089 | 43.2 ± 0.7% | 57.2 ± 1.0% | 1.32 |
| canterbury/asyoulik.txt | 125179 | 40.6 ± 0.2% | 51.7 ± 0.6% | 1.27 |
| canterbury/cp.html | 24603 | 55.5 ± 0.8% | 72.7 ± 0.7% | 1.31 |
| canterbury/fields.c | 11150 | 57.6 ± 1.4% | 83.8 ± 0.4% | 1.45 |
| canterbury/grammar.lsp | 3721 | 56.6 ± 0.7% | 86.9 ± 0.5% | 1.53 |
| canterbury/kennedy.xls | 1029744 | 72.7 ± 0.4% | 67.5 ± 0.4% | 0.93 |
| canterbury/lcet10.txt | 426754 | 44.4 ± 0.5% | 58.6 ± 1.0% | 1.32 |
| canterbury/plrabn12.txt | 481861 | 36.2 ± 0.6% | 46.9 ± 0.5% | 1.30 |
| canterbury/ptt5 | 513216 | 125.3 ± 0.7% | 121.2 ± 1.0% | 0.97 |
| canterbury/sum | 38240 | 52.1 ± 0.5% | 60.5 ± 0.3% | 1.16 |
| canterbury/xargs.1 | 4227 | 48.6 ± 0.6% | 76.6 ± 0.4% | 1.58 |
| canterbury-large/E.coli | 4638690 | 37.6 ± 0.4% | 110.5 ± 0.4% | 2.94 |
| canterbury-large/bible.txt | 4047392 | 43.6 ± 0.7% | 58.5 ± 1.4% | 1.34 |
| canterbury-large/world192.txt | 2473400 | 49.3 ± 0.7% | 72.0 ± 0.9% | 1.46 |
| http/html-1kx1024 | 1048576 | 32.0 ± 0.6% | 53.6 ± 0.5% | 1.67 |
| http/html-16kx64 | 1048576 | 72.5 ± 0.5% | 94.3 ± 1.1% | 1.30 |
| http/html-1m | 1048576 | 75.5 ± 0.7% | 101.2 ± 1.1% | 1.34 |
| http/json-1kx1024 | 1048576 | 42.9 ± 0.3% | 73.1 ± 0.7% | 1.70 |
| http/json-16kx64 | 1048576 | 94.9 ± 0.3% | 106.3 ± 0.5% | 1.12 |
| http/json-1m | 1048576 | 94.2 ± 0.5% | 97.4 ± 0.9% | 1.03 |
| http/js-1kx1024 | 1048576 | 29.1 ± 1.4% | 48.1 ± 6.6% | 1.65 |
| http/js-16kx64 | 1048576 | 60.9 ± 0.9% | 80.7 ± 0.3% | 1.33 |
| http/js-1m | 1048576 | 66.9 ± 0.6% | 92.4 ± 1.5% | 1.38 |
| http/css-1kx1024 | 1048576 | 39.4 ± 0.2% | 66.5 ± 0.4% | 1.69 |
| http/css-16kx64 | 1048576 | 91.0 ± 0.6% | 116.4 ± 0.7% | 1.28 |
| http/css-1m | 1048576 | 238.6 ± 0.4% | 289.3 ± 0.7% | 1.21 |
| shuffled/dickens-1m | 1048576 | 34.2 ± 0.6% | 81.7 ± 1.3% | 2.39 |

## Encoding ratio, level 5 at WBITS 22

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q5, ratio | stdx 5, ratio | stdx / Google |
|---|---|---|---|---|
| silesia/dickens | 10192446 | 3.014 | 2.959 | 0.982 |
| silesia/mozilla | 51220480 | 3.109 | 3.023 | 0.972 |
| silesia/mr | 9970564 | 3.061 | 3.019 | 0.986 |
| silesia/nci | 33553445 | 15.017 | 14.938 | 0.995 |
| silesia/ooffice | 6152192 | 2.158 | 2.117 | 0.981 |
| silesia/osdb | 10085684 | 3.058 | 2.973 | 0.972 |
| silesia/reymont | 6627202 | 3.872 | 3.821 | 0.987 |
| silesia/samba | 21606400 | 4.843 | 4.798 | 0.991 |
| silesia/sao | 7251944 | 1.378 | 1.376 | 0.998 |
| silesia/webster | 41458703 | 3.911 | 3.823 | 0.977 |
| silesia/x-ray | 8474240 | 1.540 | 1.562 | 1.014 |
| silesia/xml | 5345280 | 10.264 | 10.143 | 0.988 |
| canterbury/alice29.txt | 152089 | 2.880 | 2.910 | 1.010 |
| canterbury/asyoulik.txt | 125179 | 2.631 | 2.637 | 1.002 |
| canterbury/cp.html | 24603 | 3.171 | 3.189 | 1.005 |
| canterbury/fields.c | 11150 | 3.702 | 3.714 | 1.003 |
| canterbury/grammar.lsp | 3721 | 3.135 | 3.103 | 0.990 |
| canterbury/kennedy.xls | 1029744 | 14.403 | 15.123 | 1.050 |
| canterbury/lcet10.txt | 426754 | 3.185 | 3.258 | 1.023 |
| canterbury/plrabn12.txt | 481861 | 2.590 | 2.640 | 1.019 |
| canterbury/ptt5 | 513216 | 10.602 | 10.499 | 0.990 |
| canterbury/sum | 38240 | 3.307 | 3.266 | 0.987 |
| canterbury/xargs.1 | 4227 | 2.554 | 2.595 | 1.016 |
| canterbury-large/E.coli | 4638690 | 3.476 | 3.999 | 1.151 |
| canterbury-large/bible.txt | 4047392 | 3.821 | 3.798 | 0.994 |
| canterbury-large/world192.txt | 2473400 | 4.421 | 4.228 | 0.956 |
| http/html-1kx1024 | 1048576 | 3.003 | 2.992 | 0.996 |
| http/html-16kx64 | 1048576 | 5.274 | 5.282 | 1.002 |
| http/html-1m | 1048576 | 6.652 | 6.624 | 0.996 |
| http/json-1kx1024 | 1048576 | 5.358 | 5.197 | 0.970 |
| http/json-16kx64 | 1048576 | 9.313 | 9.299 | 0.999 |
| http/json-1m | 1048576 | 10.074 | 10.137 | 1.006 |
| http/js-1kx1024 | 1048576 | 2.615 | 2.593 | 0.992 |
| http/js-16kx64 | 1048576 | 4.333 | 4.347 | 1.003 |
| http/js-1m | 1048576 | 6.112 | 6.113 | 1.000 |
| http/css-1kx1024 | 1048576 | 4.293 | 4.268 | 0.994 |
| http/css-16kx64 | 1048576 | 7.638 | 7.567 | 0.991 |
| http/css-1m | 1048576 | 34.430 | 33.700 | 0.979 |
| shuffled/dickens-1m | 1048576 | 1.662 | 1.748 | 1.052 |

## Encoding, Google's brotli

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Quality | WBITS | Google, MB/s | Ratio |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 1 | 22 | 183.1 ± 0.9% | 2.522 |
| silesia/mozilla | 51220480 | 1 | 22 | 227.4 ± 0.2% | 2.516 |
| silesia/mr | 9970564 | 1 | 22 | 224.6 ± 0.8% | 2.658 |
| silesia/nci | 33553445 | 1 | 22 | 654.2 ± 5.3% | 9.472 |
| silesia/ooffice | 6152192 | 1 | 22 | 168.0 ± 0.5% | 1.770 |
| silesia/osdb | 10085684 | 1 | 22 | 239.8 ± 0.9% | 2.731 |
| silesia/reymont | 6627202 | 1 | 22 | 234.7 ± 0.3% | 3.052 |
| silesia/samba | 21606400 | 1 | 22 | 332.7 ± 0.7% | 3.880 |
| silesia/sao | 7251944 | 1 | 22 | 136.5 ± 0.8% | 1.226 |
| silesia/webster | 41458703 | 1 | 22 | 219.0 ± 0.2% | 3.080 |
| silesia/x-ray | 8474240 | 1 | 22 | 189.7 ± 0.5% | 1.267 |
| silesia/xml | 5345280 | 1 | 22 | 522.9 ± 0.4% | 6.994 |
| canterbury/alice29.txt | 152089 | 1 | 22 | 210.7 ± 0.4% | 2.523 |
| canterbury/asyoulik.txt | 125179 | 1 | 22 | 201.7 ± 0.6% | 2.344 |
| canterbury/cp.html | 24603 | 1 | 22 | 270.1 ± 1.5% | 2.682 |
| canterbury/fields.c | 11150 | 1 | 22 | 285.6 ± 0.5% | 2.965 |
| canterbury/grammar.lsp | 3721 | 1 | 22 | 236.7 ± 0.3% | 2.665 |
| canterbury/kennedy.xls | 1029744 | 1 | 22 | 342.0 ± 0.3% | 6.009 |
| canterbury/lcet10.txt | 426754 | 1 | 22 | 223.0 ± 0.5% | 2.755 |
| canterbury/plrabn12.txt | 481861 | 1 | 22 | 184.2 ± 0.4% | 2.338 |
| canterbury/ptt5 | 513216 | 1 | 22 | 705.5 ± 0.4% | 8.698 |
| canterbury/sum | 38240 | 1 | 22 | 278.5 ± 1.3% | 2.673 |
| canterbury/xargs.1 | 4227 | 1 | 22 | 208.6 ± 0.2% | 2.178 |
| canterbury-large/E.coli | 4638690 | 1 | 22 | 269.6 ± 1.0% | 3.283 |
| canterbury-large/bible.txt | 4047392 | 1 | 22 | 237.2 ± 0.3% | 3.128 |
| canterbury-large/world192.txt | 2473400 | 1 | 22 | 243.5 ± 0.6% | 3.264 |
| http/html-1kx1024 | 1048576 | 1 | 22 | 105.7 ± 0.1% | 2.436 |
| http/html-16kx64 | 1048576 | 1 | 22 | 301.9 ± 0.2% | 4.129 |
| http/html-1m | 1048576 | 1 | 22 | 391.0 ± 0.4% | 5.112 |
| http/json-1kx1024 | 1048576 | 1 | 22 | 137.6 ± 0.3% | 4.117 |
| http/json-16kx64 | 1048576 | 1 | 22 | 448.3 ± 0.3% | 6.727 |
| http/json-1m | 1048576 | 1 | 22 | 557.5 ± 0.5% | 7.629 |
| http/js-1kx1024 | 1048576 | 1 | 22 | 97.6 ± 0.1% | 2.143 |
| http/js-16kx64 | 1048576 | 1 | 22 | 260.0 ± 0.4% | 3.416 |
| http/js-1m | 1048576 | 1 | 22 | 363.4 ± 0.4% | 4.651 |
| http/css-1kx1024 | 1048576 | 1 | 22 | 122.8 ± 0.4% | 3.229 |
| http/css-16kx64 | 1048576 | 1 | 22 | 381.3 ± 0.2% | 5.368 |
| http/css-1m | 1048576 | 1 | 22 | 734.5 ± 0.6% | 9.626 |
| shuffled/dickens-1m | 1048576 | 1 | 22 | 292.8 ± 0.7% | 1.760 |

## stdx built ReleaseFast against Google's brotli, quality 11, window 22 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 451.3 ±0.5% | 598.7 ±0.5% | 1.33 |
| silesia/mozilla | 51220480 | 27.5 | 355.9 ±0.3% | 467.3 ±0.7% | 1.31 |
| silesia/mr | 9970564 | 28.3 | 321.8 ±0.4% | 452.4 ±1.0% | 1.41 |
| silesia/nci | 33553445 | 4.8 | 1615.2 ±0.4% | 2064.7 ±1.2% | 1.28 |
| silesia/ooffice | 6152192 | 40.3 | 247.5 ±0.2% | 304.7 ±0.5% | 1.23 |
| silesia/osdb | 10085684 | 28.0 | 389.8 ±0.4% | 576.2 ±1.4% | 1.48 |
| silesia/reymont | 6627202 | 20.2 | 614.2 ±0.4% | 832.0 ±0.7% | 1.35 |
| silesia/samba | 21606400 | 17.7 | 636.7 ±0.5% | 889.9 ±0.5% | 1.40 |
| silesia/sao | 7251944 | 63.3 | 194.7 ±0.3% | 296.0 ±0.7% | 1.52 |
| silesia/webster | 41458703 | 21.2 | 555.1 ±0.2% | 727.5 ±0.7% | 1.31 |
| silesia/x-ray | 8474240 | 55.3 | 167.1 ±0.5% | 204.5 ±0.6% | 1.22 |
| silesia/xml | 5345280 | 8.1 | 1313.7 ±0.5% | 1911.5 ±0.7% | 1.46 |
| canterbury/alice29.txt | 152089 | 30.6 | 384.1 ±0.1% | 572.8 ±0.5% | 1.49 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 327.3 ±0.2% | 489.4 ±1.4% | 1.50 |
| canterbury/cp.html | 24603 | 28.0 | 378.8 ±1.4% | 616.6 ±3.8% | 1.63 |
| canterbury/fields.c | 11150 | 24.4 | 491.7 ±1.2% | 728.4 ±0.4% | 1.48 |
| canterbury/grammar.lsp | 3721 | 30.2 | 346.9 ±0.4% | 501.5 ±0.1% | 1.45 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 621.1 ±0.6% | 909.5 ±0.7% | 1.46 |
| canterbury/lcet10.txt | 426754 | 26.6 | 441.2 ±0.4% | 665.7 ±0.2% | 1.51 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 375.2 ±0.3% | 554.2 ±0.3% | 1.48 |
| canterbury/ptt5 | 513216 | 8.0 | 795.6 ±0.3% | 1448.7 ±0.2% | 1.82 |
| canterbury/sum | 38240 | 26.5 | 315.3 ±0.2% | 426.4 ±0.9% | 1.35 |
| canterbury/xargs.1 | 4227 | 34.6 | 311.0 ±0.8% | 429.1 ±0.1% | 1.38 |
| canterbury-large/E.coli | 4638690 | 24.5 | 403.7 ±0.5% | 495.1 ±0.3% | 1.23 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 608.0 ±0.7% | 857.9 ±0.6% | 1.41 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 586.2 ±0.7% | 790.6 ±0.5% | 1.35 |
| http/html-1kx1024 | 1048576 | 30.3 | 189.7 ±0.1% | 236.5 ±0.1% | 1.25 |
| http/html-16kx64 | 1048576 | 16.8 | 505.4 ±0.0% | 686.9 ±0.2% | 1.36 |
| http/html-1m | 1048576 | 13.0 | 848.2 ±0.5% | 1198.8 ±0.2% | 1.41 |
| http/json-1kx1024 | 1048576 | 18.2 | 235.9 ±0.1% | 281.7 ±0.2% | 1.19 |
| http/json-16kx64 | 1048576 | 8.9 | 771.0 ±0.0% | 1035.4 ±0.2% | 1.34 |
| http/json-1m | 1048576 | 7.7 | 1001.2 ±0.6% | 1396.1 ±0.5% | 1.39 |
| http/js-1kx1024 | 1048576 | 35.1 | 171.8 ±0.2% | 219.6 ±0.3% | 1.28 |
| http/js-16kx64 | 1048576 | 20.7 | 424.3 ±0.2% | 583.0 ±0.2% | 1.37 |
| http/js-1m | 1048576 | 14.0 | 787.2 ±0.4% | 1093.6 ±0.3% | 1.39 |
| http/css-1kx1024 | 1048576 | 22.5 | 220.6 ±0.1% | 262.8 ±0.1% | 1.19 |
| http/css-16kx64 | 1048576 | 11.7 | 688.4 ±0.1% | 923.6 ±0.1% | 1.34 |
| http/css-1m | 1048576 | 2.4 | 1398.6 ±0.5% | 4768.5 ±0.5% | 3.41 |
| shuffled/dickens-1m | 1048576 | 56.8 | 327.4 ±0.7% | 385.0 ±0.9% | 1.18 |
