# bench-brotli

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | Intel(R) Xeon(R) 6973P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/48990963291 |
| Date | 2026-12-12 |
| Google | 1.2.0 |

## Decoding, quality 11, window 22

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 555.3 ±13.4% | 699.1 ±11.7% | 1.26 |
| silesia/mozilla | 51220480 | 27.5 | 354.7 ±0.2% | 443.4 ±2.0% | 1.25 |
| silesia/mr | 9970564 | 28.3 | 366.1 ±0.5% | 496.1 ±0.6% | 1.36 |
| silesia/nci | 33553445 | 4.8 | 1562.6 ±2.8% | 2099.1 ±1.7% | 1.34 |
| silesia/ooffice | 6152192 | 40.3 | 259.0 ±0.7% | 307.6 ±0.6% | 1.19 |
| silesia/osdb | 10085684 | 28.0 | 424.9 ±0.6% | 639.0 ±0.3% | 1.50 |
| silesia/reymont | 6627202 | 20.2 | 760.5 ±1.7% | 989.3 ±0.5% | 1.30 |
| silesia/samba | 21606400 | 17.7 | 574.8 ±11.5% | 779.3 ±7.3% | 1.36 |
| silesia/sao | 7251944 | 63.3 | 180.8 ±10.5% | 270.3 ±13.3% | 1.50 |
| silesia/webster | 41458703 | 21.2 | 570.9 ±1.3% | 766.0 ±5.2% | 1.34 |
| silesia/x-ray | 8474240 | 55.3 | 199.0 ±14.6% | 249.1 ±17.2% | 1.25 |
| silesia/xml | 5345280 | 8.1 | 1348.4 ±15.2% | 1754.9 ±16.0% | 1.30 |
| canterbury/alice29.txt | 152089 | 30.6 | 429.6 ±0.6% | 560.1 ±1.0% | 1.30 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 361.3 ±0.8% | 476.0 ±0.5% | 1.32 |
| canterbury/cp.html | 24603 | 28.0 | 501.9 ±3.0% | 700.9 ±1.1% | 1.40 |
| canterbury/fields.c | 11150 | 24.4 | 620.0 ±1.9% | 767.8 ±0.4% | 1.24 |
| canterbury/grammar.lsp | 3721 | 30.2 | 411.7 ±3.1% | 510.5 ±2.8% | 1.24 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 831.4 ±0.5% | 938.5 ±2.4% | 1.13 |
| canterbury/lcet10.txt | 426754 | 26.6 | 482.6 ±2.4% | 659.1 ±2.0% | 1.37 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 424.1 ±2.4% | 542.1 ±2.3% | 1.28 |
| canterbury/ptt5 | 513216 | 8.0 | 841.3 ±1.7% | 1329.0 ±1.4% | 1.58 |
| canterbury/sum | 38240 | 26.5 | 359.9 ±2.1% | 483.3 ±1.9% | 1.34 |
| canterbury/xargs.1 | 4227 | 34.6 | 394.7 ±2.1% | 463.3 ±2.7% | 1.17 |
| canterbury-large/E.coli | 4638690 | 24.5 | 614.2 ±0.7% | 596.2 ±0.4% | 0.97 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 744.4 ±2.6% | 964.8 ±2.3% | 1.30 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 646.1 ±2.4% | 854.4 ±2.1% | 1.32 |
| http/html-1kx1024 | 1048576 | 30.3 | 189.5 ±2.2% | 208.8 ±2.5% | 1.10 |
| http/html-16kx64 | 1048576 | 16.8 | 502.1 ±1.8% | 616.1 ±0.6% | 1.23 |
| http/html-1m | 1048576 | 13.0 | 871.6 ±2.1% | 1162.6 ±2.1% | 1.33 |
| http/json-1kx1024 | 1048576 | 18.2 | 251.0 ±1.5% | 249.0 ±2.1% | 0.99 |
| http/json-16kx64 | 1048576 | 8.9 | 794.8 ±2.6% | 899.1 ±0.3% | 1.13 |
| http/json-1m | 1048576 | 7.7 | 1026.7 ±1.8% | 1253.7 ±2.6% | 1.22 |
| http/js-1kx1024 | 1048576 | 35.1 | 173.9 ±4.0% | 192.9 ±2.0% | 1.11 |
| http/js-16kx64 | 1048576 | 20.7 | 428.1 ±3.0% | 521.7 ±3.8% | 1.22 |
| http/js-1m | 1048576 | 14.0 | 835.9 ±2.3% | 1079.6 ±0.3% | 1.29 |
| http/css-1kx1024 | 1048576 | 22.5 | 228.2 ±2.6% | 233.1 ±2.5% | 1.02 |
| http/css-16kx64 | 1048576 | 11.7 | 704.0 ±14.8% | 827.7 ±17.6% | 1.18 |
| http/css-1m | 1048576 | 2.4 | 1542.0 ±0.7% | 4301.6 ±1.5% | 2.79 |
| shuffled/dickens-1m | 1048576 | 56.8 | 368.0 ±0.2% | 392.6 ±1.7% | 1.07 |

