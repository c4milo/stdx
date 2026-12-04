# bench-brotli

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261122.9.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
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
| silesia/dickens | 10192446 | 28.0 | 626.3 ±11.5% | 909.8 ±13.5% | 1.45 |
| silesia/mozilla | 51220480 | 27.5 | 402.2 ±7.2% | 515.5 ±5.8% | 1.28 |
| silesia/mr | 9970564 | 28.3 | 420.5 ±2.8% | 610.9 ±3.7% | 1.45 |
| silesia/nci | 33553445 | 4.8 | 1903.3 ±2.3% | 2309.4 ±4.1% | 1.21 |
| silesia/ooffice | 6152192 | 40.3 | 291.9 ±5.7% | 342.5 ±3.5% | 1.17 |
| silesia/osdb | 10085684 | 28.0 | 491.3 ±4.7% | 744.1 ±4.7% | 1.51 |
| silesia/reymont | 6627202 | 20.2 | 861.7 ±5.0% | 1271.6 ±4.7% | 1.48 |
| silesia/samba | 21606400 | 17.7 | 751.1 ±4.7% | 1028.0 ±3.2% | 1.37 |
| silesia/sao | 7251944 | 63.3 | 242.6 ±18.4% | 350.2 ±2.9% | 1.44 |
| silesia/webster | 41458703 | 21.2 | 733.0 ±4.0% | 1096.3 ±3.9% | 1.50 |
| silesia/x-ray | 8474240 | 55.3 | 227.6 ±2.6% | 286.2 ±5.2% | 1.26 |
| silesia/xml | 5345280 | 8.1 | 1536.6 ±3.8% | 1966.3 ±4.7% | 1.28 |
| canterbury/alice29.txt | 152089 | 30.6 | 494.6 ±3.3% | 827.4 ±2.7% | 1.67 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 409.2 ±1.3% | 701.0 ±4.9% | 1.71 |
| canterbury/cp.html | 24603 | 28.0 | 596.6 ±3.7% | 823.5 ±3.9% | 1.38 |
| canterbury/fields.c | 11150 | 24.4 | 659.3 ±3.2% | 863.2 ±4.3% | 1.31 |
| canterbury/grammar.lsp | 3721 | 30.2 | 450.1 ±5.8% | 575.2 ±4.7% | 1.28 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 950.5 ±3.2% | 1095.5 ±5.7% | 1.15 |
| canterbury/lcet10.txt | 426754 | 26.6 | 513.2 ±5.6% | 742.4 ±5.4% | 1.45 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 451.5 ±3.3% | 614.8 ±4.8% | 1.36 |
| canterbury/ptt5 | 513216 | 8.0 | 892.6 ±3.7% | 1543.3 ±4.9% | 1.73 |
| canterbury/sum | 38240 | 26.5 | 489.2 ±3.7% | 675.1 ±3.2% | 1.38 |
| canterbury/xargs.1 | 4227 | 34.6 | 433.3 ±3.3% | 516.9 ±5.1% | 1.19 |
| canterbury-large/E.coli | 4638690 | 24.5 | 510.1 ±3.1% | 603.5 ±3.9% | 1.18 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 772.8 ±0.7% | 1104.7 ±2.4% | 1.43 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 691.0 ±1.2% | 914.1 ±1.0% | 1.32 |
| http/html-1kx1024 | 1048576 | 30.3 | 216.3 ±7.4% | 235.0 ±4.5% | 1.09 |
| http/html-16kx64 | 1048576 | 16.8 | 564.0 ±0.5% | 701.4 ±0.6% | 1.24 |
| http/html-1m | 1048576 | 13.0 | 971.7 ±0.7% | 1301.0 ±1.3% | 1.34 |
| http/json-1kx1024 | 1048576 | 18.2 | 293.9 ±0.8% | 283.2 ±1.0% | 0.96 |
| http/json-16kx64 | 1048576 | 8.9 | 925.7 ±0.8% | 1040.9 ±0.4% | 1.12 |
| http/json-1m | 1048576 | 7.7 | 1196.4 ±3.4% | 1447.4 ±0.5% | 1.21 |
| http/js-1kx1024 | 1048576 | 35.1 | 195.3 ±7.6% | 216.4 ±7.7% | 1.11 |
| http/js-16kx64 | 1048576 | 20.7 | 461.8 ±7.0% | 577.8 ±3.8% | 1.25 |
| http/js-1m | 1048576 | 14.0 | 845.8 ±6.2% | 1106.9 ±4.1% | 1.31 |
| http/css-1kx1024 | 1048576 | 22.5 | 242.1 ±1.9% | 244.1 ±1.3% | 1.01 |
| http/css-16kx64 | 1048576 | 11.7 | 742.8 ±6.5% | 910.5 ±3.7% | 1.23 |
| http/css-1m | 1048576 | 2.4 | 1945.5 ±4.2% | 7531.5 ±7.9% | 3.87 |
| shuffled/dickens-1m | 1048576 | 56.8 | 401.1 ±0.5% | 445.8 ±0.8% | 1.11 |

