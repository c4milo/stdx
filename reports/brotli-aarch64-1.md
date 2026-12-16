# bench-brotli

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
| Google | 1.2.0 |

## Decoding, quality 11, window 22

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 446.9 ±0.7% | 589.7 ±0.8% | 1.32 |
| silesia/mozilla | 51220480 | 27.5 | 353.9 ±0.5% | 460.0 ±0.5% | 1.30 |
| silesia/mr | 9970564 | 28.3 | 321.3 ±0.4% | 442.6 ±0.8% | 1.38 |
| silesia/nci | 33553445 | 4.8 | 1604.0 ±0.9% | 1996.7 ±1.9% | 1.24 |
| silesia/ooffice | 6152192 | 40.3 | 246.1 ±0.4% | 299.9 ±0.9% | 1.22 |
| silesia/osdb | 10085684 | 28.0 | 387.8 ±0.6% | 570.7 ±0.8% | 1.47 |
| silesia/reymont | 6627202 | 20.2 | 610.4 ±0.8% | 812.9 ±0.9% | 1.33 |
| silesia/samba | 21606400 | 17.7 | 632.8 ±0.4% | 876.2 ±1.5% | 1.38 |
| silesia/sao | 7251944 | 63.3 | 194.7 ±0.2% | 292.9 ±0.7% | 1.50 |
| silesia/webster | 41458703 | 21.2 | 549.0 ±0.8% | 710.5 ±0.8% | 1.29 |
| silesia/x-ray | 8474240 | 55.3 | 168.3 ±0.4% | 203.4 ±0.5% | 1.21 |
| silesia/xml | 5345280 | 8.1 | 1312.4 ±0.5% | 1889.2 ±0.5% | 1.44 |
| canterbury/alice29.txt | 152089 | 30.6 | 384.1 ±0.4% | 562.2 ±0.9% | 1.46 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 327.5 ±0.1% | 482.6 ±0.9% | 1.47 |
| canterbury/cp.html | 24603 | 28.0 | 373.7 ±1.0% | 582.2 ±2.4% | 1.56 |
| canterbury/fields.c | 11150 | 24.4 | 489.4 ±1.3% | 696.1 ±0.3% | 1.42 |
| canterbury/grammar.lsp | 3721 | 30.2 | 347.9 ±0.2% | 471.3 ±0.1% | 1.35 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 617.6 ±0.5% | 884.7 ±0.5% | 1.43 |
| canterbury/lcet10.txt | 426754 | 26.6 | 441.1 ±0.1% | 651.2 ±0.2% | 1.48 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 375.6 ±0.4% | 546.1 ±0.4% | 1.45 |
| canterbury/ptt5 | 513216 | 8.0 | 795.4 ±0.5% | 1435.8 ±0.5% | 1.81 |
| canterbury/sum | 38240 | 26.5 | 312.7 ±0.5% | 413.8 ±1.7% | 1.32 |
| canterbury/xargs.1 | 4227 | 34.6 | 311.2 ±1.1% | 392.9 ±0.2% | 1.26 |
| canterbury-large/E.coli | 4638690 | 24.5 | 402.0 ±0.3% | 493.9 ±0.3% | 1.23 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 603.3 ±0.6% | 848.5 ±0.5% | 1.41 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 587.9 ±0.2% | 783.4 ±0.3% | 1.33 |
| http/html-1kx1024 | 1048576 | 30.3 | 188.2 ±0.1% | 219.2 ±0.5% | 1.16 |
| http/html-16kx64 | 1048576 | 16.8 | 505.9 ±0.1% | 660.5 ±0.1% | 1.31 |
| http/html-1m | 1048576 | 13.0 | 841.2 ±0.8% | 1182.4 ±0.5% | 1.41 |
| http/json-1kx1024 | 1048576 | 18.2 | 234.8 ±0.1% | 257.0 ±0.3% | 1.09 |
| http/json-16kx64 | 1048576 | 8.9 | 770.5 ±0.1% | 1005.8 ±0.1% | 1.31 |
| http/json-1m | 1048576 | 7.7 | 996.8 ±0.3% | 1378.7 ±0.3% | 1.38 |
| http/js-1kx1024 | 1048576 | 35.1 | 170.5 ±0.2% | 205.0 ±0.2% | 1.20 |
| http/js-16kx64 | 1048576 | 20.7 | 425.5 ±0.1% | 562.4 ±0.2% | 1.32 |
| http/js-1m | 1048576 | 14.0 | 783.9 ±0.5% | 1066.9 ±0.4% | 1.36 |
| http/css-1kx1024 | 1048576 | 22.5 | 219.1 ±0.2% | 242.4 ±0.1% | 1.11 |
| http/css-16kx64 | 1048576 | 11.7 | 687.9 ±0.3% | 885.4 ±0.2% | 1.29 |
| http/css-1m | 1048576 | 2.4 | 1395.1 ±0.6% | 4645.8 ±0.4% | 3.33 |
| shuffled/dickens-1m | 1048576 | 56.8 | 332.9 ±0.8% | 386.1 ±0.4% | 1.16 |

