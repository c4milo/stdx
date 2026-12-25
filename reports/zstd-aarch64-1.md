# bench-zstd

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
| libzstd | 1.5.7 |

## Decoding, libzstd level 3

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 1294.3 ±0.3% | 1230.3 ±0.6% | 0.95 |
| silesia/mozilla | 51220480 | 35.6 | 1336.9 ±0.3% | 1373.9 ±1.6% | 1.03 |
| silesia/mr | 9970564 | 35.6 | 1375.3 ±0.2% | 1368.4 ±0.6% | 0.99 |
| silesia/nci | 33553445 | 8.4 | 2546.8 ±0.5% | 2555.7 ±1.2% | 1.00 |
| silesia/ooffice | 6152192 | 50.8 | 1116.1 ±0.5% | 1207.4 ±0.4% | 1.08 |
| silesia/osdb | 10085684 | 34.7 | 1759.7 ±0.1% | 1722.9 ±0.6% | 0.98 |
| silesia/reymont | 6627202 | 29.2 | 1488.6 ±0.2% | 1417.3 ±0.2% | 0.95 |
| silesia/samba | 21606400 | 22.9 | 1991.6 ±1.3% | 1924.0 ±2.5% | 0.97 |
| silesia/sao | 7251944 | 76.2 | 993.4 ±0.3% | 1117.4 ±0.2% | 1.12 |
| silesia/webster | 41458703 | 29.2 | 1470.2 ±0.5% | 1373.2 ±2.2% | 0.93 |
| silesia/x-ray | 8474240 | 71.8 | 953.8 ±0.2% | 1084.7 ±0.6% | 1.14 |
| silesia/xml | 5345280 | 11.9 | 2484.1 ±1.0% | 2503.7 ±4.0% | 1.01 |
| canterbury/alice29.txt | 152089 | 37.5 | 1149.5 ±0.1% | 1108.0 ±0.1% | 0.96 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1278.5 ±0.1% | 1222.6 ±0.1% | 0.96 |
| canterbury/cp.html | 24603 | 34.4 | 1469.5 ±0.2% | 1466.0 ±0.2% | 1.00 |
| canterbury/fields.c | 11150 | 30.3 | 1292.0 ±0.2% | 1253.6 ±0.1% | 0.97 |
| canterbury/grammar.lsp | 3721 | 34.8 | 954.9 ±0.4% | 942.2 ±0.2% | 0.99 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1524.9 ±0.2% | 1498.7 ±0.6% | 0.98 |
| canterbury/lcet10.txt | 426754 | 33.0 | 1413.9 ±0.1% | 1371.2 ±0.1% | 0.97 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1221.3 ±0.0% | 1176.7 ±0.2% | 0.96 |
| canterbury/ptt5 | 513216 | 10.6 | 2975.4 ±1.4% | 3200.6 ±0.3% | 1.08 |
| canterbury/sum | 38240 | 35.0 | 1481.3 ±0.2% | 1499.8 ±0.3% | 1.01 |
| canterbury/xargs.1 | 4227 | 42.7 | 940.5 ±0.5% | 906.1 ±0.2% | 0.96 |
| canterbury-large/E.coli | 4638690 | 30.0 | 1351.9 ±0.5% | 1281.4 ±0.3% | 0.95 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1486.2 ±0.2% | 1409.1 ±0.5% | 0.95 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1670.8 ±0.5% | 1639.4 ±0.2% | 0.98 |
| http/html-1kx1024 | 1048576 | 39.3 | 528.1 ±0.2% | 524.3 ±0.1% | 0.99 |
| http/html-16kx64 | 1048576 | 21.9 | 1469.9 ±1.6% | 1473.8 ±2.2% | 1.00 |
| http/html-1m | 1048576 | 17.7 | 2004.9 ±1.7% | 2002.5 ±2.2% | 1.00 |
| http/json-1kx1024 | 1048576 | 21.9 | 606.4 ±0.0% | 627.2 ±0.2% | 1.03 |
| http/json-16kx64 | 1048576 | 12.6 | 1917.3 ±0.6% | 2087.1 ±0.6% | 1.09 |
| http/json-1m | 1048576 | 12.2 | 2294.4 ±4.2% | 2701.2 ±0.5% | 1.18 |
| http/js-1kx1024 | 1048576 | 44.5 | 466.2 ±0.1% | 434.7 ±0.2% | 0.93 |
| http/js-16kx64 | 1048576 | 26.0 | 1345.2 ±1.6% | 1308.3 ±2.0% | 0.97 |
| http/js-1m | 1048576 | 19.0 | 1979.3 ±1.1% | 1984.4 ±2.6% | 1.00 |
| http/css-1kx1024 | 1048576 | 29.5 | 563.7 ±0.1% | 569.0 ±0.1% | 1.01 |
| http/css-16kx64 | 1048576 | 15.9 | 1860.5 ±0.3% | 1813.1 ±0.4% | 0.97 |
| http/css-1m | 1048576 | 3.6 | 5891.3 ±0.5% | 5751.5 ±0.4% | 0.98 |
| shuffled/dickens-1m | 1048576 | 58.8 | 1380.0 ±0.5% | 1596.1 ±0.3% | 1.16 |

