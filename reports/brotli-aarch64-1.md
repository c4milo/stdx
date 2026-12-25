# bench-brotli

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
| Google | 1.2.0 |

## Decoding, quality 11, window 22

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 417.1 ±0.4% | 538.1 ±1.3% | 1.29 |
| silesia/mozilla | 51220480 | 27.5 | 347.8 ±0.2% | 444.6 ±1.0% | 1.28 |
| silesia/mr | 9970564 | 28.3 | 305.9 ±1.2% | 408.3 ±2.5% | 1.33 |
| silesia/nci | 33553445 | 4.8 | 1542.9 ±0.4% | 1842.9 ±4.3% | 1.19 |
| silesia/ooffice | 6152192 | 40.3 | 238.0 ±0.6% | 286.9 ±1.2% | 1.21 |
| silesia/osdb | 10085684 | 28.0 | 369.6 ±0.9% | 525.7 ±4.8% | 1.42 |
| silesia/reymont | 6627202 | 20.2 | 568.1 ±0.9% | 748.3 ±0.9% | 1.32 |
| silesia/samba | 21606400 | 17.7 | 621.5 ±0.9% | 838.8 ±2.0% | 1.35 |
| silesia/sao | 7251944 | 63.3 | 187.7 ±1.4% | 278.7 ±1.7% | 1.49 |
| silesia/webster | 41458703 | 21.2 | 510.4 ±1.7% | 630.1 ±2.9% | 1.23 |
| silesia/x-ray | 8474240 | 55.3 | 158.2 ±1.2% | 186.9 ±1.8% | 1.18 |
| silesia/xml | 5345280 | 8.1 | 1295.6 ±0.6% | 1863.1 ±0.4% | 1.44 |
| canterbury/alice29.txt | 152089 | 30.6 | 382.1 ±0.1% | 560.1 ±0.5% | 1.47 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 326.7 ±0.2% | 482.5 ±0.4% | 1.48 |
| canterbury/cp.html | 24603 | 28.0 | 378.0 ±0.7% | 576.9 ±3.4% | 1.53 |
| canterbury/fields.c | 11150 | 24.4 | 491.4 ±1.7% | 688.6 ±0.3% | 1.40 |
| canterbury/grammar.lsp | 3721 | 30.2 | 349.0 ±0.3% | 470.7 ±0.3% | 1.35 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 617.8 ±0.4% | 880.2 ±0.6% | 1.42 |
| canterbury/lcet10.txt | 426754 | 26.6 | 437.0 ±0.3% | 647.1 ±0.2% | 1.48 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 374.3 ±0.3% | 544.9 ±0.3% | 1.46 |
| canterbury/ptt5 | 513216 | 8.0 | 792.9 ±1.7% | 1439.9 ±0.6% | 1.82 |
| canterbury/sum | 38240 | 26.5 | 313.9 ±0.3% | 411.9 ±0.5% | 1.31 |
| canterbury/xargs.1 | 4227 | 34.6 | 312.7 ±0.4% | 397.9 ±0.2% | 1.27 |
| canterbury-large/E.coli | 4638690 | 24.5 | 403.3 ±0.6% | 493.8 ±0.3% | 1.22 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 584.8 ±0.7% | 807.3 ±0.2% | 1.38 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 573.6 ±0.4% | 747.2 ±0.6% | 1.30 |
| http/html-1kx1024 | 1048576 | 30.3 | 190.2 ±0.2% | 219.2 ±0.2% | 1.15 |
| http/html-16kx64 | 1048576 | 16.8 | 504.0 ±0.2% | 658.8 ±0.1% | 1.31 |
| http/html-1m | 1048576 | 13.0 | 832.9 ±0.9% | 1171.4 ±0.6% | 1.41 |
| http/json-1kx1024 | 1048576 | 18.2 | 238.2 ±0.1% | 258.2 ±0.1% | 1.08 |
| http/json-16kx64 | 1048576 | 8.9 | 769.5 ±0.1% | 1006.3 ±0.1% | 1.31 |
| http/json-1m | 1048576 | 7.7 | 990.3 ±0.4% | 1374.2 ±0.5% | 1.39 |
| http/js-1kx1024 | 1048576 | 35.1 | 172.1 ±0.1% | 205.0 ±0.2% | 1.19 |
| http/js-16kx64 | 1048576 | 20.7 | 423.3 ±0.2% | 562.1 ±0.2% | 1.33 |
| http/js-1m | 1048576 | 14.0 | 776.1 ±0.7% | 1048.1 ±0.4% | 1.35 |
| http/css-1kx1024 | 1048576 | 22.5 | 222.4 ±0.1% | 242.8 ±0.1% | 1.09 |
| http/css-16kx64 | 1048576 | 11.7 | 687.1 ±0.1% | 877.0 ±0.4% | 1.28 |
| http/css-1m | 1048576 | 2.4 | 1384.7 ±0.6% | 4602.8 ±0.8% | 3.32 |
| shuffled/dickens-1m | 1048576 | 56.8 | 333.8 ±0.2% | 385.8 ±0.5% | 1.16 |

