# bench-brotli

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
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
| silesia/dickens | 10192446 | 28.0 | 517.3 ±1.6% | 745.4 ±1.0% | 1.44 |
| silesia/mozilla | 51220480 | 27.5 | 329.4 ±1.4% | 412.5 ±3.1% | 1.25 |
| silesia/mr | 9970564 | 28.3 | 334.0 ±2.5% | 484.3 ±1.0% | 1.45 |
| silesia/nci | 33553445 | 4.8 | 1555.3 ±1.2% | 1838.7 ±3.0% | 1.18 |
| silesia/ooffice | 6152192 | 40.3 | 232.8 ±1.4% | 272.6 ±1.8% | 1.17 |
| silesia/osdb | 10085684 | 28.0 | 412.3 ±2.3% | 612.2 ±2.6% | 1.48 |
| silesia/reymont | 6627202 | 20.2 | 688.7 ±2.6% | 1005.5 ±1.6% | 1.46 |
| silesia/samba | 21606400 | 17.7 | 608.6 ±2.0% | 811.9 ±6.6% | 1.33 |
| silesia/sao | 7251944 | 63.3 | 198.8 ±0.9% | 282.3 ±2.8% | 1.42 |
| silesia/webster | 41458703 | 21.2 | 598.9 ±1.5% | 879.1 ±3.6% | 1.47 |
| silesia/x-ray | 8474240 | 55.3 | 187.2 ±1.0% | 232.7 ±4.5% | 1.24 |
| silesia/xml | 5345280 | 8.1 | 1266.5 ±3.4% | 1588.8 ±4.3% | 1.25 |
| canterbury/alice29.txt | 152089 | 30.6 | 411.7 ±3.2% | 669.3 ±2.1% | 1.63 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 337.4 ±2.0% | 550.1 ±4.6% | 1.63 |
| canterbury/cp.html | 24603 | 28.0 | 490.4 ±1.9% | 651.2 ±1.1% | 1.33 |
| canterbury/fields.c | 11150 | 24.4 | 546.9 ±1.7% | 707.1 ±1.1% | 1.29 |
| canterbury/grammar.lsp | 3721 | 30.2 | 379.2 ±4.9% | 481.4 ±1.5% | 1.27 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 768.1 ±2.3% | 876.9 ±2.1% | 1.14 |
| canterbury/lcet10.txt | 426754 | 26.6 | 426.3 ±1.5% | 609.7 ±0.6% | 1.43 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 378.7 ±1.7% | 495.8 ±2.8% | 1.31 |
| canterbury/ptt5 | 513216 | 8.0 | 732.9 ±2.4% | 1228.4 ±1.8% | 1.68 |
| canterbury/sum | 38240 | 26.5 | 402.5 ±2.7% | 552.3 ±2.6% | 1.37 |
| canterbury/xargs.1 | 4227 | 34.6 | 350.3 ±5.2% | 409.8 ±5.4% | 1.17 |
| canterbury-large/E.coli | 4638690 | 24.5 | 419.6 ±1.5% | 496.4 ±3.6% | 1.18 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 668.3 ±1.7% | 931.7 ±2.3% | 1.39 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 592.9 ±1.7% | 788.3 ±1.7% | 1.33 |
| http/html-1kx1024 | 1048576 | 30.3 | 174.0 ±2.9% | 185.1 ±3.8% | 1.06 |
| http/html-16kx64 | 1048576 | 16.8 | 454.2 ±3.0% | 565.1 ±3.0% | 1.24 |
| http/html-1m | 1048576 | 13.0 | 796.0 ±1.4% | 1060.9 ±1.3% | 1.33 |
| http/json-1kx1024 | 1048576 | 18.2 | 238.9 ±4.0% | 226.4 ±0.8% | 0.95 |
| http/json-16kx64 | 1048576 | 8.9 | 738.1 ±1.1% | 824.7 ±2.1% | 1.12 |
| http/json-1m | 1048576 | 7.7 | 951.9 ±0.9% | 1140.6 ±0.9% | 1.20 |
| http/js-1kx1024 | 1048576 | 35.1 | 155.5 ±0.5% | 173.5 ±1.0% | 1.12 |
| http/js-16kx64 | 1048576 | 20.7 | 382.2 ±1.4% | 470.9 ±1.3% | 1.23 |
| http/js-1m | 1048576 | 14.0 | 727.3 ±1.2% | 940.4 ±6.0% | 1.29 |
| http/css-1kx1024 | 1048576 | 22.5 | 210.0 ±2.0% | 207.7 ±0.6% | 0.99 |
| http/css-16kx64 | 1048576 | 11.7 | 617.9 ±2.3% | 757.6 ±1.1% | 1.23 |
| http/css-1m | 1048576 | 2.4 | 1697.2 ±7.1% | 6205.0 ±1.7% | 3.66 |
| shuffled/dickens-1m | 1048576 | 56.8 | 311.8 ±1.9% | 348.4 ±1.6% | 1.12 |

