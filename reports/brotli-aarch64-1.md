# bench-brotli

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
| Google | 1.2.0 |

## Decoding, quality 11, window 22

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 418.8 ±0.6% | 543.7 ±2.0% | 1.30 |
| silesia/mozilla | 51220480 | 27.5 | 348.6 ±0.4% | 448.1 ±1.5% | 1.29 |
| silesia/mr | 9970564 | 28.3 | 307.7 ±0.8% | 419.1 ±0.9% | 1.36 |
| silesia/nci | 33553445 | 4.8 | 1550.5 ±1.1% | 1869.9 ±3.2% | 1.21 |
| silesia/ooffice | 6152192 | 40.3 | 237.6 ±2.5% | 288.2 ±2.6% | 1.21 |
| silesia/osdb | 10085684 | 28.0 | 371.3 ±2.0% | 536.7 ±4.8% | 1.45 |
| silesia/reymont | 6627202 | 20.2 | 570.8 ±0.8% | 765.2 ±0.6% | 1.34 |
| silesia/samba | 21606400 | 17.7 | 624.4 ±0.6% | 859.7 ±1.8% | 1.38 |
| silesia/sao | 7251944 | 63.3 | 191.0 ±0.7% | 287.2 ±2.2% | 1.50 |
| silesia/webster | 41458703 | 21.2 | 518.3 ±0.7% | 668.1 ±0.6% | 1.29 |
| silesia/x-ray | 8474240 | 55.3 | 159.2 ±0.5% | 190.2 ±0.9% | 1.19 |
| silesia/xml | 5345280 | 8.1 | 1292.7 ±0.9% | 1862.2 ±0.6% | 1.44 |
| canterbury/alice29.txt | 152089 | 30.6 | 381.0 ±0.2% | 562.5 ±0.8% | 1.48 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 325.8 ±0.0% | 481.5 ±0.6% | 1.48 |
| canterbury/cp.html | 24603 | 28.0 | 375.1 ±0.6% | 579.3 ±1.6% | 1.54 |
| canterbury/fields.c | 11150 | 24.4 | 488.6 ±1.6% | 696.9 ±0.2% | 1.43 |
| canterbury/grammar.lsp | 3721 | 30.2 | 346.4 ±0.4% | 471.9 ±0.6% | 1.36 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 619.0 ±0.4% | 885.2 ±0.7% | 1.43 |
| canterbury/lcet10.txt | 426754 | 26.6 | 436.9 ±0.4% | 650.0 ±0.3% | 1.49 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 373.2 ±0.2% | 543.2 ±0.3% | 1.46 |
| canterbury/ptt5 | 513216 | 8.0 | 792.7 ±0.3% | 1433.4 ±0.4% | 1.81 |
| canterbury/sum | 38240 | 26.5 | 313.8 ±0.4% | 412.8 ±0.9% | 1.32 |
| canterbury/xargs.1 | 4227 | 34.6 | 310.6 ±0.8% | 397.0 ±0.2% | 1.28 |
| canterbury-large/E.coli | 4638690 | 24.5 | 403.1 ±0.4% | 494.3 ±0.2% | 1.23 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 582.7 ±0.7% | 814.1 ±0.6% | 1.40 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 565.7 ±0.3% | 747.6 ±0.4% | 1.32 |
| http/html-1kx1024 | 1048576 | 30.3 | 189.0 ±0.1% | 219.0 ±0.2% | 1.16 |
| http/html-16kx64 | 1048576 | 16.8 | 501.2 ±0.1% | 660.1 ±0.3% | 1.32 |
| http/html-1m | 1048576 | 13.0 | 836.6 ±0.2% | 1167.8 ±0.4% | 1.40 |
| http/json-1kx1024 | 1048576 | 18.2 | 236.2 ±0.1% | 257.6 ±0.1% | 1.09 |
| http/json-16kx64 | 1048576 | 8.9 | 767.6 ±0.2% | 1005.3 ±0.0% | 1.31 |
| http/json-1m | 1048576 | 7.7 | 990.5 ±0.3% | 1372.8 ±0.3% | 1.39 |
| http/js-1kx1024 | 1048576 | 35.1 | 171.1 ±0.1% | 205.0 ±0.1% | 1.20 |
| http/js-16kx64 | 1048576 | 20.7 | 421.8 ±0.1% | 561.7 ±0.1% | 1.33 |
| http/js-1m | 1048576 | 14.0 | 773.3 ±0.6% | 1054.4 ±0.5% | 1.36 |
| http/css-1kx1024 | 1048576 | 22.5 | 220.4 ±0.3% | 241.7 ±0.1% | 1.10 |
| http/css-16kx64 | 1048576 | 11.7 | 683.3 ±0.1% | 885.7 ±0.2% | 1.30 |
| http/css-1m | 1048576 | 2.4 | 1384.0 ±0.6% | 4604.3 ±0.8% | 3.33 |
| shuffled/dickens-1m | 1048576 | 56.8 | 330.4 ±0.6% | 384.1 ±0.6% | 1.16 |