## stdx's fast paths against its checked path, libzstd level 3

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 327.7 ±0.2% | 1222.4 ±0.4% | 3.73 |
| silesia/mozilla | 51220480 | 35.6 | 326.8 ±0.4% | 1416.5 ±1.8% | 4.33 |
| silesia/mr | 9970564 | 35.6 | 310.0 ±0.9% | 1365.4 ±1.1% | 4.40 |
| silesia/nci | 33553445 | 8.4 | 879.8 ±0.5% | 2602.7 ±2.2% | 2.96 |
| silesia/ooffice | 6152192 | 50.8 | 221.7 ±0.5% | 1209.9 ±0.1% | 5.46 |
| silesia/osdb | 10085684 | 34.7 | 365.0 ±0.4% | 1729.8 ±0.1% | 4.74 |
| silesia/reymont | 6627202 | 29.2 | 402.7 ±0.2% | 1417.2 ±0.3% | 3.52 |
| silesia/samba | 21606400 | 22.9 | 565.5 ±1.0% | 1908.3 ±2.8% | 3.37 |
| silesia/sao | 7251944 | 76.2 | 181.9 ±0.1% | 1120.5 ±0.2% | 6.16 |
| silesia/webster | 41458703 | 29.2 | 380.4 ±0.4% | 1372.7 ±1.1% | 3.61 |
| silesia/x-ray | 8474240 | 71.8 | 170.4 ±0.3% | 1077.4 ±0.3% | 6.32 |
| silesia/xml | 5345280 | 11.9 | 763.8 ±0.1% | 2556.1 ±0.7% | 3.35 |
| canterbury/alice29.txt | 152089 | 37.5 | 287.4 ±0.4% | 1100.2 ±0.1% | 3.83 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 254.0 ±0.5% | 1233.7 ±0.1% | 4.86 |
| canterbury/cp.html | 24603 | 34.4 | 314.4 ±0.3% | 1451.0 ±0.1% | 4.62 |
| canterbury/fields.c | 11150 | 30.3 | 336.7 ±0.3% | 1250.1 ±0.1% | 3.71 |
| canterbury/grammar.lsp | 3721 | 34.8 | 273.3 ±0.3% | 942.7 ±0.2% | 3.45 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 385.0 ±0.1% | 1496.9 ±0.1% | 3.89 |
| canterbury/lcet10.txt | 426754 | 33.0 | 334.1 ±0.2% | 1371.3 ±0.3% | 4.10 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 275.5 ±0.2% | 1177.2 ±0.3% | 4.27 |
| canterbury/ptt5 | 513216 | 10.6 | 544.3 ±0.9% | 3216.4 ±0.4% | 5.91 |
| canterbury/sum | 38240 | 35.0 | 306.3 ±0.4% | 1490.6 ±0.1% | 4.87 |
| canterbury/xargs.1 | 4227 | 42.7 | 227.5 ±2.9% | 907.1 ±0.2% | 3.99 |
| canterbury-large/E.coli | 4638690 | 30.0 | 360.0 ±0.2% | 1291.8 ±0.3% | 3.59 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 409.1 ±0.1% | 1400.8 ±0.1% | 3.42 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 424.0 ±6.7% | 1669.6 ±10.7% | 3.94 |
| http/html-1kx1024 | 1048576 | 39.3 | 212.8 ±0.2% | 527.5 ±0.3% | 2.48 |
| http/html-16kx64 | 1048576 | 21.9 | 395.3 ±0.2% | 1491.9 ±0.9% | 3.77 |
| http/html-1m | 1048576 | 17.7 | 563.8 ±0.3% | 2038.9 ±0.7% | 3.62 |
| http/json-1kx1024 | 1048576 | 21.9 | 327.8 ±0.1% | 629.9 ±0.1% | 1.92 |
| http/json-16kx64 | 1048576 | 12.6 | 556.1 ±0.3% | 2099.4 ±1.5% | 3.78 |
| http/json-1m | 1048576 | 12.2 | 639.3 ±0.3% | 2712.3 ±0.7% | 4.24 |
| http/js-1kx1024 | 1048576 | 44.5 | 180.1 ±0.2% | 436.0 ±0.3% | 2.42 |
| http/js-16kx64 | 1048576 | 26.0 | 341.3 ±0.2% | 1338.9 ±1.0% | 3.92 |
| http/js-1m | 1048576 | 19.0 | 537.1 ±0.2% | 1991.4 ±0.9% | 3.71 |
| http/css-1kx1024 | 1048576 | 29.5 | 276.2 ±0.2% | 572.4 ±0.2% | 2.07 |
| http/css-16kx64 | 1048576 | 15.9 | 512.5 ±0.2% | 1827.2 ±0.9% | 3.57 |
| http/css-1m | 1048576 | 3.6 | 2167.5 ±0.6% | 5797.5 ±0.8% | 2.67 |
| shuffled/dickens-1m | 1048576 | 58.8 | 162.9 ±0.1% | 1589.5 ±0.6% | 9.76 |