## stdx's fast path against its checked path

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 113.2 ±1.2% | 591.4 ±0.9% | 5.22 |
| silesia/mozilla | 51220480 | 27.5 | 110.5 ±0.3% | 462.2 ±1.0% | 4.18 |
| silesia/mr | 9970564 | 28.3 | 108.7 ±7.8% | 443.6 ±2.8% | 4.08 |
| silesia/nci | 33553445 | 4.8 | 213.8 ±0.5% | 2009.2 ±2.2% | 9.40 |
| silesia/ooffice | 6152192 | 40.3 | 83.1 ±1.6% | 300.2 ±1.1% | 3.61 |
| silesia/osdb | 10085684 | 28.0 | 123.2 ±1.7% | 574.9 ±1.3% | 4.67 |
| silesia/reymont | 6627202 | 20.2 | 138.5 ±0.9% | 822.5 ±0.2% | 5.94 |
| silesia/samba | 21606400 | 17.7 | 153.2 ±0.6% | 873.5 ±2.5% | 5.70 |
| silesia/sao | 7251944 | 63.3 | 79.7 ±0.7% | 295.1 ±0.8% | 3.70 |
| silesia/webster | 41458703 | 21.2 | 128.6 ±0.4% | 709.8 ±4.7% | 5.52 |
| silesia/x-ray | 8474240 | 55.3 | 69.7 ±0.6% | 206.4 ±0.5% | 2.96 |
| silesia/xml | 5345280 | 8.1 | 199.2 ±0.3% | 1897.6 ±0.7% | 9.53 |
| canterbury/alice29.txt | 152089 | 30.6 | 108.4 ±0.1% | 563.0 ±0.4% | 5.20 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 100.0 ±0.1% | 483.4 ±0.2% | 4.83 |
| canterbury/cp.html | 24603 | 28.0 | 111.9 ±0.2% | 593.2 ±2.2% | 5.30 |
| canterbury/fields.c | 11150 | 24.4 | 116.0 ±0.1% | 697.0 ±0.4% | 6.01 |
| canterbury/grammar.lsp | 3721 | 30.2 | 99.3 ±0.2% | 469.5 ±0.2% | 4.73 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 128.8 ±0.2% | 888.1 ±0.2% | 6.89 |
| canterbury/lcet10.txt | 426754 | 26.6 | 120.1 ±0.1% | 653.6 ±0.4% | 5.44 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 105.5 ±0.1% | 553.2 ±0.3% | 5.24 |
| canterbury/ptt5 | 513216 | 8.0 | 187.1 ±0.1% | 1451.0 ±0.4% | 7.76 |
| canterbury/sum | 38240 | 26.5 | 97.0 ±0.1% | 422.3 ±0.9% | 4.35 |
| canterbury/xargs.1 | 4227 | 34.6 | 91.5 ±0.1% | 398.5 ±0.2% | 4.35 |
| canterbury-large/E.coli | 4638690 | 24.5 | 108.5 ±0.1% | 494.4 ±0.4% | 4.56 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 135.3 ±0.4% | 859.1 ±0.5% | 6.35 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 142.8 ±0.2% | 795.2 ±0.7% | 5.57 |
| http/html-1kx1024 | 1048576 | 30.3 | 84.6 ±0.0% | 219.8 ±0.2% | 2.60 |
| http/html-16kx64 | 1048576 | 16.8 | 138.9 ±0.1% | 658.3 ±0.1% | 4.74 |
| http/html-1m | 1048576 | 13.0 | 167.0 ±0.1% | 1182.9 ±0.3% | 7.08 |
| http/json-1kx1024 | 1048576 | 18.2 | 99.0 ±0.1% | 256.0 ±0.2% | 2.58 |
| http/json-16kx64 | 1048576 | 8.9 | 162.7 ±0.1% | 1005.2 ±0.1% | 6.18 |
| http/json-1m | 1048576 | 7.7 | 175.6 ±0.2% | 1380.1 ±0.4% | 7.86 |
| http/js-1kx1024 | 1048576 | 35.1 | 78.3 ±0.2% | 205.5 ±0.1% | 2.63 |
| http/js-16kx64 | 1048576 | 20.7 | 124.6 ±0.2% | 558.6 ±0.2% | 4.48 |
| http/js-1m | 1048576 | 14.0 | 160.0 ±0.2% | 1069.0 ±0.3% | 6.68 |
| http/css-1kx1024 | 1048576 | 22.5 | 94.1 ±0.2% | 242.3 ±0.3% | 2.58 |
| http/css-16kx64 | 1048576 | 11.7 | 156.6 ±0.1% | 884.6 ±0.1% | 5.65 |
| http/css-1m | 1048576 | 2.4 | 247.9 ±0.1% | 4713.6 ±0.7% | 19.02 |
| shuffled/dickens-1m | 1048576 | 56.8 | 92.4 ±0.0% | 388.0 ±0.3% | 4.20 |