## stdx's fast path against its checked path

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 109.8 ±2.6% | 550.2 ±1.2% | 5.01 |
| silesia/mozilla | 51220480 | 27.5 | 110.1 ±1.3% | 447.8 ±1.9% | 4.07 |
| silesia/mr | 9970564 | 28.3 | 107.8 ±1.9% | 422.5 ±1.8% | 3.92 |
| silesia/nci | 33553445 | 4.8 | 211.8 ±0.6% | 1918.0 ±2.9% | 9.06 |
| silesia/ooffice | 6152192 | 40.3 | 81.9 ±1.8% | 292.5 ±1.1% | 3.57 |
| silesia/osdb | 10085684 | 28.0 | 119.4 ±1.4% | 535.2 ±1.5% | 4.48 |
| silesia/reymont | 6627202 | 20.2 | 133.8 ±2.6% | 768.8 ±0.8% | 5.75 |
| silesia/samba | 21606400 | 17.7 | 152.4 ±0.8% | 854.4 ±1.5% | 5.61 |
| silesia/sao | 7251944 | 63.3 | 78.9 ±1.4% | 285.3 ±1.5% | 3.62 |
| silesia/webster | 41458703 | 21.2 | 128.1 ±2.1% | 665.7 ±1.6% | 5.20 |
| silesia/x-ray | 8474240 | 55.3 | 68.6 ±0.7% | 195.3 ±0.7% | 2.85 |
| silesia/xml | 5345280 | 8.1 | 198.8 ±0.2% | 1880.9 ±0.3% | 9.46 |
| canterbury/alice29.txt | 152089 | 30.6 | 108.8 ±0.1% | 562.3 ±0.4% | 5.17 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 100.3 ±0.1% | 483.0 ±0.5% | 4.82 |
| canterbury/cp.html | 24603 | 28.0 | 111.9 ±0.1% | 597.0 ±1.6% | 5.34 |
| canterbury/fields.c | 11150 | 24.4 | 114.6 ±0.2% | 697.9 ±0.2% | 6.09 |
| canterbury/grammar.lsp | 3721 | 30.2 | 99.6 ±0.2% | 471.2 ±0.1% | 4.73 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 129.2 ±0.1% | 885.8 ±0.5% | 6.86 |
| canterbury/lcet10.txt | 426754 | 26.6 | 120.5 ±0.1% | 654.1 ±0.3% | 5.43 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 106.6 ±0.1% | 546.6 ±0.2% | 5.13 |
| canterbury/ptt5 | 513216 | 8.0 | 188.6 ±0.1% | 1448.1 ±0.4% | 7.68 |
| canterbury/sum | 38240 | 26.5 | 97.1 ±0.2% | 420.1 ±1.9% | 4.33 |
| canterbury/xargs.1 | 4227 | 34.6 | 91.1 ±0.0% | 398.2 ±0.3% | 4.37 |
| canterbury-large/E.coli | 4638690 | 24.5 | 108.3 ±0.1% | 494.8 ±0.3% | 4.57 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 134.9 ±0.9% | 826.6 ±1.0% | 6.13 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 141.9 ±0.4% | 769.8 ±0.4% | 5.42 |
| http/html-1kx1024 | 1048576 | 30.3 | 84.6 ±0.1% | 219.8 ±0.2% | 2.60 |
| http/html-16kx64 | 1048576 | 16.8 | 137.9 ±0.1% | 659.4 ±0.2% | 4.78 |
| http/html-1m | 1048576 | 13.0 | 166.3 ±0.2% | 1179.9 ±0.5% | 7.09 |
| http/json-1kx1024 | 1048576 | 18.2 | 99.2 ±0.1% | 257.7 ±0.1% | 2.60 |
| http/json-16kx64 | 1048576 | 8.9 | 162.0 ±0.1% | 1004.8 ±0.2% | 6.20 |
| http/json-1m | 1048576 | 7.7 | 173.3 ±0.1% | 1375.5 ±0.4% | 7.94 |
| http/js-1kx1024 | 1048576 | 35.1 | 78.3 ±0.1% | 205.5 ±0.1% | 2.62 |
| http/js-16kx64 | 1048576 | 20.7 | 124.9 ±0.1% | 562.5 ±0.2% | 4.51 |
| http/js-1m | 1048576 | 14.0 | 158.7 ±0.2% | 1066.1 ±0.9% | 6.72 |
| http/css-1kx1024 | 1048576 | 22.5 | 93.7 ±0.1% | 242.9 ±0.0% | 2.59 |
| http/css-16kx64 | 1048576 | 11.7 | 156.0 ±0.1% | 882.9 ±0.1% | 5.66 |
| http/css-1m | 1048576 | 2.4 | 247.5 ±0.4% | 4689.9 ±0.6% | 18.95 |
| shuffled/dickens-1m | 1048576 | 56.8 | 92.9 ±0.1% | 386.9 ±0.3% | 4.16 |