## stdx's fast path against its checked path

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 169.3 ±2.0% | 763.5 ±2.2% | 4.51 |
| silesia/mozilla | 51220480 | 27.5 | 137.6 ±2.1% | 415.0 ±1.3% | 3.02 |
| silesia/mr | 9970564 | 28.3 | 154.0 ±3.5% | 483.6 ±0.4% | 3.14 |
| silesia/nci | 33553445 | 4.8 | 341.7 ±2.0% | 1874.9 ±1.7% | 5.49 |
| silesia/ooffice | 6152192 | 40.3 | 102.2 ±0.6% | 276.0 ±0.9% | 2.70 |
| silesia/osdb | 10085684 | 28.0 | 172.3 ±3.1% | 598.8 ±2.4% | 3.48 |
| silesia/reymont | 6627202 | 20.2 | 205.8 ±3.1% | 1006.4 ±1.6% | 4.89 |
| silesia/samba | 21606400 | 17.7 | 212.1 ±1.7% | 829.7 ±1.1% | 3.91 |
| silesia/sao | 7251944 | 63.3 | 102.2 ±1.9% | 289.1 ±1.2% | 2.83 |
| silesia/webster | 41458703 | 21.2 | 199.6 ±3.0% | 892.9 ±3.6% | 4.47 |
| silesia/x-ray | 8474240 | 55.3 | 95.6 ±1.1% | 242.1 ±2.7% | 2.53 |
| silesia/xml | 5345280 | 8.1 | 308.3 ±2.7% | 1634.6 ±1.2% | 5.30 |
| canterbury/alice29.txt | 152089 | 30.6 | 138.3 ±1.2% | 651.9 ±2.7% | 4.72 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 123.6 ±3.5% | 547.5 ±4.3% | 4.43 |
| canterbury/cp.html | 24603 | 28.0 | 150.2 ±0.6% | 650.1 ±1.5% | 4.33 |
| canterbury/fields.c | 11150 | 24.4 | 160.0 ±1.2% | 701.0 ±1.5% | 4.38 |
| canterbury/grammar.lsp | 3721 | 30.2 | 136.3 ±3.2% | 475.1 ±2.4% | 3.49 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 183.0 ±1.3% | 863.4 ±2.0% | 4.72 |
| canterbury/lcet10.txt | 426754 | 26.6 | 156.8 ±1.4% | 611.4 ±1.2% | 3.90 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 136.5 ±2.0% | 495.7 ±0.8% | 3.63 |
| canterbury/ptt5 | 513216 | 8.0 | 271.4 ±1.6% | 1260.7 ±1.8% | 4.64 |
| canterbury/sum | 38240 | 26.5 | 127.8 ±0.8% | 563.1 ±1.1% | 4.41 |
| canterbury/xargs.1 | 4227 | 34.6 | 126.2 ±2.0% | 418.4 ±0.7% | 3.32 |
| canterbury-large/E.coli | 4638690 | 24.5 | 102.8 ±1.4% | 499.6 ±1.8% | 4.86 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 193.6 ±1.3% | 940.9 ±1.5% | 4.86 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 198.4 ±3.4% | 792.1 ±2.1% | 3.99 |
| http/html-1kx1024 | 1048576 | 30.3 | 95.2 ±2.5% | 190.1 ±1.2% | 2.00 |
| http/html-16kx64 | 1048576 | 16.8 | 178.3 ±1.1% | 553.5 ±0.7% | 3.10 |
| http/html-1m | 1048576 | 13.0 | 234.5 ±3.7% | 1030.4 ±5.0% | 4.39 |
| http/json-1kx1024 | 1048576 | 18.2 | 115.5 ±2.2% | 226.3 ±1.7% | 1.96 |
| http/json-16kx64 | 1048576 | 8.9 | 220.6 ±13.6% | 827.9 ±1.7% | 3.75 |
| http/json-1m | 1048576 | 7.7 | 250.4 ±2.8% | 1151.0 ±2.5% | 4.60 |
| http/js-1kx1024 | 1048576 | 35.1 | 86.5 ±0.6% | 173.5 ±2.0% | 2.01 |
| http/js-16kx64 | 1048576 | 20.7 | 154.9 ±1.4% | 478.2 ±1.8% | 3.09 |
| http/js-1m | 1048576 | 14.0 | 222.0 ±0.6% | 944.9 ±2.2% | 4.26 |
| http/css-1kx1024 | 1048576 | 22.5 | 106.8 ±1.9% | 210.1 ±0.5% | 1.97 |
| http/css-16kx64 | 1048576 | 11.7 | 207.0 ±1.9% | 763.4 ±2.7% | 3.69 |
| http/css-1m | 1048576 | 2.4 | 425.8 ±1.2% | 6263.8 ±0.8% | 14.71 |
| shuffled/dickens-1m | 1048576 | 56.8 | 87.6 ±2.2% | 351.4 ±1.5% | 4.01 |