## The claims, each off against the fast path with all on

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | S1 word refill off | S4 chunk copies off | S5 window once off | unchecked loop off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 590.4 ±1.6% | 0.55 ±1.4% | 0.53 ±1.1% | 0.98 ±0.6% | 0.54 ±2.9% |
| silesia/mozilla | 51220480 | 27.5 | 459.6 ±0.7% | 0.67 ±1.3% | 0.65 ±1.0% | 0.98 ±1.2% | 0.66 ±1.2% |
| silesia/mr | 9970564 | 28.3 | 444.5 ±1.0% | 0.64 ±2.8% | 0.62 ±3.3% | 0.98 ±1.9% | 0.63 ±3.6% |
| silesia/nci | 33553445 | 4.8 | 1976.8 ±3.7% | 0.64 ±2.8% | 0.49 ±1.7% | 0.93 ±2.9% | 0.62 ±4.5% |
| silesia/ooffice | 6152192 | 40.3 | 301.5 ±0.4% | 0.66 ±1.7% | 0.66 ±1.6% | 0.99 ±0.8% | 0.65 ±1.3% |
| silesia/osdb | 10085684 | 28.0 | 560.4 ±4.0% | 0.62 ±5.5% | 0.58 ±7.2% | 0.96 ±3.6% | 0.62 ±7.2% |
| silesia/reymont | 6627202 | 20.2 | 814.2 ±0.9% | 0.55 ±1.4% | 0.49 ±3.2% | 0.97 ±0.8% | 0.53 ±2.0% |
| silesia/samba | 21606400 | 17.7 | 864.1 ±11.3% | 0.63 ±11.4% | 0.58 ±8.8% | 0.97 ±15.6% | 0.63 ±7.3% |
| silesia/sao | 7251944 | 63.3 | 287.5 ±2.9% | 0.66 ±3.0% | 0.71 ±6.1% | 1.00 ±3.0% | 0.66 ±5.8% |
| silesia/webster | 41458703 | 21.2 | 701.5 ±3.2% | 0.56 ±7.6% | 0.52 ±6.7% | 0.97 ±4.0% | 0.54 ±8.3% |
| silesia/x-ray | 8474240 | 55.3 | 204.3 ±0.8% | 0.69 ±2.2% | 0.78 ±14.6% | 0.99 ±0.9% | 0.67 ±0.9% |
| silesia/xml | 5345280 | 8.1 | 1897.5 ±0.8% | 0.59 ±0.6% | 0.46 ±0.7% | 0.94 ±0.5% | 0.57 ±1.0% |
| canterbury/alice29.txt | 152089 | 30.6 | 564.4 ±1.0% | 0.59 ±0.2% | 0.54 ±0.2% | 0.99 ±0.3% | 0.58 ±0.1% |
| canterbury/asyoulik.txt | 125179 | 34.1 | 485.9 ±0.7% | 0.60 ±0.2% | 0.56 ±0.1% | 0.98 ±0.6% | 0.58 ±0.4% |
| canterbury/cp.html | 24603 | 28.0 | 601.6 ±2.5% | 0.59 ±0.5% | 0.57 ±0.8% | 0.98 ±1.7% | 0.56 ±0.5% |
| canterbury/fields.c | 11150 | 24.4 | 697.0 ±0.7% | 0.58 ±0.5% | 0.57 ±1.7% | 0.99 ±0.3% | 0.52 ±0.2% |
| canterbury/grammar.lsp | 3721 | 30.2 | 471.3 ±0.2% | 0.69 ±0.6% | 0.69 ±0.7% | 0.98 ±0.2% | 0.59 ±0.4% |
| canterbury/kennedy.xls | 1029744 | 6.0 | 894.4 ±0.5% | 0.58 ±0.3% | 0.52 ±0.4% | 0.96 ±0.4% | 0.50 ±0.5% |
| canterbury/lcet10.txt | 426754 | 26.6 | 653.5 ±0.4% | 0.60 ±0.3% | 0.54 ±0.3% | 0.97 ±0.5% | 0.58 ±0.2% |
| canterbury/plrabn12.txt | 481861 | 33.9 | 552.4 ±0.5% | 0.58 ±0.2% | 0.54 ±0.4% | 0.98 ±0.4% | 0.56 ±0.1% |
| canterbury/ptt5 | 513216 | 8.0 | 1441.9 ±0.3% | 0.67 ±0.4% | 0.48 ±0.4% | 0.96 ±0.2% | 0.67 ±0.1% |
| canterbury/sum | 38240 | 26.5 | 421.2 ±2.8% | 0.65 ±0.5% | 0.63 ±0.4% | 1.00 ±2.6% | 0.64 ±0.6% |
| canterbury/xargs.1 | 4227 | 34.6 | 396.5 ±0.4% | 0.71 ±0.8% | 0.71 ±0.6% | 0.99 ±0.2% | 0.62 ±0.2% |
| canterbury-large/E.coli | 4638690 | 24.5 | 494.3 ±0.4% | 0.88 ±0.2% | 0.91 ±0.2% | 0.98 ±0.3% | 0.87 ±0.3% |
| canterbury-large/bible.txt | 4047392 | 22.0 | 856.5 ±0.4% | 0.54 ±0.5% | 0.49 ±0.5% | 0.97 ±0.9% | 0.53 ±0.8% |
| canterbury-large/world192.txt | 2473400 | 19.2 | 790.1 ±0.3% | 0.62 ±0.7% | 0.56 ±0.4% | 0.97 ±0.1% | 0.60 ±0.6% |
| http/html-1kx1024 | 1048576 | 30.3 | 220.0 ±0.1% | 0.80 ±0.1% | 0.81 ±0.4% | 0.98 ±0.1% | 0.80 ±0.1% |
| http/html-16kx64 | 1048576 | 16.8 | 659.0 ±0.2% | 0.68 ±0.2% | 0.63 ±0.1% | 0.98 ±0.4% | 0.66 ±0.1% |
| http/html-1m | 1048576 | 13.0 | 1185.4 ±0.2% | 0.58 ±0.2% | 0.51 ±0.2% | 0.96 ±0.4% | 0.57 ±0.3% |
| http/json-1kx1024 | 1048576 | 18.2 | 257.5 ±0.1% | 0.85 ±0.1% | 0.83 ±0.1% | 0.97 ±0.3% | 0.83 ±0.2% |
| http/json-16kx64 | 1048576 | 8.9 | 1006.4 ±0.7% | 0.66 ±0.2% | 0.59 ±0.2% | 0.97 ±0.1% | 0.62 ±0.4% |
| http/json-1m | 1048576 | 7.7 | 1379.0 ±0.3% | 0.60 ±0.2% | 0.52 ±0.1% | 0.95 ±0.6% | 0.56 ±0.1% |
| http/js-1kx1024 | 1048576 | 35.1 | 205.8 ±0.3% | 0.78 ±0.1% | 0.79 ±0.3% | 0.98 ±0.2% | 0.78 ±0.4% |
| http/js-16kx64 | 1048576 | 20.7 | 562.0 ±0.3% | 0.67 ±0.1% | 0.62 ±0.2% | 0.99 ±0.2% | 0.65 ±0.1% |
| http/js-1m | 1048576 | 14.0 | 1069.3 ±0.6% | 0.59 ±0.2% | 0.51 ±0.3% | 0.96 ±0.3% | 0.58 ±0.3% |
| http/css-1kx1024 | 1048576 | 22.5 | 243.2 ±0.2% | 0.82 ±0.3% | 0.80 ±0.1% | 0.98 ±0.1% | 0.81 ±0.2% |
| http/css-16kx64 | 1048576 | 11.7 | 883.7 ±0.2% | 0.65 ±0.2% | 0.57 ±0.2% | 0.98 ±0.3% | 0.64 ±0.1% |
| http/css-1m | 1048576 | 2.4 | 4671.9 ±0.9% | 0.63 ±0.3% | 0.35 ±0.2% | 0.86 ±0.6% | 0.58 ±0.3% |
| shuffled/dickens-1m | 1048576 | 56.8 | 386.6 ±0.9% | 0.88 ±0.1% | 0.94 ±0.1% | 0.99 ±0.5% | 0.87 ±0.4% |