## stdx's fast path against its checked path

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 108.3 ±2.3% | 534.2 ±1.4% | 4.93 |
| silesia/mozilla | 51220480 | 27.5 | 108.4 ±0.8% | 443.1 ±1.4% | 4.09 |
| silesia/mr | 9970564 | 28.3 | 105.1 ±2.6% | 408.1 ±3.2% | 3.88 |
| silesia/nci | 33553445 | 4.8 | 211.5 ±0.4% | 1886.8 ±2.2% | 8.92 |
| silesia/ooffice | 6152192 | 40.3 | 81.9 ±1.3% | 291.0 ±1.0% | 3.56 |
| silesia/osdb | 10085684 | 28.0 | 121.0 ±0.7% | 540.2 ±0.9% | 4.47 |
| silesia/reymont | 6627202 | 20.2 | 134.1 ±1.4% | 760.5 ±0.4% | 5.67 |
| silesia/samba | 21606400 | 17.7 | 152.1 ±0.3% | 853.2 ±1.2% | 5.61 |
| silesia/sao | 7251944 | 63.3 | 78.3 ±1.1% | 284.7 ±1.5% | 3.64 |
| silesia/webster | 41458703 | 21.2 | 126.0 ±1.0% | 650.4 ±3.1% | 5.16 |
| silesia/x-ray | 8474240 | 55.3 | 66.7 ±1.9% | 191.4 ±1.2% | 2.87 |
| silesia/xml | 5345280 | 8.1 | 198.1 ±0.2% | 1873.9 ±0.4% | 9.46 |
| canterbury/alice29.txt | 152089 | 30.6 | 108.5 ±0.2% | 561.5 ±0.5% | 5.18 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 100.2 ±0.1% | 482.2 ±0.9% | 4.81 |
| canterbury/cp.html | 24603 | 28.0 | 112.4 ±0.2% | 602.9 ±4.0% | 5.37 |
| canterbury/fields.c | 11150 | 24.4 | 116.5 ±0.1% | 698.3 ±0.3% | 6.00 |
| canterbury/grammar.lsp | 3721 | 30.2 | 99.5 ±0.3% | 471.7 ±0.2% | 4.74 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 128.9 ±0.2% | 878.1 ±0.3% | 6.81 |
| canterbury/lcet10.txt | 426754 | 26.6 | 120.0 ±0.1% | 651.6 ±0.5% | 5.43 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 105.5 ±0.2% | 551.3 ±0.3% | 5.22 |
| canterbury/ptt5 | 513216 | 8.0 | 186.8 ±0.2% | 1455.8 ±0.5% | 7.79 |
| canterbury/sum | 38240 | 26.5 | 97.1 ±0.3% | 422.6 ±2.1% | 4.35 |
| canterbury/xargs.1 | 4227 | 34.6 | 91.6 ±0.1% | 399.8 ±0.2% | 4.36 |
| canterbury-large/E.coli | 4638690 | 24.5 | 108.4 ±0.1% | 493.3 ±0.3% | 4.55 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 132.6 ±1.0% | 816.3 ±0.6% | 6.16 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 141.6 ±0.7% | 763.1 ±0.5% | 5.39 |
| http/html-1kx1024 | 1048576 | 30.3 | 84.8 ±0.2% | 220.2 ±0.2% | 2.60 |
| http/html-16kx64 | 1048576 | 16.8 | 139.0 ±0.1% | 659.6 ±0.2% | 4.74 |
| http/html-1m | 1048576 | 13.0 | 166.8 ±0.3% | 1178.0 ±0.4% | 7.06 |
| http/json-1kx1024 | 1048576 | 18.2 | 99.3 ±0.1% | 258.1 ±0.1% | 2.60 |
| http/json-16kx64 | 1048576 | 8.9 | 162.8 ±0.0% | 1007.0 ±0.2% | 6.18 |
| http/json-1m | 1048576 | 7.7 | 175.5 ±0.1% | 1378.6 ±0.2% | 7.86 |
| http/js-1kx1024 | 1048576 | 35.1 | 78.5 ±0.1% | 205.5 ±0.2% | 2.62 |
| http/js-16kx64 | 1048576 | 20.7 | 124.8 ±0.1% | 561.3 ±0.2% | 4.50 |
| http/js-1m | 1048576 | 14.0 | 160.1 ±0.2% | 1062.9 ±0.7% | 6.64 |
| http/css-1kx1024 | 1048576 | 22.5 | 94.4 ±0.1% | 243.4 ±0.2% | 2.58 |
| http/css-16kx64 | 1048576 | 11.7 | 156.7 ±0.1% | 884.3 ±0.2% | 5.64 |
| http/css-1m | 1048576 | 2.4 | 247.7 ±0.1% | 4653.6 ±0.7% | 18.79 |
| shuffled/dickens-1m | 1048576 | 56.8 | 92.4 ±0.1% | 385.7 ±0.3% | 4.18 |

