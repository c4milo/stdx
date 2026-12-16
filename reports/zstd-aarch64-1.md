# bench-zstd

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
| libzstd | 1.5.7 |

## Decoding, libzstd level 3

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 1282.1 ±1.4% | 1219.3 ±2.5% | 0.95 |
| silesia/mozilla | 51220480 | 35.6 | 1350.3 ±0.4% | 1391.1 ±2.3% | 1.03 |
| silesia/mr | 9970564 | 35.6 | 1368.9 ±1.1% | 1368.0 ±0.9% | 1.00 |
| silesia/nci | 33553445 | 8.4 | 2584.5 ±3.1% | 2514.1 ±11.1% | 0.97 |
| silesia/ooffice | 6152192 | 50.8 | 1120.8 ±0.1% | 1208.7 ±0.3% | 1.08 |
| silesia/osdb | 10085684 | 34.7 | 1756.2 ±0.2% | 1731.3 ±0.4% | 0.99 |
| silesia/reymont | 6627202 | 29.2 | 1490.1 ±0.7% | 1420.1 ±1.1% | 0.95 |
| silesia/samba | 21606400 | 22.9 | 2010.8 ±1.0% | 1943.2 ±1.4% | 0.97 |
| silesia/sao | 7251944 | 76.2 | 994.5 ±0.3% | 1120.9 ±0.1% | 1.13 |
| silesia/webster | 41458703 | 29.2 | 1465.1 ±1.2% | 1334.8 ±6.0% | 0.91 |
| silesia/x-ray | 8474240 | 71.8 | 956.6 ±0.2% | 1087.8 ±0.9% | 1.14 |
| silesia/xml | 5345280 | 11.9 | 2493.5 ±0.3% | 2504.8 ±0.2% | 1.00 |
| canterbury/alice29.txt | 152089 | 37.5 | 1147.5 ±0.0% | 1110.0 ±0.2% | 0.97 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1276.6 ±0.2% | 1225.4 ±0.1% | 0.96 |
| canterbury/cp.html | 24603 | 34.4 | 1467.6 ±0.1% | 1461.1 ±0.2% | 1.00 |
| canterbury/fields.c | 11150 | 30.3 | 1261.5 ±0.2% | 1255.5 ±0.1% | 1.00 |
| canterbury/grammar.lsp | 3721 | 34.8 | 952.9 ±0.1% | 941.4 ±0.2% | 0.99 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1519.8 ±0.1% | 1511.8 ±0.8% | 0.99 |
| canterbury/lcet10.txt | 426754 | 33.0 | 1411.2 ±0.2% | 1371.3 ±0.3% | 0.97 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1218.1 ±0.1% | 1179.3 ±0.1% | 0.97 |
| canterbury/ptt5 | 513216 | 10.6 | 2959.6 ±1.2% | 3210.7 ±1.0% | 1.08 |
| canterbury/sum | 38240 | 35.0 | 1478.3 ±0.2% | 1500.1 ±0.1% | 1.01 |
| canterbury/xargs.1 | 4227 | 42.7 | 938.0 ±0.2% | 907.6 ±0.1% | 0.97 |
| canterbury-large/E.coli | 4638690 | 30.0 | 1351.7 ±0.2% | 1285.8 ±0.1% | 0.95 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1481.2 ±0.3% | 1408.4 ±0.2% | 0.95 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1672.9 ±0.5% | 1646.7 ±0.6% | 0.98 |
| http/html-1kx1024 | 1048576 | 39.3 | 528.7 ±0.1% | 521.6 ±0.0% | 0.99 |
| http/html-16kx64 | 1048576 | 21.9 | 1463.9 ±0.9% | 1469.0 ±2.4% | 1.00 |
| http/html-1m | 1048576 | 17.7 | 2004.9 ±2.0% | 2008.6 ±2.4% | 1.00 |
| http/json-1kx1024 | 1048576 | 21.9 | 606.6 ±0.1% | 627.8 ±0.2% | 1.03 |
| http/json-16kx64 | 1048576 | 12.6 | 1923.4 ±0.9% | 2072.0 ±1.1% | 1.08 |
| http/json-1m | 1048576 | 12.2 | 2305.2 ±1.2% | 2701.4 ±0.6% | 1.17 |
| http/js-1kx1024 | 1048576 | 44.5 | 468.3 ±0.2% | 431.4 ±0.1% | 0.92 |
| http/js-16kx64 | 1048576 | 26.0 | 1344.0 ±1.2% | 1315.6 ±1.1% | 0.98 |
| http/js-1m | 1048576 | 19.0 | 1979.2 ±0.5% | 1967.7 ±1.7% | 0.99 |
| http/css-1kx1024 | 1048576 | 29.5 | 563.2 ±0.2% | 567.9 ±0.2% | 1.01 |
| http/css-16kx64 | 1048576 | 15.9 | 1860.0 ±0.2% | 1808.7 ±0.7% | 0.97 |
| http/css-1m | 1048576 | 3.6 | 5889.6 ±0.4% | 5764.6 ±0.2% | 0.98 |
| shuffled/dickens-1m | 1048576 | 58.8 | 1387.3 ±0.7% | 1565.2 ±2.2% | 1.13 |