## stdx's fast path against its checked path

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 214.5 ±5.8% | 970.9 ±0.8% | 4.53 |
| silesia/mozilla | 51220480 | 27.5 | 173.1 ±2.7% | 526.1 ±8.2% | 3.04 |
| silesia/mr | 9970564 | 28.3 | 181.6 ±0.7% | 570.6 ±0.9% | 3.14 |
| silesia/nci | 33553445 | 4.8 | 402.4 ±1.7% | 2227.8 ±1.6% | 5.54 |
| silesia/ooffice | 6152192 | 40.3 | 117.6 ±9.2% | 319.0 ±25.3% | 2.71 |
| silesia/osdb | 10085684 | 28.0 | 196.1 ±3.1% | 701.7 ±1.1% | 3.58 |
| silesia/reymont | 6627202 | 20.2 | 249.3 ±13.0% | 1213.1 ±7.1% | 4.87 |
| silesia/samba | 21606400 | 17.7 | 256.9 ±3.6% | 1019.9 ±6.1% | 3.97 |
| silesia/sao | 7251944 | 63.3 | 127.6 ±2.4% | 358.1 ±5.3% | 2.81 |
| silesia/webster | 41458703 | 21.2 | 228.7 ±26.8% | 984.7 ±34.8% | 4.31 |
| silesia/x-ray | 8474240 | 55.3 | 117.7 ±8.2% | 291.7 ±9.0% | 2.48 |
| silesia/xml | 5345280 | 8.1 | 372.1 ±11.6% | 2005.1 ±10.2% | 5.39 |
| canterbury/alice29.txt | 152089 | 30.6 | 161.5 ±7.8% | 813.9 ±8.7% | 5.04 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 154.6 ±1.0% | 730.0 ±3.3% | 4.72 |
| canterbury/cp.html | 24603 | 28.0 | 187.1 ±0.7% | 822.6 ±3.3% | 4.40 |
| canterbury/fields.c | 11150 | 24.4 | 191.4 ±3.4% | 842.1 ±1.9% | 4.40 |
| canterbury/grammar.lsp | 3721 | 30.2 | 171.6 ±2.2% | 596.4 ±5.5% | 3.48 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 230.1 ±0.7% | 1073.4 ±1.8% | 4.67 |
| canterbury/lcet10.txt | 426754 | 26.6 | 181.9 ±7.1% | 728.6 ±5.4% | 4.01 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 155.9 ±1.3% | 575.0 ±2.6% | 3.69 |
| canterbury/ptt5 | 513216 | 8.0 | 313.0 ±1.2% | 1495.1 ±1.2% | 4.78 |
| canterbury/sum | 38240 | 26.5 | 151.7 ±3.8% | 663.7 ±6.2% | 4.37 |
| canterbury/xargs.1 | 4227 | 34.6 | 150.7 ±3.4% | 498.3 ±2.7% | 3.31 |
| canterbury-large/E.coli | 4638690 | 24.5 | 125.2 ±4.5% | 617.3 ±4.7% | 4.93 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 234.8 ±5.5% | 1151.9 ±1.1% | 4.91 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 236.3 ±8.4% | 909.2 ±8.3% | 3.85 |
| http/html-1kx1024 | 1048576 | 30.3 | 106.2 ±31.5% | 214.6 ±6.9% | 2.02 |
| http/html-16kx64 | 1048576 | 16.8 | 202.0 ±4.6% | 648.2 ±6.7% | 3.21 |
| http/html-1m | 1048576 | 13.0 | 252.3 ±4.4% | 1154.8 ±2.3% | 4.58 |
| http/json-1kx1024 | 1048576 | 18.2 | 126.9 ±9.7% | 250.9 ±4.4% | 1.98 |
| http/json-16kx64 | 1048576 | 8.9 | 247.9 ±2.7% | 946.8 ±5.5% | 3.82 |
| http/json-1m | 1048576 | 7.7 | 275.9 ±4.2% | 1337.5 ±3.4% | 4.85 |
| http/js-1kx1024 | 1048576 | 35.1 | 100.4 ±2.9% | 204.1 ±2.7% | 2.03 |
| http/js-16kx64 | 1048576 | 20.7 | 177.6 ±3.0% | 557.2 ±2.1% | 3.14 |
| http/js-1m | 1048576 | 14.0 | 261.4 ±5.6% | 1182.7 ±6.0% | 4.52 |
| http/css-1kx1024 | 1048576 | 22.5 | 122.7 ±4.7% | 245.2 ±7.2% | 2.00 |
| http/css-16kx64 | 1048576 | 11.7 | 244.0 ±4.9% | 945.6 ±3.6% | 3.88 |
| http/css-1m | 1048576 | 2.4 | 499.5 ±4.0% | 7882.9 ±4.2% | 15.78 |
| shuffled/dickens-1m | 1048576 | 56.8 | 109.1 ±2.0% | 436.9 ±0.6% | 4.01 |