## The claims, each off against the fast path with all on

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | S1 word refill off | S4 chunk copies off | S5 window once off | unchecked loop off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 756.3 ±2.2% | 0.61 ±4.0% | 0.49 ±9.4% | 1.00 ±2.8% | 0.63 ±4.7% |
| silesia/mozilla | 51220480 | 27.5 | 413.7 ±1.9% | 0.74 ±2.0% | 0.69 ±1.5% | 0.98 ±3.2% | 0.78 ±1.7% |
| silesia/mr | 9970564 | 28.3 | 472.6 ±3.7% | 0.74 ±2.8% | 0.65 ±4.6% | 1.00 ±4.5% | 0.75 ±9.0% |
| silesia/nci | 33553445 | 4.8 | 1819.5 ±15.6% | 0.77 ±9.4% | 0.62 ±5.9% | 0.95 ±5.4% | 0.78 ±8.1% |
| silesia/ooffice | 6152192 | 40.3 | 263.6 ±18.3% | 0.74 ±5.0% | 0.67 ±1.6% | 0.98 ±3.2% | 0.76 ±5.5% |
| silesia/osdb | 10085684 | 28.0 | 582.0 ±3.8% | 0.75 ±2.0% | 0.71 ±12.0% | 0.99 ±7.5% | 0.71 ±9.9% |
| silesia/reymont | 6627202 | 20.2 | 987.8 ±2.3% | 0.60 ±2.1% | 0.46 ±2.4% | 0.99 ±2.3% | 0.63 ±2.1% |
| silesia/samba | 21606400 | 17.7 | 811.0 ±1.1% | 0.71 ±2.5% | 0.61 ±2.8% | 0.96 ±2.6% | 0.75 ±4.0% |
| silesia/sao | 7251944 | 63.3 | 277.1 ±1.3% | 0.76 ±2.9% | 0.77 ±2.9% | 1.00 ±1.4% | 0.78 ±1.8% |
| silesia/webster | 41458703 | 21.2 | 880.4 ±1.8% | 0.60 ±1.9% | 0.49 ±2.5% | 0.98 ±0.6% | 0.64 ±0.7% |
| silesia/x-ray | 8474240 | 55.3 | 233.3 ±2.2% | 0.71 ±1.4% | 0.77 ±1.2% | 0.98 ±2.2% | 0.75 ±9.4% |
| silesia/xml | 5345280 | 8.1 | 1537.7 ±9.4% | 0.69 ±3.2% | 0.56 ±2.2% | 0.97 ±3.3% | 0.73 ±5.4% |
| canterbury/alice29.txt | 152089 | 30.6 | 637.8 ±5.2% | 0.54 ±3.0% | 0.45 ±5.1% | 0.99 ±2.4% | 0.56 ±1.4% |
| canterbury/asyoulik.txt | 125179 | 34.1 | 558.6 ±4.7% | 0.54 ±2.5% | 0.48 ±1.7% | 0.98 ±3.1% | 0.58 ±4.2% |
| canterbury/cp.html | 24603 | 28.0 | 646.8 ±2.0% | 0.76 ±1.5% | 0.73 ±0.4% | 1.00 ±1.1% | 0.72 ±1.3% |
| canterbury/fields.c | 11150 | 24.4 | 698.8 ±1.3% | 0.72 ±1.5% | 0.70 ±1.9% | 1.00 ±1.4% | 0.66 ±2.3% |
| canterbury/grammar.lsp | 3721 | 30.2 | 467.4 ±1.4% | 0.77 ±1.8% | 0.76 ±2.4% | 1.00 ±1.3% | 0.74 ±2.2% |
| canterbury/kennedy.xls | 1029744 | 6.0 | 864.0 ±9.2% | 0.61 ±6.6% | 0.58 ±1.7% | 0.98 ±1.5% | 0.59 ±4.7% |
| canterbury/lcet10.txt | 426754 | 26.6 | 617.1 ±3.2% | 0.64 ±2.8% | 0.55 ±3.2% | 0.99 ±2.4% | 0.70 ±5.0% |
| canterbury/plrabn12.txt | 481861 | 33.9 | 510.4 ±5.2% | 0.65 ±5.0% | 0.58 ±4.0% | 0.99 ±2.0% | 0.69 ±1.4% |
| canterbury/ptt5 | 513216 | 8.0 | 1294.3 ±2.4% | 0.75 ±1.2% | 0.49 ±1.8% | 0.96 ±2.7% | 0.79 ±2.5% |
| canterbury/sum | 38240 | 26.5 | 562.7 ±1.9% | 0.73 ±1.6% | 0.70 ±2.4% | 1.01 ±0.8% | 0.67 ±2.0% |
| canterbury/xargs.1 | 4227 | 34.6 | 422.7 ±2.1% | 0.78 ±3.7% | 0.77 ±0.7% | 0.99 ±1.5% | 0.73 ±1.5% |
| canterbury-large/E.coli | 4638690 | 24.5 | 502.9 ±1.3% | 0.87 ±1.9% | 0.88 ±1.4% | 0.98 ±1.1% | 1.00 ±1.1% |
| canterbury-large/bible.txt | 4047392 | 22.0 | 920.6 ±1.3% | 0.59 ±1.3% | 0.46 ±1.3% | 0.99 ±1.9% | 0.64 ±1.6% |
| canterbury-large/world192.txt | 2473400 | 19.2 | 773.2 ±1.7% | 0.68 ±2.3% | 0.56 ±2.1% | 0.99 ±1.7% | 0.72 ±1.2% |
| http/html-1kx1024 | 1048576 | 30.3 | 185.5 ±2.3% | 0.83 ±2.1% | 0.82 ±1.9% | 1.00 ±2.6% | 0.87 ±1.4% |
| http/html-16kx64 | 1048576 | 16.8 | 553.5 ±1.7% | 0.75 ±2.9% | 0.66 ±2.9% | 0.99 ±1.8% | 0.77 ±2.1% |
| http/html-1m | 1048576 | 13.0 | 1015.7 ±1.3% | 0.66 ±2.1% | 0.55 ±1.0% | 0.98 ±1.3% | 0.71 ±2.7% |
| http/json-1kx1024 | 1048576 | 18.2 | 219.5 ±1.3% | 0.86 ±1.3% | 0.87 ±1.0% | 0.99 ±0.6% | 0.89 ±1.2% |
| http/json-16kx64 | 1048576 | 8.9 | 817.3 ±1.9% | 0.73 ±3.7% | 0.68 ±1.7% | 0.98 ±1.7% | 0.75 ±1.3% |
| http/json-1m | 1048576 | 7.7 | 1144.8 ±8.2% | 0.69 ±1.0% | 0.62 ±7.6% | 0.97 ±7.9% | 0.70 ±3.3% |
| http/js-1kx1024 | 1048576 | 35.1 | 170.2 ±2.0% | 0.82 ±4.1% | 0.79 ±1.5% | 0.99 ±0.5% | 0.85 ±1.7% |
| http/js-16kx64 | 1048576 | 20.7 | 462.0 ±1.9% | 0.74 ±2.0% | 0.65 ±2.3% | 0.99 ±1.8% | 0.77 ±2.2% |
| http/js-1m | 1048576 | 14.0 | 920.1 ±1.7% | 0.65 ±4.5% | 0.54 ±7.5% | 0.98 ±2.1% | 0.71 ±0.8% |
| http/css-1kx1024 | 1048576 | 22.5 | 202.0 ±1.6% | 0.84 ±1.3% | 0.81 ±3.1% | 0.99 ±1.5% | 0.88 ±1.0% |
| http/css-16kx64 | 1048576 | 11.7 | 742.7 ±1.2% | 0.70 ±0.9% | 0.60 ±0.6% | 0.99 ±1.5% | 0.74 ±1.4% |
| http/css-1m | 1048576 | 2.4 | 6061.3 ±1.5% | 0.59 ±2.2% | 0.34 ±1.9% | 0.90 ±2.6% | 0.57 ±2.5% |
| shuffled/dickens-1m | 1048576 | 56.8 | 339.4 ±1.2% | 0.86 ±2.2% | 0.91 ±2.7% | 0.99 ±2.9% | 0.97 ±0.8% |

