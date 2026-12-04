# bench-zstd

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
| libzstd | 1.5.7 |

## Decoding, libzstd level 3

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 970.8 ±0.9% | 921.5 ±0.7% | 0.95 |
| silesia/mozilla | 51220480 | 35.6 | 1210.5 ±1.7% | 1207.9 ±2.4% | 1.00 |
| silesia/mr | 9970564 | 35.6 | 1131.3 ±0.8% | 1098.0 ±0.4% | 0.97 |
| silesia/nci | 33553445 | 8.4 | 2103.0 ±0.9% | 2073.8 ±4.8% | 0.99 |
| silesia/ooffice | 6152192 | 50.8 | 1014.4 ±0.3% | 1016.9 ±0.9% | 1.00 |
| silesia/osdb | 10085684 | 34.7 | 1429.6 ±0.3% | 1383.4 ±0.7% | 0.97 |
| silesia/reymont | 6627202 | 29.2 | 1055.7 ±0.5% | 1006.2 ±0.6% | 0.95 |
| silesia/samba | 21606400 | 22.9 | 1656.2 ±1.2% | 1595.8 ±0.5% | 0.96 |
| silesia/sao | 7251944 | 76.2 | 906.4 ±0.7% | 971.0 ±0.5% | 1.07 |
| silesia/webster | 41458703 | 29.2 | 1060.5 ±0.5% | 1016.3 ±1.1% | 0.96 |
| silesia/x-ray | 8474240 | 71.8 | 876.3 ±0.6% | 954.4 ±0.7% | 1.09 |
| silesia/xml | 5345280 | 11.9 | 2185.2 ±0.3% | 2214.9 ±0.5% | 1.01 |
| canterbury/alice29.txt | 152089 | 37.5 | 1036.6 ±0.2% | 1029.1 ±0.1% | 0.99 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1157.7 ±0.2% | 1140.6 ±0.1% | 0.99 |
| canterbury/cp.html | 24603 | 34.4 | 1301.4 ±0.2% | 1341.2 ±0.1% | 1.03 |
| canterbury/fields.c | 11150 | 30.3 | 1095.9 ±0.1% | 1133.6 ±0.1% | 1.03 |
| canterbury/grammar.lsp | 3721 | 34.8 | 816.6 ±0.3% | 824.5 ±0.4% | 1.01 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1359.8 ±0.4% | 1267.7 ±0.4% | 0.93 |
| canterbury/lcet10.txt | 426754 | 33.0 | 1268.6 ±0.2% | 1247.7 ±1.0% | 0.98 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1102.9 ±0.2% | 1069.3 ±0.2% | 0.97 |
| canterbury/ptt5 | 513216 | 10.6 | 2348.3 ±0.2% | 2578.3 ±0.6% | 1.10 |
| canterbury/sum | 38240 | 35.0 | 1315.6 ±0.2% | 1298.3 ±0.2% | 0.99 |
| canterbury/xargs.1 | 4227 | 42.7 | 804.0 ±0.2% | 800.6 ±0.2% | 1.00 |
| canterbury-large/E.coli | 4638690 | 30.0 | 1134.5 ±0.7% | 1079.5 ±0.5% | 0.95 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1136.6 ±0.3% | 1091.3 ±0.6% | 0.96 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1315.1 ±0.7% | 1276.8 ±0.4% | 0.97 |
| http/html-1kx1024 | 1048576 | 39.3 | 468.6 ±0.1% | 452.4 ±0.1% | 0.97 |
| http/html-16kx64 | 1048576 | 21.9 | 1283.8 ±0.1% | 1278.1 ±0.6% | 1.00 |
| http/html-1m | 1048576 | 17.7 | 1692.6 ±0.4% | 1688.4 ±0.9% | 1.00 |
| http/json-1kx1024 | 1048576 | 21.9 | 542.9 ±0.1% | 546.4 ±0.0% | 1.01 |
| http/json-16kx64 | 1048576 | 12.6 | 1671.8 ±0.1% | 1684.3 ±0.1% | 1.01 |
| http/json-1m | 1048576 | 12.2 | 1974.1 ±0.5% | 2077.1 ±0.1% | 1.05 |
| http/js-1kx1024 | 1048576 | 44.5 | 408.2 ±0.1% | 374.7 ±0.1% | 0.92 |
| http/js-16kx64 | 1048576 | 26.0 | 1169.2 ±0.1% | 1152.3 ±0.5% | 0.99 |
| http/js-1m | 1048576 | 19.0 | 1686.1 ±0.4% | 1572.6 ±0.6% | 0.93 |
| http/css-1kx1024 | 1048576 | 29.5 | 494.5 ±0.2% | 493.7 ±0.1% | 1.00 |
| http/css-16kx64 | 1048576 | 15.9 | 1528.3 ±0.1% | 1506.2 ±0.2% | 0.99 |
| http/css-1m | 1048576 | 3.6 | 5158.2 ±0.6% | 4928.7 ±1.6% | 0.96 |
| shuffled/dickens-1m | 1048576 | 58.8 | 1221.8 ±0.3% | 1233.3 ±0.6% | 1.01 |

