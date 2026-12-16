# bench-brotli

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
| Google | 1.2.0 |

## Decoding, quality 11, window 22

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 504.8 ±4.3% | 683.1 ±2.1% | 1.35 |
| silesia/mozilla | 51220480 | 27.5 | 327.9 ±1.1% | 409.0 ±2.2% | 1.25 |
| silesia/mr | 9970564 | 28.3 | 325.3 ±1.7% | 437.6 ±3.9% | 1.35 |
| silesia/nci | 33553445 | 4.8 | 1515.6 ±2.0% | 1772.9 ±4.4% | 1.17 |
| silesia/ooffice | 6152192 | 40.3 | 223.6 ±4.5% | 263.5 ±2.3% | 1.18 |
| silesia/osdb | 10085684 | 28.0 | 388.8 ±3.3% | 563.3 ±3.8% | 1.45 |
| silesia/reymont | 6627202 | 20.2 | 683.0 ±2.7% | 907.9 ±5.0% | 1.33 |
| silesia/samba | 21606400 | 17.7 | 595.1 ±3.2% | 772.7 ±4.6% | 1.30 |
| silesia/sao | 7251944 | 63.3 | 187.5 ±2.2% | 254.1 ±3.1% | 1.35 |
| silesia/webster | 41458703 | 21.2 | 582.0 ±2.3% | 758.2 ±6.9% | 1.30 |
| silesia/x-ray | 8474240 | 55.3 | 166.7 ±3.4% | 202.5 ±2.9% | 1.22 |
| silesia/xml | 5345280 | 8.1 | 1215.5 ±3.4% | 1526.2 ±1.2% | 1.26 |
| canterbury/alice29.txt | 152089 | 30.6 | 413.4 ±5.1% | 579.6 ±1.9% | 1.40 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 327.6 ±1.6% | 504.2 ±8.7% | 1.54 |
| canterbury/cp.html | 24603 | 28.0 | 458.2 ±2.4% | 555.4 ±2.7% | 1.21 |
| canterbury/fields.c | 11150 | 24.4 | 516.2 ±4.0% | 573.9 ±1.6% | 1.11 |
| canterbury/grammar.lsp | 3721 | 30.2 | 355.5 ±2.1% | 412.8 ±8.4% | 1.16 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 651.2 ±3.6% | 773.5 ±2.4% | 1.19 |
| canterbury/lcet10.txt | 426754 | 26.6 | 412.3 ±0.9% | 556.1 ±1.6% | 1.35 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 364.4 ±2.7% | 450.3 ±2.5% | 1.24 |
| canterbury/ptt5 | 513216 | 8.0 | 726.7 ±5.2% | 1282.0 ±5.3% | 1.76 |
| canterbury/sum | 38240 | 26.5 | 380.6 ±3.5% | 484.1 ±2.8% | 1.27 |
| canterbury/xargs.1 | 4227 | 34.6 | 324.6 ±2.4% | 360.6 ±2.9% | 1.11 |
| canterbury-large/E.coli | 4638690 | 24.5 | 398.3 ±4.9% | 441.1 ±4.6% | 1.11 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 672.7 ±1.8% | 872.5 ±3.3% | 1.30 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 609.8 ±3.9% | 745.4 ±3.3% | 1.22 |
| http/html-1kx1024 | 1048576 | 30.3 | 180.7 ±2.4% | 190.9 ±2.1% | 1.06 |
| http/html-16kx64 | 1048576 | 16.8 | 479.9 ±1.4% | 555.1 ±1.3% | 1.16 |
| http/html-1m | 1048576 | 13.0 | 825.6 ±1.5% | 1034.6 ±1.1% | 1.25 |
| http/json-1kx1024 | 1048576 | 18.2 | 241.5 ±1.4% | 232.1 ±0.9% | 0.96 |
| http/json-16kx64 | 1048576 | 8.9 | 760.1 ±1.1% | 865.8 ±0.4% | 1.14 |
| http/json-1m | 1048576 | 7.7 | 986.5 ±0.9% | 1205.4 ±0.7% | 1.22 |
| http/js-1kx1024 | 1048576 | 35.1 | 165.0 ±0.9% | 178.5 ±0.2% | 1.08 |
| http/js-16kx64 | 1048576 | 20.7 | 409.9 ±3.8% | 478.5 ±0.6% | 1.17 |
| http/js-1m | 1048576 | 14.0 | 775.1 ±0.5% | 923.4 ±0.4% | 1.19 |
| http/css-1kx1024 | 1048576 | 22.5 | 218.5 ±0.6% | 212.6 ±1.4% | 0.97 |
| http/css-16kx64 | 1048576 | 11.7 | 666.9 ±0.4% | 756.1 ±0.8% | 1.13 |
| http/css-1m | 1048576 | 2.4 | 1591.8 ±1.2% | 5573.3 ±0.4% | 3.50 |
| shuffled/dickens-1m | 1048576 | 56.8 | 328.4 ±0.2% | 369.8 ±1.4% | 1.13 |