## The claims, each off against the fast path with all on

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | S1 word refill off | S4 chunk copies off | S5 window once off | unchecked loop off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 543.5 ±2.0% | 0.57 ±1.7% | 0.55 ±3.0% | 0.99 ±0.8% | 0.54 ±1.9% |
| silesia/mozilla | 51220480 | 27.5 | 451.1 ±0.7% | 0.67 ±1.4% | 0.65 ±2.5% | 0.98 ±2.1% | 0.67 ±0.6% |
| silesia/mr | 9970564 | 28.3 | 423.2 ±1.2% | 0.64 ±0.8% | 0.62 ±2.1% | 0.98 ±2.5% | 0.62 ±2.0% |
| silesia/nci | 33553445 | 4.8 | 1907.5 ±3.0% | 0.66 ±3.3% | 0.50 ±2.7% | 0.94 ±2.1% | 0.63 ±1.9% |
| silesia/ooffice | 6152192 | 40.3 | 295.5 ±1.4% | 0.67 ±6.3% | 0.66 ±2.4% | 0.98 ±0.8% | 0.66 ±1.5% |
| silesia/osdb | 10085684 | 28.0 | 545.3 ±1.9% | 0.66 ±2.7% | 0.62 ±2.4% | 0.96 ±1.7% | 0.66 ±4.0% |
| silesia/reymont | 6627202 | 20.2 | 778.9 ±0.7% | 0.55 ±0.9% | 0.50 ±0.8% | 0.97 ±1.0% | 0.53 ±1.0% |
| silesia/samba | 21606400 | 17.7 | 867.7 ±2.4% | 0.63 ±1.0% | 0.58 ±0.7% | 0.96 ±0.4% | 0.63 ±1.1% |
| silesia/sao | 7251944 | 63.3 | 289.6 ±1.8% | 0.66 ±3.2% | 0.71 ±3.4% | 0.99 ±1.7% | 0.65 ±4.0% |
| silesia/webster | 41458703 | 21.2 | 661.6 ±2.1% | 0.56 ±2.5% | 0.54 ±1.2% | 0.98 ±1.8% | 0.55 ±2.9% |
| silesia/x-ray | 8474240 | 55.3 | 195.8 ±2.1% | 0.70 ±4.1% | 0.79 ±4.5% | 0.98 ±1.7% | 0.68 ±0.2% |
| silesia/xml | 5345280 | 8.1 | 1874.3 ±0.6% | 0.60 ±0.8% | 0.47 ±0.6% | 0.94 ±0.8% | 0.57 ±0.7% |
| canterbury/alice29.txt | 152089 | 30.6 | 566.7 ±1.2% | 0.59 ±0.2% | 0.54 ±0.5% | 0.98 ±0.6% | 0.57 ±0.2% |
| canterbury/asyoulik.txt | 125179 | 34.1 | 485.1 ±1.1% | 0.60 ±0.1% | 0.56 ±0.1% | 0.98 ±0.3% | 0.58 ±0.0% |
| canterbury/cp.html | 24603 | 28.0 | 603.3 ±1.2% | 0.59 ±0.8% | 0.57 ±0.2% | 0.96 ±3.6% | 0.56 ±0.3% |
| canterbury/fields.c | 11150 | 24.4 | 693.2 ±0.7% | 0.60 ±0.5% | 0.57 ±0.9% | 0.99 ±0.3% | 0.52 ±0.2% |
| canterbury/grammar.lsp | 3721 | 30.2 | 472.1 ±0.1% | 0.68 ±0.7% | 0.69 ±0.5% | 0.98 ±0.1% | 0.60 ±0.8% |
| canterbury/kennedy.xls | 1029744 | 6.0 | 888.4 ±0.3% | 0.58 ±0.2% | 0.53 ±0.4% | 0.97 ±0.4% | 0.50 ±0.2% |
| canterbury/lcet10.txt | 426754 | 26.6 | 651.8 ±0.2% | 0.60 ±0.2% | 0.54 ±0.2% | 0.97 ±0.3% | 0.59 ±0.2% |
| canterbury/plrabn12.txt | 481861 | 33.9 | 550.0 ±0.4% | 0.58 ±0.6% | 0.54 ±0.3% | 0.98 ±0.6% | 0.56 ±0.2% |
| canterbury/ptt5 | 513216 | 8.0 | 1444.6 ±0.3% | 0.67 ±0.1% | 0.47 ±0.2% | 0.95 ±0.2% | 0.67 ±0.2% |
| canterbury/sum | 38240 | 26.5 | 421.7 ±2.3% | 0.65 ±0.4% | 0.63 ±0.3% | 1.00 ±2.3% | 0.63 ±0.4% |
| canterbury/xargs.1 | 4227 | 34.6 | 396.0 ±0.6% | 0.70 ±0.7% | 0.71 ±0.5% | 0.99 ±0.3% | 0.61 ±0.6% |
| canterbury-large/E.coli | 4638690 | 24.5 | 494.1 ±0.7% | 0.88 ±0.4% | 0.91 ±0.2% | 0.98 ±0.7% | 0.87 ±0.5% |
| canterbury-large/bible.txt | 4047392 | 22.0 | 828.2 ±0.6% | 0.55 ±0.1% | 0.50 ±0.8% | 0.96 ±0.9% | 0.54 ±0.7% |
| canterbury-large/world192.txt | 2473400 | 19.2 | 766.8 ±0.4% | 0.62 ±0.5% | 0.56 ±0.3% | 0.97 ±0.8% | 0.60 ±0.4% |
| http/html-1kx1024 | 1048576 | 30.3 | 220.3 ±0.2% | 0.80 ±0.1% | 0.81 ±0.2% | 0.98 ±0.2% | 0.80 ±0.1% |
| http/html-16kx64 | 1048576 | 16.8 | 660.0 ±0.1% | 0.68 ±0.1% | 0.63 ±0.1% | 0.98 ±0.2% | 0.67 ±0.1% |
| http/html-1m | 1048576 | 13.0 | 1176.4 ±0.4% | 0.59 ±0.1% | 0.51 ±0.5% | 0.96 ±0.6% | 0.57 ±0.3% |
| http/json-1kx1024 | 1048576 | 18.2 | 258.1 ±0.1% | 0.85 ±0.1% | 0.83 ±0.1% | 0.97 ±0.0% | 0.83 ±0.1% |
| http/json-16kx64 | 1048576 | 8.9 | 1003.7 ±0.1% | 0.66 ±0.1% | 0.59 ±0.0% | 0.97 ±0.1% | 0.63 ±0.1% |
| http/json-1m | 1048576 | 7.7 | 1374.4 ±0.3% | 0.60 ±0.1% | 0.52 ±0.1% | 0.95 ±0.4% | 0.56 ±0.1% |
| http/js-1kx1024 | 1048576 | 35.1 | 205.7 ±0.2% | 0.78 ±0.1% | 0.79 ±0.2% | 0.98 ±0.1% | 0.78 ±0.1% |
| http/js-16kx64 | 1048576 | 20.7 | 564.1 ±0.1% | 0.67 ±0.0% | 0.62 ±0.1% | 0.98 ±0.1% | 0.64 ±0.1% |
| http/js-1m | 1048576 | 14.0 | 1069.2 ±0.3% | 0.59 ±0.2% | 0.51 ±0.2% | 0.95 ±0.5% | 0.57 ±0.4% |
| http/css-1kx1024 | 1048576 | 22.5 | 243.8 ±0.1% | 0.82 ±0.2% | 0.80 ±0.1% | 0.98 ±0.2% | 0.81 ±0.1% |
| http/css-16kx64 | 1048576 | 11.7 | 885.2 ±0.2% | 0.65 ±0.2% | 0.57 ±0.1% | 0.98 ±0.0% | 0.64 ±0.1% |
| http/css-1m | 1048576 | 2.4 | 4545.6 ±0.9% | 0.64 ±0.2% | 0.36 ±0.4% | 0.88 ±0.4% | 0.59 ±0.5% |
| shuffled/dickens-1m | 1048576 | 56.8 | 386.3 ±0.3% | 0.88 ±0.3% | 0.94 ±0.1% | 0.99 ±0.5% | 0.87 ±0.3% |