## stdx's fast paths against its checked path, libzstd level 3

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 241.8 ±0.7% | 924.1 ±0.7% | 3.82 |
| silesia/mozilla | 51220480 | 35.6 | 278.5 ±0.3% | 1212.4 ±0.9% | 4.35 |
| silesia/mr | 9970564 | 35.6 | 246.8 ±0.3% | 1109.9 ±0.8% | 4.50 |
| silesia/nci | 33553445 | 8.4 | 691.2 ±0.6% | 2104.2 ±1.4% | 3.04 |
| silesia/ooffice | 6152192 | 50.8 | 194.1 ±0.3% | 1022.8 ±0.7% | 5.27 |
| silesia/osdb | 10085684 | 34.7 | 305.7 ±0.9% | 1402.7 ±1.4% | 4.59 |
| silesia/reymont | 6627202 | 29.2 | 289.6 ±0.7% | 1007.9 ±0.7% | 3.48 |
| silesia/samba | 21606400 | 22.9 | 455.7 ±0.4% | 1610.5 ±1.0% | 3.53 |
| silesia/sao | 7251944 | 76.2 | 164.5 ±0.5% | 975.4 ±0.9% | 5.93 |
| silesia/webster | 41458703 | 29.2 | 287.1 ±0.3% | 1046.6 ±1.2% | 3.65 |
| silesia/x-ray | 8474240 | 71.8 | 154.0 ±0.3% | 964.1 ±0.6% | 6.26 |
| silesia/xml | 5345280 | 11.9 | 632.5 ±0.4% | 2250.6 ±0.3% | 3.56 |
| canterbury/alice29.txt | 152089 | 37.5 | 221.4 ±0.8% | 1029.4 ±0.1% | 4.65 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 207.9 ±0.4% | 1141.0 ±0.1% | 5.49 |
| canterbury/cp.html | 24603 | 34.4 | 253.9 ±0.1% | 1337.5 ±0.3% | 5.27 |
| canterbury/fields.c | 11150 | 30.3 | 252.1 ±0.4% | 1134.0 ±0.1% | 4.50 |
| canterbury/grammar.lsp | 3721 | 34.8 | 215.0 ±0.6% | 826.1 ±0.1% | 3.84 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 298.1 ±0.5% | 1270.1 ±0.4% | 4.26 |
| canterbury/lcet10.txt | 426754 | 33.0 | 265.7 ±0.5% | 1266.4 ±0.2% | 4.77 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 219.3 ±0.1% | 1074.2 ±0.2% | 4.90 |
| canterbury/ptt5 | 513216 | 10.6 | 473.6 ±0.1% | 2594.1 ±0.6% | 5.48 |
| canterbury/sum | 38240 | 35.0 | 249.6 ±0.3% | 1298.5 ±0.3% | 5.20 |
| canterbury/xargs.1 | 4227 | 42.7 | 183.4 ±0.1% | 801.4 ±0.0% | 4.37 |
| canterbury-large/E.coli | 4638690 | 30.0 | 268.8 ±0.3% | 1101.0 ±1.0% | 4.10 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 300.3 ±0.8% | 1110.3 ±0.5% | 3.70 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 333.5 ±0.2% | 1307.7 ±0.5% | 3.92 |
| http/html-1kx1024 | 1048576 | 39.3 | 187.9 ±0.1% | 453.7 ±0.1% | 2.41 |
| http/html-16kx64 | 1048576 | 21.9 | 334.4 ±0.3% | 1284.1 ±0.3% | 3.84 |
| http/html-1m | 1048576 | 17.7 | 454.2 ±0.1% | 1715.2 ±0.7% | 3.78 |
| http/json-1kx1024 | 1048576 | 21.9 | 278.9 ±0.1% | 545.8 ±0.3% | 1.96 |
| http/json-16kx64 | 1048576 | 12.6 | 468.1 ±0.2% | 1697.4 ±0.1% | 3.63 |
| http/json-1m | 1048576 | 12.2 | 529.4 ±0.4% | 2098.4 ±0.7% | 3.96 |
| http/js-1kx1024 | 1048576 | 44.5 | 158.4 ±0.0% | 375.6 ±0.0% | 2.37 |
| http/js-16kx64 | 1048576 | 26.0 | 287.5 ±0.2% | 1156.8 ±0.2% | 4.02 |
| http/js-1m | 1048576 | 19.0 | 429.1 ±0.4% | 1656.7 ±1.1% | 3.86 |
| http/css-1kx1024 | 1048576 | 29.5 | 234.1 ±0.1% | 495.5 ±0.1% | 2.12 |
| http/css-16kx64 | 1048576 | 15.9 | 422.0 ±0.1% | 1503.9 ±0.2% | 3.56 |
| http/css-1m | 1048576 | 3.6 | 1771.1 ±0.5% | 4937.8 ±1.0% | 2.79 |
| shuffled/dickens-1m | 1048576 | 58.8 | 153.2 ±0.2% | 1252.9 ±0.6% | 8.18 |