## stdx's fast path against its checked path

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 138.6 ±4.7% | 713.8 ±0.8% | 5.15 |
| silesia/mozilla | 51220480 | 27.5 | 116.4 ±4.7% | 402.7 ±2.0% | 3.46 |
| silesia/mr | 9970564 | 28.3 | 121.1 ±6.7% | 445.1 ±2.2% | 3.68 |
| silesia/nci | 33553445 | 4.8 | 264.2 ±2.1% | 1862.4 ±4.8% | 7.05 |
| silesia/ooffice | 6152192 | 40.3 | 86.1 ±1.6% | 264.9 ±3.7% | 3.08 |
| silesia/osdb | 10085684 | 28.0 | 143.0 ±5.4% | 562.0 ±3.5% | 3.93 |
| silesia/reymont | 6627202 | 20.2 | 152.2 ±3.4% | 908.6 ±2.5% | 5.97 |
| silesia/samba | 21606400 | 17.7 | 168.6 ±9.1% | 783.1 ±2.4% | 4.64 |
| silesia/sao | 7251944 | 63.3 | 86.4 ±5.3% | 266.2 ±2.1% | 3.08 |
| silesia/webster | 41458703 | 21.2 | 150.1 ±2.8% | 809.0 ±1.4% | 5.39 |
| silesia/x-ray | 8474240 | 55.3 | 76.9 ±2.5% | 201.4 ±12.6% | 2.62 |
| silesia/xml | 5345280 | 8.1 | 233.8 ±0.9% | 1522.9 ±2.6% | 6.51 |
| canterbury/alice29.txt | 152089 | 30.6 | 111.3 ±3.4% | 574.4 ±6.4% | 5.16 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 102.2 ±2.0% | 500.1 ±5.5% | 4.89 |
| canterbury/cp.html | 24603 | 28.0 | 137.0 ±2.5% | 568.7 ±3.1% | 4.15 |
| canterbury/fields.c | 11150 | 24.4 | 134.3 ±1.3% | 613.4 ±2.7% | 4.57 |
| canterbury/grammar.lsp | 3721 | 30.2 | 117.7 ±2.2% | 416.4 ±2.8% | 3.54 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 142.5 ±3.8% | 795.3 ±2.2% | 5.58 |
| canterbury/lcet10.txt | 426754 | 26.6 | 123.1 ±1.8% | 548.0 ±13.0% | 4.45 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 107.5 ±2.0% | 453.6 ±1.0% | 4.22 |
| canterbury/ptt5 | 513216 | 8.0 | 208.4 ±10.2% | 1280.9 ±8.9% | 6.15 |
| canterbury/sum | 38240 | 26.5 | 112.5 ±9.1% | 473.4 ±3.3% | 4.21 |
| canterbury/xargs.1 | 4227 | 34.6 | 105.7 ±8.7% | 352.3 ±4.1% | 3.33 |
| canterbury-large/E.coli | 4638690 | 24.5 | 97.4 ±2.4% | 424.4 ±1.1% | 4.36 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 144.1 ±12.0% | 815.4 ±3.5% | 5.66 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 156.9 ±2.6% | 720.1 ±4.4% | 4.59 |
| http/html-1kx1024 | 1048576 | 30.3 | 82.0 ±1.7% | 181.3 ±1.9% | 2.21 |
| http/html-16kx64 | 1048576 | 16.8 | 144.4 ±1.7% | 523.3 ±1.2% | 3.62 |
| http/html-1m | 1048576 | 13.0 | 181.9 ±2.3% | 967.4 ±2.0% | 5.32 |
| http/json-1kx1024 | 1048576 | 18.2 | 100.1 ±2.5% | 217.4 ±1.1% | 2.17 |
| http/json-16kx64 | 1048576 | 8.9 | 178.4 ±2.4% | 800.7 ±6.2% | 4.49 |
| http/json-1m | 1048576 | 7.7 | 199.4 ±2.0% | 1137.7 ±5.3% | 5.71 |
| http/js-1kx1024 | 1048576 | 35.1 | 73.4 ±2.6% | 164.2 ±1.7% | 2.24 |
| http/js-16kx64 | 1048576 | 20.7 | 124.2 ±2.0% | 439.1 ±1.6% | 3.54 |
| http/js-1m | 1048576 | 14.0 | 169.8 ±2.2% | 877.8 ±0.7% | 5.17 |
| http/css-1kx1024 | 1048576 | 22.5 | 90.3 ±1.2% | 197.9 ±3.6% | 2.19 |
| http/css-16kx64 | 1048576 | 11.7 | 159.6 ±2.5% | 704.0 ±16.6% | 4.41 |
| http/css-1m | 1048576 | 2.4 | 301.9 ±13.7% | 5150.5 ±1.6% | 17.06 |
| shuffled/dickens-1m | 1048576 | 56.8 | 84.3 ±0.5% | 338.8 ±1.8% | 4.02 |