## Encoding speed, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, MB/s | stdx 1, MB/s | stdx 1 checked, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 205.2 ± 2.2% | 156.5 ± 0.9% | 156.7 ± 1.2% | 0.76 |
| silesia/mozilla | 51220480 | 296.2 ± 1.9% | 264.2 ± 3.6% | 267.4 ± 1.2% | 0.89 |
| silesia/mr | 9970564 | 294.2 ± 2.3% | 248.7 ± 1.7% | 248.2 ± 1.8% | 0.85 |
| silesia/nci | 33553445 | 680.9 ± 2.3% | 514.1 ± 1.7% | 512.4 ± 2.3% | 0.75 |
| silesia/ooffice | 6152192 | 248.6 ± 2.1% | 210.4 ± 1.5% | 211.4 ± 8.9% | 0.85 |
| silesia/osdb | 10085684 | 346.1 ± 1.6% | 314.2 ± 5.3% | 316.8 ± 3.7% | 0.91 |
| silesia/reymont | 6627202 | 239.8 ± 1.3% | 216.0 ± 1.3% | 215.9 ± 1.2% | 0.90 |
| silesia/samba | 21606400 | 392.7 ± 2.1% | 322.1 ± 2.1% | 323.9 ± 2.9% | 0.82 |
| silesia/sao | 7251944 | 238.1 ± 1.5% | 214.4 ± 2.5% | 214.7 ± 1.2% | 0.90 |
| silesia/webster | 41458703 | 262.0 ± 2.0% | 207.1 ± 3.6% | 209.0 ± 2.3% | 0.79 |
| silesia/x-ray | 8474240 | 317.3 ± 2.8% | 301.5 ± 2.3% | 303.6 ± 0.5% | 0.95 |
| silesia/xml | 5345280 | 529.0 ± 2.0% | 430.1 ± 2.1% | 427.4 ± 2.1% | 0.81 |
| canterbury/alice29.txt | 152089 | 230.0 ± 2.4% | 162.6 ± 0.6% | 164.4 ± 0.5% | 0.71 |
| canterbury/asyoulik.txt | 125179 | 228.7 ± 1.3% | 149.7 ± 3.4% | 150.5 ± 2.6% | 0.65 |
| canterbury/cp.html | 24603 | 358.0 ± 1.1% | 493.5 ± 2.3% | 501.5 ± 2.5% | 1.38 |
| canterbury/fields.c | 11150 | 341.8 ± 1.4% | 467.8 ± 0.9% | 468.3 ± 2.1% | 1.37 |
| canterbury/grammar.lsp | 3721 | 272.6 ± 1.6% | 327.6 ± 2.0% | 325.7 ± 3.3% | 1.20 |
| canterbury/kennedy.xls | 1029744 | 369.2 ± 2.7% | 472.1 ± 2.7% | 474.1 ± 2.9% | 1.28 |
| canterbury/lcet10.txt | 426754 | 241.4 ± 1.2% | 186.3 ± 1.4% | 186.6 ± 1.1% | 0.77 |
| canterbury/plrabn12.txt | 481861 | 206.6 ± 1.5% | 151.7 ± 2.2% | 152.4 ± 1.6% | 0.73 |
| canterbury/ptt5 | 513216 | 810.4 ± 1.6% | 490.5 ± 2.1% | 486.1 ± 3.7% | 0.61 |
| canterbury/sum | 38240 | 401.7 ± 1.3% | 467.5 ± 6.8% | 501.0 ± 10.1% | 1.16 |
| canterbury/xargs.1 | 4227 | 259.8 ± 1.5% | 313.1 ± 2.2% | 315.3 ± 0.8% | 1.21 |
| canterbury-large/E.coli | 4638690 | 277.7 ± 2.2% | 678.1 ± 2.2% | 679.8 ± 1.0% | 2.44 |
| canterbury-large/bible.txt | 4047392 | 262.7 ± 1.1% | 211.2 ± 1.2% | 209.7 ± 4.8% | 0.80 |
| canterbury-large/world192.txt | 2473400 | 288.8 ± 1.1% | 231.8 ± 4.5% | 228.8 ± 3.3% | 0.80 |
| http/html-1kx1024 | 1048576 | 96.4 ± 1.4% | 125.5 ± 2.0% | 126.5 ± 1.4% | 1.30 |
| http/html-16kx64 | 1048576 | 307.5 ± 1.9% | 264.5 ± 1.9% | 265.5 ± 1.8% | 0.86 |
| http/html-1m | 1048576 | 413.1 ± 2.0% | 314.1 ± 3.0% | 314.2 ± 1.2% | 0.76 |
| http/json-1kx1024 | 1048576 | 122.9 ± 1.0% | 163.8 ± 1.3% | 165.7 ± 0.5% | 1.33 |
| http/json-16kx64 | 1048576 | 440.7 ± 4.7% | 441.3 ± 2.0% | 440.8 ± 5.2% | 1.00 |
| http/json-1m | 1048576 | 589.5 ± 1.8% | 463.7 ± 1.1% | 465.3 ± 0.9% | 0.79 |
| http/js-1kx1024 | 1048576 | 86.3 ± 2.7% | 109.6 ± 1.2% | 110.4 ± 0.9% | 1.27 |
| http/js-16kx64 | 1048576 | 259.6 ± 1.3% | 219.0 ± 4.3% | 220.7 ± 0.8% | 0.84 |
| http/js-1m | 1048576 | 382.4 ± 1.2% | 301.4 ± 2.3% | 303.7 ± 2.6% | 0.79 |
| http/css-1kx1024 | 1048576 | 109.0 ± 7.0% | 143.2 ± 5.4% | 144.4 ± 1.2% | 1.31 |
| http/css-16kx64 | 1048576 | 392.1 ± 4.5% | 369.3 ± 1.6% | 369.7 ± 2.1% | 0.94 |
| http/css-1m | 1048576 | 636.7 ± 1.9% | 577.0 ± 1.3% | 575.5 ± 3.2% | 0.91 |
| shuffled/dickens-1m | 1048576 | 357.0 ± 2.3% | 822.6 ± 1.1% | 833.4 ± 2.4% | 2.30 |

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
| silesia/dickens | 10192446 | 46.0 ± 4.1% | 51.5 ± 2.5% | 1.12 |
| silesia/mozilla | 51220480 | 66.8 ± 2.5% | 63.8 ± 3.1% | 0.96 |
| silesia/mr | 9970564 | 54.2 ± 2.7% | 59.3 ± 1.4% | 1.09 |
| silesia/nci | 33553445 | 134.4 ± 4.4% | 130.7 ± 1.9% | 0.97 |
| silesia/ooffice | 6152192 | 47.5 ± 2.6% | 49.1 ± 2.8% | 1.03 |
| silesia/osdb | 10085684 | 71.4 ± 4.2% | 81.5 ± 1.5% | 1.14 |
| silesia/reymont | 6627202 | 52.9 ± 3.6% | 57.5 ± 4.5% | 1.09 |
| silesia/samba | 21606400 | 90.8 ± 3.8% | 87.6 ± 2.6% | 0.96 |
| silesia/sao | 7251944 | 42.6 ± 1.4% | 48.2 ± 1.9% | 1.13 |
| silesia/webster | 41458703 | 61.3 ± 2.4% | 63.5 ± 2.3% | 1.03 |
| silesia/x-ray | 8474240 | 48.4 ± 1.9% | 49.2 ± 3.6% | 1.02 |
| silesia/xml | 5345280 | 128.4 ± 1.6% | 129.4 ± 5.0% | 1.01 |
| canterbury/alice29.txt | 152089 | 49.1 ± 0.9% | 57.1 ± 2.0% | 1.16 |
| canterbury/asyoulik.txt | 125179 | 44.8 ± 3.2% | 51.0 ± 4.7% | 1.14 |
| canterbury/cp.html | 24603 | 65.2 ± 2.0% | 95.1 ± 2.0% | 1.46 |
| canterbury/fields.c | 11150 | 106.8 ± 2.5% | 126.5 ± 2.5% | 1.19 |
| canterbury/grammar.lsp | 3721 | 85.5 ± 2.0% | 108.8 ± 1.7% | 1.27 |
| canterbury/kennedy.xls | 1029744 | 97.4 ± 3.0% | 74.4 ± 1.8% | 0.76 |
| canterbury/lcet10.txt | 426754 | 52.9 ± 6.1% | 58.2 ± 4.5% | 1.10 |
| canterbury/plrabn12.txt | 481861 | 45.0 ± 0.9% | 47.8 ± 1.0% | 1.06 |
| canterbury/ptt5 | 513216 | 125.6 ± 0.8% | 118.9 ± 1.3% | 0.95 |
| canterbury/sum | 38240 | 57.3 ± 1.6% | 67.4 ± 9.0% | 1.18 |
| canterbury/xargs.1 | 4227 | 78.8 ± 5.3% | 102.4 ± 2.8% | 1.30 |
| canterbury-large/E.coli | 4638690 | 41.2 ± 2.6% | 126.2 ± 1.7% | 3.06 |
| canterbury-large/bible.txt | 4047392 | 58.3 ± 2.6% | 60.9 ± 2.3% | 1.05 |
| canterbury-large/world192.txt | 2473400 | 66.7 ± 3.0% | 74.9 ± 3.9% | 1.12 |
| http/html-1kx1024 | 1048576 | 31.8 ± 1.5% | 54.2 ± 2.1% | 1.71 |
| http/html-16kx64 | 1048576 | 75.0 ± 0.9% | 93.1 ± 0.8% | 1.24 |
| http/html-1m | 1048576 | 90.2 ± 1.8% | 101.4 ± 2.7% | 1.12 |
| http/json-1kx1024 | 1048576 | 45.3 ± 2.8% | 75.8 ± 1.5% | 1.67 |
| http/json-16kx64 | 1048576 | 103.3 ± 3.4% | 105.4 ± 3.3% | 1.02 |
| http/json-1m | 1048576 | 109.0 ± 1.8% | 97.6 ± 0.8% | 0.90 |
| http/js-1kx1024 | 1048576 | 28.9 ± 0.8% | 49.0 ± 3.6% | 1.69 |
| http/js-16kx64 | 1048576 | 63.3 ± 3.9% | 78.9 ± 1.2% | 1.25 |
| http/js-1m | 1048576 | 80.9 ± 1.5% | 93.6 ± 2.0% | 1.16 |
| http/css-1kx1024 | 1048576 | 39.8 ± 1.7% | 67.6 ± 2.2% | 1.70 |
| http/css-16kx64 | 1048576 | 98.4 ± 0.8% | 117.3 ± 1.5% | 1.19 |
| http/css-1m | 1048576 | 330.5 ± 1.1% | 317.0 ± 3.1% | 0.96 |
| shuffled/dickens-1m | 1048576 | 51.1 ± 3.8% | 113.8 ± 4.2% | 2.23 |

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
| silesia/dickens | 10192446 | 1 | 22 | 190.9 ± 2.7% | 2.522 |
| silesia/mozilla | 51220480 | 1 | 22 | 280.4 ± 1.3% | 2.516 |
| silesia/mr | 9970564 | 1 | 22 | 271.7 ± 0.8% | 2.658 |
| silesia/nci | 33553445 | 1 | 22 | 685.6 ± 5.0% | 9.472 |
| silesia/ooffice | 6152192 | 1 | 22 | 228.2 ± 0.8% | 1.770 |
| silesia/osdb | 10085684 | 1 | 22 | 326.0 ± 2.6% | 2.731 |
| silesia/reymont | 6627202 | 1 | 22 | 243.4 ± 1.8% | 3.052 |
| silesia/samba | 21606400 | 1 | 22 | 365.2 ± 0.7% | 3.880 |
| silesia/sao | 7251944 | 1 | 22 | 211.0 ± 2.7% | 1.226 |
| silesia/webster | 41458703 | 1 | 22 | 227.8 ± 1.5% | 3.080 |
| silesia/x-ray | 8474240 | 1 | 22 | 259.0 ± 2.7% | 1.267 |
| silesia/xml | 5345280 | 1 | 22 | 535.2 ± 1.3% | 6.994 |
| canterbury/alice29.txt | 152089 | 1 | 22 | 231.7 ± 1.7% | 2.523 |
| canterbury/asyoulik.txt | 125179 | 1 | 22 | 225.0 ± 1.2% | 2.344 |
| canterbury/cp.html | 24603 | 1 | 22 | 359.0 ± 0.3% | 2.682 |
| canterbury/fields.c | 11150 | 1 | 22 | 338.4 ± 1.6% | 2.965 |
| canterbury/grammar.lsp | 3721 | 1 | 22 | 269.1 ± 0.8% | 2.665 |
| canterbury/kennedy.xls | 1029744 | 1 | 22 | 352.8 ± 1.1% | 6.009 |
| canterbury/lcet10.txt | 426754 | 1 | 22 | 230.9 ± 1.7% | 2.755 |
| canterbury/plrabn12.txt | 481861 | 1 | 22 | 190.6 ± 1.5% | 2.338 |
| canterbury/ptt5 | 513216 | 1 | 22 | 770.1 ± 2.3% | 8.698 |
| canterbury/sum | 38240 | 1 | 22 | 376.1 ± 0.9% | 2.673 |
| canterbury/xargs.1 | 4227 | 1 | 22 | 243.8 ± 1.1% | 2.178 |
| canterbury-large/E.coli | 4638690 | 1 | 22 | 267.8 ± 2.1% | 3.283 |
| canterbury-large/bible.txt | 4047392 | 1 | 22 | 242.5 ± 1.3% | 3.128 |
| canterbury-large/world192.txt | 2473400 | 1 | 22 | 261.3 ± 2.4% | 3.264 |
| http/html-1kx1024 | 1048576 | 1 | 22 | 92.7 ± 1.7% | 2.436 |
| http/html-16kx64 | 1048576 | 1 | 22 | 299.0 ± 0.7% | 4.129 |
| http/html-1m | 1048576 | 1 | 22 | 394.3 ± 0.7% | 5.112 |
| http/json-1kx1024 | 1048576 | 1 | 22 | 121.1 ± 1.5% | 4.117 |
| http/json-16kx64 | 1048576 | 1 | 22 | 441.2 ± 1.4% | 6.727 |
| http/json-1m | 1048576 | 1 | 22 | 575.9 ± 0.5% | 7.629 |
| http/js-1kx1024 | 1048576 | 1 | 22 | 85.9 ± 1.4% | 2.143 |
| http/js-16kx64 | 1048576 | 1 | 22 | 256.9 ± 1.7% | 3.416 |
| http/js-1m | 1048576 | 1 | 22 | 367.8 ± 0.7% | 4.651 |
| http/css-1kx1024 | 1048576 | 1 | 22 | 107.7 ± 2.0% | 3.229 |
| http/css-16kx64 | 1048576 | 1 | 22 | 386.5 ± 3.0% | 5.368 |
| http/css-1m | 1048576 | 1 | 22 | 778.9 ± 1.4% | 9.626 |
| shuffled/dickens-1m | 1048576 | 1 | 22 | 355.2 ± 1.2% | 1.760 |