## Decision 14's claims, each off against the fast paths with all on, libzstd level 3

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | Z1 interleaved streams off | Z2 pairs off | Z4 chunk copies off | Z5 block in input off | Z6 window once off |
|---|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 1236.8 ±0.7% | 0.91 ±0.7% | 1.00 ±0.5% | 0.60 ±0.2% | 0.98 ±0.5% | 0.44 ±0.7% |
| silesia/mozilla | 51220480 | 35.6 | 1412.7 ±0.8% | 0.67 ±0.6% | 1.01 ±2.0% | 0.62 ±0.3% | 0.98 ±1.2% | 0.49 ±0.7% |
| silesia/mr | 9970564 | 35.6 | 1369.6 ±0.2% | 0.77 ±0.4% | 1.00 ±0.4% | 0.59 ±0.4% | 0.99 ±0.2% | 0.46 ±0.4% |
| silesia/nci | 33553445 | 8.4 | 2644.2 ±1.4% | 0.94 ±2.4% | 1.01 ±1.4% | 0.64 ±0.8% | 1.00 ±1.1% | 0.48 ±1.2% |
| silesia/ooffice | 6152192 | 50.8 | 1212.9 ±0.1% | 0.55 ±0.4% | 1.00 ±0.1% | 0.58 ±0.3% | 0.99 ±0.4% | 0.50 ±0.2% |
| silesia/osdb | 10085684 | 34.7 | 1750.8 ±0.6% | 0.59 ±0.1% | 1.00 ±0.4% | 0.70 ±0.4% | 0.99 ±0.4% | 0.50 ±0.5% |
| silesia/reymont | 6627202 | 29.2 | 1436.1 ±0.4% | 0.93 ±0.2% | 1.00 ±0.1% | 0.61 ±0.5% | 0.99 ±0.1% | 0.45 ±0.3% |
| silesia/samba | 21606400 | 22.9 | 1952.7 ±0.7% | 0.90 ±0.2% | 1.02 ±1.1% | 0.63 ±0.9% | 0.99 ±0.5% | 0.48 ±1.3% |
| silesia/sao | 7251944 | 76.2 | 1128.9 ±0.3% | 0.44 ±0.2% | 1.00 ±0.1% | 0.71 ±2.7% | 0.98 ±0.3% | 0.59 ±0.4% |
| silesia/webster | 41458703 | 29.2 | 1410.1 ±1.5% | 0.88 ±0.9% | 0.98 ±1.0% | 0.61 ±1.1% | 0.99 ±1.3% | 0.45 ±0.6% |
| silesia/x-ray | 8474240 | 71.8 | 1080.7 ±0.2% | 0.45 ±0.4% | 1.01 ±0.3% | 0.69 ±0.2% | 0.98 ±0.1% | 0.55 ±0.4% |
| silesia/xml | 5345280 | 11.9 | 2538.1 ±0.2% | 0.91 ±0.3% | 1.00 ±0.2% | 0.64 ±0.1% | 1.00 ±0.2% | 0.47 ±0.6% |
| canterbury/alice29.txt | 152089 | 37.5 | 1105.5 ±0.0% | 0.92 ±0.1% | 0.99 ±0.0% | 0.62 ±0.8% | 1.00 ±0.2% | 0.46 ±0.1% |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1236.9 ±0.1% | 0.82 ±0.0% | 0.97 ±0.2% | 0.60 ±1.1% | 0.98 ±0.1% | 0.46 ±0.1% |
| canterbury/cp.html | 24603 | 34.4 | 1469.5 ±0.3% | 0.57 ±0.1% | 1.00 ±0.5% | 0.74 ±0.3% | 0.99 ±0.3% | 0.58 ±0.3% |
| canterbury/fields.c | 11150 | 30.3 | 1248.2 ±0.3% | 0.78 ±0.1% | 1.00 ±0.1% | 0.70 ±0.3% | 0.99 ±0.0% | 0.52 ±0.2% |
| canterbury/grammar.lsp | 3721 | 34.8 | 948.8 ±0.3% | 0.74 ±0.2% | 1.00 ±0.1% | 0.74 ±0.1% | 0.99 ±0.1% | 0.58 ±0.1% |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1494.1 ±0.3% | 0.82 ±0.1% | 1.00 ±0.3% | 0.63 ±0.4% | 1.00 ±0.2% | 0.45 ±0.2% |
| canterbury/lcet10.txt | 426754 | 33.0 | 1377.2 ±0.4% | 0.87 ±0.1% | 0.99 ±0.1% | 0.59 ±0.6% | 0.99 ±0.4% | 0.45 ±0.2% |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1179.5 ±0.3% | 0.89 ±0.2% | 0.98 ±0.3% | 0.57 ±0.4% | 0.99 ±0.3% | 0.45 ±0.1% |
| canterbury/ptt5 | 513216 | 10.6 | 3207.4 ±0.4% | 0.74 ±0.1% | 0.98 ±0.7% | 0.57 ±1.3% | 0.99 ±0.4% | 0.45 ±0.5% |
| canterbury/sum | 38240 | 35.0 | 1492.1 ±0.1% | 0.56 ±0.2% | 1.00 ±0.1% | 0.73 ±0.2% | 0.99 ±0.4% | 0.56 ±0.2% |
| canterbury/xargs.1 | 4227 | 42.7 | 907.9 ±0.2% | 0.68 ±0.1% | 1.00 ±0.1% | 0.72 ±0.1% | 0.98 ±0.2% | 0.57 ±0.1% |
| canterbury-large/E.coli | 4638690 | 30.0 | 1294.7 ±0.3% | 0.98 ±0.2% | 1.00 ±0.2% | 0.61 ±0.4% | 0.99 ±0.1% | 0.42 ±2.9% |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1407.8 ±0.2% | 0.95 ±0.1% | 1.00 ±0.1% | 0.62 ±0.2% | 1.00 ±0.2% | 0.45 ±0.9% |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1681.0 ±0.3% | 0.86 ±0.6% | 1.00 ±0.4% | 0.60 ±0.2% | 1.00 ±0.3% | 0.45 ±0.4% |
| http/html-1kx1024 | 1048576 | 39.3 | 528.3 ±0.5% | 0.82 ±0.2% | 1.00 ±0.3% | 0.80 ±0.2% | 0.99 ±0.1% | 0.70 ±0.1% |
| http/html-16kx64 | 1048576 | 21.9 | 1491.5 ±0.2% | 0.79 ±0.2% | 1.02 ±0.1% | 0.64 ±0.3% | 0.99 ±1.0% | 0.51 ±0.2% |
| http/html-1m | 1048576 | 17.7 | 2011.5 ±0.3% | 0.93 ±1.2% | 1.02 ±1.8% | 0.61 ±0.3% | 0.99 ±0.2% | 0.44 ±0.2% |
| http/json-1kx1024 | 1048576 | 21.9 | 632.2 ±0.1% | 0.97 ±0.1% | 1.00 ±0.2% | 0.83 ±0.1% | 0.98 ±0.1% | 0.71 ±0.1% |
| http/json-16kx64 | 1048576 | 12.6 | 2123.2 ±1.1% | 0.79 ±0.3% | 1.01 ±0.3% | 0.61 ±0.2% | 0.99 ±0.7% | 0.48 ±0.2% |
| http/json-1m | 1048576 | 12.2 | 2709.4 ±0.4% | 0.83 ±0.2% | 1.00 ±0.4% | 0.55 ±0.4% | 0.99 ±0.2% | 0.40 ±0.2% |
| http/js-1kx1024 | 1048576 | 44.5 | 438.1 ±0.3% | 0.82 ±0.2% | 1.00 ±0.2% | 0.80 ±0.1% | 0.99 ±0.2% | 0.70 ±0.1% |
| http/js-16kx64 | 1048576 | 26.0 | 1346.5 ±1.0% | 0.77 ±0.6% | 1.01 ±0.5% | 0.62 ±0.1% | 0.99 ±0.5% | 0.50 ±0.1% |
| http/js-1m | 1048576 | 19.0 | 1972.8 ±0.5% | 0.90 ±0.7% | 1.02 ±1.3% | 0.60 ±0.6% | 0.99 ±2.7% | 0.44 ±0.1% |
| http/css-1kx1024 | 1048576 | 29.5 | 574.4 ±0.3% | 0.92 ±0.2% | 1.00 ±0.1% | 0.81 ±0.1% | 0.98 ±0.2% | 0.70 ±0.1% |
| http/css-16kx64 | 1048576 | 15.9 | 1829.5 ±0.4% | 0.84 ±0.2% | 1.01 ±0.6% | 0.67 ±0.2% | 0.99 ±0.1% | 0.50 ±0.1% |
| http/css-1m | 1048576 | 3.6 | 5773.5 ±1.0% | 0.93 ±0.2% | 1.00 ±0.8% | 0.73 ±0.9% | 0.99 ±0.4% | 0.51 ±0.4% |
| shuffled/dickens-1m | 1048576 | 58.8 | 1589.8 ±1.3% | 0.43 ±0.4% | 0.79 ±0.8% | 0.73 ±0.6% | 0.98 ±1.1% | 0.57 ±0.5% |