## Decision 14's claims, each off against the fast paths with all on, libzstd level 3

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | Z1 interleaved streams off | Z2 pairs off | Z4 chunk copies off | Z5 block in input off | Z6 window once off |
|---|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 953.4 ±0.6% | 0.94 ±0.9% | 1.00 ±0.8% | 0.59 ±1.0% | 0.97 ±1.1% | 0.39 ±0.5% |
| silesia/mozilla | 51220480 | 35.6 | 1221.9 ±2.1% | 0.73 ±1.1% | 1.01 ±1.4% | 0.60 ±0.9% | 0.98 ±0.9% | 0.44 ±0.8% |
| silesia/mr | 9970564 | 35.6 | 1125.5 ±0.5% | 0.82 ±0.6% | 1.01 ±0.6% | 0.57 ±0.2% | 0.97 ±0.9% | 0.39 ±0.7% |
| silesia/nci | 33553445 | 8.4 | 2120.1 ±0.5% | 0.92 ±0.6% | 1.00 ±0.8% | 0.65 ±0.3% | 0.99 ±0.9% | 0.45 ±0.9% |
| silesia/ooffice | 6152192 | 50.8 | 1026.3 ±0.3% | 0.62 ±0.5% | 1.00 ±0.3% | 0.59 ±0.3% | 0.98 ±0.4% | 0.45 ±0.4% |
| silesia/osdb | 10085684 | 34.7 | 1434.7 ±0.5% | 0.67 ±0.2% | 1.00 ±0.6% | 0.69 ±1.1% | 0.97 ±0.5% | 0.46 ±0.4% |
| silesia/reymont | 6627202 | 29.2 | 1038.8 ±0.4% | 0.95 ±0.7% | 1.00 ±0.3% | 0.62 ±0.7% | 0.97 ±0.4% | 0.41 ±0.6% |
| silesia/samba | 21606400 | 22.9 | 1613.1 ±0.8% | 0.92 ±0.7% | 1.00 ±0.7% | 0.63 ±0.4% | 0.98 ±1.0% | 0.42 ±0.4% |
| silesia/sao | 7251944 | 76.2 | 975.2 ±0.9% | 0.52 ±0.5% | 1.00 ±0.7% | 0.70 ±0.4% | 0.98 ±0.6% | 0.53 ±0.3% |
| silesia/webster | 41458703 | 29.2 | 1045.7 ±0.9% | 0.93 ±1.1% | 1.00 ±0.2% | 0.62 ±1.0% | 0.96 ±2.3% | 0.41 ±0.9% |
| silesia/x-ray | 8474240 | 71.8 | 959.1 ±0.3% | 0.51 ±0.5% | 1.00 ±0.8% | 0.65 ±0.3% | 0.97 ±0.6% | 0.48 ±0.3% |
| silesia/xml | 5345280 | 11.9 | 2244.7 ±0.4% | 0.92 ±0.6% | 1.00 ±0.6% | 0.61 ±0.6% | 0.99 ±0.9% | 0.41 ±0.8% |
| canterbury/alice29.txt | 152089 | 37.5 | 1028.0 ±0.2% | 0.94 ±0.2% | 1.00 ±0.1% | 0.53 ±0.1% | 0.99 ±0.0% | 0.36 ±0.3% |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1138.8 ±0.1% | 0.85 ±0.1% | 0.98 ±0.1% | 0.51 ±0.1% | 0.99 ±0.2% | 0.37 ±0.3% |
| canterbury/cp.html | 24603 | 34.4 | 1339.3 ±0.1% | 0.63 ±0.2% | 1.00 ±0.2% | 0.63 ±0.5% | 0.99 ±0.2% | 0.45 ±0.1% |
| canterbury/fields.c | 11150 | 30.3 | 1135.0 ±0.1% | 0.81 ±0.1% | 1.00 ±0.2% | 0.59 ±0.1% | 0.98 ±0.2% | 0.41 ±0.1% |
| canterbury/grammar.lsp | 3721 | 34.8 | 827.4 ±0.2% | 0.79 ±0.1% | 1.00 ±0.1% | 0.67 ±0.2% | 0.99 ±0.2% | 0.49 ±0.1% |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1272.7 ±0.5% | 0.86 ±0.3% | 1.01 ±0.4% | 0.58 ±0.2% | 1.00 ±0.4% | 0.39 ±0.4% |
| canterbury/lcet10.txt | 426754 | 33.0 | 1267.2 ±0.2% | 0.89 ±0.1% | 1.00 ±0.2% | 0.53 ±0.1% | 0.99 ±0.1% | 0.35 ±0.3% |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1078.3 ±0.2% | 0.91 ±0.1% | 0.99 ±0.1% | 0.52 ±0.1% | 0.99 ±0.2% | 0.36 ±0.5% |
| canterbury/ptt5 | 513216 | 10.6 | 2559.8 ±0.6% | 0.81 ±0.5% | 1.01 ±2.1% | 0.55 ±0.1% | 1.01 ±0.9% | 0.44 ±0.4% |
| canterbury/sum | 38240 | 35.0 | 1298.3 ±0.1% | 0.64 ±0.1% | 1.00 ±0.1% | 0.64 ±0.5% | 0.99 ±0.2% | 0.45 ±0.1% |
| canterbury/xargs.1 | 4227 | 42.7 | 800.5 ±0.2% | 0.74 ±0.1% | 1.00 ±0.1% | 0.64 ±0.6% | 0.98 ±0.2% | 0.47 ±0.3% |
| canterbury-large/E.coli | 4638690 | 30.0 | 1095.6 ±1.1% | 0.98 ±0.6% | 1.00 ±0.9% | 0.58 ±0.9% | 0.98 ±0.5% | 0.36 ±0.8% |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1106.9 ±0.8% | 0.97 ±0.9% | 1.00 ±0.8% | 0.61 ±0.5% | 0.98 ±0.5% | 0.39 ±0.6% |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1304.5 ±0.6% | 0.89 ±0.5% | 1.00 ±0.8% | 0.61 ±0.7% | 0.98 ±0.7% | 0.41 ±0.8% |
| http/html-1kx1024 | 1048576 | 39.3 | 453.7 ±0.1% | 0.86 ±0.0% | 1.00 ±0.1% | 0.78 ±0.0% | 0.99 ±0.4% | 0.67 ±0.1% |
| http/html-16kx64 | 1048576 | 21.9 | 1283.8 ±0.3% | 0.83 ±0.3% | 1.00 ±0.3% | 0.62 ±0.1% | 0.99 ±0.1% | 0.46 ±0.3% |
| http/html-1m | 1048576 | 17.7 | 1705.2 ±0.8% | 0.94 ±0.8% | 1.00 ±0.5% | 0.60 ±0.5% | 0.99 ±0.7% | 0.40 ±0.5% |
| http/json-1kx1024 | 1048576 | 21.9 | 547.2 ±0.0% | 0.98 ±0.1% | 1.00 ±0.1% | 0.81 ±0.1% | 0.98 ±0.2% | 0.68 ±0.0% |
| http/json-16kx64 | 1048576 | 12.6 | 1693.6 ±0.2% | 0.85 ±0.1% | 1.00 ±0.2% | 0.64 ±0.1% | 0.99 ±0.3% | 0.47 ±0.1% |
| http/json-1m | 1048576 | 12.2 | 2094.1 ±0.5% | 0.88 ±0.4% | 1.00 ±0.4% | 0.59 ±0.4% | 0.99 ±0.9% | 0.40 ±0.5% |
| http/js-1kx1024 | 1048576 | 44.5 | 375.1 ±0.1% | 0.86 ±0.2% | 1.00 ±0.1% | 0.78 ±0.1% | 0.99 ±0.1% | 0.67 ±0.1% |
| http/js-16kx64 | 1048576 | 26.0 | 1154.0 ±0.1% | 0.82 ±0.2% | 1.00 ±0.3% | 0.61 ±0.1% | 0.99 ±0.1% | 0.45 ±0.3% |
| http/js-1m | 1048576 | 19.0 | 1653.0 ±1.0% | 0.92 ±0.4% | 1.00 ±0.5% | 0.60 ±0.3% | 0.99 ±0.5% | 0.40 ±0.4% |
| http/css-1kx1024 | 1048576 | 29.5 | 496.8 ±0.1% | 0.94 ±0.1% | 1.00 ±0.1% | 0.79 ±0.1% | 0.99 ±0.1% | 0.66 ±0.1% |
| http/css-16kx64 | 1048576 | 15.9 | 1507.3 ±0.5% | 0.89 ±0.2% | 1.00 ±0.1% | 0.65 ±0.2% | 0.99 ±0.1% | 0.45 ±0.1% |
| http/css-1m | 1048576 | 3.6 | 4943.4 ±0.4% | 0.96 ±0.4% | 1.00 ±0.3% | 0.70 ±0.4% | 0.99 ±1.0% | 0.46 ±0.3% |
| shuffled/dickens-1m | 1048576 | 58.8 | 1251.1 ±0.4% | 0.52 ±0.3% | 0.86 ±0.4% | 0.74 ±0.2% | 0.98 ±0.5% | 0.55 ±0.5% |