## The claims, each off against the fast path with all on

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | S1 word refill off | S4 chunk copies off | S5 window once off | unchecked loop off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 540.0 ±1.5% | 0.56 ±2.4% | 0.55 ±2.8% | 0.98 ±1.4% | 0.54 ±1.8% |
| silesia/mozilla | 51220480 | 27.5 | 446.5 ±0.7% | 0.67 ±1.0% | 0.65 ±1.7% | 0.98 ±1.4% | 0.66 ±1.6% |
| silesia/mr | 9970564 | 28.3 | 406.0 ±3.3% | 0.64 ±1.5% | 0.63 ±2.0% | 0.99 ±1.1% | 0.63 ±2.2% |
| silesia/nci | 33553445 | 4.8 | 1851.0 ±3.3% | 0.66 ±0.9% | 0.51 ±2.5% | 0.95 ±3.5% | 0.64 ±1.8% |
| silesia/ooffice | 6152192 | 40.3 | 288.9 ±1.1% | 0.66 ±1.4% | 0.66 ±1.9% | 0.99 ±0.8% | 0.66 ±2.2% |
| silesia/osdb | 10085684 | 28.0 | 529.3 ±1.7% | 0.65 ±2.2% | 0.61 ±1.5% | 0.98 ±2.8% | 0.65 ±2.6% |
| silesia/reymont | 6627202 | 20.2 | 752.5 ±0.6% | 0.55 ±1.8% | 0.50 ±1.5% | 0.98 ±0.4% | 0.52 ±0.9% |
| silesia/samba | 21606400 | 17.7 | 844.6 ±1.2% | 0.64 ±1.0% | 0.58 ±1.2% | 0.97 ±1.2% | 0.63 ±0.8% |
| silesia/sao | 7251944 | 63.3 | 283.1 ±1.6% | 0.66 ±3.6% | 0.71 ±0.9% | 0.99 ±2.0% | 0.65 ±2.4% |
| silesia/webster | 41458703 | 21.2 | 650.6 ±3.3% | 0.56 ±1.9% | 0.54 ±2.3% | 0.98 ±1.5% | 0.56 ±4.3% |
| silesia/x-ray | 8474240 | 55.3 | 193.0 ±1.0% | 0.70 ±0.9% | 0.79 ±1.4% | 0.99 ±0.3% | 0.68 ±1.0% |
| silesia/xml | 5345280 | 8.1 | 1869.0 ±0.4% | 0.60 ±0.6% | 0.47 ±0.4% | 0.94 ±0.4% | 0.57 ±0.6% |
| canterbury/alice29.txt | 152089 | 30.6 | 568.0 ±1.2% | 0.59 ±0.2% | 0.54 ±0.4% | 0.98 ±0.4% | 0.57 ±0.1% |
| canterbury/asyoulik.txt | 125179 | 34.1 | 485.4 ±1.3% | 0.59 ±0.2% | 0.56 ±0.1% | 0.98 ±0.5% | 0.58 ±0.1% |
| canterbury/cp.html | 24603 | 28.0 | 607.1 ±1.7% | 0.59 ±0.2% | 0.56 ±0.8% | 0.98 ±1.0% | 0.55 ±0.2% |
| canterbury/fields.c | 11150 | 24.4 | 694.4 ±0.4% | 0.59 ±0.2% | 0.57 ±1.0% | 0.96 ±0.3% | 0.52 ±0.3% |
| canterbury/grammar.lsp | 3721 | 30.2 | 472.3 ±0.2% | 0.69 ±0.8% | 0.69 ±1.0% | 0.99 ±0.1% | 0.60 ±0.5% |
| canterbury/kennedy.xls | 1029744 | 6.0 | 889.2 ±0.3% | 0.58 ±0.3% | 0.53 ±0.2% | 0.96 ±0.4% | 0.50 ±0.2% |
| canterbury/lcet10.txt | 426754 | 26.6 | 649.3 ±0.5% | 0.60 ±0.2% | 0.55 ±0.2% | 0.97 ±0.2% | 0.59 ±0.3% |
| canterbury/plrabn12.txt | 481861 | 33.9 | 551.4 ±0.4% | 0.58 ±0.4% | 0.53 ±0.2% | 0.97 ±0.1% | 0.56 ±0.3% |
| canterbury/ptt5 | 513216 | 8.0 | 1449.3 ±0.3% | 0.67 ±0.3% | 0.47 ±0.1% | 0.95 ±0.3% | 0.66 ±0.0% |
| canterbury/sum | 38240 | 26.5 | 419.1 ±2.2% | 0.65 ±0.4% | 0.64 ±0.7% | 1.01 ±3.0% | 0.64 ±0.4% |
| canterbury/xargs.1 | 4227 | 34.6 | 396.8 ±0.3% | 0.70 ±0.7% | 0.71 ±1.0% | 0.98 ±0.3% | 0.61 ±0.4% |
| canterbury-large/E.coli | 4638690 | 24.5 | 494.0 ±0.6% | 0.88 ±0.4% | 0.91 ±0.4% | 0.98 ±0.7% | 0.87 ±0.1% |
| canterbury-large/bible.txt | 4047392 | 22.0 | 814.4 ±0.5% | 0.55 ±0.8% | 0.50 ±0.7% | 0.97 ±0.7% | 0.54 ±0.9% |
| canterbury-large/world192.txt | 2473400 | 19.2 | 755.5 ±0.4% | 0.63 ±0.5% | 0.57 ±0.6% | 0.97 ±0.6% | 0.61 ±0.6% |
| http/html-1kx1024 | 1048576 | 30.3 | 220.2 ±0.1% | 0.80 ±0.2% | 0.81 ±0.1% | 0.98 ±0.1% | 0.80 ±0.1% |
| http/html-16kx64 | 1048576 | 16.8 | 659.7 ±0.1% | 0.68 ±0.2% | 0.63 ±0.5% | 0.98 ±0.1% | 0.67 ±0.1% |
| http/html-1m | 1048576 | 13.0 | 1181.0 ±0.5% | 0.59 ±0.5% | 0.51 ±0.3% | 0.95 ±0.7% | 0.57 ±0.1% |
| http/json-1kx1024 | 1048576 | 18.2 | 258.6 ±0.1% | 0.85 ±0.2% | 0.83 ±0.1% | 0.97 ±0.1% | 0.83 ±0.1% |
| http/json-16kx64 | 1048576 | 8.9 | 1007.8 ±0.2% | 0.65 ±0.1% | 0.59 ±0.1% | 0.97 ±0.1% | 0.62 ±0.6% |
| http/json-1m | 1048576 | 7.7 | 1375.9 ±0.2% | 0.60 ±0.2% | 0.52 ±0.2% | 0.95 ±0.4% | 0.56 ±0.2% |
| http/js-1kx1024 | 1048576 | 35.1 | 205.9 ±0.2% | 0.78 ±0.1% | 0.79 ±0.3% | 0.98 ±0.1% | 0.78 ±0.2% |
| http/js-16kx64 | 1048576 | 20.7 | 562.8 ±0.2% | 0.67 ±0.2% | 0.62 ±0.6% | 0.98 ±0.1% | 0.65 ±0.1% |
| http/js-1m | 1048576 | 14.0 | 1064.6 ±0.2% | 0.59 ±0.4% | 0.51 ±0.3% | 0.95 ±0.7% | 0.57 ±0.6% |
| http/css-1kx1024 | 1048576 | 22.5 | 243.8 ±0.1% | 0.82 ±0.2% | 0.80 ±0.1% | 0.98 ±0.2% | 0.81 ±0.2% |
| http/css-16kx64 | 1048576 | 11.7 | 884.7 ±0.2% | 0.65 ±0.1% | 0.57 ±0.2% | 0.98 ±0.5% | 0.64 ±0.1% |
| http/css-1m | 1048576 | 2.4 | 4591.6 ±0.9% | 0.63 ±0.2% | 0.35 ±0.2% | 0.87 ±0.6% | 0.58 ±0.7% |
| shuffled/dickens-1m | 1048576 | 56.8 | 386.5 ±0.5% | 0.88 ±0.1% | 0.94 ±0.2% | 0.99 ±0.7% | 0.87 ±0.1% |