## stdx's fast path against its checked path

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 140.7 ±2.4% | 643.1 ±7.0% | 4.57 |
| silesia/mozilla | 51220480 | 27.5 | 142.3 ±1.7% | 447.6 ±1.8% | 3.14 |
| silesia/mr | 9970564 | 28.3 | 153.7 ±1.3% | 496.2 ±1.0% | 3.23 |
| silesia/nci | 33553445 | 4.8 | 344.6 ±3.3% | 2102.9 ±0.9% | 6.10 |
| silesia/ooffice | 6152192 | 40.3 | 102.2 ±0.2% | 307.9 ±0.6% | 3.01 |
| silesia/osdb | 10085684 | 28.0 | 177.7 ±1.7% | 639.3 ±0.8% | 3.60 |
| silesia/reymont | 6627202 | 20.2 | 201.9 ±1.3% | 995.5 ±0.8% | 4.93 |
| silesia/samba | 21606400 | 17.7 | 217.1 ±1.1% | 906.4 ±1.4% | 4.17 |
| silesia/sao | 7251944 | 63.3 | 106.7 ±1.7% | 313.6 ±0.2% | 2.94 |
| silesia/webster | 41458703 | 21.2 | 186.7 ±2.1% | 862.5 ±7.5% | 4.62 |
| silesia/x-ray | 8474240 | 55.3 | 97.0 ±0.5% | 251.3 ±0.6% | 2.59 |
| silesia/xml | 5345280 | 8.1 | 309.5 ±1.3% | 1807.9 ±0.1% | 5.84 |
| canterbury/alice29.txt | 152089 | 30.6 | 134.7 ±0.8% | 561.6 ±0.2% | 4.17 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 121.8 ±0.9% | 477.7 ±0.4% | 3.92 |
| canterbury/cp.html | 24603 | 28.0 | 145.4 ±1.0% | 701.6 ±1.0% | 4.82 |
| canterbury/fields.c | 11150 | 24.4 | 160.4 ±1.3% | 765.1 ±0.2% | 4.77 |
| canterbury/grammar.lsp | 3721 | 30.2 | 145.2 ±0.8% | 519.2 ±0.3% | 3.58 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 180.1 ±0.9% | 978.4 ±0.5% | 5.43 |
| canterbury/lcet10.txt | 426754 | 26.6 | 153.5 ±1.5% | 664.8 ±0.2% | 4.33 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 132.0 ±6.4% | 544.0 ±20.1% | 4.12 |
| canterbury/ptt5 | 513216 | 8.0 | 240.0 ±7.2% | 1167.3 ±15.0% | 4.86 |
| canterbury/sum | 38240 | 26.5 | 103.6 ±0.4% | 419.1 ±1.1% | 4.05 |
| canterbury/xargs.1 | 4227 | 34.6 | 113.7 ±10.7% | 397.1 ±0.3% | 3.49 |
| canterbury-large/E.coli | 4638690 | 24.5 | 120.9 ±0.2% | 511.7 ±2.9% | 4.23 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 163.1 ±3.8% | 850.4 ±4.0% | 5.22 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 197.4 ±0.6% | 868.3 ±1.6% | 4.40 |
| http/html-1kx1024 | 1048576 | 30.3 | 96.4 ±0.3% | 209.5 ±0.4% | 2.17 |
| http/html-16kx64 | 1048576 | 16.8 | 178.3 ±1.0% | 626.5 ±0.7% | 3.51 |
| http/html-1m | 1048576 | 13.0 | 234.5 ±1.1% | 1185.5 ±0.5% | 5.06 |
| http/json-1kx1024 | 1048576 | 18.2 | 120.0 ±1.1% | 251.8 ±0.4% | 2.10 |
| http/json-16kx64 | 1048576 | 8.9 | 227.5 ±1.1% | 921.0 ±0.1% | 4.05 |
| http/json-1m | 1048576 | 7.7 | 257.6 ±0.9% | 1286.9 ±1.1% | 5.00 |
| http/js-1kx1024 | 1048576 | 35.1 | 87.6 ±1.1% | 194.3 ±0.4% | 2.22 |
| http/js-16kx64 | 1048576 | 20.7 | 155.1 ±1.1% | 534.3 ±0.1% | 3.44 |
| http/js-1m | 1048576 | 14.0 | 222.8 ±0.7% | 1080.2 ±0.2% | 4.85 |
| http/css-1kx1024 | 1048576 | 22.5 | 109.0 ±0.6% | 234.3 ±0.2% | 2.15 |
| http/css-16kx64 | 1048576 | 11.7 | 207.5 ±7.5% | 832.1 ±0.1% | 4.01 |
| http/css-1m | 1048576 | 2.4 | 443.1 ±1.7% | 5060.3 ±2.1% | 11.42 |
| shuffled/dickens-1m | 1048576 | 56.8 | 112.1 ±0.6% | 458.0 ±0.2% | 4.08 |