## The claims, each off against the fast path with all on

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | S1 word refill off | S4 chunk copies off | S5 window once off | unchecked loop off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 894.6 ±7.2% | 0.59 ±4.4% | 0.50 ±5.9% | 0.99 ±1.7% | 0.63 ±9.7% |
| silesia/mozilla | 51220480 | 27.5 | 486.4 ±5.8% | 0.76 ±4.3% | 0.70 ±5.2% | 0.99 ±4.8% | 0.78 ±2.9% |
| silesia/mr | 9970564 | 28.3 | 566.5 ±3.3% | 0.73 ±3.4% | 0.64 ±2.4% | 0.99 ±4.0% | 0.74 ±2.5% |
| silesia/nci | 33553445 | 4.8 | 2202.2 ±2.8% | 0.74 ±2.9% | 0.62 ±2.1% | 0.93 ±3.1% | 0.77 ±2.4% |
| silesia/ooffice | 6152192 | 40.3 | 310.7 ±1.1% | 0.74 ±4.4% | 0.67 ±3.3% | 1.01 ±2.1% | 0.78 ±3.1% |
| silesia/osdb | 10085684 | 28.0 | 693.5 ±5.1% | 0.76 ±3.9% | 0.70 ±4.3% | 0.98 ±5.9% | 0.77 ±3.4% |
| silesia/reymont | 6627202 | 20.2 | 1173.5 ±1.8% | 0.60 ±2.0% | 0.46 ±5.6% | 0.97 ±1.4% | 0.63 ±4.1% |
| silesia/samba | 21606400 | 17.7 | 927.1 ±19.0% | 0.72 ±73.0% | 0.62 ±24.3% | 0.97 ±42.3% | 0.77 ±5.1% |
| silesia/sao | 7251944 | 63.3 | 322.1 ±24.2% | 0.74 ±9.1% | 0.74 ±6.4% | 1.00 ±5.5% | 0.76 ±5.1% |
| silesia/webster | 41458703 | 21.2 | 993.3 ±3.4% | 0.59 ±14.0% | 0.50 ±4.3% | 0.99 ±7.2% | 0.63 ±5.7% |
| silesia/x-ray | 8474240 | 55.3 | 266.7 ±2.5% | 0.72 ±7.1% | 0.78 ±5.3% | 0.98 ±4.5% | 0.75 ±5.2% |
| silesia/xml | 5345280 | 8.1 | 1881.3 ±2.8% | 0.69 ±1.8% | 0.56 ±3.9% | 0.96 ±7.0% | 0.73 ±3.2% |
| canterbury/alice29.txt | 152089 | 30.6 | 799.7 ±1.6% | 0.52 ±1.2% | 0.44 ±1.6% | 0.99 ±5.1% | 0.54 ±2.0% |
| canterbury/asyoulik.txt | 125179 | 34.1 | 680.4 ±9.6% | 0.53 ±3.2% | 0.47 ±2.5% | 0.97 ±7.1% | 0.56 ±4.1% |
| canterbury/cp.html | 24603 | 28.0 | 768.4 ±2.5% | 0.76 ±2.8% | 0.73 ±1.7% | 1.00 ±2.2% | 0.72 ±2.3% |
| canterbury/fields.c | 11150 | 24.4 | 832.1 ±6.8% | 0.73 ±11.2% | 0.69 ±5.5% | 0.99 ±6.4% | 0.66 ±6.4% |
| canterbury/grammar.lsp | 3721 | 30.2 | 556.8 ±1.4% | 0.78 ±2.7% | 0.76 ±9.7% | 0.99 ±4.7% | 0.72 ±4.6% |
| canterbury/kennedy.xls | 1029744 | 6.0 | 1091.6 ±0.6% | 0.63 ±2.8% | 0.58 ±1.1% | 0.97 ±10.8% | 0.60 ±0.9% |
| canterbury/lcet10.txt | 426754 | 26.6 | 775.2 ±9.4% | 0.61 ±41.2% | 0.54 ±5.4% | 0.98 ±3.3% | 0.69 ±2.3% |
| canterbury/plrabn12.txt | 481861 | 33.9 | 620.1 ±1.4% | 0.64 ±10.8% | 0.57 ±1.8% | 0.99 ±1.5% | 0.69 ±6.0% |
| canterbury/ptt5 | 513216 | 8.0 | 1578.0 ±5.5% | 0.74 ±7.1% | 0.49 ±6.7% | 0.97 ±5.2% | 0.78 ±5.9% |
| canterbury/sum | 38240 | 26.5 | 691.0 ±2.9% | 0.72 ±0.7% | 0.69 ±1.8% | 1.00 ±1.7% | 0.66 ±5.6% |
| canterbury/xargs.1 | 4227 | 34.6 | 528.7 ±1.6% | 0.77 ±1.5% | 0.75 ±4.2% | 0.98 ±1.3% | 0.72 ±4.0% |
| canterbury-large/E.coli | 4638690 | 24.5 | 620.4 ±5.3% | 0.87 ±2.5% | 0.89 ±0.4% | 0.98 ±2.9% | 1.00 ±6.2% |
| canterbury-large/bible.txt | 4047392 | 22.0 | 1115.1 ±9.5% | 0.58 ±6.0% | 0.46 ±6.2% | 0.99 ±7.7% | 0.64 ±8.6% |
| canterbury-large/world192.txt | 2473400 | 19.2 | 930.2 ±1.6% | 0.67 ±1.2% | 0.55 ±2.2% | 0.99 ±2.4% | 0.71 ±1.8% |
| http/html-1kx1024 | 1048576 | 30.3 | 220.2 ±6.0% | 0.83 ±5.2% | 0.81 ±4.9% | 0.99 ±6.5% | 0.85 ±5.7% |
| http/html-16kx64 | 1048576 | 16.8 | 650.5 ±3.0% | 0.76 ±2.0% | 0.66 ±3.3% | 1.01 ±3.9% | 0.79 ±1.8% |
| http/html-1m | 1048576 | 13.0 | 1231.9 ±2.9% | 0.65 ±2.1% | 0.54 ±2.3% | 0.97 ±2.8% | 0.71 ±1.4% |
| http/json-1kx1024 | 1048576 | 18.2 | 262.4 ±3.3% | 0.88 ±3.1% | 0.88 ±1.2% | 0.99 ±2.1% | 0.89 ±2.6% |
| http/json-16kx64 | 1048576 | 8.9 | 943.1 ±37.7% | 0.75 ±7.2% | 0.71 ±2.9% | 1.02 ±2.9% | 0.76 ±16.0% |
| http/json-1m | 1048576 | 7.7 | 1380.1 ±1.6% | 0.68 ±3.1% | 0.61 ±16.7% | 0.97 ±2.5% | 0.70 ±1.9% |
| http/js-1kx1024 | 1048576 | 35.1 | 214.6 ±4.9% | 0.81 ±5.0% | 0.80 ±4.4% | 0.99 ±6.0% | 0.85 ±5.1% |
| http/js-16kx64 | 1048576 | 20.7 | 579.0 ±5.8% | 0.72 ±7.2% | 0.64 ±4.9% | 0.97 ±6.2% | 0.75 ±5.4% |
| http/js-1m | 1048576 | 14.0 | 1187.3 ±0.4% | 0.65 ±1.5% | 0.54 ±1.5% | 0.98 ±4.7% | 0.71 ±10.1% |
| http/css-1kx1024 | 1048576 | 22.5 | 262.4 ±6.6% | 0.84 ±6.5% | 0.81 ±8.6% | 0.98 ±7.4% | 0.84 ±7.4% |
| http/css-16kx64 | 1048576 | 11.7 | 915.9 ±43.9% | 0.70 ±34.5% | 0.59 ±75.1% | 0.98 ±27.1% | 0.73 ±24.1% |
| http/css-1m | 1048576 | 2.4 | 7581.1 ±2.6% | 0.58 ±2.5% | 0.33 ±1.3% | 0.89 ±6.4% | 0.56 ±4.0% |
| shuffled/dickens-1m | 1048576 | 56.8 | 418.4 ±3.2% | 0.86 ±10.9% | 0.89 ±62.4% | 0.99 ±1.5% | 0.96 ±1.2% |