## The claims, each off against the fast path with all on

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | S1 word refill off | S4 chunk copies off | S5 window once off | unchecked loop off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 650.1 ±2.3% | 0.58 ±6.1% | 0.50 ±4.4% | 0.97 ±4.6% | 0.59 ±2.2% |
| silesia/mozilla | 51220480 | 27.5 | 396.5 ±5.5% | 0.69 ±1.4% | 0.66 ±3.1% | 0.99 ±2.2% | 0.73 ±2.4% |
| silesia/mr | 9970564 | 28.3 | 426.1 ±3.5% | 0.72 ±2.9% | 0.64 ±0.5% | 0.99 ±2.7% | 0.72 ±1.6% |
| silesia/nci | 33553445 | 4.8 | 1813.2 ±3.9% | 0.70 ±3.9% | 0.57 ±3.5% | 0.92 ±6.8% | 0.71 ±5.3% |
| silesia/ooffice | 6152192 | 40.3 | 262.1 ±3.7% | 0.71 ±4.5% | 0.65 ±5.5% | 0.99 ±5.9% | 0.72 ±3.6% |
| silesia/osdb | 10085684 | 28.0 | 558.0 ±2.9% | 0.70 ±4.2% | 0.67 ±2.7% | 0.98 ±3.0% | 0.71 ±2.9% |
| silesia/reymont | 6627202 | 20.2 | 903.4 ±3.4% | 0.60 ±3.2% | 0.49 ±2.2% | 0.97 ±4.2% | 0.60 ±1.8% |
| silesia/samba | 21606400 | 17.7 | 789.8 ±2.6% | 0.68 ±4.7% | 0.60 ±3.6% | 0.95 ±4.9% | 0.71 ±3.4% |
| silesia/sao | 7251944 | 63.3 | 263.5 ±5.1% | 0.73 ±4.2% | 0.73 ±3.1% | 1.01 ±1.6% | 0.74 ±2.5% |
| silesia/webster | 41458703 | 21.2 | 814.9 ±3.3% | 0.60 ±6.3% | 0.50 ±2.7% | 0.97 ±2.6% | 0.61 ±1.7% |
| silesia/x-ray | 8474240 | 55.3 | 215.1 ±5.8% | 0.70 ±7.0% | 0.74 ±3.6% | 0.99 ±1.7% | 0.73 ±6.2% |
| silesia/xml | 5345280 | 8.1 | 1564.1 ±2.2% | 0.68 ±3.4% | 0.54 ±2.9% | 0.96 ±4.5% | 0.68 ±6.2% |
| canterbury/alice29.txt | 152089 | 30.6 | 588.2 ±2.2% | 0.55 ±3.7% | 0.48 ±3.1% | 1.00 ±0.9% | 0.56 ±2.7% |
| canterbury/asyoulik.txt | 125179 | 34.1 | 507.2 ±4.5% | 0.55 ±4.2% | 0.48 ±8.4% | 0.98 ±7.1% | 0.54 ±1.6% |
| canterbury/cp.html | 24603 | 28.0 | 546.9 ±4.0% | 0.75 ±1.8% | 0.68 ±1.9% | 1.01 ±1.4% | 0.69 ±11.8% |
| canterbury/fields.c | 11150 | 24.4 | 610.4 ±2.4% | 0.67 ±3.2% | 0.65 ±4.8% | 0.98 ±5.6% | 0.63 ±3.9% |
| canterbury/grammar.lsp | 3721 | 30.2 | 414.1 ±1.8% | 0.77 ±2.9% | 0.73 ±2.3% | 1.00 ±0.7% | 0.71 ±2.7% |
| canterbury/kennedy.xls | 1029744 | 6.0 | 822.2 ±8.4% | 0.60 ±4.2% | 0.54 ±4.2% | 0.98 ±2.2% | 0.56 ±2.5% |
| canterbury/lcet10.txt | 426754 | 26.6 | 559.3 ±7.1% | 0.64 ±4.3% | 0.55 ±4.8% | 0.97 ±4.7% | 0.65 ±4.0% |
| canterbury/plrabn12.txt | 481861 | 33.9 | 462.9 ±5.9% | 0.64 ±6.5% | 0.56 ±5.4% | 0.99 ±7.1% | 0.66 ±3.9% |
| canterbury/ptt5 | 513216 | 8.0 | 1394.4 ±1.8% | 0.64 ±5.6% | 0.44 ±4.7% | 0.95 ±3.2% | 0.67 ±1.8% |
| canterbury/sum | 38240 | 26.5 | 498.3 ±8.5% | 0.71 ±4.8% | 0.67 ±14.0% | 1.01 ±3.2% | 0.66 ±3.4% |
| canterbury/xargs.1 | 4227 | 34.6 | 372.2 ±3.2% | 0.78 ±4.1% | 0.73 ±4.8% | 0.98 ±4.8% | 0.72 ±2.6% |
| canterbury-large/E.coli | 4638690 | 24.5 | 447.2 ±4.6% | 0.91 ±2.9% | 0.90 ±2.7% | 0.98 ±2.1% | 1.02 ±3.5% |
| canterbury-large/bible.txt | 4047392 | 22.0 | 854.3 ±3.8% | 0.60 ±5.6% | 0.48 ±2.7% | 0.98 ±2.0% | 0.59 ±3.3% |
| canterbury-large/world192.txt | 2473400 | 19.2 | 735.1 ±3.9% | 0.68 ±2.8% | 0.57 ±2.4% | 0.98 ±3.2% | 0.68 ±1.7% |
| http/html-1kx1024 | 1048576 | 30.3 | 186.9 ±3.2% | 0.82 ±3.4% | 0.82 ±14.1% | 0.99 ±33.1% | 0.84 ±28.5% |
| http/html-16kx64 | 1048576 | 16.8 | 541.9 ±1.7% | 0.75 ±6.2% | 0.67 ±3.7% | 0.98 ±4.1% | 0.76 ±2.5% |
| http/html-1m | 1048576 | 13.0 | 998.8 ±4.2% | 0.65 ±1.3% | 0.55 ±1.8% | 0.98 ±2.7% | 0.67 ±4.6% |
| http/json-1kx1024 | 1048576 | 18.2 | 221.4 ±2.9% | 0.86 ±2.6% | 0.84 ±2.6% | 0.99 ±3.7% | 0.85 ±4.2% |
| http/json-16kx64 | 1048576 | 8.9 | 834.4 ±1.4% | 0.69 ±2.1% | 0.65 ±5.1% | 0.98 ±4.4% | 0.71 ±4.5% |
| http/json-1m | 1048576 | 7.7 | 1174.3 ±11.1% | 0.65 ±2.1% | 0.58 ±6.3% | 0.96 ±2.0% | 0.65 ±5.1% |
| http/js-1kx1024 | 1048576 | 35.1 | 172.0 ±1.5% | 0.81 ±3.1% | 0.79 ±3.0% | 0.99 ±1.7% | 0.83 ±2.5% |
| http/js-16kx64 | 1048576 | 20.7 | 462.3 ±2.2% | 0.73 ±1.9% | 0.65 ±3.7% | 0.99 ±2.1% | 0.75 ±1.5% |
| http/js-1m | 1048576 | 14.0 | 917.4 ±2.0% | 0.64 ±1.3% | 0.54 ±2.7% | 0.98 ±2.8% | 0.67 ±4.6% |
| http/css-1kx1024 | 1048576 | 22.5 | 206.9 ±2.6% | 0.84 ±3.2% | 0.80 ±6.4% | 0.99 ±4.3% | 0.84 ±4.5% |
| http/css-16kx64 | 1048576 | 11.7 | 729.7 ±4.5% | 0.70 ±5.0% | 0.60 ±4.0% | 0.96 ±3.0% | 0.71 ±5.3% |
| http/css-1m | 1048576 | 2.4 | 5414.1 ±3.9% | 0.69 ±9.5% | 0.33 ±5.3% | 0.87 ±2.9% | 0.58 ±2.0% |
| shuffled/dickens-1m | 1048576 | 56.8 | 359.8 ±4.8% | 0.83 ±4.8% | 0.90 ±4.3% | 1.01 ±4.0% | 0.91 ±4.5% |