## The claims, each off against the fast path with all on

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | S1 word refill off | S4 chunk copies off | S5 window once off | unchecked loop off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 723.1 ±2.8% | 0.57 ±0.9% | 0.53 ±0.5% | 0.94 ±5.6% | 0.61 ±0.8% |
| silesia/mozilla | 51220480 | 27.5 | 442.4 ±1.7% | 0.69 ±0.6% | 0.66 ±3.7% | 0.95 ±12.1% | 0.72 ±15.8% |
| silesia/mr | 9970564 | 28.3 | 431.7 ±9.0% | 0.67 ±7.3% | 0.65 ±1.7% | 0.96 ±1.2% | 0.69 ±0.5% |
| silesia/nci | 33553445 | 4.8 | 2012.4 ±17.7% | 0.69 ±11.1% | 0.57 ±16.4% | 0.85 ±13.1% | 0.70 ±15.0% |
| silesia/ooffice | 6152192 | 40.3 | 306.1 ±1.7% | 0.67 ±0.7% | 0.61 ±1.3% | 0.98 ±3.4% | 0.69 ±3.2% |
| silesia/osdb | 10085684 | 28.0 | 637.9 ±0.3% | 0.69 ±1.3% | 0.67 ±1.5% | 0.94 ±1.7% | 0.72 ±0.6% |
| silesia/reymont | 6627202 | 20.2 | 986.4 ±1.1% | 0.57 ±0.9% | 0.49 ±1.4% | 0.92 ±2.8% | 0.61 ±1.1% |
| silesia/samba | 21606400 | 17.7 | 871.1 ±2.7% | 0.67 ±1.4% | 0.60 ±0.4% | 0.92 ±3.1% | 0.71 ±0.2% |
| silesia/sao | 7251944 | 63.3 | 310.8 ±1.9% | 0.68 ±1.0% | 0.72 ±0.6% | 0.96 ±3.6% | 0.71 ±0.3% |
| silesia/webster | 41458703 | 21.2 | 821.5 ±1.7% | 0.60 ±4.9% | 0.54 ±1.8% | 0.89 ±3.5% | 0.63 ±0.7% |
| silesia/x-ray | 8474240 | 55.3 | 218.2 ±2.1% | 0.68 ±0.6% | 0.74 ±2.1% | 0.98 ±1.4% | 0.70 ±1.4% |
| silesia/xml | 5345280 | 8.1 | 1550.5 ±0.5% | 0.62 ±2.5% | 0.52 ±2.3% | 0.90 ±3.1% | 0.65 ±15.8% |
| canterbury/alice29.txt | 152089 | 30.6 | 481.2 ±1.9% | 0.59 ±0.8% | 0.54 ±3.1% | 0.99 ±0.9% | 0.64 ±0.4% |
| canterbury/asyoulik.txt | 125179 | 34.1 | 479.9 ±17.1% | 0.60 ±17.1% | 0.57 ±6.9% | 0.99 ±0.3% | 0.65 ±1.2% |
| canterbury/cp.html | 24603 | 28.0 | 699.5 ±14.3% | 0.62 ±9.4% | 0.59 ±2.5% | 0.98 ±1.7% | 0.62 ±1.9% |
| canterbury/fields.c | 11150 | 24.4 | 764.3 ±1.0% | 0.66 ±0.3% | 0.67 ±0.4% | 0.99 ±2.8% | 0.64 ±2.5% |
| canterbury/grammar.lsp | 3721 | 30.2 | 493.2 ±16.0% | 0.68 ±15.6% | 0.67 ±16.3% | 0.89 ±15.0% | 0.65 ±15.1% |
| canterbury/kennedy.xls | 1029744 | 6.0 | 977.9 ±0.8% | 0.64 ±5.7% | 0.56 ±6.5% | 0.95 ±17.7% | 0.58 ±16.9% |
| canterbury/lcet10.txt | 426754 | 26.6 | 663.1 ±16.9% | 0.58 ±16.8% | 0.53 ±17.6% | 0.99 ±12.8% | 0.64 ±16.4% |
| canterbury/plrabn12.txt | 481861 | 33.9 | 545.8 ±0.5% | 0.58 ±0.6% | 0.54 ±0.9% | 0.99 ±7.7% | 0.63 ±0.9% |
| canterbury/ptt5 | 513216 | 8.0 | 1356.1 ±0.4% | 0.71 ±0.9% | 0.52 ±0.5% | 0.97 ±0.3% | 0.71 ±0.8% |
| canterbury/sum | 38240 | 26.5 | 493.9 ±1.3% | 0.60 ±0.7% | 0.56 ±6.6% | 0.98 ±1.1% | 0.65 ±1.1% |
| canterbury/xargs.1 | 4227 | 34.6 | 463.4 ±0.2% | 0.73 ±0.9% | 0.74 ±0.4% | 0.98 ±0.9% | 0.69 ±0.3% |
| canterbury-large/E.coli | 4638690 | 24.5 | 597.0 ±0.3% | 0.71 ±0.4% | 0.73 ±1.3% | 0.96 ±0.9% | 0.71 ±0.2% |
| canterbury-large/bible.txt | 4047392 | 22.0 | 846.8 ±16.8% | 0.53 ±13.6% | 0.47 ±13.7% | 0.94 ±8.0% | 0.60 ±9.1% |
| canterbury-large/world192.txt | 2473400 | 19.2 | 750.0 ±1.4% | 0.61 ±0.2% | 0.53 ±1.7% | 0.95 ±1.0% | 0.66 ±2.5% |
| http/html-1kx1024 | 1048576 | 30.3 | 179.0 ±15.5% | 0.79 ±6.6% | 0.77 ±1.1% | 0.98 ±1.5% | 0.80 ±1.7% |
| http/html-16kx64 | 1048576 | 16.8 | 624.9 ±16.8% | 0.65 ±16.1% | 0.56 ±16.0% | 0.90 ±19.5% | 0.71 ±17.0% |
| http/html-1m | 1048576 | 13.0 | 1168.8 ±17.3% | 0.57 ±17.2% | 0.48 ±16.2% | 0.82 ±17.2% | 0.55 ±14.9% |
| http/json-1kx1024 | 1048576 | 18.2 | 251.3 ±16.5% | 0.85 ±16.9% | 0.84 ±16.9% | 0.98 ±1.9% | 0.84 ±6.2% |
| http/json-16kx64 | 1048576 | 8.9 | 920.0 ±16.8% | 0.69 ±16.7% | 0.65 ±16.6% | 0.98 ±16.8% | 0.67 ±17.3% |
| http/json-1m | 1048576 | 7.7 | 1286.5 ±1.2% | 0.64 ±1.2% | 0.59 ±0.7% | 0.94 ±0.8% | 0.63 ±1.5% |
| http/js-1kx1024 | 1048576 | 35.1 | 193.7 ±0.4% | 0.78 ±0.7% | 0.75 ±0.6% | 0.99 ±0.7% | 0.79 ±0.6% |
| http/js-16kx64 | 1048576 | 20.7 | 532.0 ±0.6% | 0.67 ±0.1% | 0.60 ±0.4% | 0.99 ±0.5% | 0.69 ±0.2% |
| http/js-1m | 1048576 | 14.0 | 1077.0 ±0.2% | 0.58 ±0.3% | 0.51 ±0.3% | 0.95 ±0.1% | 0.64 ±4.0% |
| http/css-1kx1024 | 1048576 | 22.5 | 234.0 ±0.7% | 0.82 ±0.2% | 0.78 ±3.0% | 0.98 ±0.3% | 0.82 ±0.3% |
| http/css-16kx64 | 1048576 | 11.7 | 818.6 ±20.4% | 0.67 ±17.5% | 0.58 ±17.0% | 0.99 ±12.5% | 0.70 ±16.6% |
| http/css-1m | 1048576 | 2.4 | 5022.4 ±0.8% | 0.63 ±0.1% | 0.42 ±0.4% | 0.86 ±0.7% | 0.64 ±0.7% |
| shuffled/dickens-1m | 1048576 | 56.8 | 457.5 ±17.0% | 0.72 ±9.0% | 0.77 ±11.2% | 0.98 ±16.5% | 0.75 ±16.8% |