## Encoding speed

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Level | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 1 | 336.1 ± 0.9% | 139.3 ± 1.1% | 0.41 |
| silesia/dickens | 10192446 | 3 | 146.9 ± 1.3% | 93.1 ± 0.3% | 0.63 |
| silesia/mozilla | 51220480 | 1 | 483.6 ± 0.5% | 191.4 ± 0.3% | 0.40 |
| silesia/mozilla | 51220480 | 3 | 197.4 ± 0.2% | 108.7 ± 0.2% | 0.55 |
| silesia/mr | 9970564 | 1 | 443.4 ± 0.5% | 170.0 ± 1.0% | 0.38 |
| silesia/mr | 9970564 | 3 | 167.5 ± 1.2% | 96.3 ± 0.9% | 0.58 |
| silesia/nci | 33553445 | 1 | 975.6 ± 0.9% | 438.8 ± 0.3% | 0.45 |
| silesia/nci | 33553445 | 3 | 623.5 ± 1.2% | 295.9 ± 0.2% | 0.47 |
| silesia/ooffice | 6152192 | 1 | 398.6 ± 0.2% | 146.5 ± 0.5% | 0.37 |
| silesia/ooffice | 6152192 | 3 | 142.3 ± 1.0% | 79.3 ± 0.8% | 0.56 |
| silesia/osdb | 10085684 | 1 | 482.6 ± 0.7% | 205.9 ± 0.5% | 0.43 |
| silesia/osdb | 10085684 | 3 | 187.8 ± 1.1% | 104.6 ± 0.6% | 0.56 |
| silesia/reymont | 6627202 | 1 | 350.1 ± 0.5% | 167.9 ± 0.6% | 0.48 |
| silesia/reymont | 6627202 | 3 | 184.0 ± 0.7% | 119.1 ± 0.8% | 0.65 |
| silesia/samba | 21606400 | 1 | 575.0 ± 1.2% | 251.7 ± 0.6% | 0.44 |
| silesia/samba | 21606400 | 3 | 280.4 ± 1.3% | 164.2 ± 1.3% | 0.59 |
| silesia/sao | 7251944 | 1 | 374.6 ± 0.1% | 129.6 ± 0.7% | 0.35 |
| silesia/sao | 7251944 | 3 | 107.8 ± 1.1% | 64.6 ± 1.2% | 0.60 |
| silesia/webster | 41458703 | 1 | 391.7 ± 0.5% | 165.9 ± 0.3% | 0.42 |
| silesia/webster | 41458703 | 3 | 174.0 ± 1.1% | 108.1 ± 0.4% | 0.62 |
| silesia/x-ray | 8474240 | 1 | 729.2 ± 0.8% | 141.1 ± 0.5% | 0.19 |
| silesia/x-ray | 8474240 | 3 | 105.2 ± 0.7% | 69.9 ± 0.5% | 0.66 |
| silesia/xml | 5345280 | 1 | 802.9 ± 0.2% | 327.1 ± 0.5% | 0.41 |
| silesia/xml | 5345280 | 3 | 502.8 ± 0.5% | 266.9 ± 0.7% | 0.53 |
| canterbury/alice29.txt | 152089 | 1 | 315.2 ± 0.4% | 150.6 ± 0.6% | 0.48 |
| canterbury/alice29.txt | 152089 | 3 | 215.7 ± 0.3% | 125.9 ± 0.8% | 0.58 |
| canterbury/asyoulik.txt | 125179 | 1 | 349.5 ± 0.1% | 142.7 ± 0.3% | 0.41 |
| canterbury/asyoulik.txt | 125179 | 3 | 222.1 ± 0.2% | 117.5 ± 0.6% | 0.53 |
| canterbury/cp.html | 24603 | 1 | 496.3 ± 0.3% | 212.3 ± 0.3% | 0.43 |
| canterbury/cp.html | 24603 | 3 | 354.9 ± 0.3% | 188.5 ± 0.4% | 0.53 |
| canterbury/fields.c | 11150 | 1 | 398.3 ± 1.0% | 201.3 ± 0.6% | 0.51 |
| canterbury/fields.c | 11150 | 3 | 366.5 ± 0.9% | 196.4 ± 0.4% | 0.54 |
| canterbury/grammar.lsp | 3721 | 1 | 356.5 ± 0.8% | 169.0 ± 0.5% | 0.47 |
| canterbury/grammar.lsp | 3721 | 3 | 316.8 ± 0.6% | 158.6 ± 0.2% | 0.50 |
| canterbury/kennedy.xls | 1029744 | 1 | 561.4 ± 0.2% | 229.9 ± 0.2% | 0.41 |
| canterbury/kennedy.xls | 1029744 | 3 | 395.0 ± 0.6% | 164.1 ± 0.6% | 0.42 |
| canterbury/lcet10.txt | 426754 | 1 | 343.6 ± 0.5% | 157.4 ± 0.4% | 0.46 |
| canterbury/lcet10.txt | 426754 | 3 | 202.5 ± 0.5% | 127.3 ± 0.9% | 0.63 |
| canterbury/plrabn12.txt | 481861 | 1 | 327.6 ± 0.2% | 133.6 ± 0.1% | 0.41 |
| canterbury/plrabn12.txt | 481861 | 3 | 166.2 ± 0.4% | 104.2 ± 0.7% | 0.63 |
| canterbury/ptt5 | 513216 | 1 | 1082.8 ± 1.0% | 447.9 ± 0.6% | 0.41 |
| canterbury/ptt5 | 513216 | 3 | 688.2 ± 0.4% | 351.7 ± 0.7% | 0.51 |
| canterbury/sum | 38240 | 1 | 524.2 ± 0.6% | 202.1 ± 0.4% | 0.39 |
| canterbury/sum | 38240 | 3 | 373.6 ± 0.7% | 167.5 ± 0.8% | 0.45 |
| canterbury/xargs.1 | 4227 | 1 | 340.6 ± 0.2% | 162.8 ± 0.3% | 0.48 |
| canterbury/xargs.1 | 4227 | 3 | 277.3 ± 0.6% | 148.2 ± 0.2% | 0.53 |
| canterbury-large/E.coli | 4638690 | 1 | 325.7 ± 0.5% | 154.9 ± 0.5% | 0.48 |
| canterbury-large/E.coli | 4638690 | 3 | 219.9 ± 0.6% | 142.5 ± 0.5% | 0.65 |
| canterbury-large/bible.txt | 4047392 | 1 | 347.7 ± 0.6% | 165.5 ± 0.6% | 0.48 |
| canterbury-large/bible.txt | 4047392 | 3 | 184.1 ± 0.9% | 119.5 ± 0.3% | 0.65 |
| canterbury-large/world192.txt | 2473400 | 1 | 416.3 ± 0.2% | 181.3 ± 0.3% | 0.44 |
| canterbury-large/world192.txt | 2473400 | 3 | 215.2 ± 0.7% | 133.5 ± 0.7% | 0.62 |
| http/html-1kx1024 | 1048576 | 1 | 197.4 ± 0.2% | 94.9 ± 0.1% | 0.48 |
| http/html-1kx1024 | 1048576 | 3 | 177.7 ± 0.1% | 88.3 ± 0.5% | 0.50 |
| http/html-16kx64 | 1048576 | 1 | 440.4 ± 0.1% | 239.5 ± 0.4% | 0.54 |
| http/html-16kx64 | 1048576 | 3 | 385.8 ± 0.4% | 218.2 ± 0.6% | 0.57 |
| http/html-1m | 1048576 | 1 | 541.4 ± 0.2% | 260.8 ± 0.4% | 0.48 |
| http/html-1m | 1048576 | 3 | 359.8 ± 0.7% | 211.9 ± 0.8% | 0.59 |
| http/json-1kx1024 | 1048576 | 1 | 235.6 ± 0.1% | 115.2 ± 0.1% | 0.49 |
| http/json-1kx1024 | 1048576 | 3 | 228.0 ± 0.1% | 109.4 ± 0.3% | 0.48 |
| http/json-16kx64 | 1048576 | 1 | 708.9 ± 0.1% | 348.3 ± 0.2% | 0.49 |
| http/json-16kx64 | 1048576 | 3 | 633.7 ± 0.5% | 317.9 ± 0.5% | 0.50 |
| http/json-1m | 1048576 | 1 | 836.3 ± 0.3% | 366.9 ± 0.4% | 0.44 |
| http/json-1m | 1048576 | 3 | 536.2 ± 0.6% | 292.4 ± 0.3% | 0.55 |
| http/js-1kx1024 | 1048576 | 1 | 181.5 ± 0.1% | 85.1 ± 0.3% | 0.47 |
| http/js-1kx1024 | 1048576 | 3 | 158.1 ± 0.1% | 79.9 ± 0.5% | 0.51 |
| http/js-16kx64 | 1048576 | 1 | 384.0 ± 0.2% | 204.2 ± 0.2% | 0.53 |
| http/js-16kx64 | 1048576 | 3 | 336.0 ± 0.4% | 188.8 ± 0.5% | 0.56 |
| http/js-1m | 1048576 | 1 | 517.2 ± 0.4% | 241.7 ± 0.6% | 0.47 |
| http/js-1m | 1048576 | 3 | 335.3 ± 0.7% | 196.6 ± 0.6% | 0.59 |
| http/css-1kx1024 | 1048576 | 1 | 216.7 ± 0.4% | 105.4 ± 0.1% | 0.49 |
| http/css-1kx1024 | 1048576 | 3 | 203.2 ± 0.1% | 99.5 ± 0.6% | 0.49 |
| http/css-16kx64 | 1048576 | 1 | 554.7 ± 0.1% | 273.3 ± 0.1% | 0.49 |
| http/css-16kx64 | 1048576 | 3 | 516.5 ± 0.4% | 260.5 ± 0.5% | 0.50 |
| http/css-1m | 1048576 | 1 | 2303.9 ± 0.5% | 851.6 ± 0.4% | 0.37 |
| http/css-1m | 1048576 | 3 | 1730.7 ± 0.3% | 852.4 ± 0.5% | 0.49 |
| shuffled/dickens-1m | 1048576 | 1 | 967.8 ± 0.3% | 370.8 ± 0.3% | 0.38 |
| shuffled/dickens-1m | 1048576 | 3 | 117.7 ± 0.5% | 160.1 ± 0.4% | 1.36 |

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
| silesia/dickens | 10192446 | 35.9 | 970.3 ±0.8% | 922.5 ±0.7% | 0.95 |
| silesia/mozilla | 51220480 | 35.6 | 1201.3 ±1.9% | 1221.4 ±2.2% | 1.02 |
| silesia/mr | 9970564 | 35.6 | 1125.4 ±0.8% | 1096.9 ±0.8% | 0.97 |
| silesia/nci | 33553445 | 8.4 | 2094.6 ±0.9% | 2095.7 ±1.5% | 1.00 |
| silesia/ooffice | 6152192 | 50.8 | 1008.4 ±0.6% | 1012.2 ±0.8% | 1.00 |
| silesia/osdb | 10085684 | 34.7 | 1419.4 ±1.0% | 1396.7 ±1.4% | 0.98 |
| silesia/reymont | 6627202 | 29.2 | 1047.9 ±0.6% | 1001.5 ±1.0% | 0.96 |
| silesia/samba | 21606400 | 22.9 | 1647.1 ±0.8% | 1597.6 ±1.1% | 0.97 |
| silesia/sao | 7251944 | 76.2 | 904.2 ±0.6% | 977.0 ±0.7% | 1.08 |
| silesia/webster | 41458703 | 29.2 | 1052.6 ±0.5% | 1012.0 ±0.8% | 0.96 |
| silesia/x-ray | 8474240 | 71.8 | 875.3 ±0.8% | 954.2 ±0.8% | 1.09 |
| silesia/xml | 5345280 | 11.9 | 2167.1 ±0.4% | 2212.6 ±0.9% | 1.02 |
| canterbury/alice29.txt | 152089 | 37.5 | 1030.2 ±0.3% | 1026.4 ±0.1% | 1.00 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1156.4 ±0.0% | 1136.6 ±0.1% | 0.98 |
| canterbury/cp.html | 24603 | 34.4 | 1297.7 ±0.4% | 1333.0 ±0.1% | 1.03 |
| canterbury/fields.c | 11150 | 30.3 | 1094.8 ±0.1% | 1116.9 ±0.0% | 1.02 |
| canterbury/grammar.lsp | 3721 | 34.8 | 812.0 ±0.3% | 823.4 ±0.2% | 1.01 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1353.8 ±0.4% | 1264.1 ±0.2% | 0.93 |
| canterbury/lcet10.txt | 426754 | 33.0 | 1260.2 ±0.1% | 1257.7 ±0.5% | 1.00 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1102.4 ±0.3% | 1046.0 ±0.5% | 0.95 |
| canterbury/ptt5 | 513216 | 10.6 | 2346.2 ±0.2% | 2587.4 ±0.1% | 1.10 |
| canterbury/sum | 38240 | 35.0 | 1312.7 ±0.1% | 1291.3 ±0.1% | 0.98 |
| canterbury/xargs.1 | 4227 | 42.7 | 803.7 ±0.2% | 799.0 ±0.0% | 0.99 |
| canterbury-large/E.coli | 4638690 | 30.0 | 1110.4 ±0.6% | 1059.7 ±0.6% | 0.95 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1128.1 ±0.8% | 1073.0 ±0.8% | 0.95 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1308.4 ±0.7% | 1274.2 ±0.7% | 0.97 |
| http/html-1kx1024 | 1048576 | 39.3 | 468.4 ±0.1% | 478.1 ±0.1% | 1.02 |
| http/html-16kx64 | 1048576 | 21.9 | 1277.4 ±0.1% | 1278.2 ±0.4% | 1.00 |
| http/html-1m | 1048576 | 17.7 | 1682.1 ±0.5% | 1679.9 ±0.2% | 1.00 |
| http/json-1kx1024 | 1048576 | 21.9 | 542.4 ±0.1% | 573.0 ±0.2% | 1.06 |
| http/json-16kx64 | 1048576 | 12.6 | 1660.0 ±0.1% | 1698.7 ±0.1% | 1.02 |
| http/json-1m | 1048576 | 12.2 | 1969.1 ±0.4% | 2076.0 ±0.3% | 1.05 |
| http/js-1kx1024 | 1048576 | 44.5 | 407.8 ±0.1% | 391.0 ±0.1% | 0.96 |
| http/js-16kx64 | 1048576 | 26.0 | 1163.7 ±0.2% | 1151.4 ±0.3% | 0.99 |
| http/js-1m | 1048576 | 19.0 | 1625.8 ±0.4% | 1611.3 ±0.9% | 0.99 |
| http/css-1kx1024 | 1048576 | 29.5 | 494.6 ±0.1% | 519.2 ±0.1% | 1.05 |
| http/css-16kx64 | 1048576 | 15.9 | 1523.1 ±0.2% | 1508.5 ±0.2% | 0.99 |
| http/css-1m | 1048576 | 3.6 | 5161.5 ±0.5% | 4863.4 ±0.6% | 0.94 |
| shuffled/dickens-1m | 1048576 | 58.8 | 1218.0 ±0.5% | 1231.3 ±0.6% | 1.01 |