## stdx's fast paths against its checked path, libzstd level 3

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 328.9 ±0.6% | 1231.1 ±0.8% | 3.74 |
| silesia/mozilla | 51220480 | 35.6 | 327.6 ±0.7% | 1427.2 ±4.2% | 4.36 |
| silesia/mr | 9970564 | 35.6 | 312.4 ±0.5% | 1377.5 ±0.7% | 4.41 |
| silesia/nci | 33553445 | 8.4 | 878.2 ±1.9% | 2589.9 ±12.5% | 2.95 |
| silesia/ooffice | 6152192 | 50.8 | 223.9 ±0.5% | 1213.6 ±0.4% | 5.42 |
| silesia/osdb | 10085684 | 34.7 | 367.5 ±1.9% | 1740.0 ±0.5% | 4.73 |
| silesia/reymont | 6627202 | 29.2 | 406.4 ±0.5% | 1437.7 ±0.9% | 3.54 |
| silesia/samba | 21606400 | 22.9 | 574.7 ±0.6% | 1964.3 ±1.2% | 3.42 |
| silesia/sao | 7251944 | 76.2 | 180.9 ±1.4% | 1118.4 ±1.1% | 6.18 |
| silesia/webster | 41458703 | 29.2 | 381.8 ±0.5% | 1374.6 ±4.0% | 3.60 |
| silesia/x-ray | 8474240 | 71.8 | 170.5 ±0.5% | 1078.4 ±1.2% | 6.33 |
| silesia/xml | 5345280 | 11.9 | 773.7 ±0.1% | 2560.2 ±0.2% | 3.31 |
| canterbury/alice29.txt | 152089 | 37.5 | 287.5 ±0.3% | 1102.8 ±0.0% | 3.84 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 255.2 ±0.2% | 1234.8 ±0.0% | 4.84 |
| canterbury/cp.html | 24603 | 34.4 | 316.1 ±4.4% | 1452.5 ±0.1% | 4.59 |
| canterbury/fields.c | 11150 | 30.3 | 337.3 ±0.2% | 1254.9 ±0.1% | 3.72 |
| canterbury/grammar.lsp | 3721 | 34.8 | 273.7 ±0.2% | 943.0 ±0.1% | 3.45 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 385.7 ±0.2% | 1497.5 ±0.2% | 3.88 |
| canterbury/lcet10.txt | 426754 | 33.0 | 335.6 ±0.2% | 1365.9 ±0.3% | 4.07 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 277.9 ±0.2% | 1179.8 ±0.2% | 4.25 |
| canterbury/ptt5 | 513216 | 10.6 | 547.2 ±1.2% | 3215.9 ±0.2% | 5.88 |
| canterbury/sum | 38240 | 35.0 | 308.2 ±0.2% | 1490.9 ±0.2% | 4.84 |
| canterbury/xargs.1 | 4227 | 42.7 | 234.8 ±0.2% | 907.8 ±0.1% | 3.87 |
| canterbury-large/E.coli | 4638690 | 30.0 | 361.1 ±0.2% | 1304.2 ±0.4% | 3.61 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 413.2 ±0.5% | 1413.9 ±0.2% | 3.42 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 426.5 ±1.1% | 1695.7 ±0.2% | 3.98 |
| http/html-1kx1024 | 1048576 | 39.3 | 213.6 ±0.1% | 524.0 ±0.5% | 2.45 |
| http/html-16kx64 | 1048576 | 21.9 | 398.5 ±0.4% | 1494.9 ±0.5% | 3.75 |
| http/html-1m | 1048576 | 17.7 | 565.5 ±0.2% | 2027.6 ±0.5% | 3.59 |
| http/json-1kx1024 | 1048576 | 21.9 | 330.5 ±0.2% | 630.0 ±0.1% | 1.91 |
| http/json-16kx64 | 1048576 | 12.6 | 559.5 ±0.4% | 2089.0 ±0.8% | 3.73 |
| http/json-1m | 1048576 | 12.2 | 642.2 ±0.2% | 2708.2 ±0.5% | 4.22 |
| http/js-1kx1024 | 1048576 | 44.5 | 180.7 ±0.3% | 433.9 ±0.2% | 2.40 |
| http/js-16kx64 | 1048576 | 26.0 | 343.9 ±0.4% | 1340.6 ±0.4% | 3.90 |
| http/js-1m | 1048576 | 19.0 | 538.6 ±0.4% | 1978.1 ±0.8% | 3.67 |
| http/css-1kx1024 | 1048576 | 29.5 | 277.5 ±0.2% | 570.9 ±0.3% | 2.06 |
| http/css-16kx64 | 1048576 | 15.9 | 515.5 ±0.3% | 1814.4 ±0.7% | 3.52 |
| http/css-1m | 1048576 | 3.6 | 2189.3 ±0.6% | 5761.3 ±0.4% | 2.63 |
| shuffled/dickens-1m | 1048576 | 58.8 | 162.9 ±0.3% | 1595.4 ±0.7% | 9.79 |