## Encoding speed, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, MB/s | stdx 1, MB/s | stdx 1 checked, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 235.0 ± 0.2% | 167.9 ± 0.1% | 167.8 ± 0.9% | 0.71 |
| silesia/mozilla | 51220480 | 359.4 ± 17.5% | 290.6 ± 16.4% | 290.4 ± 16.6% | 0.81 |
| silesia/mr | 9970564 | 349.6 ± 16.7% | 265.9 ± 16.0% | 265.8 ± 16.6% | 0.76 |
| silesia/nci | 33553445 | 780.5 ± 0.4% | 546.8 ± 0.4% | 547.7 ± 1.2% | 0.70 |
| silesia/ooffice | 6152192 | 289.5 ± 1.8% | 225.2 ± 0.3% | 224.4 ± 4.0% | 0.78 |
| silesia/osdb | 10085684 | 396.3 ± 0.2% | 320.9 ± 0.7% | 320.6 ± 0.6% | 0.81 |
| silesia/reymont | 6627202 | 269.6 ± 2.6% | 227.9 ± 2.2% | 228.3 ± 2.4% | 0.85 |
| silesia/samba | 21606400 | 444.4 ± 0.5% | 341.4 ± 0.6% | 341.8 ± 0.6% | 0.77 |
| silesia/sao | 7251944 | 273.3 ± 1.8% | 216.8 ± 0.3% | 216.6 ± 0.4% | 0.79 |
| silesia/webster | 41458703 | 292.9 ± 0.4% | 213.2 ± 0.2% | 213.2 ± 5.7% | 0.73 |
| silesia/x-ray | 8474240 | 371.4 ± 13.5% | 302.4 ± 18.0% | 306.5 ± 21.8% | 0.81 |
| silesia/xml | 5345280 | 509.3 ± 0.0% | 393.5 ± 0.5% | 393.3 ± 0.4% | 0.77 |
| canterbury/alice29.txt | 152089 | 216.2 ± 0.7% | 150.5 ± 0.3% | 150.6 ± 0.4% | 0.70 |
| canterbury/asyoulik.txt | 125179 | 211.4 ± 0.3% | 137.2 ± 2.5% | 137.2 ± 6.4% | 0.65 |
| canterbury/cp.html | 24603 | 374.8 ± 16.9% | 239.6 ± 16.4% | 247.8 ± 16.0% | 0.64 |
| canterbury/fields.c | 11150 | 360.4 ± 0.5% | 442.1 ± 0.2% | 443.5 ± 0.3% | 1.23 |
| canterbury/grammar.lsp | 3721 | 288.8 ± 0.5% | 306.6 ± 2.0% | 304.1 ± 10.1% | 1.06 |
| canterbury/kennedy.xls | 1029744 | 376.4 ± 18.6% | 416.9 ± 15.2% | 418.8 ± 6.9% | 1.11 |
| canterbury/lcet10.txt | 426754 | 225.2 ± 14.2% | 167.0 ± 17.0% | 187.3 ± 17.6% | 0.74 |
| canterbury/plrabn12.txt | 481861 | 222.4 ± 0.2% | 158.1 ± 0.5% | 158.2 ± 0.2% | 0.71 |
| canterbury/ptt5 | 513216 | 811.7 ± 16.9% | 468.7 ± 15.9% | 471.2 ± 16.3% | 0.58 |
| canterbury/sum | 38240 | 375.8 ± 17.1% | 201.9 ± 19.1% | 188.4 ± 18.4% | 0.54 |
| canterbury/xargs.1 | 4227 | 263.9 ± 0.2% | 285.6 ± 0.6% | 286.1 ± 1.3% | 1.08 |
| canterbury-large/E.coli | 4638690 | 296.2 ± 0.5% | 692.6 ± 0.6% | 692.5 ± 3.0% | 2.34 |
| canterbury-large/bible.txt | 4047392 | 284.3 ± 18.3% | 215.4 ± 17.5% | 215.0 ± 17.9% | 0.76 |
| canterbury-large/world192.txt | 2473400 | 318.2 ± 0.9% | 241.8 ± 1.0% | 241.7 ± 0.4% | 0.76 |
| http/html-1kx1024 | 1048576 | 103.2 ± 1.6% | 125.5 ± 0.4% | 125.2 ± 0.7% | 1.22 |
| http/html-16kx64 | 1048576 | 332.3 ± 16.7% | 274.6 ± 17.5% | 276.4 ± 16.2% | 0.83 |
| http/html-1m | 1048576 | 461.0 ± 4.8% | 338.3 ± 0.4% | 338.1 ± 0.8% | 0.73 |
| http/json-1kx1024 | 1048576 | 133.0 ± 0.5% | 161.6 ± 0.4% | 161.9 ± 0.5% | 1.22 |
| http/json-16kx64 | 1048576 | 495.1 ± 0.5% | 466.7 ± 0.7% | 463.5 ± 0.5% | 0.94 |
| http/json-1m | 1048576 | 675.3 ± 8.8% | 495.8 ± 6.5% | 490.0 ± 19.7% | 0.73 |
| http/js-1kx1024 | 1048576 | 94.8 ± 17.4% | 105.1 ± 15.8% | 97.9 ± 14.7% | 1.11 |
| http/js-16kx64 | 1048576 | 289.2 ± 0.1% | 237.0 ± 0.2% | 236.7 ± 5.2% | 0.82 |
| http/js-1m | 1048576 | 428.3 ± 3.6% | 321.3 ± 0.4% | 321.4 ± 0.5% | 0.75 |
| http/css-1kx1024 | 1048576 | 117.2 ± 2.1% | 142.8 ± 0.8% | 143.1 ± 5.8% | 1.22 |
| http/css-16kx64 | 1048576 | 420.5 ± 18.1% | 380.7 ± 3.9% | 383.2 ± 7.8% | 0.91 |
| http/css-1m | 1048576 | 676.7 ± 1.1% | 598.5 ± 1.5% | 599.9 ± 9.6% | 0.88 |
| shuffled/dickens-1m | 1048576 | 429.3 ± 0.4% | 847.5 ± 0.9% | 843.2 ± 4.9% | 1.97 |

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
| silesia/dickens | 10192446 | 42.8 ± 2.9% | 58.0 ± 1.4% | 1.35 |
| silesia/mozilla | 51220480 | 66.2 ± 1.8% | 69.4 ± 0.1% | 1.05 |
| silesia/mr | 9970564 | 52.8 ± 1.8% | 68.3 ± 0.8% | 1.29 |
| silesia/nci | 33553445 | 140.1 ± 1.7% | 141.2 ± 0.3% | 1.01 |
| silesia/ooffice | 6152192 | 48.5 ± 4.3% | 57.7 ± 4.0% | 1.19 |
| silesia/osdb | 10085684 | 59.0 ± 15.1% | 75.9 ± 16.5% | 1.29 |
| silesia/reymont | 6627202 | 45.9 ± 12.3% | 56.0 ± 7.0% | 1.22 |
| silesia/samba | 21606400 | 79.0 ± 14.0% | 80.3 ± 14.0% | 1.02 |
| silesia/sao | 7251944 | 42.9 ± 2.1% | 54.7 ± 4.7% | 1.27 |
| silesia/webster | 41458703 | 59.4 ± 1.1% | 67.5 ± 2.9% | 1.14 |
| silesia/x-ray | 8474240 | 45.4 ± 1.3% | 55.9 ± 1.1% | 1.23 |
| silesia/xml | 5345280 | 132.9 ± 0.5% | 149.7 ± 1.1% | 1.13 |
| canterbury/alice29.txt | 152089 | 54.0 ± 0.9% | 66.7 ± 6.0% | 1.23 |
| canterbury/asyoulik.txt | 125179 | 51.0 ± 4.1% | 60.4 ± 0.4% | 1.18 |
| canterbury/cp.html | 24603 | 60.9 ± 18.5% | 79.9 ± 15.3% | 1.31 |
| canterbury/fields.c | 11150 | 60.6 ± 1.6% | 93.4 ± 1.1% | 1.54 |
| canterbury/grammar.lsp | 3721 | 70.9 ± 1.2% | 101.7 ± 0.6% | 1.43 |
| canterbury/kennedy.xls | 1029744 | 87.2 ± 0.3% | 70.6 ± 1.2% | 0.81 |
| canterbury/lcet10.txt | 426754 | 49.1 ± 0.9% | 59.3 ± 1.0% | 1.21 |
| canterbury/plrabn12.txt | 481861 | 47.0 ± 9.2% | 55.3 ± 0.4% | 1.18 |
| canterbury/ptt5 | 513216 | 139.5 ± 17.4% | 135.4 ± 16.6% | 0.97 |
| canterbury/sum | 38240 | 50.7 ± 0.3% | 60.8 ± 13.2% | 1.20 |
| canterbury/xargs.1 | 4227 | 58.8 ± 4.5% | 97.2 ± 3.9% | 1.65 |
| canterbury-large/E.coli | 4638690 | 40.2 ± 14.6% | 143.5 ± 17.3% | 3.57 |
| canterbury-large/bible.txt | 4047392 | 56.1 ± 1.4% | 70.3 ± 1.4% | 1.25 |
| canterbury-large/world192.txt | 2473400 | 65.1 ± 3.3% | 86.2 ± 0.6% | 1.32 |
| http/html-1kx1024 | 1048576 | 33.1 ± 0.8% | 57.3 ± 0.5% | 1.73 |
| http/html-16kx64 | 1048576 | 81.3 ± 0.8% | 104.9 ± 0.6% | 1.29 |
| http/html-1m | 1048576 | 92.9 ± 2.0% | 115.7 ± 0.4% | 1.25 |
| http/json-1kx1024 | 1048576 | 45.3 ± 0.3% | 77.7 ± 4.5% | 1.71 |
| http/json-16kx64 | 1048576 | 110.8 ± 0.1% | 115.3 ± 3.8% | 1.04 |
| http/json-1m | 1048576 | 98.9 ± 5.4% | 92.3 ± 0.8% | 0.93 |
| http/js-1kx1024 | 1048576 | 30.3 ± 0.8% | 52.0 ± 7.4% | 1.72 |
| http/js-16kx64 | 1048576 | 69.5 ± 0.6% | 90.1 ± 0.6% | 1.30 |
| http/js-1m | 1048576 | 82.8 ± 1.0% | 106.3 ± 5.3% | 1.28 |
| http/css-1kx1024 | 1048576 | 40.7 ± 3.8% | 69.8 ± 11.3% | 1.72 |
| http/css-16kx64 | 1048576 | 87.9 ± 15.9% | 108.7 ± 14.5% | 1.24 |
| http/css-1m | 1048576 | 315.9 ± 0.3% | 342.9 ± 0.3% | 1.09 |
| shuffled/dickens-1m | 1048576 | 49.1 ± 11.1% | 128.7 ± 2.1% | 2.62 |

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
| silesia/dickens | 10192446 | 1 | 22 | 220.4 ± 22.9% | 2.522 |
| silesia/mozilla | 51220480 | 1 | 22 | 322.8 ± 0.3% | 2.516 |
| silesia/mr | 9970564 | 1 | 22 | 311.0 ± 0.5% | 2.658 |
| silesia/nci | 33553445 | 1 | 22 | 770.3 ± 1.1% | 9.472 |
| silesia/ooffice | 6152192 | 1 | 22 | 263.3 ± 0.0% | 1.770 |
| silesia/osdb | 10085684 | 1 | 22 | 373.7 ± 3.0% | 2.731 |
| silesia/reymont | 6627202 | 1 | 22 | 276.0 ± 0.6% | 3.052 |
| silesia/samba | 21606400 | 1 | 22 | 423.0 ± 0.7% | 3.880 |
| silesia/sao | 7251944 | 1 | 22 | 245.7 ± 0.5% | 1.226 |
| silesia/webster | 41458703 | 1 | 22 | 268.1 ± 0.4% | 3.080 |
| silesia/x-ray | 8474240 | 1 | 22 | 309.9 ± 0.8% | 1.267 |
| silesia/xml | 5345280 | 1 | 22 | 609.4 ± 0.1% | 6.994 |
| canterbury/alice29.txt | 152089 | 1 | 22 | 252.7 ± 10.6% | 2.523 |
| canterbury/asyoulik.txt | 125179 | 1 | 22 | 212.2 ± 1.5% | 2.344 |
| canterbury/cp.html | 24603 | 1 | 22 | 325.9 ± 1.7% | 2.682 |
| canterbury/fields.c | 11150 | 1 | 22 | 308.3 ± 0.6% | 2.965 |
| canterbury/grammar.lsp | 3721 | 1 | 22 | 247.5 ± 0.5% | 2.665 |
| canterbury/kennedy.xls | 1029744 | 1 | 22 | 357.6 ± 0.7% | 6.009 |
| canterbury/lcet10.txt | 426754 | 1 | 22 | 224.1 ± 0.3% | 2.755 |
| canterbury/plrabn12.txt | 481861 | 1 | 22 | 185.6 ± 0.3% | 2.338 |
| canterbury/ptt5 | 513216 | 1 | 22 | 729.7 ± 0.6% | 8.698 |
| canterbury/sum | 38240 | 1 | 22 | 329.8 ± 12.2% | 2.673 |
| canterbury/xargs.1 | 4227 | 1 | 22 | 262.6 ± 1.0% | 2.178 |
| canterbury-large/E.coli | 4638690 | 1 | 22 | 301.0 ± 0.4% | 3.283 |
| canterbury-large/bible.txt | 4047392 | 1 | 22 | 279.7 ± 1.2% | 3.128 |
| canterbury-large/world192.txt | 2473400 | 1 | 22 | 293.8 ± 0.4% | 3.264 |
| http/html-1kx1024 | 1048576 | 1 | 22 | 103.2 ± 0.5% | 2.436 |
| http/html-16kx64 | 1048576 | 1 | 22 | 333.7 ± 0.6% | 4.129 |
| http/html-1m | 1048576 | 1 | 22 | 451.3 ± 0.3% | 5.112 |
| http/json-1kx1024 | 1048576 | 1 | 22 | 132.5 ± 1.1% | 4.117 |
| http/json-16kx64 | 1048576 | 1 | 22 | 495.3 ± 0.4% | 6.727 |
| http/json-1m | 1048576 | 1 | 22 | 671.2 ± 0.2% | 7.629 |
| http/js-1kx1024 | 1048576 | 1 | 22 | 95.9 ± 0.5% | 2.143 |
| http/js-16kx64 | 1048576 | 1 | 22 | 289.5 ± 0.1% | 3.416 |
| http/js-1m | 1048576 | 1 | 22 | 423.3 ± 3.9% | 4.651 |
| http/css-1kx1024 | 1048576 | 1 | 22 | 117.7 ± 1.2% | 3.229 |
| http/css-16kx64 | 1048576 | 1 | 22 | 423.4 ± 0.3% | 5.368 |
| http/css-1m | 1048576 | 1 | 22 | 833.7 ± 1.0% | 9.626 |
| shuffled/dickens-1m | 1048576 | 1 | 22 | 424.1 ± 0.5% | 1.760 |