## Encoding speed, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, MB/s | stdx 1, MB/s | stdx 1 checked, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 248.8 ± 2.0% | 191.7 ± 2.8% | 189.6 ± 3.1% | 0.77 |
| silesia/mozilla | 51220480 | 366.2 ± 5.0% | 330.1 ± 3.5% | 332.3 ± 6.7% | 0.90 |
| silesia/mr | 9970564 | 363.5 ± 90.9% | 307.6 ± 68.8% | 305.8 ± 15.0% | 0.85 |
| silesia/nci | 33553445 | 858.8 ± 2.2% | 649.2 ± 15.4% | 636.3 ± 13.1% | 0.76 |
| silesia/ooffice | 6152192 | 310.5 ± 3.1% | 263.4 ± 0.3% | 264.9 ± 0.7% | 0.85 |
| silesia/osdb | 10085684 | 430.7 ± 0.6% | 393.0 ± 1.4% | 389.0 ± 0.3% | 0.91 |
| silesia/reymont | 6627202 | 294.4 ± 1.0% | 266.3 ± 1.1% | 265.8 ± 1.0% | 0.90 |
| silesia/samba | 21606400 | 482.8 ± 1.3% | 399.6 ± 1.5% | 400.5 ± 0.8% | 0.83 |
| silesia/sao | 7251944 | 292.3 ± 3.2% | 267.8 ± 3.1% | 269.2 ± 0.9% | 0.92 |
| silesia/webster | 41458703 | 322.0 ± 1.1% | 255.0 ± 3.8% | 252.5 ± 1.8% | 0.79 |
| silesia/x-ray | 8474240 | 382.3 ± 1.9% | 371.3 ± 5.1% | 374.1 ± 6.0% | 0.97 |
| silesia/xml | 5345280 | 623.2 ± 7.2% | 511.9 ± 7.1% | 509.7 ± 7.2% | 0.82 |
| canterbury/alice29.txt | 152089 | 286.2 ± 3.1% | 200.3 ± 2.1% | 201.8 ± 2.3% | 0.70 |
| canterbury/asyoulik.txt | 125179 | 281.1 ± 0.6% | 185.9 ± 0.9% | 187.3 ± 0.7% | 0.66 |
| canterbury/cp.html | 24603 | 433.1 ± 5.5% | 611.6 ± 6.2% | 618.8 ± 5.1% | 1.41 |
| canterbury/fields.c | 11150 | 411.3 ± 3.4% | 572.9 ± 2.6% | 567.9 ± 2.2% | 1.39 |
| canterbury/grammar.lsp | 3721 | 331.7 ± 6.2% | 394.7 ± 3.1% | 395.3 ± 4.5% | 1.19 |
| canterbury/kennedy.xls | 1029744 | 451.1 ± 4.7% | 585.8 ± 5.5% | 585.6 ± 5.8% | 1.30 |
| canterbury/lcet10.txt | 426754 | 279.4 ± 2.8% | 215.6 ± 4.6% | 216.1 ± 2.7% | 0.77 |
| canterbury/plrabn12.txt | 481861 | 239.7 ± 4.7% | 175.7 ± 1.0% | 175.7 ± 2.9% | 0.73 |
| canterbury/ptt5 | 513216 | 920.1 ± 1.1% | 554.4 ± 3.4% | 553.5 ± 3.2% | 0.60 |
| canterbury/sum | 38240 | 438.3 ± 1.0% | 514.8 ± 4.3% | 540.1 ± 3.7% | 1.17 |
| canterbury/xargs.1 | 4227 | 288.0 ± 2.8% | 350.6 ± 2.6% | 352.2 ± 2.6% | 1.22 |
| canterbury-large/E.coli | 4638690 | 315.9 ± 0.7% | 784.5 ± 4.5% | 775.3 ± 1.6% | 2.48 |
| canterbury-large/bible.txt | 4047392 | 293.9 ± 4.6% | 241.7 ± 4.8% | 240.1 ± 5.1% | 0.82 |
| canterbury-large/world192.txt | 2473400 | 337.0 ± 1.5% | 272.7 ± 1.4% | 272.7 ± 1.2% | 0.81 |
| http/html-1kx1024 | 1048576 | 111.2 ± 1.0% | 142.6 ± 2.9% | 144.0 ± 22.1% | 1.28 |
| http/html-16kx64 | 1048576 | 354.9 ± 34.1% | 306.4 ± 15.7% | 304.3 ± 11.3% | 0.86 |
| http/html-1m | 1048576 | 478.2 ± 3.7% | 368.5 ± 4.3% | 372.8 ± 4.6% | 0.77 |
| http/json-1kx1024 | 1048576 | 143.3 ± 15.2% | 187.7 ± 7.4% | 188.6 ± 1.7% | 1.31 |
| http/json-16kx64 | 1048576 | 521.1 ± 2.1% | 523.1 ± 4.8% | 525.6 ± 1.6% | 1.00 |
| http/json-1m | 1048576 | 698.2 ± 1.9% | 561.6 ± 1.7% | 556.3 ± 2.4% | 0.80 |
| http/js-1kx1024 | 1048576 | 102.6 ± 3.9% | 128.0 ± 5.2% | 129.1 ± 2.9% | 1.25 |
| http/js-16kx64 | 1048576 | 309.3 ± 5.5% | 266.1 ± 5.5% | 273.0 ± 4.8% | 0.86 |
| http/js-1m | 1048576 | 451.7 ± 4.8% | 361.6 ± 4.7% | 364.0 ± 4.7% | 0.80 |
| http/css-1kx1024 | 1048576 | 129.8 ± 6.4% | 164.6 ± 5.6% | 165.7 ± 2.5% | 1.27 |
| http/css-16kx64 | 1048576 | 458.7 ± 5.8% | 440.0 ± 5.8% | 448.6 ± 3.3% | 0.96 |
| http/css-1m | 1048576 | 756.3 ± 6.0% | 700.4 ± 4.2% | 692.3 ± 3.3% | 0.93 |
| shuffled/dickens-1m | 1048576 | 423.3 ± 5.9% | 975.9 ± 6.1% | 975.0 ± 4.4% | 2.31 |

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
| silesia/dickens | 10192446 | 51.9 ± 6.7% | 60.8 ± 3.5% | 1.17 |
| silesia/mozilla | 51220480 | 76.6 ± 5.1% | 75.1 ± 7.3% | 0.98 |
| silesia/mr | 9970564 | 65.8 ± 7.7% | 73.7 ± 5.7% | 1.12 |
| silesia/nci | 33553445 | 167.5 ± 3.7% | 160.6 ± 1.7% | 0.96 |
| silesia/ooffice | 6152192 | 58.3 ± 3.3% | 60.6 ± 2.5% | 1.04 |
| silesia/osdb | 10085684 | 86.2 ± 4.7% | 99.5 ± 2.8% | 1.15 |
| silesia/reymont | 6627202 | 67.4 ± 3.5% | 72.2 ± 3.6% | 1.07 |
| silesia/samba | 21606400 | 110.7 ± 18.0% | 106.0 ± 13.1% | 0.96 |
| silesia/sao | 7251944 | 52.6 ± 8.1% | 59.3 ± 4.9% | 1.13 |
| silesia/webster | 41458703 | 79.4 ± 7.6% | 81.9 ± 3.3% | 1.03 |
| silesia/x-ray | 8474240 | 61.3 ± 1.0% | 62.3 ± 1.2% | 1.02 |
| silesia/xml | 5345280 | 166.5 ± 4.7% | 167.9 ± 3.7% | 1.01 |
| canterbury/alice29.txt | 152089 | 64.1 ± 1.7% | 73.1 ± 2.4% | 1.14 |
| canterbury/asyoulik.txt | 125179 | 60.5 ± 0.9% | 66.7 ± 0.9% | 1.10 |
| canterbury/cp.html | 24603 | 83.0 ± 5.6% | 118.9 ± 2.0% | 1.43 |
| canterbury/fields.c | 11150 | 134.4 ± 1.0% | 158.5 ± 3.2% | 1.18 |
| canterbury/grammar.lsp | 3721 | 106.6 ± 11.6% | 135.3 ± 40.8% | 1.27 |
| canterbury/kennedy.xls | 1029744 | 123.3 ± 3.4% | 93.0 ± 2.8% | 0.75 |
| canterbury/lcet10.txt | 426754 | 67.7 ± 3.5% | 75.1 ± 27.2% | 1.11 |
| canterbury/plrabn12.txt | 481861 | 55.3 ± 12.7% | 58.3 ± 7.6% | 1.05 |
| canterbury/ptt5 | 513216 | 155.3 ± 10.6% | 144.7 ± 27.5% | 0.93 |
| canterbury/sum | 38240 | 68.9 ± 2.3% | 81.2 ± 2.4% | 1.18 |
| canterbury/xargs.1 | 4227 | 94.6 ± 2.2% | 123.4 ± 12.2% | 1.30 |
| canterbury-large/E.coli | 4638690 | 51.4 ± 4.5% | 156.8 ± 5.0% | 3.05 |
| canterbury-large/bible.txt | 4047392 | 72.7 ± 5.2% | 78.2 ± 2.9% | 1.08 |
| canterbury-large/world192.txt | 2473400 | 84.7 ± 4.2% | 95.3 ± 5.4% | 1.13 |
| http/html-1kx1024 | 1048576 | 38.6 ± 5.4% | 67.0 ± 4.2% | 1.73 |
| http/html-16kx64 | 1048576 | 92.4 ± 7.5% | 116.7 ± 20.3% | 1.26 |
| http/html-1m | 1048576 | 112.3 ± 4.9% | 127.0 ± 5.2% | 1.13 |
| http/json-1kx1024 | 1048576 | 54.9 ± 2.9% | 93.3 ± 5.3% | 1.70 |
| http/json-16kx64 | 1048576 | 129.1 ± 1.9% | 131.6 ± 1.4% | 1.02 |
| http/json-1m | 1048576 | 134.3 ± 1.8% | 120.9 ± 3.6% | 0.90 |
| http/js-1kx1024 | 1048576 | 35.4 ± 3.9% | 59.5 ± 4.0% | 1.68 |
| http/js-16kx64 | 1048576 | 79.7 ± 0.8% | 100.5 ± 5.7% | 1.26 |
| http/js-1m | 1048576 | 101.2 ± 24.1% | 117.4 ± 19.4% | 1.16 |
| http/css-1kx1024 | 1048576 | 49.1 ± 3.3% | 83.0 ± 1.7% | 1.69 |
| http/css-16kx64 | 1048576 | 122.2 ± 2.2% | 146.6 ± 4.3% | 1.20 |
| http/css-1m | 1048576 | 409.2 ± 6.8% | 391.9 ± 3.4% | 0.96 |
| shuffled/dickens-1m | 1048576 | 62.9 ± 5.6% | 141.7 ± 5.8% | 2.25 |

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
| silesia/dickens | 10192446 | 1 | 22 | 240.8 ± 0.6% | 2.522 |
| silesia/mozilla | 51220480 | 1 | 22 | 321.0 ± 3.2% | 2.516 |
| silesia/mr | 9970564 | 1 | 22 | 339.3 ± 0.2% | 2.658 |
| silesia/nci | 33553445 | 1 | 22 | 820.0 ± 5.7% | 9.472 |
| silesia/ooffice | 6152192 | 1 | 22 | 276.4 ± 6.9% | 1.770 |
| silesia/osdb | 10085684 | 1 | 22 | 399.9 ± 5.3% | 2.731 |
| silesia/reymont | 6627202 | 1 | 22 | 303.1 ± 0.2% | 3.052 |
| silesia/samba | 21606400 | 1 | 22 | 444.1 ± 9.9% | 3.880 |
| silesia/sao | 7251944 | 1 | 22 | 245.2 ± 2.4% | 1.226 |
| silesia/webster | 41458703 | 1 | 22 | 273.9 ± 3.4% | 3.080 |
| silesia/x-ray | 8474240 | 1 | 22 | 314.1 ± 0.6% | 1.267 |
| silesia/xml | 5345280 | 1 | 22 | 635.4 ± 0.8% | 6.994 |
| canterbury/alice29.txt | 152089 | 1 | 22 | 270.3 ± 1.0% | 2.523 |
| canterbury/asyoulik.txt | 125179 | 1 | 22 | 263.6 ± 1.6% | 2.344 |
| canterbury/cp.html | 24603 | 1 | 22 | 415.1 ± 0.7% | 2.682 |
| canterbury/fields.c | 11150 | 1 | 22 | 390.2 ± 0.5% | 2.965 |
| canterbury/grammar.lsp | 3721 | 1 | 22 | 317.3 ± 3.3% | 2.665 |
| canterbury/kennedy.xls | 1029744 | 1 | 22 | 415.8 ± 0.3% | 6.009 |
| canterbury/lcet10.txt | 426754 | 1 | 22 | 273.1 ± 2.3% | 2.755 |
| canterbury/plrabn12.txt | 481861 | 1 | 22 | 224.7 ± 1.0% | 2.338 |
| canterbury/ptt5 | 513216 | 1 | 22 | 907.8 ± 3.3% | 8.698 |
| canterbury/sum | 38240 | 1 | 22 | 441.1 ± 6.2% | 2.673 |
| canterbury/xargs.1 | 4227 | 1 | 22 | 284.0 ± 3.6% | 2.178 |
| canterbury-large/E.coli | 4638690 | 1 | 22 | 318.3 ± 3.5% | 3.283 |
| canterbury-large/bible.txt | 4047392 | 1 | 22 | 289.2 ± 1.7% | 3.128 |
| canterbury-large/world192.txt | 2473400 | 1 | 22 | 308.3 ± 0.3% | 3.264 |
| http/html-1kx1024 | 1048576 | 1 | 22 | 109.4 ± 2.0% | 2.436 |
| http/html-16kx64 | 1048576 | 1 | 22 | 349.2 ± 1.1% | 4.129 |
| http/html-1m | 1048576 | 1 | 22 | 466.0 ± 1.3% | 5.112 |
| http/json-1kx1024 | 1048576 | 1 | 22 | 143.4 ± 2.7% | 4.117 |
| http/json-16kx64 | 1048576 | 1 | 22 | 514.7 ± 0.7% | 6.727 |
| http/json-1m | 1048576 | 1 | 22 | 687.0 ± 0.2% | 7.629 |
| http/js-1kx1024 | 1048576 | 1 | 22 | 101.7 ± 1.8% | 2.143 |
| http/js-16kx64 | 1048576 | 1 | 22 | 304.4 ± 2.1% | 3.416 |
| http/js-1m | 1048576 | 1 | 22 | 438.3 ± 5.2% | 4.651 |
| http/css-1kx1024 | 1048576 | 1 | 22 | 129.9 ± 6.0% | 3.229 |
| http/css-16kx64 | 1048576 | 1 | 22 | 455.8 ± 1.2% | 5.368 |
| http/css-1m | 1048576 | 1 | 22 | 932.2 ± 0.5% | 9.626 |
| shuffled/dickens-1m | 1048576 | 1 | 22 | 419.4 ± 1.6% | 1.760 |