## Encoding speed, level 1 at WBITS 18

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Google q1, MB/s | stdx 1, MB/s | stdx 1 checked, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 199.6 ± 3.7% | 148.2 ± 2.2% | 151.4 ± 3.7% | 0.74 |
| silesia/mozilla | 51220480 | 302.5 ± 1.2% | 251.6 ± 0.8% | 253.5 ± 0.8% | 0.83 |
| silesia/mr | 9970564 | 292.8 ± 2.8% | 229.6 ± 2.1% | 230.7 ± 1.1% | 0.78 |
| silesia/nci | 33553445 | 685.5 ± 0.5% | 485.3 ± 0.9% | 482.4 ± 0.5% | 0.71 |
| silesia/ooffice | 6152192 | 243.4 ± 0.5% | 189.2 ± 1.3% | 189.2 ± 1.3% | 0.78 |
| silesia/osdb | 10085684 | 328.8 ± 0.9% | 276.4 ± 1.1% | 278.3 ± 0.8% | 0.84 |
| silesia/reymont | 6627202 | 233.2 ± 1.3% | 202.1 ± 0.5% | 200.5 ± 1.0% | 0.87 |
| silesia/samba | 21606400 | 382.9 ± 1.3% | 301.3 ± 0.2% | 303.3 ± 0.4% | 0.79 |
| silesia/sao | 7251944 | 221.0 ± 4.0% | 177.5 ± 3.6% | 178.8 ± 5.9% | 0.80 |
| silesia/webster | 41458703 | 235.9 ± 3.5% | 178.9 ± 2.3% | 179.3 ± 6.1% | 0.76 |
| silesia/x-ray | 8474240 | 299.6 ± 2.9% | 243.1 ± 1.5% | 241.9 ± 2.0% | 0.81 |
| silesia/xml | 5345280 | 482.4 ± 3.2% | 372.4 ± 2.1% | 369.1 ± 7.1% | 0.77 |
| canterbury/alice29.txt | 152089 | 208.4 ± 5.6% | 148.6 ± 3.0% | 148.0 ± 3.4% | 0.71 |
| canterbury/asyoulik.txt | 125179 | 210.3 ± 1.7% | 133.8 ± 3.6% | 135.1 ± 1.5% | 0.64 |
| canterbury/cp.html | 24603 | 311.3 ± 1.8% | 366.8 ± 2.9% | 365.4 ± 2.2% | 1.18 |
| canterbury/fields.c | 11150 | 291.0 ± 2.2% | 333.9 ± 2.6% | 337.1 ± 1.8% | 1.15 |
| canterbury/grammar.lsp | 3721 | 232.9 ± 1.3% | 236.4 ± 1.5% | 234.5 ± 4.3% | 1.02 |
| canterbury/kennedy.xls | 1029744 | 333.5 ± 2.7% | 385.5 ± 2.3% | 384.3 ± 3.2% | 1.16 |
| canterbury/lcet10.txt | 426754 | 214.7 ± 2.4% | 162.3 ± 2.9% | 161.6 ± 7.3% | 0.76 |
| canterbury/plrabn12.txt | 481861 | 181.9 ± 2.2% | 130.1 ± 3.3% | 128.4 ± 7.0% | 0.72 |
| canterbury/ptt5 | 513216 | 703.8 ± 4.4% | 413.5 ± 6.5% | 410.7 ± 7.1% | 0.59 |
| canterbury/sum | 38240 | 318.1 ± 7.0% | 349.3 ± 8.9% | 352.0 ± 8.0% | 1.10 |
| canterbury/xargs.1 | 4227 | 213.2 ± 2.0% | 223.8 ± 4.6% | 222.6 ± 11.7% | 1.05 |
| canterbury-large/E.coli | 4638690 | 232.2 ± 1.6% | 516.8 ± 2.9% | 528.2 ± 1.9% | 2.23 |
| canterbury-large/bible.txt | 4047392 | 227.1 ± 3.1% | 179.4 ± 2.2% | 178.5 ± 2.0% | 0.79 |
| canterbury-large/world192.txt | 2473400 | 260.0 ± 2.8% | 201.8 ± 2.3% | 203.0 ± 1.0% | 0.78 |
| http/html-1kx1024 | 1048576 | 91.1 ± 2.8% | 103.4 ± 4.7% | 104.8 ± 4.0% | 1.14 |
| http/html-16kx64 | 1048576 | 286.0 ± 2.7% | 237.5 ± 1.4% | 235.1 ± 3.0% | 0.83 |
| http/html-1m | 1048576 | 380.5 ± 3.4% | 280.8 ± 2.7% | 285.0 ± 3.2% | 0.74 |
| http/json-1kx1024 | 1048576 | 118.5 ± 2.5% | 137.7 ± 2.3% | 139.7 ± 5.3% | 1.16 |
| http/json-16kx64 | 1048576 | 424.1 ± 2.6% | 401.0 ± 1.8% | 397.5 ± 2.3% | 0.95 |
| http/json-1m | 1048576 | 558.1 ± 3.1% | 416.3 ± 1.6% | 425.6 ± 4.1% | 0.75 |
| http/js-1kx1024 | 1048576 | 81.4 ± 2.6% | 91.8 ± 2.4% | 91.3 ± 2.0% | 1.13 |
| http/js-16kx64 | 1048576 | 246.2 ± 2.4% | 200.5 ± 1.6% | 199.7 ± 3.1% | 0.81 |
| http/js-1m | 1048576 | 355.4 ± 5.3% | 269.2 ± 2.2% | 269.0 ± 1.3% | 0.76 |
| http/css-1kx1024 | 1048576 | 105.1 ± 1.8% | 121.7 ± 2.4% | 122.4 ± 2.9% | 1.16 |
| http/css-16kx64 | 1048576 | 361.6 ± 2.7% | 322.6 ± 4.9% | 319.9 ± 2.3% | 0.89 |
| http/css-1m | 1048576 | 558.7 ± 3.5% | 495.5 ± 2.5% | 490.8 ± 2.5% | 0.89 |
| shuffled/dickens-1m | 1048576 | 343.3 ± 3.5% | 699.6 ± 3.8% | 676.4 ± 3.4% | 2.04 |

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
| silesia/dickens | 10192446 | 36.0 ± 5.7% | 45.9 ± 2.3% | 1.27 |
| silesia/mozilla | 51220480 | 54.8 ± 4.7% | 55.0 ± 2.7% | 1.00 |
| silesia/mr | 9970564 | 42.5 ± 5.7% | 54.5 ± 3.3% | 1.28 |
| silesia/nci | 33553445 | 112.4 ± 14.8% | 113.8 ± 6.5% | 1.01 |
| silesia/ooffice | 6152192 | 44.6 ± 3.7% | 47.8 ± 5.7% | 1.07 |
| silesia/osdb | 10085684 | 63.0 ± 2.0% | 74.7 ± 2.7% | 1.19 |
| silesia/reymont | 6627202 | 46.1 ± 4.5% | 53.4 ± 4.2% | 1.16 |
| silesia/samba | 21606400 | 74.8 ± 5.3% | 78.4 ± 4.4% | 1.05 |
| silesia/sao | 7251944 | 37.6 ± 3.9% | 43.8 ± 4.4% | 1.17 |
| silesia/webster | 41458703 | 49.3 ± 6.4% | 57.2 ± 1.9% | 1.16 |
| silesia/x-ray | 8474240 | 41.3 ± 3.3% | 43.7 ± 2.6% | 1.06 |
| silesia/xml | 5345280 | 105.4 ± 3.4% | 112.9 ± 2.2% | 1.07 |
| canterbury/alice29.txt | 152089 | 42.9 ± 2.6% | 51.6 ± 3.1% | 1.20 |
| canterbury/asyoulik.txt | 125179 | 41.0 ± 6.4% | 45.7 ± 1.5% | 1.12 |
| canterbury/cp.html | 24603 | 60.8 ± 3.3% | 83.7 ± 9.0% | 1.38 |
| canterbury/fields.c | 11150 | 81.1 ± 2.8% | 98.1 ± 3.5% | 1.21 |
| canterbury/grammar.lsp | 3721 | 62.7 ± 1.0% | 85.0 ± 2.0% | 1.36 |
| canterbury/kennedy.xls | 1029744 | 77.2 ± 2.3% | 63.7 ± 2.1% | 0.83 |
| canterbury/lcet10.txt | 426754 | 46.0 ± 4.5% | 53.6 ± 2.0% | 1.17 |
| canterbury/plrabn12.txt | 481861 | 38.4 ± 2.2% | 43.7 ± 3.4% | 1.14 |
| canterbury/ptt5 | 513216 | 117.0 ± 3.6% | 113.8 ± 3.7% | 0.97 |
| canterbury/sum | 38240 | 50.7 ± 1.8% | 59.8 ± 2.7% | 1.18 |
| canterbury/xargs.1 | 4227 | 61.6 ± 3.3% | 82.0 ± 1.4% | 1.33 |
| canterbury-large/E.coli | 4638690 | 36.3 ± 2.9% | 115.3 ± 2.2% | 3.17 |
| canterbury-large/bible.txt | 4047392 | 46.6 ± 7.7% | 56.3 ± 5.0% | 1.21 |
| canterbury-large/world192.txt | 2473400 | 56.3 ± 6.0% | 68.4 ± 3.5% | 1.21 |
| http/html-1kx1024 | 1048576 | 27.3 ± 5.8% | 47.1 ± 2.2% | 1.73 |
| http/html-16kx64 | 1048576 | 66.7 ± 5.5% | 83.0 ± 3.2% | 1.25 |
| http/html-1m | 1048576 | 75.2 ± 3.2% | 90.5 ± 6.7% | 1.20 |
| http/json-1kx1024 | 1048576 | 38.8 ± 3.4% | 62.7 ± 3.5% | 1.61 |
| http/json-16kx64 | 1048576 | 91.1 ± 3.8% | 93.0 ± 3.7% | 1.02 |
| http/json-1m | 1048576 | 84.5 ± 7.3% | 84.5 ± 3.5% | 1.00 |
| http/js-1kx1024 | 1048576 | 24.6 ± 3.6% | 42.0 ± 1.8% | 1.71 |
| http/js-16kx64 | 1048576 | 56.0 ± 2.4% | 72.1 ± 4.0% | 1.29 |
| http/js-1m | 1048576 | 64.5 ± 8.9% | 84.6 ± 4.4% | 1.31 |
| http/css-1kx1024 | 1048576 | 36.0 ± 7.1% | 60.1 ± 26.0% | 1.67 |
| http/css-16kx64 | 1048576 | 89.5 ± 1.4% | 107.1 ± 2.1% | 1.20 |
| http/css-1m | 1048576 | 266.7 ± 4.5% | 253.7 ± 1.6% | 0.95 |
| shuffled/dickens-1m | 1048576 | 44.6 ± 3.4% | 99.1 ± 3.1% | 2.22 |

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
| silesia/dickens | 10192446 | 1 | 22 | 176.8 ± 5.7% | 2.522 |
| silesia/mozilla | 51220480 | 1 | 22 | 273.2 ± 0.8% | 2.516 |
| silesia/mr | 9970564 | 1 | 22 | 249.1 ± 0.8% | 2.658 |
| silesia/nci | 33553445 | 1 | 22 | 674.9 ± 1.4% | 9.472 |
| silesia/ooffice | 6152192 | 1 | 22 | 218.9 ± 4.3% | 1.770 |
| silesia/osdb | 10085684 | 1 | 22 | 290.7 ± 5.3% | 2.731 |
| silesia/reymont | 6627202 | 1 | 22 | 221.9 ± 4.4% | 3.052 |
| silesia/samba | 21606400 | 1 | 22 | 344.4 ± 2.5% | 3.880 |
| silesia/sao | 7251944 | 1 | 22 | 187.3 ± 2.7% | 1.226 |
| silesia/webster | 41458703 | 1 | 22 | 219.1 ± 4.3% | 3.080 |
| silesia/x-ray | 8474240 | 1 | 22 | 242.7 ± 6.5% | 1.267 |
| silesia/xml | 5345280 | 1 | 22 | 503.2 ± 4.5% | 6.994 |
| canterbury/alice29.txt | 152089 | 1 | 22 | 213.6 ± 3.9% | 2.523 |
| canterbury/asyoulik.txt | 125179 | 1 | 22 | 211.8 ± 6.3% | 2.344 |
| canterbury/cp.html | 24603 | 1 | 22 | 312.4 ± 4.2% | 2.682 |
| canterbury/fields.c | 11150 | 1 | 22 | 294.1 ± 2.7% | 2.965 |
| canterbury/grammar.lsp | 3721 | 1 | 22 | 236.4 ± 1.5% | 2.665 |
| canterbury/kennedy.xls | 1029744 | 1 | 22 | 328.4 ± 3.6% | 6.009 |
| canterbury/lcet10.txt | 426754 | 1 | 22 | 211.1 ± 3.4% | 2.755 |
| canterbury/plrabn12.txt | 481861 | 1 | 22 | 176.5 ± 3.0% | 2.338 |
| canterbury/ptt5 | 513216 | 1 | 22 | 707.3 ± 4.5% | 8.698 |
| canterbury/sum | 38240 | 1 | 22 | 333.4 ± 2.6% | 2.673 |
| canterbury/xargs.1 | 4227 | 1 | 22 | 223.1 ± 2.1% | 2.178 |
| canterbury-large/E.coli | 4638690 | 1 | 22 | 246.7 ± 4.5% | 3.283 |
| canterbury-large/bible.txt | 4047392 | 1 | 22 | 228.4 ± 5.1% | 3.128 |
| canterbury-large/world192.txt | 2473400 | 1 | 22 | 244.1 ± 1.2% | 3.264 |
| http/html-1kx1024 | 1048576 | 1 | 22 | 93.3 ± 3.3% | 2.436 |
| http/html-16kx64 | 1048576 | 1 | 22 | 290.6 ± 1.6% | 4.129 |
| http/html-1m | 1048576 | 1 | 22 | 382.2 ± 1.9% | 5.112 |
| http/json-1kx1024 | 1048576 | 1 | 22 | 117.3 ± 2.6% | 4.117 |
| http/json-16kx64 | 1048576 | 1 | 22 | 418.0 ± 1.1% | 6.727 |
| http/json-1m | 1048576 | 1 | 22 | 562.9 ± 4.6% | 7.629 |
| http/js-1kx1024 | 1048576 | 1 | 22 | 84.4 ± 5.3% | 2.143 |
| http/js-16kx64 | 1048576 | 1 | 22 | 248.9 ± 1.2% | 3.416 |
| http/js-1m | 1048576 | 1 | 22 | 355.9 ± 2.5% | 4.651 |
| http/css-1kx1024 | 1048576 | 1 | 22 | 105.1 ± 8.2% | 3.229 |
| http/css-16kx64 | 1048576 | 1 | 22 | 369.3 ± 2.1% | 5.368 |
| http/css-1m | 1048576 | 1 | 22 | 709.5 ± 2.7% | 9.626 |
| shuffled/dickens-1m | 1048576 | 1 | 22 | 336.3 ± 4.2% | 1.760 |