## Encoding speed, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, MB/s | stdx 1, MB/s | stdx 1 checked, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 200.3 ± 1.0% | 172.9 ± 0.3% | 172.8 ± 0.9% | 0.86 |
| silesia/mozilla | 51220480 | 270.8 ± 0.2% | 273.1 ± 0.2% | 272.8 ± 0.1% | 1.01 |
| silesia/mr | 9970564 | 271.8 ± 1.4% | 245.0 ± 0.2% | 244.9 ± 0.2% | 0.90 |
| silesia/nci | 33553445 | 682.2 ± 0.3% | 552.5 ± 0.3% | 552.9 ± 0.4% | 0.81 |
| silesia/ooffice | 6152192 | 205.9 ± 0.4% | 199.2 ± 0.3% | 199.0 ± 0.2% | 0.97 |
| silesia/osdb | 10085684 | 291.4 ± 0.3% | 287.1 ± 0.2% | 287.0 ± 0.2% | 0.99 |
| silesia/reymont | 6627202 | 236.7 ± 0.4% | 232.4 ± 0.3% | 232.6 ± 0.1% | 0.98 |
| silesia/samba | 21606400 | 364.2 ± 0.4% | 338.5 ± 0.2% | 337.8 ± 0.2% | 0.93 |
| silesia/sao | 7251944 | 174.6 ± 0.2% | 179.2 ± 0.1% | 179.3 ± 0.1% | 1.03 |
| silesia/webster | 41458703 | 249.1 ± 0.4% | 219.0 ± 0.2% | 219.8 ± 0.2% | 0.88 |
| silesia/x-ray | 8474240 | 246.2 ± 0.2% | 255.0 ± 0.3% | 255.6 ± 0.4% | 1.04 |
| silesia/xml | 5345280 | 513.8 ± 0.6% | 455.4 ± 0.8% | 453.0 ± 0.6% | 0.89 |
| canterbury/alice29.txt | 152089 | 211.8 ± 0.5% | 184.3 ± 0.2% | 184.4 ± 0.5% | 0.87 |
| canterbury/asyoulik.txt | 125179 | 202.7 ± 0.4% | 168.5 ± 0.4% | 168.7 ± 0.2% | 0.83 |
| canterbury/cp.html | 24603 | 272.3 ± 0.2% | 235.4 ± 0.9% | 243.5 ± 0.8% | 0.86 |
| canterbury/fields.c | 11150 | 293.8 ± 0.6% | 336.7 ± 1.2% | 340.4 ± 1.1% | 1.15 |
| canterbury/grammar.lsp | 3721 | 241.2 ± 0.3% | 260.6 ± 1.0% | 260.5 ± 0.6% | 1.08 |
| canterbury/kennedy.xls | 1029744 | 354.1 ± 0.5% | 432.9 ± 0.2% | 433.1 ± 0.2% | 1.22 |
| canterbury/lcet10.txt | 426754 | 224.2 ± 0.4% | 200.9 ± 0.2% | 201.0 ± 0.2% | 0.90 |
| canterbury/plrabn12.txt | 481861 | 188.6 ± 0.4% | 161.6 ± 0.3% | 161.8 ± 0.2% | 0.86 |
| canterbury/ptt5 | 513216 | 707.8 ± 0.6% | 509.0 ± 0.2% | 504.9 ± 0.4% | 0.72 |
| canterbury/sum | 38240 | 282.5 ± 0.5% | 219.3 ± 0.4% | 220.9 ± 0.6% | 0.78 |
| canterbury/xargs.1 | 4227 | 213.8 ± 0.4% | 237.4 ± 0.7% | 238.2 ± 0.6% | 1.11 |
| canterbury-large/E.coli | 4638690 | 265.9 ± 0.3% | 592.6 ± 1.0% | 594.2 ± 1.0% | 2.23 |
| canterbury-large/bible.txt | 4047392 | 247.8 ± 0.3% | 219.4 ± 0.2% | 219.8 ± 0.3% | 0.89 |
| canterbury-large/world192.txt | 2473400 | 266.6 ± 0.3% | 243.7 ± 0.4% | 243.8 ± 0.3% | 0.91 |
| http/html-1kx1024 | 1048576 | 106.3 ± 0.4% | 128.1 ± 0.3% | 128.8 ± 0.4% | 1.20 |
| http/html-16kx64 | 1048576 | 308.5 ± 0.3% | 296.1 ± 0.2% | 297.0 ± 0.2% | 0.96 |
| http/html-1m | 1048576 | 404.6 ± 0.4% | 349.7 ± 0.3% | 349.9 ± 0.4% | 0.86 |
| http/json-1kx1024 | 1048576 | 139.5 ± 0.2% | 169.8 ± 0.4% | 170.1 ± 0.2% | 1.22 |
| http/json-16kx64 | 1048576 | 465.2 ± 0.2% | 484.0 ± 0.2% | 483.6 ± 0.2% | 1.04 |
| http/json-1m | 1048576 | 571.9 ± 0.4% | 508.1 ± 0.3% | 506.9 ± 0.2% | 0.89 |
| http/js-1kx1024 | 1048576 | 98.2 ± 0.4% | 114.8 ± 0.3% | 115.1 ± 0.7% | 1.17 |
| http/js-16kx64 | 1048576 | 264.4 ± 0.3% | 254.2 ± 0.2% | 254.6 ± 0.4% | 0.96 |
| http/js-1m | 1048576 | 371.4 ± 0.3% | 333.0 ± 0.4% | 333.2 ± 0.2% | 0.90 |
| http/css-1kx1024 | 1048576 | 124.1 ± 0.3% | 149.8 ± 0.5% | 150.2 ± 0.3% | 1.21 |
| http/css-16kx64 | 1048576 | 392.3 ± 0.2% | 401.8 ± 0.1% | 402.6 ± 0.3% | 1.02 |
| http/css-1m | 1048576 | 601.7 ± 0.2% | 621.6 ± 0.5% | 618.2 ± 0.6% | 1.03 |
| shuffled/dickens-1m | 1048576 | 297.8 ± 0.4% | 640.5 ± 0.3% | 642.0 ± 0.5% | 2.15 |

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
| silesia/dickens | 10192446 | 30.2 ± 14.9% | 46.2 ± 0.4% | 1.53 |
| silesia/mozilla | 51220480 | 52.4 ± 6.4% | 56.3 ± 0.7% | 1.07 |
| silesia/mr | 9970564 | 39.4 ± 23.2% | 53.2 ± 0.5% | 1.35 |
| silesia/nci | 33553445 | 108.4 ± 0.4% | 123.7 ± 0.9% | 1.14 |
| silesia/ooffice | 6152192 | 36.8 ± 0.6% | 44.7 ± 0.7% | 1.21 |
| silesia/osdb | 10085684 | 47.8 ± 0.7% | 65.4 ± 0.9% | 1.37 |
| silesia/reymont | 6627202 | 40.6 ± 1.1% | 54.8 ± 0.9% | 1.35 |
| silesia/samba | 21606400 | 69.6 ± 20.0% | 79.6 ± 0.5% | 1.14 |
| silesia/sao | 7251944 | 29.3 ± 0.3% | 36.7 ± 0.4% | 1.25 |
| silesia/webster | 41458703 | 43.0 ± 2.8% | 58.2 ± 0.9% | 1.35 |
| silesia/x-ray | 8474240 | 31.8 ± 0.7% | 38.4 ± 0.8% | 1.21 |
| silesia/xml | 5345280 | 105.2 ± 1.1% | 127.4 ± 1.2% | 1.21 |
| canterbury/alice29.txt | 152089 | 42.2 ± 0.9% | 55.7 ± 0.5% | 1.32 |
| canterbury/asyoulik.txt | 125179 | 39.5 ± 0.3% | 50.5 ± 0.3% | 1.28 |
| canterbury/cp.html | 24603 | 55.5 ± 0.6% | 71.4 ± 0.4% | 1.29 |
| canterbury/fields.c | 11150 | 57.6 ± 1.3% | 84.0 ± 0.4% | 1.46 |
| canterbury/grammar.lsp | 3721 | 56.9 ± 0.7% | 87.9 ± 0.3% | 1.54 |
| canterbury/kennedy.xls | 1029744 | 72.3 ± 0.7% | 66.5 ± 0.5% | 0.92 |
| canterbury/lcet10.txt | 426754 | 43.3 ± 0.4% | 57.0 ± 0.6% | 1.32 |
| canterbury/plrabn12.txt | 481861 | 35.2 ± 0.4% | 45.7 ± 0.4% | 1.30 |
| canterbury/ptt5 | 513216 | 122.7 ± 0.3% | 118.8 ± 0.8% | 0.97 |
| canterbury/sum | 38240 | 51.4 ± 0.6% | 58.7 ± 0.7% | 1.14 |
| canterbury/xargs.1 | 4227 | 48.8 ± 0.8% | 77.7 ± 0.6% | 1.59 |
| canterbury-large/E.coli | 4638690 | 37.4 ± 0.3% | 109.7 ± 0.2% | 2.94 |
| canterbury-large/bible.txt | 4047392 | 40.4 ± 0.7% | 56.3 ± 1.2% | 1.39 |
| canterbury-large/world192.txt | 2473400 | 46.6 ± 0.8% | 69.0 ± 0.6% | 1.48 |
| http/html-1kx1024 | 1048576 | 32.3 ± 0.4% | 54.2 ± 0.4% | 1.68 |
| http/html-16kx64 | 1048576 | 71.2 ± 0.2% | 92.8 ± 0.5% | 1.30 |
| http/html-1m | 1048576 | 72.4 ± 0.5% | 98.0 ± 1.0% | 1.35 |
| http/json-1kx1024 | 1048576 | 43.7 ± 2.2% | 74.3 ± 3.6% | 1.70 |
| http/json-16kx64 | 1048576 | 93.8 ± 0.6% | 104.4 ± 0.4% | 1.11 |
| http/json-1m | 1048576 | 91.8 ± 0.3% | 95.1 ± 0.9% | 1.04 |
| http/js-1kx1024 | 1048576 | 29.4 ± 0.3% | 48.5 ± 1.3% | 1.65 |
| http/js-16kx64 | 1048576 | 60.0 ± 0.3% | 79.0 ± 0.4% | 1.32 |
| http/js-1m | 1048576 | 64.4 ± 0.2% | 90.5 ± 1.3% | 1.41 |
| http/css-1kx1024 | 1048576 | 40.2 ± 0.3% | 68.6 ± 0.3% | 1.71 |
| http/css-16kx64 | 1048576 | 90.1 ± 0.5% | 116.0 ± 0.6% | 1.29 |
| http/css-1m | 1048576 | 233.6 ± 0.4% | 284.3 ± 0.5% | 1.22 |
| shuffled/dickens-1m | 1048576 | 32.7 ± 0.4% | 76.7 ± 1.6% | 2.35 |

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
| silesia/dickens | 10192446 | 1 | 22 | 178.5 ± 0.4% | 2.522 |
| silesia/mozilla | 51220480 | 1 | 22 | 217.6 ± 0.5% | 2.516 |
| silesia/mr | 9970564 | 1 | 22 | 215.2 ± 1.0% | 2.658 |
| silesia/nci | 33553445 | 1 | 22 | 641.4 ± 0.7% | 9.472 |
| silesia/ooffice | 6152192 | 1 | 22 | 159.6 ± 0.3% | 1.770 |
| silesia/osdb | 10085684 | 1 | 22 | 224.7 ± 0.5% | 2.731 |
| silesia/reymont | 6627202 | 1 | 22 | 229.5 ± 0.6% | 3.052 |
| silesia/samba | 21606400 | 1 | 22 | 322.8 ± 0.5% | 3.880 |
| silesia/sao | 7251944 | 1 | 22 | 127.7 ± 0.3% | 1.226 |
| silesia/webster | 41458703 | 1 | 22 | 210.9 ± 0.4% | 3.080 |
| silesia/x-ray | 8474240 | 1 | 22 | 180.1 ± 0.8% | 1.267 |
| silesia/xml | 5345280 | 1 | 22 | 512.5 ± 0.3% | 6.994 |
| canterbury/alice29.txt | 152089 | 1 | 22 | 212.8 ± 0.6% | 2.523 |
| canterbury/asyoulik.txt | 125179 | 1 | 22 | 203.6 ± 0.8% | 2.344 |
| canterbury/cp.html | 24603 | 1 | 22 | 275.9 ± 2.2% | 2.682 |
| canterbury/fields.c | 11150 | 1 | 22 | 294.6 ± 0.4% | 2.965 |
| canterbury/grammar.lsp | 3721 | 1 | 22 | 240.1 ± 0.3% | 2.665 |
| canterbury/kennedy.xls | 1029744 | 1 | 22 | 340.8 ± 0.3% | 6.009 |
| canterbury/lcet10.txt | 426754 | 1 | 22 | 223.1 ± 0.4% | 2.755 |
| canterbury/plrabn12.txt | 481861 | 1 | 22 | 183.4 ± 0.2% | 2.338 |
| canterbury/ptt5 | 513216 | 1 | 22 | 707.4 ± 0.4% | 8.698 |
| canterbury/sum | 38240 | 1 | 22 | 286.2 ± 1.2% | 2.673 |
| canterbury/xargs.1 | 4227 | 1 | 22 | 213.8 ± 0.2% | 2.178 |
| canterbury-large/E.coli | 4638690 | 1 | 22 | 269.7 ± 0.1% | 3.283 |
| canterbury-large/bible.txt | 4047392 | 1 | 22 | 231.4 ± 0.3% | 3.128 |
| canterbury-large/world192.txt | 2473400 | 1 | 22 | 235.3 ± 0.2% | 3.264 |
| http/html-1kx1024 | 1048576 | 1 | 22 | 106.5 ± 0.3% | 2.436 |
| http/html-16kx64 | 1048576 | 1 | 22 | 309.4 ± 0.2% | 4.129 |
| http/html-1m | 1048576 | 1 | 22 | 386.1 ± 0.2% | 5.112 |
| http/json-1kx1024 | 1048576 | 1 | 22 | 139.6 ± 0.3% | 4.117 |
| http/json-16kx64 | 1048576 | 1 | 22 | 465.5 ± 0.1% | 6.727 |
| http/json-1m | 1048576 | 1 | 22 | 551.8 ± 0.8% | 7.629 |
| http/js-1kx1024 | 1048576 | 1 | 22 | 98.6 ± 0.2% | 2.143 |
| http/js-16kx64 | 1048576 | 1 | 22 | 265.2 ± 0.2% | 3.416 |
| http/js-1m | 1048576 | 1 | 22 | 355.7 ± 0.2% | 4.651 |
| http/css-1kx1024 | 1048576 | 1 | 22 | 124.3 ± 0.2% | 3.229 |
| http/css-16kx64 | 1048576 | 1 | 22 | 393.4 ± 0.3% | 5.368 |
| http/css-1m | 1048576 | 1 | 22 | 735.1 ± 0.3% | 9.626 |
| shuffled/dickens-1m | 1048576 | 1 | 22 | 289.4 ± 0.4% | 1.760 |