## Encoding speed, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, MB/s | stdx 1, MB/s | stdx 1 checked, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 200.5 ± 0.4% | 173.0 ± 0.4% | 173.5 ± 0.1% | 0.86 |
| silesia/mozilla | 51220480 | 270.4 ± 0.4% | 272.9 ± 0.2% | 273.1 ± 0.1% | 1.01 |
| silesia/mr | 9970564 | 271.7 ± 0.5% | 245.4 ± 0.2% | 245.3 ± 0.3% | 0.90 |
| silesia/nci | 33553445 | 677.4 ± 0.2% | 555.0 ± 0.4% | 554.3 ± 0.5% | 0.82 |
| silesia/ooffice | 6152192 | 206.2 ± 0.4% | 199.4 ± 0.3% | 199.2 ± 0.2% | 0.97 |
| silesia/osdb | 10085684 | 292.7 ± 0.3% | 288.3 ± 0.3% | 287.5 ± 0.5% | 0.98 |
| silesia/reymont | 6627202 | 236.9 ± 0.4% | 233.0 ± 0.3% | 232.7 ± 0.2% | 0.98 |
| silesia/samba | 21606400 | 362.6 ± 0.4% | 340.0 ± 0.3% | 339.0 ± 0.3% | 0.94 |
| silesia/sao | 7251944 | 175.3 ± 0.4% | 179.5 ± 0.7% | 179.5 ± 0.2% | 1.02 |
| silesia/webster | 41458703 | 249.4 ± 0.2% | 219.9 ± 0.1% | 220.5 ± 0.2% | 0.88 |
| silesia/x-ray | 8474240 | 246.5 ± 0.4% | 256.3 ± 0.4% | 256.3 ± 0.4% | 1.04 |
| silesia/xml | 5345280 | 513.6 ± 0.4% | 461.7 ± 0.7% | 460.2 ± 0.5% | 0.90 |
| canterbury/alice29.txt | 152089 | 212.9 ± 0.2% | 184.8 ± 0.2% | 185.3 ± 0.2% | 0.87 |
| canterbury/asyoulik.txt | 125179 | 200.2 ± 0.5% | 168.3 ± 0.2% | 168.5 ± 0.2% | 0.84 |
| canterbury/cp.html | 24603 | 267.4 ± 0.8% | 235.5 ± 0.7% | 243.3 ± 0.4% | 0.88 |
| canterbury/fields.c | 11150 | 288.7 ± 0.2% | 336.0 ± 1.2% | 338.5 ± 1.3% | 1.16 |
| canterbury/grammar.lsp | 3721 | 236.8 ± 0.5% | 255.1 ± 0.6% | 254.6 ± 0.6% | 1.08 |
| canterbury/kennedy.xls | 1029744 | 353.3 ± 0.2% | 434.2 ± 0.2% | 434.6 ± 0.1% | 1.23 |
| canterbury/lcet10.txt | 426754 | 225.3 ± 0.6% | 201.2 ± 0.4% | 201.6 ± 0.2% | 0.89 |
| canterbury/plrabn12.txt | 481861 | 188.5 ± 0.4% | 161.8 ± 0.4% | 162.2 ± 0.5% | 0.86 |
| canterbury/ptt5 | 513216 | 715.2 ± 0.4% | 509.0 ± 0.2% | 505.9 ± 0.7% | 0.71 |
| canterbury/sum | 38240 | 273.7 ± 1.1% | 218.9 ± 0.4% | 220.3 ± 0.3% | 0.80 |
| canterbury/xargs.1 | 4227 | 210.5 ± 0.5% | 234.2 ± 1.8% | 235.1 ± 1.4% | 1.11 |
| canterbury-large/E.coli | 4638690 | 265.4 ± 0.5% | 609.8 ± 0.6% | 612.1 ± 0.2% | 2.30 |
| canterbury-large/bible.txt | 4047392 | 247.2 ± 0.6% | 221.4 ± 0.7% | 221.1 ± 0.6% | 0.90 |
| canterbury-large/world192.txt | 2473400 | 267.3 ± 0.6% | 246.3 ± 0.9% | 246.7 ± 0.6% | 0.92 |
| http/html-1kx1024 | 1048576 | 105.5 ± 0.4% | 123.7 ± 0.3% | 124.2 ± 0.3% | 1.17 |
| http/html-16kx64 | 1048576 | 304.3 ± 0.6% | 295.4 ± 0.3% | 296.4 ± 0.2% | 0.97 |
| http/html-1m | 1048576 | 399.9 ± 1.1% | 339.8 ± 1.6% | 339.2 ± 3.5% | 0.85 |
| http/json-1kx1024 | 1048576 | 138.0 ± 0.2% | 162.0 ± 0.2% | 162.3 ± 0.1% | 1.17 |
| http/json-16kx64 | 1048576 | 457.1 ± 0.2% | 481.6 ± 0.2% | 481.7 ± 0.2% | 1.05 |
| http/json-1m | 1048576 | 568.6 ± 0.6% | 509.9 ± 0.4% | 509.1 ± 0.3% | 0.90 |
| http/js-1kx1024 | 1048576 | 97.7 ± 0.2% | 111.4 ± 0.9% | 111.6 ± 0.7% | 1.14 |
| http/js-16kx64 | 1048576 | 261.8 ± 0.2% | 253.7 ± 0.4% | 254.0 ± 0.2% | 0.97 |
| http/js-1m | 1048576 | 371.4 ± 0.5% | 333.6 ± 0.4% | 333.1 ± 0.6% | 0.90 |
| http/css-1kx1024 | 1048576 | 123.0 ± 0.1% | 144.0 ± 0.2% | 144.3 ± 0.2% | 1.17 |
| http/css-16kx64 | 1048576 | 387.2 ± 0.1% | 400.9 ± 0.3% | 400.7 ± 0.4% | 1.04 |
| http/css-1m | 1048576 | 598.0 ± 0.5% | 624.1 ± 0.2% | 623.1 ± 0.5% | 1.04 |
| shuffled/dickens-1m | 1048576 | 297.8 ± 0.8% | 636.6 ± 0.5% | 644.3 ± 0.4% | 2.14 |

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
| silesia/dickens | 10192446 | 36.1 ± 13.1% | 48.7 ± 0.4% | 1.35 |
| silesia/mozilla | 51220480 | 57.3 ± 0.7% | 58.5 ± 0.4% | 1.02 |
| silesia/mr | 9970564 | 45.3 ± 8.7% | 55.5 ± 0.9% | 1.23 |
| silesia/nci | 33553445 | 117.3 ± 1.0% | 129.1 ± 1.0% | 1.10 |
| silesia/ooffice | 6152192 | 41.1 ± 0.3% | 46.2 ± 0.5% | 1.12 |
| silesia/osdb | 10085684 | 54.9 ± 0.5% | 69.1 ± 0.4% | 1.26 |
| silesia/reymont | 6627202 | 45.6 ± 18.6% | 56.6 ± 2.5% | 1.24 |
| silesia/samba | 21606400 | 77.0 ± 0.4% | 82.7 ± 0.3% | 1.08 |
| silesia/sao | 7251944 | 33.5 ± 0.4% | 38.5 ± 0.8% | 1.15 |
| silesia/webster | 41458703 | 49.3 ± 14.8% | 60.9 ± 0.6% | 1.23 |
| silesia/x-ray | 8474240 | 37.0 ± 0.6% | 40.4 ± 0.6% | 1.09 |
| silesia/xml | 5345280 | 113.5 ± 0.6% | 129.8 ± 0.9% | 1.14 |
| canterbury/alice29.txt | 152089 | 43.1 ± 1.1% | 56.9 ± 0.3% | 1.32 |
| canterbury/asyoulik.txt | 125179 | 40.4 ± 0.4% | 51.4 ± 0.1% | 1.27 |
| canterbury/cp.html | 24603 | 55.6 ± 1.4% | 72.3 ± 0.8% | 1.30 |
| canterbury/fields.c | 11150 | 57.5 ± 0.6% | 83.3 ± 0.8% | 1.45 |
| canterbury/grammar.lsp | 3721 | 56.9 ± 0.7% | 85.4 ± 0.8% | 1.50 |
| canterbury/kennedy.xls | 1029744 | 72.5 ± 0.2% | 67.3 ± 0.7% | 0.93 |
| canterbury/lcet10.txt | 426754 | 44.5 ± 1.1% | 58.4 ± 0.9% | 1.31 |
| canterbury/plrabn12.txt | 481861 | 36.2 ± 0.3% | 46.9 ± 0.5% | 1.29 |
| canterbury/ptt5 | 513216 | 124.4 ± 0.6% | 120.7 ± 1.2% | 0.97 |
| canterbury/sum | 38240 | 52.1 ± 0.3% | 60.1 ± 1.2% | 1.15 |
| canterbury/xargs.1 | 4227 | 48.9 ± 0.7% | 76.0 ± 0.5% | 1.55 |
| canterbury-large/E.coli | 4638690 | 38.3 ± 0.6% | 110.2 ± 0.4% | 2.88 |
| canterbury-large/bible.txt | 4047392 | 46.4 ± 0.7% | 58.8 ± 1.0% | 1.27 |
| canterbury-large/world192.txt | 2473400 | 53.8 ± 0.7% | 71.8 ± 1.0% | 1.33 |
| http/html-1kx1024 | 1048576 | 32.1 ± 0.4% | 50.9 ± 0.9% | 1.58 |
| http/html-16kx64 | 1048576 | 72.3 ± 0.2% | 93.1 ± 0.5% | 1.29 |
| http/html-1m | 1048576 | 78.2 ± 0.7% | 99.9 ± 0.6% | 1.28 |
| http/json-1kx1024 | 1048576 | 42.9 ± 0.2% | 67.8 ± 0.3% | 1.58 |
| http/json-16kx64 | 1048576 | 94.4 ± 0.5% | 104.9 ± 0.6% | 1.11 |
| http/json-1m | 1048576 | 95.6 ± 0.8% | 96.8 ± 0.5% | 1.01 |
| http/js-1kx1024 | 1048576 | 29.3 ± 0.3% | 46.0 ± 1.0% | 1.57 |
| http/js-16kx64 | 1048576 | 60.9 ± 0.5% | 79.9 ± 0.7% | 1.31 |
| http/js-1m | 1048576 | 69.8 ± 0.4% | 92.1 ± 0.9% | 1.32 |
| http/css-1kx1024 | 1048576 | 39.5 ± 0.1% | 62.4 ± 0.6% | 1.58 |
| http/css-16kx64 | 1048576 | 90.5 ± 0.3% | 115.1 ± 0.4% | 1.27 |
| http/css-1m | 1048576 | 239.6 ± 0.8% | 285.9 ± 0.7% | 1.19 |
| shuffled/dickens-1m | 1048576 | 37.9 ± 0.8% | 80.2 ± 1.8% | 2.11 |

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
| silesia/dickens | 10192446 | 1 | 22 | 181.5 ± 0.7% | 2.522 |
| silesia/mozilla | 51220480 | 1 | 22 | 225.1 ± 0.2% | 2.516 |
| silesia/mr | 9970564 | 1 | 22 | 223.6 ± 0.8% | 2.658 |
| silesia/nci | 33553445 | 1 | 22 | 650.9 ± 0.5% | 9.472 |
| silesia/ooffice | 6152192 | 1 | 22 | 166.8 ± 0.4% | 1.770 |
| silesia/osdb | 10085684 | 1 | 22 | 236.4 ± 0.4% | 2.731 |
| silesia/reymont | 6627202 | 1 | 22 | 232.3 ± 0.3% | 3.052 |
| silesia/samba | 21606400 | 1 | 22 | 329.0 ± 0.5% | 3.880 |
| silesia/sao | 7251944 | 1 | 22 | 134.8 ± 1.1% | 1.226 |
| silesia/webster | 41458703 | 1 | 22 | 217.1 ± 0.2% | 3.080 |
| silesia/x-ray | 8474240 | 1 | 22 | 187.9 ± 0.2% | 1.267 |
| silesia/xml | 5345280 | 1 | 22 | 521.4 ± 0.5% | 6.994 |
| canterbury/alice29.txt | 152089 | 1 | 22 | 213.0 ± 0.5% | 2.523 |
| canterbury/asyoulik.txt | 125179 | 1 | 22 | 200.7 ± 0.2% | 2.344 |
| canterbury/cp.html | 24603 | 1 | 22 | 269.7 ± 2.9% | 2.682 |
| canterbury/fields.c | 11150 | 1 | 22 | 290.6 ± 0.5% | 2.965 |
| canterbury/grammar.lsp | 3721 | 1 | 22 | 236.8 ± 0.3% | 2.665 |
| canterbury/kennedy.xls | 1029744 | 1 | 22 | 343.2 ± 0.4% | 6.009 |
| canterbury/lcet10.txt | 426754 | 1 | 22 | 224.8 ± 0.5% | 2.755 |
| canterbury/plrabn12.txt | 481861 | 1 | 22 | 183.4 ± 0.4% | 2.338 |
| canterbury/ptt5 | 513216 | 1 | 22 | 704.7 ± 0.7% | 8.698 |
| canterbury/sum | 38240 | 1 | 22 | 277.6 ± 1.3% | 2.673 |
| canterbury/xargs.1 | 4227 | 1 | 22 | 209.3 ± 0.2% | 2.178 |
| canterbury-large/E.coli | 4638690 | 1 | 22 | 270.5 ± 0.3% | 3.283 |
| canterbury-large/bible.txt | 4047392 | 1 | 22 | 235.9 ± 0.9% | 3.128 |
| canterbury-large/world192.txt | 2473400 | 1 | 22 | 242.2 ± 0.4% | 3.264 |
| http/html-1kx1024 | 1048576 | 1 | 22 | 105.7 ± 0.2% | 2.436 |
| http/html-16kx64 | 1048576 | 1 | 22 | 305.7 ± 0.5% | 4.129 |
| http/html-1m | 1048576 | 1 | 22 | 390.5 ± 0.4% | 5.112 |
| http/json-1kx1024 | 1048576 | 1 | 22 | 138.2 ± 0.2% | 4.117 |
| http/json-16kx64 | 1048576 | 1 | 22 | 458.1 ± 0.1% | 6.727 |
| http/json-1m | 1048576 | 1 | 22 | 557.7 ± 0.4% | 7.629 |
| http/js-1kx1024 | 1048576 | 1 | 22 | 98.0 ± 0.2% | 2.143 |
| http/js-16kx64 | 1048576 | 1 | 22 | 262.8 ± 0.3% | 3.416 |
| http/js-1m | 1048576 | 1 | 22 | 362.4 ± 0.7% | 4.651 |
| http/css-1kx1024 | 1048576 | 1 | 22 | 123.2 ± 0.2% | 3.229 |
| http/css-16kx64 | 1048576 | 1 | 22 | 388.0 ± 0.2% | 5.368 |
| http/css-1m | 1048576 | 1 | 22 | 738.1 ± 0.4% | 9.626 |
| shuffled/dickens-1m | 1048576 | 1 | 22 | 293.1 ± 0.2% | 1.760 |