## stdx built ReleaseFast against Google's brotli, quality 11, window 22 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 578.5 ±0.7% | 721.1 ±3.7% | 1.25 |
| silesia/mozilla | 51220480 | 27.5 | 355.1 ±0.6% | 460.3 ±4.5% | 1.30 |
| silesia/mr | 9970564 | 28.3 | 365.3 ±0.7% | 497.9 ±0.4% | 1.36 |
| silesia/nci | 33553445 | 4.8 | 1598.9 ±3.1% | 2135.5 ±1.0% | 1.34 |
| silesia/ooffice | 6152192 | 40.3 | 257.4 ±0.3% | 308.5 ±0.5% | 1.20 |
| silesia/osdb | 10085684 | 28.0 | 423.7 ±0.6% | 639.1 ±0.1% | 1.51 |
| silesia/reymont | 6627202 | 20.2 | 754.4 ±0.3% | 993.4 ±0.7% | 1.32 |
| silesia/samba | 21606400 | 17.7 | 665.9 ±2.2% | 906.0 ±0.7% | 1.36 |
| silesia/sao | 7251944 | 63.3 | 209.0 ±0.5% | 312.5 ±2.6% | 1.50 |
| silesia/webster | 41458703 | 21.2 | 639.5 ±1.1% | 867.8 ±1.8% | 1.36 |
| silesia/x-ray | 8474240 | 55.3 | 199.1 ±0.7% | 250.3 ±3.2% | 1.26 |
| silesia/xml | 5345280 | 8.1 | 1344.9 ±0.2% | 1819.4 ±0.4% | 1.35 |
| canterbury/alice29.txt | 152089 | 30.6 | 430.3 ±0.5% | 571.8 ±0.5% | 1.33 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 363.9 ±0.6% | 485.1 ±0.5% | 1.33 |
| canterbury/cp.html | 24603 | 28.0 | 502.3 ±4.4% | 728.7 ±0.8% | 1.45 |
| canterbury/fields.c | 11150 | 24.4 | 620.0 ±0.6% | 794.6 ±0.6% | 1.28 |
| canterbury/grammar.lsp | 3721 | 30.2 | 414.8 ±0.7% | 556.6 ±0.2% | 1.34 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 859.8 ±0.9% | 981.3 ±0.3% | 1.14 |
| canterbury/lcet10.txt | 426754 | 26.6 | 484.4 ±0.6% | 672.2 ±0.8% | 1.39 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 429.9 ±0.2% | 548.7 ±0.3% | 1.28 |
| canterbury/ptt5 | 513216 | 8.0 | 853.2 ±1.0% | 1365.3 ±0.5% | 1.60 |
| canterbury/sum | 38240 | 26.5 | 365.7 ±7.9% | 513.8 ±17.9% | 1.41 |
| canterbury/xargs.1 | 4227 | 34.6 | 336.1 ±1.3% | 420.5 ±0.1% | 1.25 |
| canterbury-large/E.coli | 4638690 | 24.5 | 473.2 ±1.0% | 514.1 ±0.4% | 1.09 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 644.4 ±0.3% | 849.9 ±0.2% | 1.32 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 566.4 ±1.1% | 756.3 ±0.1% | 1.34 |
| http/html-1kx1024 | 1048576 | 30.3 | 187.0 ±16.6% | 220.9 ±16.6% | 1.18 |
| http/html-16kx64 | 1048576 | 16.8 | 512.2 ±0.8% | 645.8 ±0.3% | 1.26 |
| http/html-1m | 1048576 | 13.0 | 878.8 ±0.2% | 1190.2 ±0.3% | 1.35 |
| http/json-1kx1024 | 1048576 | 18.2 | 255.8 ±0.8% | 272.4 ±0.1% | 1.06 |
| http/json-16kx64 | 1048576 | 8.9 | 808.7 ±0.3% | 947.4 ±0.5% | 1.17 |
| http/json-1m | 1048576 | 7.7 | 1018.6 ±16.3% | 1196.4 ±18.1% | 1.17 |
| http/js-1kx1024 | 1048576 | 35.1 | 172.8 ±16.7% | 206.2 ±17.1% | 1.19 |
| http/js-16kx64 | 1048576 | 20.7 | 437.2 ±0.7% | 549.8 ±0.3% | 1.26 |
| http/js-1m | 1048576 | 14.0 | 833.4 ±0.4% | 1087.2 ±0.6% | 1.30 |
| http/css-1kx1024 | 1048576 | 22.5 | 231.6 ±4.5% | 251.1 ±2.8% | 1.08 |
| http/css-16kx64 | 1048576 | 11.7 | 707.1 ±0.4% | 854.0 ±2.0% | 1.21 |
| http/css-1m | 1048576 | 2.4 | 1794.6 ±0.4% | 5024.1 ±0.7% | 2.80 |
| shuffled/dickens-1m | 1048576 | 56.8 | 420.6 ±0.6% | 458.7 ±0.3% | 1.09 |