## stdx built ReleaseFast against Google's brotli, quality 11, window 22 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 661.1 ±0.6% | 964.9 ±0.4% | 1.46 |
| silesia/mozilla | 51220480 | 27.5 | 410.5 ±0.6% | 503.0 ±3.9% | 1.23 |
| silesia/mr | 9970564 | 28.3 | 421.2 ±0.5% | 614.1 ±0.2% | 1.46 |
| silesia/nci | 33553445 | 4.8 | 1919.1 ±4.7% | 2390.1 ±1.9% | 1.25 |
| silesia/ooffice | 6152192 | 40.3 | 272.7 ±5.9% | 324.5 ±5.7% | 1.19 |
| silesia/osdb | 10085684 | 28.0 | 510.1 ±2.1% | 758.3 ±1.3% | 1.49 |
| silesia/reymont | 6627202 | 20.2 | 867.6 ±1.7% | 1274.3 ±0.6% | 1.47 |
| silesia/samba | 21606400 | 17.7 | 760.3 ±1.0% | 1037.2 ±1.4% | 1.36 |
| silesia/sao | 7251944 | 63.3 | 248.4 ±2.7% | 355.8 ±4.3% | 1.43 |
| silesia/webster | 41458703 | 21.2 | 744.0 ±1.8% | 1115.5 ±3.2% | 1.50 |
| silesia/x-ray | 8474240 | 55.3 | 235.5 ±0.7% | 294.6 ±0.4% | 1.25 |
| silesia/xml | 5345280 | 8.1 | 1557.1 ±1.1% | 2029.0 ±3.1% | 1.30 |
| canterbury/alice29.txt | 152089 | 30.6 | 496.0 ±5.3% | 839.3 ±3.7% | 1.69 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 412.1 ±0.4% | 725.2 ±3.1% | 1.76 |
| canterbury/cp.html | 24603 | 28.0 | 610.7 ±0.4% | 824.1 ±3.7% | 1.35 |
| canterbury/fields.c | 11150 | 24.4 | 670.6 ±0.2% | 889.5 ±0.3% | 1.33 |
| canterbury/grammar.lsp | 3721 | 30.2 | 463.8 ±0.7% | 616.3 ±0.2% | 1.33 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 947.5 ±0.9% | 1102.9 ±0.5% | 1.16 |
| canterbury/lcet10.txt | 426754 | 26.6 | 527.5 ±0.3% | 779.8 ±0.1% | 1.48 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 466.4 ±3.8% | 624.5 ±7.1% | 1.34 |
| canterbury/ptt5 | 513216 | 8.0 | 897.4 ±2.3% | 1570.3 ±1.8% | 1.75 |
| canterbury/sum | 38240 | 26.5 | 507.2 ±6.3% | 679.6 ±8.1% | 1.34 |
| canterbury/xargs.1 | 4227 | 34.6 | 440.6 ±3.6% | 529.6 ±0.8% | 1.20 |
| canterbury-large/E.coli | 4638690 | 24.5 | 526.6 ±1.0% | 625.7 ±0.3% | 1.19 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 835.0 ±0.9% | 1183.6 ±0.4% | 1.42 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 739.2 ±0.4% | 990.6 ±0.5% | 1.34 |
| http/html-1kx1024 | 1048576 | 30.3 | 213.8 ±0.3% | 243.0 ±0.8% | 1.14 |
| http/html-16kx64 | 1048576 | 16.8 | 555.3 ±0.9% | 702.5 ±5.7% | 1.27 |
| http/html-1m | 1048576 | 13.0 | 964.8 ±2.8% | 1310.8 ±0.9% | 1.36 |
| http/json-1kx1024 | 1048576 | 18.2 | 284.8 ±0.3% | 292.6 ±1.9% | 1.03 |
| http/json-16kx64 | 1048576 | 8.9 | 899.7 ±0.6% | 1044.9 ±0.6% | 1.16 |
| http/json-1m | 1048576 | 7.7 | 1123.9 ±6.3% | 1356.5 ±6.6% | 1.21 |
| http/js-1kx1024 | 1048576 | 35.1 | 193.0 ±0.7% | 224.1 ±0.6% | 1.16 |
| http/js-16kx64 | 1048576 | 20.7 | 476.2 ±1.1% | 600.7 ±0.3% | 1.26 |
| http/js-1m | 1048576 | 14.0 | 911.9 ±4.6% | 1197.2 ±3.8% | 1.31 |
| http/css-1kx1024 | 1048576 | 22.5 | 255.3 ±0.3% | 273.4 ±0.6% | 1.07 |
| http/css-16kx64 | 1048576 | 11.7 | 776.9 ±0.2% | 968.2 ±1.5% | 1.25 |
| http/css-1m | 1048576 | 2.4 | 2137.2 ±0.5% | 8036.2 ±0.7% | 3.76 |
| shuffled/dickens-1m | 1048576 | 56.8 | 399.6 ±0.8% | 441.7 ±0.1% | 1.11 |