## Encoding speed

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Level | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 1 | 384.8 ± 0.4% | 164.1 ± 0.7% | 0.43 |
| silesia/dickens | 10192446 | 3 | 254.5 ± 0.3% | 155.0 ± 0.7% | 0.61 |
| silesia/mozilla | 51220480 | 1 | 571.6 ± 1.6% | 236.6 ± 0.7% | 0.41 |
| silesia/mozilla | 51220480 | 3 | 379.7 ± 0.4% | 201.7 ± 0.3% | 0.53 |
| silesia/mr | 9970564 | 1 | 520.8 ± 0.3% | 201.5 ± 0.2% | 0.39 |
| silesia/mr | 9970564 | 3 | 312.7 ± 0.7% | 176.0 ± 0.7% | 0.56 |
| silesia/nci | 33553445 | 1 | 1095.2 ± 0.9% | 531.6 ± 0.7% | 0.49 |
| silesia/nci | 33553445 | 3 | 970.8 ± 2.2% | 409.4 ± 1.2% | 0.42 |
| silesia/ooffice | 6152192 | 1 | 491.2 ± 0.4% | 187.4 ± 0.5% | 0.38 |
| silesia/ooffice | 6152192 | 3 | 289.2 ± 1.2% | 158.4 ± 0.2% | 0.55 |
| silesia/osdb | 10085684 | 1 | 570.5 ± 0.4% | 260.0 ± 0.6% | 0.46 |
| silesia/osdb | 10085684 | 3 | 395.4 ± 0.2% | 216.6 ± 0.2% | 0.55 |
| silesia/reymont | 6627202 | 1 | 379.6 ± 0.4% | 198.2 ± 0.3% | 0.52 |
| silesia/reymont | 6627202 | 3 | 314.0 ± 0.2% | 187.5 ± 0.4% | 0.60 |
| silesia/samba | 21606400 | 1 | 649.2 ± 0.6% | 297.2 ± 0.3% | 0.46 |
| silesia/samba | 21606400 | 3 | 487.0 ± 0.9% | 261.5 ± 0.4% | 0.54 |
| silesia/sao | 7251944 | 1 | 479.6 ± 0.2% | 173.5 ± 0.3% | 0.36 |
| silesia/sao | 7251944 | 3 | 235.7 ± 0.4% | 139.4 ± 0.5% | 0.59 |
| silesia/webster | 41458703 | 1 | 441.1 ± 0.4% | 195.1 ± 0.3% | 0.44 |
| silesia/webster | 41458703 | 3 | 295.6 ± 0.7% | 175.6 ± 0.4% | 0.59 |
| silesia/x-ray | 8474240 | 1 | 847.2 ± 0.7% | 186.3 ± 0.2% | 0.22 |
| silesia/x-ray | 8474240 | 3 | 225.3 ± 1.1% | 145.1 ± 0.8% | 0.64 |
| silesia/xml | 5345280 | 1 | 908.2 ± 0.2% | 392.3 ± 0.4% | 0.43 |
| silesia/xml | 5345280 | 3 | 779.3 ± 0.3% | 369.7 ± 0.6% | 0.47 |
| canterbury/alice29.txt | 152089 | 1 | 394.1 ± 5.8% | 178.0 ± 1.1% | 0.45 |
| canterbury/alice29.txt | 152089 | 3 | 275.0 ± 2.0% | 164.8 ± 0.2% | 0.60 |
| canterbury/asyoulik.txt | 125179 | 1 | 464.0 ± 5.1% | 171.0 ± 1.1% | 0.37 |
| canterbury/asyoulik.txt | 125179 | 3 | 284.1 ± 2.8% | 152.8 ± 1.2% | 0.54 |
| canterbury/cp.html | 24603 | 1 | 676.6 ± 0.1% | 310.4 ± 1.5% | 0.46 |
| canterbury/cp.html | 24603 | 3 | 503.7 ± 0.1% | 291.8 ± 0.5% | 0.58 |
| canterbury/fields.c | 11150 | 1 | 504.1 ± 0.1% | 274.7 ± 0.3% | 0.55 |
| canterbury/fields.c | 11150 | 3 | 470.6 ± 0.3% | 276.6 ± 0.2% | 0.59 |
| canterbury/grammar.lsp | 3721 | 1 | 440.6 ± 0.1% | 222.2 ± 0.1% | 0.50 |
| canterbury/grammar.lsp | 3721 | 3 | 395.0 ± 0.1% | 217.6 ± 0.2% | 0.55 |
| canterbury/kennedy.xls | 1029744 | 1 | 649.3 ± 0.1% | 292.6 ± 0.3% | 0.45 |
| canterbury/kennedy.xls | 1029744 | 3 | 633.4 ± 0.0% | 281.0 ± 0.4% | 0.44 |
| canterbury/lcet10.txt | 426754 | 1 | 394.0 ± 1.3% | 186.9 ± 0.2% | 0.47 |
| canterbury/lcet10.txt | 426754 | 3 | 302.1 ± 0.5% | 172.8 ± 0.1% | 0.57 |
| canterbury/plrabn12.txt | 481861 | 1 | 387.2 ± 1.0% | 159.3 ± 0.2% | 0.41 |
| canterbury/plrabn12.txt | 481861 | 3 | 246.7 ± 0.3% | 145.8 ± 0.5% | 0.59 |
| canterbury/ptt5 | 513216 | 1 | 1449.3 ± 1.3% | 550.0 ± 0.3% | 0.38 |
| canterbury/ptt5 | 513216 | 3 | 1155.3 ± 0.6% | 504.6 ± 0.3% | 0.44 |
| canterbury/sum | 38240 | 1 | 701.3 ± 0.1% | 293.1 ± 3.7% | 0.42 |
| canterbury/sum | 38240 | 3 | 542.7 ± 0.2% | 273.1 ± 2.1% | 0.50 |
| canterbury/xargs.1 | 4227 | 1 | 433.8 ± 0.1% | 222.2 ± 0.0% | 0.51 |
| canterbury/xargs.1 | 4227 | 3 | 361.3 ± 0.2% | 212.9 ± 0.1% | 0.59 |
| canterbury-large/E.coli | 4638690 | 1 | 354.8 ± 0.5% | 181.7 ± 0.8% | 0.51 |
| canterbury-large/E.coli | 4638690 | 3 | 330.8 ± 0.4% | 191.3 ± 0.5% | 0.58 |
| canterbury-large/bible.txt | 4047392 | 1 | 381.0 ± 2.0% | 197.8 ± 0.2% | 0.52 |
| canterbury-large/bible.txt | 4047392 | 3 | 312.4 ± 0.6% | 186.8 ± 0.5% | 0.60 |
| canterbury-large/world192.txt | 2473400 | 1 | 469.6 ± 0.2% | 212.7 ± 0.6% | 0.45 |
| canterbury-large/world192.txt | 2473400 | 3 | 361.2 ± 0.3% | 214.9 ± 0.4% | 0.59 |
| http/html-1kx1024 | 1048576 | 1 | 236.9 ± 0.1% | 113.6 ± 0.1% | 0.48 |
| http/html-1kx1024 | 1048576 | 3 | 214.7 ± 0.1% | 111.4 ± 0.0% | 0.52 |
| http/html-16kx64 | 1048576 | 1 | 492.8 ± 0.1% | 285.7 ± 0.3% | 0.58 |
| http/html-16kx64 | 1048576 | 3 | 451.9 ± 0.3% | 277.8 ± 0.4% | 0.61 |
| http/html-1m | 1048576 | 1 | 606.5 ± 0.5% | 312.8 ± 0.3% | 0.52 |
| http/html-1m | 1048576 | 3 | 536.2 ± 0.3% | 305.2 ± 0.3% | 0.57 |
| http/json-1kx1024 | 1048576 | 1 | 280.8 ± 0.1% | 136.8 ± 0.2% | 0.49 |
| http/json-1kx1024 | 1048576 | 3 | 275.0 ± 0.1% | 135.3 ± 0.1% | 0.49 |
| http/json-16kx64 | 1048576 | 1 | 842.7 ± 0.1% | 421.6 ± 0.3% | 0.50 |
| http/json-16kx64 | 1048576 | 3 | 785.9 ± 0.3% | 412.8 ± 0.1% | 0.53 |
| http/json-1m | 1048576 | 1 | 1000.9 ± 0.7% | 460.4 ± 0.2% | 0.46 |
| http/json-1m | 1048576 | 3 | 854.4 ± 0.4% | 433.7 ± 0.2% | 0.51 |
| http/js-1kx1024 | 1048576 | 1 | 217.9 ± 0.1% | 100.3 ± 0.2% | 0.46 |
| http/js-1kx1024 | 1048576 | 3 | 190.3 ± 0.1% | 99.6 ± 0.1% | 0.52 |
| http/js-16kx64 | 1048576 | 1 | 429.3 ± 0.3% | 242.8 ± 0.5% | 0.57 |
| http/js-16kx64 | 1048576 | 3 | 395.1 ± 0.4% | 240.7 ± 0.4% | 0.61 |
| http/js-1m | 1048576 | 1 | 577.4 ± 0.6% | 288.9 ± 0.2% | 0.50 |
| http/js-1m | 1048576 | 3 | 510.2 ± 0.1% | 287.3 ± 0.1% | 0.56 |
| http/css-1kx1024 | 1048576 | 1 | 261.9 ± 0.3% | 126.3 ± 0.1% | 0.48 |
| http/css-1kx1024 | 1048576 | 3 | 248.1 ± 0.1% | 125.1 ± 0.1% | 0.50 |
| http/css-16kx64 | 1048576 | 1 | 666.3 ± 0.1% | 336.0 ± 0.1% | 0.50 |
| http/css-16kx64 | 1048576 | 3 | 642.4 ± 0.2% | 340.7 ± 0.2% | 0.53 |
| http/css-1m | 1048576 | 1 | 3097.3 ± 1.8% | 1063.0 ± 0.6% | 0.34 |
| http/css-1m | 1048576 | 3 | 2642.5 ± 1.1% | 1190.3 ± 1.1% | 0.45 |
| shuffled/dickens-1m | 1048576 | 1 | 1181.9 ± 0.2% | 477.3 ± 0.9% | 0.40 |
| shuffled/dickens-1m | 1048576 | 3 | 261.9 ± 0.2% | 253.5 ± 0.2% | 0.97 |