## stdx built ReleaseFast against Google's brotli, quality 11, window 22 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 410.9 ±0.7% | 535.1 ±1.2% | 1.30 |
| silesia/mozilla | 51220480 | 27.5 | 346.5 ±0.5% | 447.0 ±1.2% | 1.29 |
| silesia/mr | 9970564 | 28.3 | 303.2 ±1.0% | 408.0 ±3.0% | 1.35 |
| silesia/nci | 33553445 | 4.8 | 1540.6 ±0.2% | 1853.1 ±2.4% | 1.20 |
| silesia/ooffice | 6152192 | 40.3 | 236.2 ±0.8% | 288.5 ±1.8% | 1.22 |
| silesia/osdb | 10085684 | 28.0 | 366.4 ±1.0% | 520.2 ±2.6% | 1.42 |
| silesia/reymont | 6627202 | 20.2 | 562.2 ±0.7% | 749.2 ±0.4% | 1.33 |
| silesia/samba | 21606400 | 17.7 | 621.9 ±0.3% | 849.9 ±1.5% | 1.37 |
| silesia/sao | 7251944 | 63.3 | 187.4 ±1.3% | 280.2 ±0.9% | 1.50 |
| silesia/webster | 41458703 | 21.2 | 508.9 ±1.2% | 641.5 ±1.9% | 1.26 |
| silesia/x-ray | 8474240 | 55.3 | 155.6 ±0.9% | 187.6 ±0.9% | 1.21 |
| silesia/xml | 5345280 | 8.1 | 1294.1 ±0.8% | 1863.8 ±0.7% | 1.44 |
| canterbury/alice29.txt | 152089 | 30.6 | 382.7 ±0.1% | 571.8 ±0.7% | 1.49 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 327.0 ±0.1% | 489.8 ±1.7% | 1.50 |
| canterbury/cp.html | 24603 | 28.0 | 376.1 ±0.8% | 610.4 ±4.1% | 1.62 |
| canterbury/fields.c | 11150 | 24.4 | 489.2 ±1.3% | 730.1 ±0.4% | 1.49 |
| canterbury/grammar.lsp | 3721 | 30.2 | 348.8 ±0.6% | 502.2 ±0.1% | 1.44 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 612.8 ±0.4% | 905.4 ±0.4% | 1.48 |
| canterbury/lcet10.txt | 426754 | 26.6 | 438.7 ±0.4% | 655.9 ±0.1% | 1.50 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 373.7 ±0.3% | 544.5 ±0.4% | 1.46 |
| canterbury/ptt5 | 513216 | 8.0 | 792.3 ±0.2% | 1453.4 ±0.5% | 1.83 |
| canterbury/sum | 38240 | 26.5 | 314.5 ±0.6% | 429.5 ±0.4% | 1.37 |
| canterbury/xargs.1 | 4227 | 34.6 | 313.3 ±0.4% | 432.0 ±0.4% | 1.38 |
| canterbury-large/E.coli | 4638690 | 24.5 | 401.8 ±0.5% | 494.1 ±0.2% | 1.23 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 578.9 ±0.5% | 803.5 ±0.5% | 1.39 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 559.7 ±0.8% | 752.5 ±0.4% | 1.34 |
| http/html-1kx1024 | 1048576 | 30.3 | 190.5 ±0.2% | 236.0 ±0.2% | 1.24 |
| http/html-16kx64 | 1048576 | 16.8 | 504.8 ±0.0% | 683.1 ±0.1% | 1.35 |
| http/html-1m | 1048576 | 13.0 | 838.8 ±0.4% | 1187.9 ±0.3% | 1.42 |
| http/json-1kx1024 | 1048576 | 18.2 | 238.5 ±0.1% | 282.9 ±0.5% | 1.19 |
| http/json-16kx64 | 1048576 | 8.9 | 771.3 ±0.0% | 1037.9 ±0.2% | 1.35 |
| http/json-1m | 1048576 | 7.7 | 994.6 ±0.5% | 1385.2 ±0.5% | 1.39 |
| http/js-1kx1024 | 1048576 | 35.1 | 172.4 ±0.1% | 219.5 ±0.1% | 1.27 |
| http/js-16kx64 | 1048576 | 20.7 | 423.7 ±0.1% | 580.0 ±0.2% | 1.37 |
| http/js-1m | 1048576 | 14.0 | 777.3 ±0.2% | 1077.9 ±0.5% | 1.39 |
| http/css-1kx1024 | 1048576 | 22.5 | 222.6 ±0.1% | 262.2 ±0.2% | 1.18 |
| http/css-16kx64 | 1048576 | 11.7 | 690.5 ±0.1% | 920.8 ±0.2% | 1.33 |
| http/css-1m | 1048576 | 2.4 | 1391.5 ±0.5% | 4717.9 ±1.3% | 3.39 |
| shuffled/dickens-1m | 1048576 | 56.8 | 334.7 ±0.2% | 385.5 ±0.6% | 1.15 |