## Encoding speed, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, MB/s | stdx 1, MB/s | stdx 1 checked, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 199.0 ± 0.4% | 172.9 ± 0.4% | 173.0 ± 0.3% | 0.87 |
| silesia/mozilla | 51220480 | 268.0 ± 0.2% | 272.4 ± 0.3% | 272.3 ± 0.3% | 1.02 |
| silesia/mr | 9970564 | 268.6 ± 0.5% | 245.5 ± 0.3% | 243.9 ± 0.1% | 0.91 |
| silesia/nci | 33553445 | 668.5 ± 0.5% | 554.1 ± 0.6% | 553.4 ± 0.3% | 0.83 |
| silesia/ooffice | 6152192 | 204.0 ± 0.5% | 199.2 ± 0.3% | 199.5 ± 0.3% | 0.98 |
| silesia/osdb | 10085684 | 290.3 ± 0.4% | 287.7 ± 0.1% | 287.6 ± 0.3% | 0.99 |
| silesia/reymont | 6627202 | 235.4 ± 0.4% | 232.8 ± 0.4% | 232.9 ± 0.3% | 0.99 |
| silesia/samba | 21606400 | 359.1 ± 0.7% | 338.8 ± 0.2% | 338.9 ± 0.2% | 0.94 |
| silesia/sao | 7251944 | 174.0 ± 0.7% | 179.1 ± 0.3% | 179.3 ± 0.2% | 1.03 |
| silesia/webster | 41458703 | 247.6 ± 0.1% | 220.2 ± 0.1% | 220.2 ± 0.2% | 0.89 |
| silesia/x-ray | 8474240 | 244.7 ± 0.5% | 255.8 ± 0.3% | 255.8 ± 0.4% | 1.05 |
| silesia/xml | 5345280 | 507.8 ± 0.6% | 461.0 ± 0.8% | 459.3 ± 0.7% | 0.91 |
| canterbury/alice29.txt | 152089 | 210.1 ± 0.4% | 184.4 ± 0.3% | 184.9 ± 0.1% | 0.88 |
| canterbury/asyoulik.txt | 125179 | 201.7 ± 0.4% | 168.2 ± 0.1% | 168.3 ± 0.2% | 0.83 |
| canterbury/cp.html | 24603 | 266.9 ± 1.4% | 236.2 ± 0.9% | 243.1 ± 0.5% | 0.88 |
| canterbury/fields.c | 11150 | 287.2 ± 0.5% | 334.0 ± 0.4% | 338.7 ± 0.9% | 1.16 |
| canterbury/grammar.lsp | 3721 | 238.5 ± 0.3% | 254.7 ± 0.7% | 255.3 ± 0.6% | 1.07 |
| canterbury/kennedy.xls | 1029744 | 350.0 ± 0.3% | 432.2 ± 0.4% | 432.7 ± 0.3% | 1.23 |
| canterbury/lcet10.txt | 426754 | 223.0 ± 0.2% | 201.2 ± 0.3% | 201.5 ± 0.3% | 0.90 |
| canterbury/plrabn12.txt | 481861 | 188.1 ± 0.3% | 162.3 ± 0.2% | 162.3 ± 0.3% | 0.86 |
| canterbury/ptt5 | 513216 | 701.6 ± 0.4% | 508.3 ± 0.2% | 507.0 ± 0.3% | 0.72 |
| canterbury/sum | 38240 | 276.6 ± 0.7% | 219.8 ± 0.2% | 220.9 ± 0.3% | 0.79 |
| canterbury/xargs.1 | 4227 | 209.4 ± 0.5% | 234.7 ± 0.9% | 234.5 ± 0.7% | 1.12 |
| canterbury-large/E.coli | 4638690 | 263.6 ± 0.4% | 592.3 ± 1.1% | 595.1 ± 0.8% | 2.25 |
| canterbury-large/bible.txt | 4047392 | 246.2 ± 0.3% | 220.2 ± 0.5% | 219.6 ± 0.2% | 0.89 |
| canterbury-large/world192.txt | 2473400 | 264.5 ± 0.4% | 244.2 ± 0.9% | 244.3 ± 0.8% | 0.92 |
| http/html-1kx1024 | 1048576 | 105.7 ± 0.1% | 124.2 ± 0.1% | 124.7 ± 0.1% | 1.17 |
| http/html-16kx64 | 1048576 | 303.9 ± 0.3% | 295.7 ± 0.1% | 296.5 ± 0.2% | 0.97 |
| http/html-1m | 1048576 | 398.8 ± 0.2% | 351.0 ± 0.2% | 350.9 ± 0.2% | 0.88 |
| http/json-1kx1024 | 1048576 | 138.2 ± 0.2% | 162.1 ± 0.2% | 162.2 ± 0.1% | 1.17 |
| http/json-16kx64 | 1048576 | 453.5 ± 0.1% | 482.3 ± 0.2% | 480.8 ± 0.4% | 1.06 |
| http/json-1m | 1048576 | 562.9 ± 0.4% | 508.5 ± 0.5% | 506.3 ± 0.5% | 0.90 |
| http/js-1kx1024 | 1048576 | 97.8 ± 0.3% | 111.4 ± 0.5% | 111.6 ± 0.3% | 1.14 |
| http/js-16kx64 | 1048576 | 261.1 ± 0.3% | 254.1 ± 0.1% | 254.6 ± 0.1% | 0.97 |
| http/js-1m | 1048576 | 367.8 ± 0.3% | 333.5 ± 0.2% | 333.2 ± 0.4% | 0.91 |
| http/css-1kx1024 | 1048576 | 123.2 ± 0.3% | 143.7 ± 0.2% | 144.5 ± 0.2% | 1.17 |
| http/css-16kx64 | 1048576 | 384.3 ± 0.2% | 400.8 ± 0.6% | 401.9 ± 0.2% | 1.04 |
| http/css-1m | 1048576 | 590.6 ± 0.3% | 622.1 ± 0.3% | 620.6 ± 0.5% | 1.05 |
| shuffled/dickens-1m | 1048576 | 295.1 ± 0.4% | 643.8 ± 0.6% | 645.2 ± 0.6% | 2.18 |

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
| silesia/dickens | 10192446 | 31.7 ± 15.5% | 46.8 ± 0.8% | 1.48 |
| silesia/mozilla | 51220480 | 53.1 ± 3.3% | 56.3 ± 0.8% | 1.06 |
| silesia/mr | 9970564 | 40.1 ± 18.1% | 53.5 ± 0.8% | 1.34 |
| silesia/nci | 33553445 | 109.6 ± 1.1% | 125.8 ± 0.8% | 1.15 |
| silesia/ooffice | 6152192 | 37.3 ± 0.4% | 44.9 ± 0.6% | 1.20 |
| silesia/osdb | 10085684 | 48.6 ± 0.8% | 66.4 ± 0.8% | 1.37 |
| silesia/reymont | 6627202 | 41.5 ± 0.6% | 55.1 ± 1.0% | 1.33 |
| silesia/samba | 21606400 | 70.3 ± 16.8% | 80.6 ± 0.9% | 1.15 |
| silesia/sao | 7251944 | 29.8 ± 0.3% | 37.0 ± 0.8% | 1.24 |
| silesia/webster | 41458703 | 43.9 ± 5.0% | 58.8 ± 0.4% | 1.34 |
| silesia/x-ray | 8474240 | 32.2 ± 0.5% | 38.8 ± 0.5% | 1.20 |
| silesia/xml | 5345280 | 105.5 ± 0.8% | 127.7 ± 1.3% | 1.21 |
| canterbury/alice29.txt | 152089 | 42.5 ± 0.7% | 55.8 ± 0.5% | 1.31 |
| canterbury/asyoulik.txt | 125179 | 39.8 ± 0.6% | 50.5 ± 0.7% | 1.27 |
| canterbury/cp.html | 24603 | 56.2 ± 0.8% | 71.7 ± 0.6% | 1.28 |
| canterbury/fields.c | 11150 | 57.3 ± 2.0% | 83.6 ± 0.5% | 1.46 |
| canterbury/grammar.lsp | 3721 | 56.4 ± 0.8% | 86.6 ± 1.3% | 1.53 |
| canterbury/kennedy.xls | 1029744 | 72.1 ± 0.8% | 66.5 ± 0.9% | 0.92 |
| canterbury/lcet10.txt | 426754 | 43.1 ± 0.6% | 57.2 ± 0.7% | 1.33 |
| canterbury/plrabn12.txt | 481861 | 34.9 ± 1.0% | 45.8 ± 0.4% | 1.31 |
| canterbury/ptt5 | 513216 | 122.7 ± 0.9% | 118.3 ± 0.6% | 0.96 |
| canterbury/sum | 38240 | 51.4 ± 0.3% | 59.3 ± 0.5% | 1.15 |
| canterbury/xargs.1 | 4227 | 48.6 ± 0.3% | 76.2 ± 0.6% | 1.57 |
| canterbury-large/E.coli | 4638690 | 37.5 ± 0.7% | 109.6 ± 0.5% | 2.93 |
| canterbury-large/bible.txt | 4047392 | 41.1 ± 0.5% | 57.1 ± 1.5% | 1.39 |
| canterbury-large/world192.txt | 2473400 | 47.0 ± 0.8% | 69.5 ± 0.5% | 1.48 |
| http/html-1kx1024 | 1048576 | 32.0 ± 0.4% | 52.3 ± 0.9% | 1.63 |
| http/html-16kx64 | 1048576 | 71.8 ± 0.4% | 92.4 ± 1.0% | 1.29 |
| http/html-1m | 1048576 | 72.6 ± 0.7% | 98.5 ± 0.9% | 1.36 |
| http/json-1kx1024 | 1048576 | 43.1 ± 0.3% | 70.9 ± 0.5% | 1.65 |
| http/json-16kx64 | 1048576 | 93.7 ± 0.5% | 104.7 ± 1.0% | 1.12 |
| http/json-1m | 1048576 | 92.3 ± 0.4% | 95.5 ± 1.2% | 1.03 |
| http/js-1kx1024 | 1048576 | 29.2 ± 0.5% | 47.4 ± 1.3% | 1.62 |
| http/js-16kx64 | 1048576 | 60.4 ± 0.6% | 79.6 ± 0.4% | 1.32 |
| http/js-1m | 1048576 | 64.8 ± 0.1% | 90.7 ± 1.0% | 1.40 |
| http/css-1kx1024 | 1048576 | 39.6 ± 1.0% | 65.4 ± 0.6% | 1.65 |
| http/css-16kx64 | 1048576 | 90.2 ± 0.3% | 115.2 ± 0.5% | 1.28 |
| http/css-1m | 1048576 | 234.8 ± 0.5% | 284.9 ± 0.7% | 1.21 |
| shuffled/dickens-1m | 1048576 | 33.1 ± 0.3% | 78.4 ± 1.5% | 2.37 |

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
| silesia/dickens | 10192446 | 1 | 22 | 179.5 ± 0.9% | 2.522 |
| silesia/mozilla | 51220480 | 1 | 22 | 219.0 ± 0.4% | 2.516 |
| silesia/mr | 9970564 | 1 | 22 | 215.8 ± 0.7% | 2.658 |
| silesia/nci | 33553445 | 1 | 22 | 645.1 ± 0.8% | 9.472 |
| silesia/ooffice | 6152192 | 1 | 22 | 161.6 ± 0.5% | 1.770 |
| silesia/osdb | 10085684 | 1 | 22 | 227.3 ± 0.2% | 2.731 |
| silesia/reymont | 6627202 | 1 | 22 | 229.9 ± 0.4% | 3.052 |
| silesia/samba | 21606400 | 1 | 22 | 322.5 ± 0.5% | 3.880 |
| silesia/sao | 7251944 | 1 | 22 | 129.3 ± 0.6% | 1.226 |
| silesia/webster | 41458703 | 1 | 22 | 212.0 ± 0.8% | 3.080 |
| silesia/x-ray | 8474240 | 1 | 22 | 182.2 ± 0.6% | 1.267 |
| silesia/xml | 5345280 | 1 | 22 | 513.8 ± 0.9% | 6.994 |
| canterbury/alice29.txt | 152089 | 1 | 22 | 210.6 ± 0.3% | 2.523 |
| canterbury/asyoulik.txt | 125179 | 1 | 22 | 202.1 ± 0.3% | 2.344 |
| canterbury/cp.html | 24603 | 1 | 22 | 271.8 ± 1.4% | 2.682 |
| canterbury/fields.c | 11150 | 1 | 22 | 288.9 ± 0.5% | 2.965 |
| canterbury/grammar.lsp | 3721 | 1 | 22 | 238.0 ± 0.1% | 2.665 |
| canterbury/kennedy.xls | 1029744 | 1 | 22 | 339.5 ± 0.3% | 6.009 |
| canterbury/lcet10.txt | 426754 | 1 | 22 | 224.1 ± 0.3% | 2.755 |
| canterbury/plrabn12.txt | 481861 | 1 | 22 | 183.4 ± 0.6% | 2.338 |
| canterbury/ptt5 | 513216 | 1 | 22 | 701.6 ± 0.6% | 8.698 |
| canterbury/sum | 38240 | 1 | 22 | 280.1 ± 1.2% | 2.673 |
| canterbury/xargs.1 | 4227 | 1 | 22 | 209.3 ± 0.2% | 2.178 |
| canterbury-large/E.coli | 4638690 | 1 | 22 | 270.2 ± 0.4% | 3.283 |
| canterbury-large/bible.txt | 4047392 | 1 | 22 | 233.0 ± 0.6% | 3.128 |
| canterbury-large/world192.txt | 2473400 | 1 | 22 | 237.1 ± 0.2% | 3.264 |
| http/html-1kx1024 | 1048576 | 1 | 22 | 105.9 ± 0.3% | 2.436 |
| http/html-16kx64 | 1048576 | 1 | 22 | 304.5 ± 0.2% | 4.129 |
| http/html-1m | 1048576 | 1 | 22 | 386.0 ± 0.3% | 5.112 |
| http/json-1kx1024 | 1048576 | 1 | 22 | 138.2 ± 0.1% | 4.117 |
| http/json-16kx64 | 1048576 | 1 | 22 | 454.4 ± 0.2% | 6.727 |
| http/json-1m | 1048576 | 1 | 22 | 553.1 ± 0.7% | 7.629 |
| http/js-1kx1024 | 1048576 | 1 | 22 | 98.1 ± 0.2% | 2.143 |
| http/js-16kx64 | 1048576 | 1 | 22 | 261.5 ± 0.2% | 3.416 |
| http/js-1m | 1048576 | 1 | 22 | 357.1 ± 0.4% | 4.651 |
| http/css-1kx1024 | 1048576 | 1 | 22 | 123.4 ± 0.2% | 3.229 |
| http/css-16kx64 | 1048576 | 1 | 22 | 385.4 ± 0.2% | 5.368 |
| http/css-1m | 1048576 | 1 | 22 | 731.7 ± 0.4% | 9.626 |
| shuffled/dickens-1m | 1048576 | 1 | 22 | 290.6 ± 0.4% | 1.760 |