## Encoding ratio

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Level | libzstd, ratio | stdx, ratio | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 1 | 2.392 | 2.513 | 1.051 |
| silesia/dickens | 10192446 | 3 | 2.782 | 2.770 | 0.996 |
| silesia/mozilla | 51220480 | 1 | 2.565 | 2.627 | 1.024 |
| silesia/mozilla | 51220480 | 3 | 2.810 | 2.718 | 0.967 |
| silesia/mr | 9970564 | 1 | 2.615 | 2.765 | 1.058 |
| silesia/mr | 9970564 | 3 | 2.811 | 2.793 | 0.994 |
| silesia/nci | 33553445 | 1 | 11.779 | 9.291 | 0.789 |
| silesia/nci | 33553445 | 3 | 11.840 | 10.252 | 0.866 |
| silesia/ooffice | 6152192 | 1 | 1.712 | 1.907 | 1.114 |
| silesia/ooffice | 6152192 | 3 | 1.968 | 1.947 | 0.990 |
| silesia/osdb | 10085684 | 1 | 2.704 | 2.824 | 1.045 |
| silesia/osdb | 10085684 | 3 | 2.880 | 2.869 | 0.996 |
| silesia/reymont | 6627202 | 1 | 3.084 | 2.989 | 0.969 |
| silesia/reymont | 6627202 | 3 | 3.420 | 3.397 | 0.993 |
| silesia/samba | 21606400 | 1 | 3.937 | 3.888 | 0.987 |
| silesia/samba | 21606400 | 3 | 4.360 | 4.237 | 0.972 |
| silesia/sao | 7251944 | 1 | 1.160 | 1.291 | 1.112 |
| silesia/sao | 7251944 | 3 | 1.312 | 1.304 | 0.994 |
| silesia/webster | 41458703 | 1 | 3.035 | 3.107 | 1.024 |
| silesia/webster | 41458703 | 3 | 3.427 | 3.406 | 0.994 |
| silesia/x-ray | 8474240 | 1 | 1.251 | 1.363 | 1.089 |
| silesia/x-ray | 8474240 | 3 | 1.393 | 1.363 | 0.979 |
| silesia/xml | 5345280 | 1 | 7.710 | 6.565 | 0.851 |
| silesia/xml | 5345280 | 3 | 8.414 | 7.806 | 0.928 |
| canterbury/alice29.txt | 152089 | 1 | 2.549 | 2.555 | 1.002 |
| canterbury/alice29.txt | 152089 | 3 | 2.670 | 2.713 | 1.016 |
| canterbury/asyoulik.txt | 125179 | 1 | 2.296 | 2.397 | 1.044 |
| canterbury/asyoulik.txt | 125179 | 3 | 2.487 | 2.488 | 1.000 |
| canterbury/cp.html | 24603 | 1 | 2.789 | 2.838 | 1.017 |
| canterbury/cp.html | 24603 | 3 | 2.907 | 2.905 | 1.000 |
| canterbury/fields.c | 11150 | 1 | 3.136 | 3.136 | 1.000 |
| canterbury/fields.c | 11150 | 3 | 3.299 | 3.277 | 0.993 |
| canterbury/grammar.lsp | 3721 | 1 | 2.783 | 2.769 | 0.995 |
| canterbury/grammar.lsp | 3721 | 3 | 2.882 | 2.845 | 0.987 |
| canterbury/kennedy.xls | 1029744 | 1 | 8.924 | 7.381 | 0.827 |
| canterbury/kennedy.xls | 1029744 | 3 | 9.208 | 8.369 | 0.909 |
| canterbury/lcet10.txt | 426754 | 1 | 2.692 | 2.754 | 1.023 |
| canterbury/lcet10.txt | 426754 | 3 | 3.026 | 3.007 | 0.994 |
| canterbury/plrabn12.txt | 481861 | 1 | 2.212 | 2.355 | 1.065 |
| canterbury/plrabn12.txt | 481861 | 3 | 2.514 | 2.504 | 0.996 |
| canterbury/ptt5 | 513216 | 1 | 9.933 | 8.713 | 0.877 |
| canterbury/ptt5 | 513216 | 3 | 9.431 | 8.870 | 0.941 |
| canterbury/sum | 38240 | 1 | 2.808 | 2.765 | 0.985 |
| canterbury/sum | 38240 | 3 | 2.859 | 2.809 | 0.982 |
| canterbury/xargs.1 | 4227 | 1 | 2.273 | 2.269 | 0.998 |
| canterbury/xargs.1 | 4227 | 3 | 2.350 | 2.294 | 0.976 |
| canterbury-large/E.coli | 4638690 | 1 | 3.285 | 3.186 | 0.970 |
| canterbury-large/E.coli | 4638690 | 3 | 3.332 | 3.293 | 0.988 |
| canterbury-large/bible.txt | 4047392 | 1 | 3.124 | 3.040 | 0.973 |
| canterbury-large/bible.txt | 4047392 | 3 | 3.455 | 3.430 | 0.993 |
| canterbury-large/world192.txt | 2473400 | 1 | 3.228 | 3.329 | 1.031 |
| canterbury-large/world192.txt | 2473400 | 3 | 3.774 | 3.723 | 0.986 |
| http/html-1kx1024 | 1048576 | 1 | 2.541 | 2.550 | 1.004 |
| http/html-1kx1024 | 1048576 | 3 | 2.573 | 2.576 | 1.001 |
| http/html-16kx64 | 1048576 | 1 | 4.415 | 4.388 | 0.994 |
| http/html-16kx64 | 1048576 | 3 | 4.576 | 4.548 | 0.994 |
| http/html-1m | 1048576 | 1 | 5.232 | 5.110 | 0.977 |
| http/html-1m | 1048576 | 3 | 5.645 | 5.561 | 0.985 |
| http/json-1kx1024 | 1048576 | 1 | 4.607 | 4.560 | 0.990 |
| http/json-1kx1024 | 1048576 | 3 | 4.647 | 4.636 | 0.998 |
| http/json-16kx64 | 1048576 | 1 | 7.939 | 7.289 | 0.918 |
| http/json-16kx64 | 1048576 | 3 | 7.950 | 7.526 | 0.947 |
| http/json-1m | 1048576 | 1 | 7.648 | 7.267 | 0.950 |
| http/json-1m | 1048576 | 3 | 8.223 | 7.541 | 0.917 |
| http/js-1kx1024 | 1048576 | 1 | 2.233 | 2.236 | 1.001 |
| http/js-1kx1024 | 1048576 | 3 | 2.268 | 2.265 | 0.999 |
| http/js-16kx64 | 1048576 | 1 | 3.697 | 3.662 | 0.990 |
| http/js-16kx64 | 1048576 | 3 | 3.850 | 3.831 | 0.995 |
| http/js-1m | 1048576 | 1 | 4.776 | 4.676 | 0.979 |
| http/js-1m | 1048576 | 3 | 5.251 | 5.193 | 0.989 |
| http/css-1kx1024 | 1048576 | 1 | 3.381 | 3.397 | 1.005 |
| http/css-1kx1024 | 1048576 | 3 | 3.439 | 3.453 | 1.004 |
| http/css-16kx64 | 1048576 | 1 | 6.065 | 5.679 | 0.936 |
| http/css-16kx64 | 1048576 | 3 | 6.307 | 5.940 | 0.942 |
| http/css-1m | 1048576 | 1 | 26.317 | 21.892 | 0.832 |
| http/css-1m | 1048576 | 3 | 27.466 | 25.155 | 0.916 |
| shuffled/dickens-1m | 1048576 | 1 | 1.756 | 1.745 | 0.994 |
| shuffled/dickens-1m | 1048576 | 3 | 1.702 | 1.732 | 1.018 |