## Decision 14's claims, each off against the fast paths with all on, libzstd level 3

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | Z1 interleaved streams off | Z2 pairs off | Z4 chunk copies off | Z5 block in input off | Z6 window once off |
|---|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 1241.6 ±1.1% | 0.91 ±1.0% | 1.00 ±1.0% | 0.61 ±1.4% | 0.99 ±1.6% | 0.44 ±1.7% |
| silesia/mozilla | 51220480 | 35.6 | 1410.0 ±2.3% | 0.68 ±0.6% | 1.00 ±2.8% | 0.62 ±1.5% | 0.99 ±3.9% | 0.49 ±0.9% |
| silesia/mr | 9970564 | 35.6 | 1368.5 ±1.9% | 0.77 ±1.9% | 1.00 ±2.4% | 0.60 ±0.6% | 0.99 ±1.0% | 0.46 ±1.4% |
| silesia/nci | 33553445 | 8.4 | 2721.4 ±4.9% | 0.91 ±4.7% | 1.00 ±6.7% | 0.63 ±1.1% | 0.99 ±7.1% | 0.47 ±2.0% |
| silesia/ooffice | 6152192 | 50.8 | 1213.5 ±0.6% | 0.55 ±0.4% | 1.00 ±0.3% | 0.59 ±1.2% | 0.99 ±1.6% | 0.50 ±1.6% |
| silesia/osdb | 10085684 | 34.7 | 1750.4 ±0.4% | 0.59 ±1.1% | 1.00 ±1.4% | 0.71 ±0.3% | 0.99 ±0.6% | 0.51 ±2.2% |
| silesia/reymont | 6627202 | 29.2 | 1441.5 ±0.4% | 0.93 ±0.2% | 1.00 ±0.4% | 0.62 ±1.0% | 0.99 ±2.3% | 0.45 ±1.1% |
| silesia/samba | 21606400 | 22.9 | 1970.3 ±5.9% | 0.89 ±0.6% | 1.02 ±1.3% | 0.64 ±1.8% | 0.95 ±4.6% | 0.47 ±4.6% |
| silesia/sao | 7251944 | 76.2 | 1128.7 ±0.7% | 0.44 ±0.9% | 1.00 ±1.5% | 0.72 ±0.4% | 0.98 ±0.6% | 0.58 ±3.1% |
| silesia/webster | 41458703 | 29.2 | 1411.5 ±3.0% | 0.88 ±3.3% | 0.97 ±2.7% | 0.62 ±0.6% | 0.98 ±2.7% | 0.46 ±1.0% |
| silesia/x-ray | 8474240 | 71.8 | 1081.5 ±0.8% | 0.45 ±38.3% | 1.01 ±38.0% | 0.70 ±1.0% | 0.97 ±3.0% | 0.55 ±2.4% |
| silesia/xml | 5345280 | 11.9 | 2547.0 ±0.3% | 0.91 ±0.3% | 1.00 ±0.2% | 0.65 ±0.4% | 0.99 ±0.7% | 0.47 ±0.6% |
| canterbury/alice29.txt | 152089 | 37.5 | 1105.4 ±0.1% | 0.93 ±0.2% | 0.99 ±0.0% | 0.64 ±1.0% | 1.00 ±0.1% | 0.46 ±0.0% |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1239.3 ±0.1% | 0.81 ±0.1% | 0.96 ±0.1% | 0.63 ±1.1% | 0.99 ±0.0% | 0.47 ±0.1% |
| canterbury/cp.html | 24603 | 34.4 | 1469.1 ±0.2% | 0.57 ±0.1% | 1.00 ±0.4% | 0.76 ±0.1% | 0.99 ±0.2% | 0.58 ±1.7% |
| canterbury/fields.c | 11150 | 30.3 | 1248.7 ±0.2% | 0.78 ±0.2% | 1.00 ±0.1% | 0.72 ±0.4% | 0.99 ±0.1% | 0.52 ±0.3% |
| canterbury/grammar.lsp | 3721 | 34.8 | 951.1 ±0.2% | 0.73 ±0.1% | 1.00 ±0.1% | 0.75 ±0.1% | 0.98 ±0.1% | 0.59 ±0.1% |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1494.1 ±0.1% | 0.82 ±0.4% | 1.00 ±0.1% | 0.64 ±2.0% | 1.00 ±0.1% | 0.45 ±0.1% |
| canterbury/lcet10.txt | 426754 | 33.0 | 1375.1 ±0.4% | 0.87 ±0.2% | 0.99 ±0.3% | 0.61 ±0.3% | 0.99 ±0.4% | 0.45 ±0.1% |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1180.6 ±0.3% | 0.89 ±0.3% | 0.98 ±0.2% | 0.58 ±0.5% | 0.98 ±0.2% | 0.46 ±0.2% |
| canterbury/ptt5 | 513216 | 10.6 | 3215.4 ±0.8% | 0.74 ±1.4% | 0.98 ±0.6% | 0.57 ±1.5% | 0.99 ±0.2% | 0.44 ±0.2% |
| canterbury/sum | 38240 | 35.0 | 1491.4 ±0.4% | 0.57 ±0.3% | 1.00 ±0.2% | 0.75 ±0.2% | 0.99 ±0.2% | 0.56 ±0.1% |
| canterbury/xargs.1 | 4227 | 42.7 | 905.5 ±0.3% | 0.69 ±0.1% | 1.00 ±0.2% | 0.75 ±0.1% | 0.99 ±0.2% | 0.57 ±0.1% |
| canterbury-large/E.coli | 4638690 | 30.0 | 1297.2 ±0.2% | 0.98 ±0.5% | 1.00 ±0.1% | 0.63 ±0.3% | 0.99 ±0.1% | 0.44 ±0.5% |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1412.3 ±0.3% | 0.95 ±0.4% | 1.00 ±0.2% | 0.64 ±0.6% | 0.99 ±0.6% | 0.45 ±0.3% |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1698.8 ±0.5% | 0.85 ±0.5% | 0.99 ±0.5% | 0.61 ±0.7% | 0.99 ±0.7% | 0.44 ±0.2% |
| http/html-1kx1024 | 1048576 | 39.3 | 525.5 ±0.5% | 0.82 ±0.2% | 0.98 ±0.2% | 0.81 ±0.1% | 0.99 ±0.2% | 0.70 ±0.1% |
| http/html-16kx64 | 1048576 | 21.9 | 1494.1 ±1.6% | 0.79 ±0.5% | 1.02 ±0.5% | 0.65 ±0.3% | 0.99 ±0.9% | 0.51 ±0.1% |
| http/html-1m | 1048576 | 17.7 | 2014.7 ±0.5% | 0.92 ±1.3% | 1.01 ±1.6% | 0.63 ±1.2% | 1.00 ±2.0% | 0.44 ±0.5% |
| http/json-1kx1024 | 1048576 | 21.9 | 629.7 ±0.1% | 0.98 ±0.1% | 1.01 ±0.2% | 0.84 ±0.2% | 0.98 ±0.2% | 0.72 ±0.1% |
| http/json-16kx64 | 1048576 | 12.6 | 2117.6 ±1.0% | 0.79 ±0.3% | 1.01 ±0.3% | 0.62 ±0.2% | 1.00 ±0.3% | 0.48 ±0.2% |
| http/json-1m | 1048576 | 12.2 | 2709.1 ±0.3% | 0.83 ±0.2% | 1.00 ±0.3% | 0.56 ±0.3% | 0.99 ±0.3% | 0.40 ±0.3% |
| http/js-1kx1024 | 1048576 | 44.5 | 435.0 ±0.3% | 0.82 ±0.2% | 1.00 ±0.4% | 0.80 ±0.0% | 0.99 ±0.2% | 0.71 ±0.2% |
| http/js-16kx64 | 1048576 | 26.0 | 1346.1 ±0.6% | 0.77 ±0.3% | 1.01 ±0.4% | 0.63 ±0.3% | 0.99 ±1.0% | 0.50 ±0.1% |
| http/js-1m | 1048576 | 19.0 | 1979.2 ±0.8% | 0.89 ±0.9% | 1.01 ±1.8% | 0.61 ±0.4% | 0.99 ±0.7% | 0.44 ±0.2% |
| http/css-1kx1024 | 1048576 | 29.5 | 572.4 ±0.2% | 0.93 ±0.2% | 1.01 ±0.2% | 0.82 ±0.1% | 0.98 ±0.1% | 0.71 ±0.1% |
| http/css-16kx64 | 1048576 | 15.9 | 1838.6 ±0.9% | 0.84 ±0.1% | 1.01 ±0.3% | 0.68 ±0.2% | 0.99 ±0.4% | 0.50 ±0.2% |
| http/css-1m | 1048576 | 3.6 | 5759.7 ±1.2% | 0.94 ±0.7% | 1.02 ±1.4% | 0.75 ±1.2% | 1.00 ±0.2% | 0.51 ±0.2% |
| shuffled/dickens-1m | 1048576 | 58.8 | 1585.6 ±0.8% | 0.43 ±0.4% | 0.79 ±0.6% | 0.74 ±0.3% | 0.98 ±1.1% | 0.58 ±0.4% |