## stdx built ReleaseFast against Google's brotli, quality 11, window 22 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Google, MB/s | stdx, MB/s | stdx / Google |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 28.0 | 506.0 ±1.6% | 673.6 ±4.8% | 1.33 |
| silesia/mozilla | 51220480 | 27.5 | 322.5 ±1.6% | 392.7 ±6.7% | 1.22 |
| silesia/mr | 9970564 | 28.3 | 328.3 ±0.9% | 442.5 ±3.5% | 1.35 |
| silesia/nci | 33553445 | 4.8 | 1551.9 ±2.5% | 1866.8 ±6.8% | 1.20 |
| silesia/ooffice | 6152192 | 40.3 | 232.9 ±3.8% | 271.6 ±4.9% | 1.17 |
| silesia/osdb | 10085684 | 28.0 | 421.2 ±1.5% | 586.2 ±5.2% | 1.39 |
| silesia/reymont | 6627202 | 20.2 | 715.0 ±1.3% | 949.3 ±7.9% | 1.33 |
| silesia/samba | 21606400 | 17.7 | 635.1 ±1.0% | 804.6 ±2.1% | 1.27 |
| silesia/sao | 7251944 | 63.3 | 200.4 ±4.1% | 281.3 ±5.0% | 1.40 |
| silesia/webster | 41458703 | 21.2 | 625.5 ±0.8% | 807.3 ±3.4% | 1.29 |
| silesia/x-ray | 8474240 | 55.3 | 183.7 ±3.3% | 224.0 ±4.8% | 1.22 |
| silesia/xml | 5345280 | 8.1 | 1297.4 ±1.1% | 1646.1 ±1.5% | 1.27 |
| canterbury/alice29.txt | 152089 | 30.6 | 431.4 ±1.1% | 564.0 ±0.7% | 1.31 |
| canterbury/asyoulik.txt | 125179 | 34.1 | 364.5 ±0.4% | 545.5 ±2.3% | 1.50 |
| canterbury/cp.html | 24603 | 28.0 | 486.8 ±0.1% | 583.8 ±0.2% | 1.20 |
| canterbury/fields.c | 11150 | 24.4 | 561.5 ±0.2% | 651.8 ±0.7% | 1.16 |
| canterbury/grammar.lsp | 3721 | 30.2 | 381.9 ±0.7% | 454.4 ±0.9% | 1.19 |
| canterbury/kennedy.xls | 1029744 | 6.0 | 711.9 ±0.8% | 851.3 ±2.0% | 1.20 |
| canterbury/lcet10.txt | 426754 | 26.6 | 435.3 ±4.6% | 590.0 ±1.0% | 1.36 |
| canterbury/plrabn12.txt | 481861 | 33.9 | 379.4 ±2.8% | 474.1 ±0.8% | 1.25 |
| canterbury/ptt5 | 513216 | 8.0 | 758.0 ±6.9% | 1278.3 ±6.8% | 1.69 |
| canterbury/sum | 38240 | 26.5 | 385.9 ±2.1% | 481.3 ±2.7% | 1.25 |
| canterbury/xargs.1 | 4227 | 34.6 | 330.9 ±1.6% | 356.0 ±2.0% | 1.08 |
| canterbury-large/E.coli | 4638690 | 24.5 | 400.1 ±2.2% | 436.2 ±1.5% | 1.09 |
| canterbury-large/bible.txt | 4047392 | 22.0 | 653.4 ±1.2% | 848.6 ±4.6% | 1.30 |
| canterbury-large/world192.txt | 2473400 | 19.2 | 599.4 ±3.5% | 748.8 ±3.7% | 1.25 |
| http/html-1kx1024 | 1048576 | 30.3 | 176.2 ±2.1% | 194.9 ±5.5% | 1.11 |
| http/html-16kx64 | 1048576 | 16.8 | 464.5 ±4.3% | 555.8 ±1.3% | 1.20 |
| http/html-1m | 1048576 | 13.0 | 799.1 ±2.5% | 1006.7 ±1.4% | 1.26 |
| http/json-1kx1024 | 1048576 | 18.2 | 232.0 ±2.6% | 228.4 ±3.2% | 0.98 |
| http/json-16kx64 | 1048576 | 8.9 | 724.0 ±1.2% | 840.8 ±2.6% | 1.16 |
| http/json-1m | 1048576 | 7.7 | 949.0 ±1.4% | 1156.4 ±1.3% | 1.22 |
| http/js-1kx1024 | 1048576 | 35.1 | 156.1 ±1.3% | 174.7 ±2.7% | 1.12 |
| http/js-16kx64 | 1048576 | 20.7 | 384.7 ±2.8% | 461.8 ±3.6% | 1.20 |
| http/js-1m | 1048576 | 14.0 | 751.3 ±1.5% | 923.6 ±6.6% | 1.23 |
| http/css-1kx1024 | 1048576 | 22.5 | 207.9 ±1.6% | 215.2 ±0.6% | 1.03 |
| http/css-16kx64 | 1048576 | 11.7 | 637.0 ±2.9% | 744.4 ±4.1% | 1.17 |
| http/css-1m | 1048576 | 2.4 | 1476.4 ±19.6% | 5420.2 ±3.9% | 3.67 |
| shuffled/dickens-1m | 1048576 | 56.8 | 306.5 ±1.5% | 350.7 ±2.9% | 1.14 |