## stdx built ReleaseFast against Google's brotli, quality 11, window 22 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 443.9 ±1.3% | 586.0 ±1.2% | 1.32 |
| silesia/mozilla | 51220480 | 27.5 | 352.3 ±0.4% | 463.4 ±1.2% | 1.32 |
| silesia/mr | 9970564 | 28.3 | 319.5 ±0.4% | 437.8 ±0.6% | 1.37 |
| silesia/nci | 33553445 | 4.8 | 1599.0 ±0.3% | 1985.0 ±3.4% | 1.24 |
| silesia/ooffice | 6152192 | 40.3 | 245.4 ±0.7% | 301.6 ±0.2% | 1.23 |
| silesia/osdb | 10085684 | 28.0 | 387.4 ±0.8% | 570.7 ±1.0% | 1.47 |
| silesia/reymont | 6627202 | 20.2 | 612.5 ±0.4% | 816.6 ±0.6% | 1.33 |
| silesia/samba | 21606400 | 17.7 | 634.7 ±0.6% | 885.8 ±0.9% | 1.40 |
| silesia/sao | 7251944 | 63.3 | 194.8 ±0.8% | 297.0 ±0.4% | 1.53 |
| silesia/webster | 41458703 | 21.2 | 549.5 ±0.3% | 714.3 ±1.4% | 1.30 |
| silesia/x-ray | 8474240 | 55.3 | 169.1 ±0.5% | 204.3 ±0.2% | 1.21 |
| silesia/xml | 5345280 | 8.1 | 1309.7 ±0.8% | 1909.5 ±0.4% | 1.46 |
| canterbury/alice29.txt | 152089 | 30.6 | 383.6 ±0.3% | 571.8 ±1.3% | 1.49 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 327.1 ±0.3% | 491.1 ±1.0% | 1.50 |
| canterbury/cp.html | 24603 | 28.0 | 377.5 ±1.0% | 605.0 ±4.1% | 1.60 |
| canterbury/fields.c | 11150 | 24.4 | 488.8 ±1.2% | 729.4 ±0.3% | 1.49 |
| canterbury/grammar.lsp | 3721 | 30.2 | 347.9 ±0.4% | 503.3 ±0.3% | 1.45 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 622.9 ±0.6% | 909.7 ±0.3% | 1.46 |
| canterbury/lcet10.txt | 426754 | 26.6 | 438.6 ±0.3% | 664.3 ±0.2% | 1.51 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 374.2 ±0.5% | 552.2 ±0.4% | 1.48 |
| canterbury/ptt5 | 513216 | 8.0 | 793.6 ±0.2% | 1443.0 ±0.4% | 1.82 |
| canterbury/sum | 38240 | 26.5 | 314.6 ±0.4% | 431.6 ±1.3% | 1.37 |
| canterbury/xargs.1 | 4227 | 34.6 | 313.0 ±0.8% | 432.6 ±0.2% | 1.38 |
| canterbury-large/E.coli | 4638690 | 24.5 | 403.4 ±0.5% | 494.9 ±0.4% | 1.23 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 606.2 ±0.6% | 844.6 ±0.9% | 1.39 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 588.0 ±0.2% | 786.5 ±0.4% | 1.34 |
| http/html-1kx1024 | 1048576 | 30.3 | 188.9 ±0.1% | 235.8 ±0.2% | 1.25 |
| http/html-16kx64 | 1048576 | 16.8 | 504.7 ±0.1% | 683.4 ±0.3% | 1.35 |
| http/html-1m | 1048576 | 13.0 | 839.7 ±0.2% | 1192.7 ±0.3% | 1.42 |
| http/json-1kx1024 | 1048576 | 18.2 | 235.2 ±0.1% | 282.2 ±0.0% | 1.20 |
| http/json-16kx64 | 1048576 | 8.9 | 769.0 ±0.3% | 1037.7 ±0.1% | 1.35 |
| http/json-1m | 1048576 | 7.7 | 993.1 ±0.3% | 1385.4 ±0.3% | 1.39 |
| http/js-1kx1024 | 1048576 | 35.1 | 171.1 ±0.1% | 219.2 ±0.1% | 1.28 |
| http/js-16kx64 | 1048576 | 20.7 | 424.0 ±0.1% | 579.2 ±0.1% | 1.37 |
| http/js-1m | 1048576 | 14.0 | 782.0 ±0.3% | 1080.2 ±0.6% | 1.38 |
| http/css-1kx1024 | 1048576 | 22.5 | 219.7 ±0.3% | 263.7 ±0.3% | 1.20 |
| http/css-16kx64 | 1048576 | 11.7 | 687.7 ±0.1% | 921.4 ±0.2% | 1.34 |
| http/css-1m | 1048576 | 2.4 | 1389.0 ±0.3% | 4746.5 ±0.4% | 3.42 |
| shuffled/dickens-1m | 1048576 | 56.8 | 330.8 ±0.5% | 384.0 ±0.6% | 1.16 |