## Encoding speed

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Level | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 1 | 383.4 ± 0.6% | 164.0 ± 0.8% | 0.43 |
| silesia/dickens | 10192446 | 3 | 242.1 ± 1.9% | 155.0 ± 0.6% | 0.64 |
| silesia/mozilla | 51220480 | 1 | 569.9 ± 0.2% | 236.5 ± 0.0% | 0.41 |
| silesia/mozilla | 51220480 | 3 | 375.8 ± 0.8% | 207.8 ± 0.5% | 0.55 |
| silesia/mr | 9970564 | 1 | 522.7 ± 0.1% | 201.5 ± 0.5% | 0.39 |
| silesia/mr | 9970564 | 3 | 298.8 ± 0.4% | 176.3 ± 0.5% | 0.59 |
| silesia/nci | 33553445 | 1 | 1105.4 ± 0.5% | 534.5 ± 0.5% | 0.48 |
| silesia/nci | 33553445 | 3 | 974.2 ± 0.9% | 416.8 ± 1.9% | 0.43 |
| silesia/ooffice | 6152192 | 1 | 488.7 ± 0.6% | 187.0 ± 0.4% | 0.38 |
| silesia/ooffice | 6152192 | 3 | 281.8 ± 0.6% | 162.2 ± 0.3% | 0.58 |
| silesia/osdb | 10085684 | 1 | 571.7 ± 0.3% | 259.4 ± 0.5% | 0.45 |
| silesia/osdb | 10085684 | 3 | 382.8 ± 2.2% | 218.3 ± 0.4% | 0.57 |
| silesia/reymont | 6627202 | 1 | 379.9 ± 0.7% | 198.8 ± 0.5% | 0.52 |
| silesia/reymont | 6627202 | 3 | 307.4 ± 3.1% | 188.2 ± 0.6% | 0.61 |
| silesia/samba | 21606400 | 1 | 651.5 ± 0.6% | 297.5 ± 0.5% | 0.46 |
| silesia/samba | 21606400 | 3 | 471.9 ± 2.2% | 263.2 ± 0.7% | 0.56 |
| silesia/sao | 7251944 | 1 | 478.7 ± 1.4% | 174.1 ± 0.7% | 0.36 |
| silesia/sao | 7251944 | 3 | 226.7 ± 0.9% | 140.9 ± 0.6% | 0.62 |
| silesia/webster | 41458703 | 1 | 441.8 ± 0.5% | 194.6 ± 0.7% | 0.44 |
| silesia/webster | 41458703 | 3 | 287.7 ± 0.4% | 174.6 ± 0.3% | 0.61 |
| silesia/x-ray | 8474240 | 1 | 838.4 ± 2.8% | 186.6 ± 0.5% | 0.22 |
| silesia/x-ray | 8474240 | 3 | 219.6 ± 0.6% | 147.5 ± 0.8% | 0.67 |
| silesia/xml | 5345280 | 1 | 913.1 ± 0.5% | 392.0 ± 1.5% | 0.43 |
| silesia/xml | 5345280 | 3 | 758.5 ± 2.3% | 368.1 ± 0.8% | 0.49 |
| canterbury/alice29.txt | 152089 | 1 | 383.0 ± 1.5% | 178.8 ± 1.0% | 0.47 |
| canterbury/alice29.txt | 152089 | 3 | 275.7 ± 3.5% | 164.8 ± 2.4% | 0.60 |
| canterbury/asyoulik.txt | 125179 | 1 | 450.8 ± 4.2% | 171.6 ± 1.0% | 0.38 |
| canterbury/asyoulik.txt | 125179 | 3 | 280.1 ± 5.0% | 152.9 ± 0.5% | 0.55 |
| canterbury/cp.html | 24603 | 1 | 674.8 ± 0.5% | 310.2 ± 1.4% | 0.46 |
| canterbury/cp.html | 24603 | 3 | 499.5 ± 0.1% | 290.9 ± 0.7% | 0.58 |
| canterbury/fields.c | 11150 | 1 | 502.8 ± 0.1% | 273.7 ± 0.2% | 0.54 |
| canterbury/fields.c | 11150 | 3 | 468.8 ± 0.3% | 275.7 ± 0.2% | 0.59 |
| canterbury/grammar.lsp | 3721 | 1 | 438.1 ± 0.1% | 220.3 ± 0.2% | 0.50 |
| canterbury/grammar.lsp | 3721 | 3 | 392.7 ± 0.1% | 214.7 ± 0.1% | 0.55 |
| canterbury/kennedy.xls | 1029744 | 1 | 645.4 ± 0.1% | 292.8 ± 0.2% | 0.45 |
| canterbury/kennedy.xls | 1029744 | 3 | 630.5 ± 0.2% | 281.3 ± 0.5% | 0.45 |
| canterbury/lcet10.txt | 426754 | 1 | 392.8 ± 1.4% | 187.3 ± 0.3% | 0.48 |
| canterbury/lcet10.txt | 426754 | 3 | 288.2 ± 0.5% | 173.1 ± 0.6% | 0.60 |
| canterbury/plrabn12.txt | 481861 | 1 | 385.5 ± 0.5% | 159.6 ± 0.4% | 0.41 |
| canterbury/plrabn12.txt | 481861 | 3 | 234.6 ± 0.8% | 146.4 ± 0.2% | 0.62 |
| canterbury/ptt5 | 513216 | 1 | 1443.1 ± 1.8% | 550.8 ± 0.3% | 0.38 |
| canterbury/ptt5 | 513216 | 3 | 1127.6 ± 2.0% | 505.8 ± 0.6% | 0.45 |
| canterbury/sum | 38240 | 1 | 694.3 ± 0.1% | 292.3 ± 2.8% | 0.42 |
| canterbury/sum | 38240 | 3 | 537.0 ± 0.3% | 280.8 ± 1.7% | 0.52 |
| canterbury/xargs.1 | 4227 | 1 | 430.0 ± 0.0% | 220.6 ± 0.0% | 0.51 |
| canterbury/xargs.1 | 4227 | 3 | 360.6 ± 0.3% | 210.5 ± 0.3% | 0.58 |
| canterbury-large/E.coli | 4638690 | 1 | 353.4 ± 0.4% | 181.8 ± 1.1% | 0.51 |
| canterbury-large/E.coli | 4638690 | 3 | 322.6 ± 1.3% | 192.7 ± 0.9% | 0.60 |
| canterbury-large/bible.txt | 4047392 | 1 | 381.9 ± 0.2% | 198.3 ± 0.6% | 0.52 |
| canterbury-large/bible.txt | 4047392 | 3 | 304.5 ± 1.7% | 189.0 ± 0.6% | 0.62 |
| canterbury-large/world192.txt | 2473400 | 1 | 470.9 ± 0.1% | 214.3 ± 0.4% | 0.46 |
| canterbury-large/world192.txt | 2473400 | 3 | 355.0 ± 0.4% | 215.2 ± 0.4% | 0.61 |
| http/html-1kx1024 | 1048576 | 1 | 232.9 ± 0.4% | 112.0 ± 0.3% | 0.48 |
| http/html-1kx1024 | 1048576 | 3 | 211.0 ± 0.1% | 109.4 ± 0.1% | 0.52 |
| http/html-16kx64 | 1048576 | 1 | 496.5 ± 0.3% | 284.6 ± 0.1% | 0.57 |
| http/html-16kx64 | 1048576 | 3 | 452.1 ± 0.2% | 277.0 ± 0.3% | 0.61 |
| http/html-1m | 1048576 | 1 | 609.4 ± 0.4% | 313.5 ± 0.2% | 0.51 |
| http/html-1m | 1048576 | 3 | 517.7 ± 0.2% | 305.7 ± 0.2% | 0.59 |
| http/json-1kx1024 | 1048576 | 1 | 273.8 ± 0.1% | 134.5 ± 0.1% | 0.49 |
| http/json-1kx1024 | 1048576 | 3 | 268.5 ± 0.1% | 132.6 ± 0.2% | 0.49 |
| http/json-16kx64 | 1048576 | 1 | 839.2 ± 0.1% | 420.9 ± 0.3% | 0.50 |
| http/json-16kx64 | 1048576 | 3 | 782.1 ± 0.2% | 412.5 ± 0.2% | 0.53 |
| http/json-1m | 1048576 | 1 | 999.2 ± 0.7% | 459.5 ± 0.3% | 0.46 |
| http/json-1m | 1048576 | 3 | 833.5 ± 0.3% | 434.4 ± 0.1% | 0.52 |
| http/js-1kx1024 | 1048576 | 1 | 214.1 ± 0.2% | 99.0 ± 0.1% | 0.46 |
| http/js-1kx1024 | 1048576 | 3 | 187.6 ± 0.1% | 98.1 ± 0.2% | 0.52 |
| http/js-16kx64 | 1048576 | 1 | 432.7 ± 0.2% | 243.6 ± 0.2% | 0.56 |
| http/js-16kx64 | 1048576 | 3 | 394.5 ± 0.1% | 241.0 ± 0.3% | 0.61 |
| http/js-1m | 1048576 | 1 | 580.9 ± 0.4% | 290.1 ± 0.1% | 0.50 |
| http/js-1m | 1048576 | 3 | 494.3 ± 0.3% | 288.2 ± 0.5% | 0.58 |
| http/css-1kx1024 | 1048576 | 1 | 256.8 ± 0.1% | 124.5 ± 0.2% | 0.48 |
| http/css-1kx1024 | 1048576 | 3 | 243.0 ± 0.2% | 122.8 ± 0.2% | 0.51 |
| http/css-16kx64 | 1048576 | 1 | 667.5 ± 0.3% | 335.1 ± 0.1% | 0.50 |
| http/css-16kx64 | 1048576 | 3 | 643.3 ± 0.3% | 340.4 ± 0.1% | 0.53 |
| http/css-1m | 1048576 | 1 | 3112.0 ± 1.5% | 1061.7 ± 0.8% | 0.34 |
| http/css-1m | 1048576 | 3 | 2612.3 ± 1.3% | 1194.0 ± 0.8% | 0.46 |
| shuffled/dickens-1m | 1048576 | 1 | 1179.5 ± 0.2% | 478.4 ± 0.6% | 0.41 |
| shuffled/dickens-1m | 1048576 | 3 | 254.6 ± 0.3% | 254.0 ± 0.3% | 1.00 |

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
| silesia/dickens | 10192446 | 35.9 | 1294.6 ±0.2% | 1254.9 ±0.6% | 0.97 |
| silesia/mozilla | 51220480 | 35.6 | 1341.7 ±0.9% | 1394.4 ±2.2% | 1.04 |
| silesia/mr | 9970564 | 35.6 | 1370.4 ±1.3% | 1400.5 ±2.5% | 1.02 |
| silesia/nci | 33553445 | 8.4 | 2578.1 ±4.5% | 2659.5 ±2.6% | 1.03 |
| silesia/ooffice | 6152192 | 50.8 | 1116.9 ±0.4% | 1224.3 ±0.5% | 1.10 |
| silesia/osdb | 10085684 | 34.7 | 1758.5 ±1.2% | 1742.0 ±1.3% | 0.99 |
| silesia/reymont | 6627202 | 29.2 | 1489.2 ±0.3% | 1444.5 ±0.4% | 0.97 |
| silesia/samba | 21606400 | 22.9 | 2006.9 ±2.3% | 1940.2 ±3.6% | 0.97 |
| silesia/sao | 7251944 | 76.2 | 989.1 ±1.2% | 1115.8 ±1.7% | 1.13 |
| silesia/webster | 41458703 | 29.2 | 1475.0 ±1.1% | 1413.4 ±1.8% | 0.96 |
| silesia/x-ray | 8474240 | 71.8 | 952.2 ±0.6% | 1109.0 ±0.9% | 1.16 |
| silesia/xml | 5345280 | 11.9 | 2490.5 ±0.3% | 2542.1 ±0.5% | 1.02 |
| canterbury/alice29.txt | 152089 | 37.5 | 1149.5 ±0.2% | 1119.6 ±0.4% | 0.97 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1278.6 ±0.2% | 1239.4 ±0.0% | 0.97 |
| canterbury/cp.html | 24603 | 34.4 | 1473.0 ±0.2% | 1471.0 ±0.2% | 1.00 |
| canterbury/fields.c | 11150 | 30.3 | 1291.9 ±0.5% | 1248.1 ±0.1% | 0.97 |
| canterbury/grammar.lsp | 3721 | 34.8 | 958.4 ±0.1% | 934.5 ±0.2% | 0.98 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1518.1 ±0.3% | 1530.5 ±0.4% | 1.01 |
| canterbury/lcet10.txt | 426754 | 33.0 | 1413.4 ±0.1% | 1381.6 ±0.2% | 0.98 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1211.5 ±0.0% | 1181.8 ±0.2% | 0.98 |
| canterbury/ptt5 | 513216 | 10.6 | 2973.3 ±1.3% | 3217.2 ±0.5% | 1.08 |
| canterbury/sum | 38240 | 35.0 | 1483.4 ±0.1% | 1482.0 ±0.1% | 1.00 |
| canterbury/xargs.1 | 4227 | 42.7 | 941.1 ±0.1% | 908.9 ±0.2% | 0.97 |
| canterbury-large/E.coli | 4638690 | 30.0 | 1348.9 ±0.2% | 1289.0 ±0.5% | 0.96 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1483.2 ±0.6% | 1441.2 ±0.4% | 0.97 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1675.6 ±0.6% | 1648.9 ±0.5% | 0.98 |
| http/html-1kx1024 | 1048576 | 39.3 | 527.4 ±0.2% | 547.5 ±0.1% | 1.04 |
| http/html-16kx64 | 1048576 | 21.9 | 1468.8 ±1.2% | 1502.1 ±2.9% | 1.02 |
| http/html-1m | 1048576 | 17.7 | 2006.1 ±1.0% | 2021.9 ±2.0% | 1.01 |
| http/json-1kx1024 | 1048576 | 21.9 | 605.8 ±0.2% | 658.3 ±0.2% | 1.09 |
| http/json-16kx64 | 1048576 | 12.6 | 1919.8 ±0.5% | 2116.7 ±1.1% | 1.10 |
| http/json-1m | 1048576 | 12.2 | 2293.7 ±0.4% | 2700.2 ±0.3% | 1.18 |
| http/js-1kx1024 | 1048576 | 44.5 | 467.8 ±0.1% | 449.5 ±0.2% | 0.96 |
| http/js-16kx64 | 1048576 | 26.0 | 1346.5 ±1.1% | 1320.2 ±2.0% | 0.98 |
| http/js-1m | 1048576 | 19.0 | 1981.2 ±1.4% | 1973.2 ±2.5% | 1.00 |
| http/css-1kx1024 | 1048576 | 29.5 | 562.8 ±0.2% | 595.5 ±0.1% | 1.06 |
| http/css-16kx64 | 1048576 | 15.9 | 1863.5 ±0.2% | 1830.4 ±0.5% | 0.98 |
| http/css-1m | 1048576 | 3.6 | 5905.1 ±0.5% | 5764.2 ±0.1% | 0.98 |
| shuffled/dickens-1m | 1048576 | 58.8 | 1381.2 ±1.2% | 1594.9 ±2.8% | 1.15 |