## stdx built ReleaseFast against libzstd, libzstd level 3 (decision 17)

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 1283.0 ±0.4% | 1242.9 ±0.6% | 0.97 |
| silesia/mozilla | 51220480 | 35.6 | 1335.6 ±0.6% | 1354.1 ±0.8% | 1.01 |
| silesia/mr | 9970564 | 35.6 | 1360.2 ±4.6% | 1381.7 ±12.9% | 1.02 |
| silesia/nci | 33553445 | 8.4 | 2496.1 ±1.3% | 2421.5 ±5.6% | 0.97 |
| silesia/ooffice | 6152192 | 50.8 | 1117.2 ±0.1% | 1225.0 ±0.2% | 1.10 |
| silesia/osdb | 10085684 | 34.7 | 1753.3 ±0.1% | 1733.7 ±0.5% | 0.99 |
| silesia/reymont | 6627202 | 29.2 | 1480.2 ±0.2% | 1445.7 ±0.5% | 0.98 |
| silesia/samba | 21606400 | 22.9 | 1954.5 ±1.1% | 1888.1 ±1.2% | 0.97 |
| silesia/sao | 7251944 | 76.2 | 990.8 ±0.2% | 1117.0 ±0.1% | 1.13 |
| silesia/webster | 41458703 | 29.2 | 1457.7 ±0.3% | 1355.2 ±1.7% | 0.93 |
| silesia/x-ray | 8474240 | 71.8 | 949.2 ±0.7% | 1099.7 ±1.3% | 1.16 |
| silesia/xml | 5345280 | 11.9 | 2486.3 ±0.2% | 2535.3 ±0.9% | 1.02 |
| canterbury/alice29.txt | 152089 | 37.5 | 1145.1 ±0.1% | 1119.3 ±0.2% | 0.98 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1271.8 ±0.0% | 1228.0 ±0.1% | 0.97 |
| canterbury/cp.html | 24603 | 34.4 | 1467.0 ±0.1% | 1472.5 ±0.3% | 1.00 |
| canterbury/fields.c | 11150 | 30.3 | 1284.8 ±0.2% | 1260.9 ±0.1% | 0.98 |
| canterbury/grammar.lsp | 3721 | 34.8 | 951.4 ±0.0% | 933.0 ±0.3% | 0.98 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1516.4 ±0.2% | 1531.5 ±0.3% | 1.01 |
| canterbury/lcet10.txt | 426754 | 33.0 | 1406.2 ±0.1% | 1382.1 ±0.1% | 0.98 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1214.9 ±0.1% | 1179.6 ±0.1% | 0.97 |
| canterbury/ptt5 | 513216 | 10.6 | 2962.4 ±1.1% | 3215.2 ±0.2% | 1.09 |
| canterbury/sum | 38240 | 35.0 | 1472.6 ±0.1% | 1507.2 ±0.2% | 1.02 |
| canterbury/xargs.1 | 4227 | 42.7 | 936.5 ±0.0% | 907.5 ±0.2% | 0.97 |
| canterbury-large/E.coli | 4638690 | 30.0 | 1334.1 ±0.3% | 1284.3 ±0.2% | 0.96 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1474.6 ±0.3% | 1439.6 ±0.3% | 0.98 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1673.8 ±0.6% | 1653.2 ±0.5% | 0.99 |
| http/html-1kx1024 | 1048576 | 39.3 | 531.9 ±0.1% | 549.0 ±0.2% | 1.03 |
| http/html-16kx64 | 1048576 | 21.9 | 1464.8 ±0.8% | 1479.8 ±2.8% | 1.01 |
| http/html-1m | 1048576 | 17.7 | 2002.1 ±1.5% | 2009.6 ±2.6% | 1.00 |
| http/json-1kx1024 | 1048576 | 21.9 | 610.1 ±0.1% | 660.7 ±0.3% | 1.08 |
| http/json-16kx64 | 1048576 | 12.6 | 1928.2 ±0.6% | 2112.6 ±0.5% | 1.10 |
| http/json-1m | 1048576 | 12.2 | 2307.4 ±2.0% | 2696.4 ±0.3% | 1.17 |
| http/js-1kx1024 | 1048576 | 44.5 | 470.1 ±0.2% | 449.9 ±0.2% | 0.96 |
| http/js-16kx64 | 1048576 | 26.0 | 1344.7 ±1.7% | 1337.4 ±1.5% | 0.99 |
| http/js-1m | 1048576 | 19.0 | 1977.2 ±1.6% | 1976.6 ±2.5% | 1.00 |
| http/css-1kx1024 | 1048576 | 29.5 | 567.0 ±0.2% | 596.5 ±0.1% | 1.05 |
| http/css-16kx64 | 1048576 | 15.9 | 1857.0 ±0.3% | 1827.0 ±0.2% | 0.98 |
| http/css-1m | 1048576 | 3.6 | 5874.8 ±0.5% | 5787.2 ±0.5% | 0.99 |
| shuffled/dickens-1m | 1048576 | 58.8 | 1382.8 ±0.7% | 1590.7 ±0.8% | 1.15 |