## stdx built ReleaseFast against Google's brotli, quality 11, window 22 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 487.2 ±1.6% | 642.0 ±12.4% | 1.32 |
| silesia/mozilla | 51220480 | 27.5 | 307.6 ±1.0% | 376.3 ±1.7% | 1.22 |
| silesia/mr | 9970564 | 28.3 | 313.2 ±1.1% | 431.0 ±2.2% | 1.38 |
| silesia/nci | 33553445 | 4.8 | 1487.3 ±1.0% | 1683.8 ±4.3% | 1.13 |
| silesia/ooffice | 6152192 | 40.3 | 206.0 ±1.7% | 237.1 ±4.0% | 1.15 |
| silesia/osdb | 10085684 | 28.0 | 378.7 ±3.3% | 520.4 ±10.8% | 1.37 |
| silesia/reymont | 6627202 | 20.2 | 648.9 ±1.4% | 919.6 ±4.6% | 1.42 |
| silesia/samba | 21606400 | 17.7 | 560.4 ±1.7% | 728.8 ±2.8% | 1.30 |
| silesia/sao | 7251944 | 63.3 | 183.8 ±6.2% | 253.3 ±8.7% | 1.38 |
| silesia/webster | 41458703 | 21.2 | 583.1 ±2.7% | 783.0 ±18.7% | 1.34 |
| silesia/x-ray | 8474240 | 55.3 | 176.9 ±12.1% | 218.2 ±9.1% | 1.23 |
| silesia/xml | 5345280 | 8.1 | 1177.4 ±1.2% | 1532.3 ±1.6% | 1.30 |
| canterbury/alice29.txt | 152089 | 30.6 | 385.2 ±1.4% | 654.1 ±1.0% | 1.70 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 320.2 ±1.5% | 547.3 ±4.6% | 1.71 |
| canterbury/cp.html | 24603 | 28.0 | 473.5 ±0.8% | 637.1 ±1.3% | 1.35 |
| canterbury/fields.c | 11150 | 24.4 | 520.7 ±1.4% | 693.7 ±1.1% | 1.33 |
| canterbury/grammar.lsp | 3721 | 30.2 | 364.1 ±0.8% | 476.2 ±3.2% | 1.31 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 740.1 ±1.1% | 842.7 ±2.0% | 1.14 |
| canterbury/lcet10.txt | 426754 | 26.6 | 411.9 ±1.3% | 599.0 ±2.1% | 1.45 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 365.1 ±1.7% | 475.9 ±1.3% | 1.30 |
| canterbury/ptt5 | 513216 | 8.0 | 706.9 ±1.8% | 1195.2 ±1.1% | 1.69 |
| canterbury/sum | 38240 | 26.5 | 394.6 ±1.2% | 530.5 ±0.8% | 1.34 |
| canterbury/xargs.1 | 4227 | 34.6 | 335.2 ±6.4% | 402.5 ±6.2% | 1.20 |
| canterbury-large/E.coli | 4638690 | 24.5 | 402.1 ±2.4% | 479.5 ±2.1% | 1.19 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 620.4 ±2.1% | 873.6 ±4.3% | 1.41 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 560.0 ±1.8% | 747.5 ±1.3% | 1.33 |
| http/html-1kx1024 | 1048576 | 30.3 | 165.2 ±0.8% | 186.2 ±0.8% | 1.13 |
| http/html-16kx64 | 1048576 | 16.8 | 432.1 ±1.1% | 539.3 ±0.7% | 1.25 |
| http/html-1m | 1048576 | 13.0 | 745.7 ±1.5% | 999.8 ±3.1% | 1.34 |
| http/json-1kx1024 | 1048576 | 18.2 | 221.1 ±11.4% | 226.6 ±4.5% | 1.03 |
| http/json-16kx64 | 1048576 | 8.9 | 705.9 ±1.8% | 803.9 ±1.5% | 1.14 |
| http/json-1m | 1048576 | 7.7 | 910.2 ±2.1% | 1097.7 ±1.3% | 1.21 |
| http/js-1kx1024 | 1048576 | 35.1 | 148.3 ±2.1% | 171.3 ±1.2% | 1.16 |
| http/js-16kx64 | 1048576 | 20.7 | 365.5 ±1.2% | 452.5 ±1.3% | 1.24 |
| http/js-1m | 1048576 | 14.0 | 695.5 ±0.9% | 901.6 ±1.7% | 1.30 |
| http/css-1kx1024 | 1048576 | 22.5 | 193.2 ±4.7% | 205.7 ±0.8% | 1.06 |
| http/css-16kx64 | 1048576 | 11.7 | 597.5 ±1.5% | 734.5 ±0.9% | 1.23 |
| http/css-1m | 1048576 | 2.4 | 1619.6 ±2.1% | 6062.1 ±1.0% | 3.74 |
| shuffled/dickens-1m | 1048576 | 56.8 | 303.3 ±1.6% | 335.9 ±1.2% | 1.11 |