## stdx built ReleaseFast against Google's brotli, quality 11, window 22 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 421.3 ±1.3% | 548.6 ±3.1% | 1.30 |
| silesia/mozilla | 51220480 | 27.5 | 349.6 ±0.4% | 454.9 ±1.4% | 1.30 |
| silesia/mr | 9970564 | 28.3 | 309.4 ±1.1% | 424.7 ±1.6% | 1.37 |
| silesia/nci | 33553445 | 4.8 | 1561.4 ±0.5% | 1938.6 ±2.7% | 1.24 |
| silesia/ooffice | 6152192 | 40.3 | 238.2 ±1.3% | 291.1 ±1.7% | 1.22 |
| silesia/osdb | 10085684 | 28.0 | 372.7 ±1.0% | 541.1 ±2.8% | 1.45 |
| silesia/reymont | 6627202 | 20.2 | 577.1 ±0.7% | 764.0 ±0.5% | 1.32 |
| silesia/samba | 21606400 | 17.7 | 625.2 ±0.5% | 859.0 ±1.8% | 1.37 |
| silesia/sao | 7251944 | 63.3 | 190.7 ±2.0% | 284.8 ±4.0% | 1.49 |
| silesia/webster | 41458703 | 21.2 | 519.3 ±0.7% | 662.9 ±1.8% | 1.28 |
| silesia/x-ray | 8474240 | 55.3 | 162.1 ±0.4% | 194.3 ±0.8% | 1.20 |
| silesia/xml | 5345280 | 8.1 | 1298.5 ±0.6% | 1871.1 ±1.0% | 1.44 |
| canterbury/alice29.txt | 152089 | 30.6 | 383.8 ±0.1% | 572.2 ±0.9% | 1.49 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 327.4 ±0.1% | 494.2 ±1.3% | 1.51 |
| canterbury/cp.html | 24603 | 28.0 | 377.6 ±1.1% | 612.1 ±2.0% | 1.62 |
| canterbury/fields.c | 11150 | 24.4 | 488.1 ±1.2% | 728.1 ±0.2% | 1.49 |
| canterbury/grammar.lsp | 3721 | 30.2 | 346.4 ±0.4% | 501.4 ±0.1% | 1.45 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 620.7 ±0.3% | 907.6 ±0.3% | 1.46 |
| canterbury/lcet10.txt | 426754 | 26.6 | 439.8 ±0.4% | 665.8 ±0.4% | 1.51 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 372.8 ±0.2% | 546.7 ±0.2% | 1.47 |
| canterbury/ptt5 | 513216 | 8.0 | 790.0 ±0.3% | 1446.8 ±0.3% | 1.83 |
| canterbury/sum | 38240 | 26.5 | 313.8 ±0.5% | 424.7 ±1.0% | 1.35 |
| canterbury/xargs.1 | 4227 | 34.6 | 313.1 ±1.0% | 431.1 ±0.2% | 1.38 |
| canterbury-large/E.coli | 4638690 | 24.5 | 403.1 ±0.3% | 493.8 ±0.7% | 1.22 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 586.8 ±0.5% | 809.4 ±0.6% | 1.38 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 574.7 ±0.6% | 769.0 ±0.5% | 1.34 |
| http/html-1kx1024 | 1048576 | 30.3 | 188.6 ±0.3% | 236.2 ±0.2% | 1.25 |
| http/html-16kx64 | 1048576 | 16.8 | 505.3 ±0.3% | 685.6 ±0.3% | 1.36 |
| http/html-1m | 1048576 | 13.0 | 838.0 ±0.2% | 1185.2 ±0.4% | 1.41 |
| http/json-1kx1024 | 1048576 | 18.2 | 234.5 ±0.2% | 281.8 ±0.1% | 1.20 |
| http/json-16kx64 | 1048576 | 8.9 | 769.1 ±0.2% | 1036.0 ±0.2% | 1.35 |
| http/json-1m | 1048576 | 7.7 | 993.5 ±0.3% | 1387.6 ±0.4% | 1.40 |
| http/js-1kx1024 | 1048576 | 35.1 | 171.0 ±0.1% | 219.5 ±0.2% | 1.28 |
| http/js-16kx64 | 1048576 | 20.7 | 424.2 ±0.1% | 582.1 ±0.2% | 1.37 |
| http/js-1m | 1048576 | 14.0 | 779.3 ±0.3% | 1077.0 ±0.7% | 1.38 |
| http/css-1kx1024 | 1048576 | 22.5 | 219.3 ±0.3% | 262.0 ±0.1% | 1.19 |
| http/css-16kx64 | 1048576 | 11.7 | 689.4 ±0.1% | 924.7 ±0.2% | 1.34 |
| http/css-1m | 1048576 | 2.4 | 1391.8 ±0.6% | 4667.9 ±0.4% | 3.35 |
| shuffled/dickens-1m | 1048576 | 56.8 | 328.3 ±0.4% | 385.1 ±0.4% | 1.17 |
