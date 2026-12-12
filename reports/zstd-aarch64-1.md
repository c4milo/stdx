# bench-zstd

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
| libzstd | 1.5.7 |

## Decoding, libzstd level 3

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 943.6 ±0.5% | 889.1 ±0.3% | 0.94 |
| silesia/mozilla | 51220480 | 35.6 | 1180.1 ±0.5% | 1176.3 ±0.9% | 1.00 |
| silesia/mr | 9970564 | 35.6 | 1110.9 ±12.0% | 1065.1 ±21.3% | 0.96 |
| silesia/nci | 33553445 | 8.4 | 2004.9 ±2.1% | 1971.8 ±2.7% | 0.98 |
| silesia/ooffice | 6152192 | 50.8 | 999.8 ±0.2% | 1003.4 ±0.5% | 1.00 |
| silesia/osdb | 10085684 | 34.7 | 1407.0 ±0.5% | 1352.2 ±0.4% | 0.96 |
| silesia/reymont | 6627202 | 29.2 | 1018.6 ±0.2% | 963.8 ±0.2% | 0.95 |
| silesia/samba | 21606400 | 22.9 | 1615.8 ±1.5% | 1547.3 ±0.5% | 0.96 |
| silesia/sao | 7251944 | 76.2 | 890.3 ±0.5% | 959.8 ±0.5% | 1.08 |
| silesia/webster | 41458703 | 29.2 | 1021.1 ±0.5% | 979.4 ±1.3% | 0.96 |
| silesia/x-ray | 8474240 | 71.8 | 863.4 ±0.3% | 935.6 ±0.5% | 1.08 |
| silesia/xml | 5345280 | 11.9 | 2140.4 ±0.6% | 2160.2 ±0.5% | 1.01 |
| canterbury/alice29.txt | 152089 | 37.5 | 1032.5 ±0.1% | 1026.7 ±0.1% | 0.99 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1156.8 ±0.2% | 1138.2 ±0.2% | 0.98 |
| canterbury/cp.html | 24603 | 34.4 | 1303.1 ±0.2% | 1334.1 ±0.1% | 1.02 |
| canterbury/fields.c | 11150 | 30.3 | 1094.6 ±0.1% | 1129.4 ±0.3% | 1.03 |
| canterbury/grammar.lsp | 3721 | 34.8 | 813.5 ±0.2% | 823.3 ±0.2% | 1.01 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1350.3 ±0.4% | 1256.7 ±0.8% | 0.93 |
| canterbury/lcet10.txt | 426754 | 33.0 | 1258.2 ±0.1% | 1261.7 ±0.4% | 1.00 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1097.0 ±0.3% | 1061.9 ±0.1% | 0.97 |
| canterbury/ptt5 | 513216 | 10.6 | 2336.0 ±0.3% | 2553.6 ±0.8% | 1.09 |
| canterbury/sum | 38240 | 35.0 | 1312.5 ±0.2% | 1295.4 ±0.1% | 0.99 |
| canterbury/xargs.1 | 4227 | 42.7 | 803.0 ±0.2% | 798.5 ±0.2% | 0.99 |
| canterbury-large/E.coli | 4638690 | 30.0 | 1121.4 ±0.1% | 1065.2 ±0.5% | 0.95 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1105.6 ±0.7% | 1046.5 ±0.6% | 0.95 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1260.5 ±0.3% | 1253.0 ±0.3% | 0.99 |
| http/html-1kx1024 | 1048576 | 39.3 | 466.7 ±0.2% | 451.8 ±0.2% | 0.97 |
| http/html-16kx64 | 1048576 | 21.9 | 1281.8 ±0.2% | 1272.6 ±0.4% | 0.99 |
| http/html-1m | 1048576 | 17.7 | 1671.8 ±0.2% | 1647.4 ±0.3% | 0.99 |
| http/json-1kx1024 | 1048576 | 21.9 | 539.2 ±0.4% | 544.3 ±0.3% | 1.01 |
| http/json-16kx64 | 1048576 | 12.6 | 1658.9 ±0.1% | 1684.4 ±0.1% | 1.02 |
| http/json-1m | 1048576 | 12.2 | 1959.5 ±0.2% | 2048.8 ±0.6% | 1.05 |
| http/js-1kx1024 | 1048576 | 44.5 | 406.8 ±0.1% | 373.3 ±0.1% | 0.92 |
| http/js-16kx64 | 1048576 | 26.0 | 1168.0 ±0.2% | 1140.4 ±0.4% | 0.98 |
| http/js-1m | 1048576 | 19.0 | 1620.0 ±0.6% | 1604.9 ±0.4% | 0.99 |
| http/css-1kx1024 | 1048576 | 29.5 | 492.5 ±0.1% | 493.5 ±0.2% | 1.00 |
| http/css-16kx64 | 1048576 | 15.9 | 1524.8 ±0.2% | 1503.0 ±0.1% | 0.99 |
| http/css-1m | 1048576 | 3.6 | 5113.2 ±0.2% | 4865.5 ±2.2% | 0.95 |
| shuffled/dickens-1m | 1048576 | 58.8 | 1208.5 ±0.1% | 1222.9 ±0.5% | 1.01 |

## stdx's fast paths against its checked path, libzstd level 3

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | Checked, MB/s | Fast, MB/s | Fast / checked |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 239.3 ±2.2% | 896.6 ±8.5% | 3.75 |
| silesia/mozilla | 51220480 | 35.6 | 277.4 ±0.2% | 1176.1 ±1.3% | 4.24 |
| silesia/mr | 9970564 | 35.6 | 243.2 ±0.6% | 1075.1 ±0.7% | 4.42 |
| silesia/nci | 33553445 | 8.4 | 674.9 ±1.7% | 1939.4 ±1.8% | 2.87 |
| silesia/ooffice | 6152192 | 50.8 | 193.7 ±0.4% | 1006.8 ±2.4% | 5.20 |
| silesia/osdb | 10085684 | 34.7 | 303.0 ±0.7% | 1360.8 ±0.6% | 4.49 |
| silesia/reymont | 6627202 | 29.2 | 286.3 ±0.5% | 995.9 ±0.4% | 3.48 |
| silesia/samba | 21606400 | 22.9 | 446.2 ±1.4% | 1532.9 ±2.2% | 3.44 |
| silesia/sao | 7251944 | 76.2 | 164.1 ±0.7% | 967.7 ±0.8% | 5.90 |
| silesia/webster | 41458703 | 29.2 | 283.3 ±0.8% | 1000.2 ±1.7% | 3.53 |
| silesia/x-ray | 8474240 | 71.8 | 153.0 ±0.6% | 944.4 ±0.4% | 6.17 |
| silesia/xml | 5345280 | 11.9 | 628.6 ±0.3% | 2219.3 ±0.2% | 3.53 |
| canterbury/alice29.txt | 152089 | 37.5 | 221.8 ±0.3% | 1026.9 ±0.1% | 4.63 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 207.8 ±0.3% | 1138.5 ±0.1% | 5.48 |
| canterbury/cp.html | 24603 | 34.4 | 253.2 ±0.1% | 1335.4 ±0.1% | 5.27 |
| canterbury/fields.c | 11150 | 30.3 | 250.4 ±0.1% | 1127.5 ±0.1% | 4.50 |
| canterbury/grammar.lsp | 3721 | 34.8 | 213.4 ±0.2% | 821.3 ±0.1% | 3.85 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 298.2 ±0.7% | 1263.7 ±0.1% | 4.24 |
| canterbury/lcet10.txt | 426754 | 33.0 | 265.9 ±1.1% | 1260.4 ±0.3% | 4.74 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 219.4 ±0.2% | 1073.4 ±0.2% | 4.89 |
| canterbury/ptt5 | 513216 | 10.6 | 472.4 ±0.1% | 2589.0 ±1.5% | 5.48 |
| canterbury/sum | 38240 | 35.0 | 250.0 ±0.3% | 1294.6 ±0.3% | 5.18 |
| canterbury/xargs.1 | 4227 | 42.7 | 182.6 ±0.8% | 799.1 ±0.1% | 4.38 |
| canterbury-large/E.coli | 4638690 | 30.0 | 265.3 ±1.1% | 1082.5 ±0.4% | 4.08 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 297.0 ±0.2% | 1082.8 ±0.2% | 3.65 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 330.3 ±0.6% | 1281.1 ±0.3% | 3.88 |
| http/html-1kx1024 | 1048576 | 39.3 | 187.5 ±0.3% | 452.7 ±0.1% | 2.41 |
| http/html-16kx64 | 1048576 | 21.9 | 334.6 ±0.1% | 1282.7 ±0.3% | 3.83 |
| http/html-1m | 1048576 | 17.7 | 450.9 ±0.1% | 1695.6 ±0.4% | 3.76 |
| http/json-1kx1024 | 1048576 | 21.9 | 278.3 ±0.2% | 544.4 ±0.1% | 1.96 |
| http/json-16kx64 | 1048576 | 12.6 | 467.4 ±0.3% | 1692.0 ±0.2% | 3.62 |
| http/json-1m | 1048576 | 12.2 | 526.8 ±0.2% | 2075.5 ±0.6% | 3.94 |
| http/js-1kx1024 | 1048576 | 44.5 | 157.7 ±0.2% | 374.3 ±0.2% | 2.37 |
| http/js-16kx64 | 1048576 | 26.0 | 286.1 ±0.3% | 1154.1 ±0.3% | 4.03 |
| http/js-1m | 1048576 | 19.0 | 428.7 ±0.3% | 1641.9 ±0.2% | 3.83 |
| http/css-1kx1024 | 1048576 | 29.5 | 233.7 ±0.1% | 494.6 ±0.1% | 2.12 |
| http/css-16kx64 | 1048576 | 15.9 | 422.8 ±0.2% | 1505.2 ±0.3% | 3.56 |
| http/css-1m | 1048576 | 3.6 | 1761.8 ±0.2% | 4863.5 ±0.8% | 2.76 |
| shuffled/dickens-1m | 1048576 | 58.8 | 152.8 ±0.2% | 1240.5 ±0.4% | 8.12 |

## Decision 14's claims, each off against the fast paths with all on, libzstd level 3

Each claim's column is its throughput with the claim off over the throughput with all on.

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Compressed, % | All on, MB/s | Z1 interleaved streams off | Z2 pairs off | Z4 chunk copies off | Z5 block in input off | Z6 window once off |
|---|---|---|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 35.9 | 929.8 ±0.6% | 0.94 ±0.4% | 1.00 ±0.3% | 0.59 ±0.8% | 0.96 ±1.2% | 0.39 ±1.6% |
| silesia/mozilla | 51220480 | 35.6 | 1174.4 ±1.8% | 0.74 ±0.5% | 1.00 ±2.1% | 0.61 ±0.5% | 0.98 ±1.4% | 0.45 ±0.6% |
| silesia/mr | 9970564 | 35.6 | 1100.8 ±0.6% | 0.82 ±0.4% | 1.00 ±0.6% | 0.56 ±0.6% | 0.96 ±0.8% | 0.39 ±2.1% |
| silesia/nci | 33553445 | 8.4 | 1976.4 ±4.9% | 0.93 ±5.8% | 1.00 ±0.8% | 0.67 ±0.9% | 0.97 ±1.7% | 0.47 ±0.8% |
| silesia/ooffice | 6152192 | 50.8 | 1010.3 ±0.3% | 0.62 ±0.3% | 1.01 ±0.4% | 0.59 ±0.2% | 0.98 ±0.5% | 0.45 ±0.6% |
| silesia/osdb | 10085684 | 34.7 | 1393.1 ±0.9% | 0.67 ±0.5% | 1.01 ±0.1% | 0.69 ±0.9% | 0.97 ±1.4% | 0.46 ±0.8% |
| silesia/reymont | 6627202 | 29.2 | 998.2 ±0.7% | 0.96 ±0.4% | 1.01 ±0.5% | 0.63 ±0.4% | 0.97 ±0.8% | 0.41 ±1.0% |
| silesia/samba | 21606400 | 22.9 | 1562.1 ±1.6% | 0.92 ±1.4% | 1.00 ±1.5% | 0.63 ±0.9% | 0.98 ±1.4% | 0.42 ±1.2% |
| silesia/sao | 7251944 | 76.2 | 964.1 ±0.3% | 0.52 ±0.2% | 1.00 ±0.7% | 0.69 ±0.4% | 0.98 ±0.4% | 0.53 ±0.2% |
| silesia/webster | 41458703 | 29.2 | 991.2 ±0.5% | 0.93 ±1.4% | 1.00 ±1.4% | 0.63 ±0.7% | 0.97 ±1.0% | 0.43 ±0.3% |
| silesia/x-ray | 8474240 | 71.8 | 945.2 ±1.2% | 0.51 ±0.5% | 1.00 ±1.2% | 0.65 ±0.5% | 0.97 ±3.8% | 0.48 ±0.7% |
| silesia/xml | 5345280 | 11.9 | 2219.1 ±0.4% | 0.92 ±0.7% | 1.00 ±0.5% | 0.61 ±0.5% | 0.99 ±0.3% | 0.41 ±0.4% |
| canterbury/alice29.txt | 152089 | 37.5 | 1026.9 ±0.2% | 0.94 ±0.1% | 1.00 ±0.1% | 0.53 ±0.1% | 0.99 ±0.1% | 0.36 ±1.0% |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1138.5 ±0.1% | 0.85 ±0.1% | 0.98 ±0.0% | 0.51 ±0.1% | 0.99 ±0.1% | 0.37 ±0.5% |
| canterbury/cp.html | 24603 | 34.4 | 1340.9 ±0.2% | 0.63 ±0.1% | 1.00 ±0.1% | 0.62 ±0.7% | 0.98 ±0.2% | 0.44 ±0.4% |
| canterbury/fields.c | 11150 | 30.3 | 1133.4 ±0.1% | 0.81 ±0.1% | 1.00 ±0.1% | 0.58 ±0.3% | 0.99 ±0.1% | 0.41 ±0.4% |
| canterbury/grammar.lsp | 3721 | 34.8 | 822.8 ±0.2% | 0.79 ±0.1% | 1.00 ±0.2% | 0.67 ±0.5% | 0.99 ±0.1% | 0.49 ±0.8% |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1262.6 ±0.2% | 0.86 ±0.1% | 1.01 ±0.1% | 0.58 ±0.2% | 1.00 ±0.2% | 0.39 ±0.4% |
| canterbury/lcet10.txt | 426754 | 33.0 | 1263.1 ±0.1% | 0.89 ±0.1% | 1.00 ±0.3% | 0.53 ±0.2% | 0.99 ±0.2% | 0.35 ±0.3% |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1072.5 ±0.1% | 0.91 ±0.1% | 0.99 ±0.1% | 0.52 ±0.5% | 0.99 ±1.2% | 0.35 ±0.8% |
| canterbury/ptt5 | 513216 | 10.6 | 2563.7 ±1.6% | 0.81 ±1.3% | 1.01 ±1.7% | 0.55 ±0.2% | 1.01 ±2.2% | 0.43 ±0.5% |
| canterbury/sum | 38240 | 35.0 | 1296.0 ±0.1% | 0.64 ±0.1% | 0.99 ±0.2% | 0.63 ±0.5% | 0.99 ±0.2% | 0.45 ±0.2% |
| canterbury/xargs.1 | 4227 | 42.7 | 799.4 ±0.3% | 0.74 ±0.1% | 1.00 ±0.1% | 0.64 ±0.3% | 0.98 ±0.1% | 0.46 ±0.7% |
| canterbury-large/E.coli | 4638690 | 30.0 | 1083.5 ±0.5% | 0.98 ±0.3% | 1.00 ±0.4% | 0.58 ±0.2% | 0.97 ±1.1% | 0.36 ±0.5% |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1081.0 ±0.9% | 0.96 ±6.2% | 1.00 ±5.4% | 0.61 ±3.1% | 0.97 ±1.4% | 0.39 ±1.1% |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1277.0 ±0.3% | 0.90 ±0.2% | 0.99 ±0.3% | 0.61 ±0.1% | 0.97 ±0.4% | 0.41 ±0.4% |
| http/html-1kx1024 | 1048576 | 39.3 | 453.3 ±0.2% | 0.86 ±0.2% | 1.00 ±0.1% | 0.78 ±0.1% | 0.99 ±0.1% | 0.66 ±0.2% |
| http/html-16kx64 | 1048576 | 21.9 | 1280.6 ±0.3% | 0.83 ±0.3% | 1.00 ±0.3% | 0.62 ±0.1% | 0.99 ±0.2% | 0.46 ±0.2% |
| http/html-1m | 1048576 | 17.7 | 1692.2 ±0.3% | 0.94 ±0.5% | 1.00 ±0.7% | 0.59 ±0.3% | 0.98 ±0.2% | 0.39 ±0.6% |
| http/json-1kx1024 | 1048576 | 21.9 | 545.9 ±0.1% | 0.98 ±0.2% | 1.00 ±0.1% | 0.81 ±0.1% | 0.98 ±0.1% | 0.68 ±0.1% |
| http/json-16kx64 | 1048576 | 12.6 | 1689.9 ±0.1% | 0.85 ±0.2% | 1.00 ±0.1% | 0.64 ±0.2% | 0.99 ±0.2% | 0.47 ±0.1% |
| http/json-1m | 1048576 | 12.2 | 2072.7 ±0.3% | 0.88 ±0.3% | 1.00 ±0.2% | 0.59 ±0.3% | 0.99 ±0.4% | 0.40 ±0.4% |
| http/js-1kx1024 | 1048576 | 44.5 | 374.7 ±0.1% | 0.86 ±0.2% | 1.00 ±0.1% | 0.78 ±0.1% | 0.99 ±0.2% | 0.67 ±0.1% |
| http/js-16kx64 | 1048576 | 26.0 | 1152.1 ±0.2% | 0.82 ±0.2% | 1.00 ±0.2% | 0.60 ±0.1% | 0.99 ±0.2% | 0.45 ±0.6% |
| http/js-1m | 1048576 | 19.0 | 1640.3 ±0.2% | 0.91 ±0.3% | 1.00 ±0.3% | 0.59 ±0.2% | 0.99 ±0.5% | 0.40 ±0.5% |
| http/css-1kx1024 | 1048576 | 29.5 | 495.4 ±0.1% | 0.94 ±0.0% | 1.00 ±0.1% | 0.79 ±0.1% | 0.99 ±0.1% | 0.66 ±0.1% |
| http/css-16kx64 | 1048576 | 15.9 | 1505.6 ±0.1% | 0.89 ±0.1% | 1.00 ±0.2% | 0.64 ±0.1% | 0.99 ±0.1% | 0.45 ±0.2% |
| http/css-1m | 1048576 | 3.6 | 4833.8 ±0.4% | 0.96 ±0.6% | 1.01 ±0.5% | 0.71 ±0.2% | 0.99 ±0.7% | 0.46 ±0.3% |
| shuffled/dickens-1m | 1048576 | 58.8 | 1234.6 ±0.3% | 0.52 ±0.1% | 0.86 ±1.0% | 0.74 ±0.1% | 0.98 ±1.2% | 0.55 ±1.9% |

## Encoding speed

A row named `<file>x<count>` codes that many slices of the file's 1 MiB payload, one after another, each as a stream of its own (decision 45). A row that repeats one file of 256 KiB or less measures an input the branch predictor has learned, the shorter the file the more: canterbury/alice29.txt, canterbury/asyoulik.txt, canterbury/cp.html, canterbury/fields.c, canterbury/grammar.lsp, canterbury/sum, canterbury/xargs.1.

| File | Octets | Level | libzstd, MB/s | stdx, MB/s | stdx / libzstd |
|---|---|---|---|---|---|
| silesia/dickens | 10192446 | 1 | 333.5 ± 0.2% | 136.8 ± 0.2% | 0.41 |
| silesia/dickens | 10192446 | 3 | 137.4 ± 0.5% | 87.8 ± 0.5% | 0.64 |
| silesia/mozilla | 51220480 | 1 | 478.7 ± 0.3% | 188.4 ± 0.2% | 0.39 |
| silesia/mozilla | 51220480 | 3 | 183.9 ± 0.3% | 102.2 ± 0.3% | 0.56 |
| silesia/mr | 9970564 | 1 | 434.7 ± 0.3% | 166.2 ± 0.1% | 0.38 |
| silesia/mr | 9970564 | 3 | 156.2 ± 0.7% | 90.9 ± 1.0% | 0.58 |
| silesia/nci | 33553445 | 1 | 946.5 ± 0.4% | 428.1 ± 0.9% | 0.45 |
| silesia/nci | 33553445 | 3 | 581.4 ± 0.6% | 281.2 ± 0.3% | 0.48 |
| silesia/ooffice | 6152192 | 1 | 392.0 ± 0.2% | 143.5 ± 0.4% | 0.37 |
| silesia/ooffice | 6152192 | 3 | 130.2 ± 0.1% | 73.9 ± 0.5% | 0.57 |
| silesia/osdb | 10085684 | 1 | 475.2 ± 0.4% | 201.5 ± 0.2% | 0.42 |
| silesia/osdb | 10085684 | 3 | 172.7 ± 0.2% | 97.5 ± 0.3% | 0.56 |
| silesia/reymont | 6627202 | 1 | 345.7 ± 0.3% | 164.8 ± 0.2% | 0.48 |
| silesia/reymont | 6627202 | 3 | 170.9 ± 0.2% | 113.1 ± 0.3% | 0.66 |
| silesia/samba | 21606400 | 1 | 564.0 ± 0.2% | 245.6 ± 0.2% | 0.44 |
| silesia/samba | 21606400 | 3 | 262.7 ± 0.5% | 154.6 ± 0.3% | 0.59 |
| silesia/sao | 7251944 | 1 | 370.5 ± 0.1% | 128.1 ± 0.5% | 0.35 |
| silesia/sao | 7251944 | 3 | 99.0 ± 0.3% | 60.5 ± 0.3% | 0.61 |
| silesia/webster | 41458703 | 1 | 388.2 ± 0.3% | 163.2 ± 0.3% | 0.42 |
| silesia/webster | 41458703 | 3 | 163.6 ± 0.7% | 102.4 ± 0.3% | 0.63 |
| silesia/x-ray | 8474240 | 1 | 702.6 ± 0.3% | 139.9 ± 0.2% | 0.20 |
| silesia/x-ray | 8474240 | 3 | 97.2 ± 0.4% | 65.4 ± 0.3% | 0.67 |
| silesia/xml | 5345280 | 1 | 797.9 ± 0.3% | 321.6 ± 0.3% | 0.40 |
| silesia/xml | 5345280 | 3 | 474.9 ± 0.3% | 255.2 ± 0.6% | 0.54 |
| canterbury/alice29.txt | 152089 | 1 | 314.8 ± 0.2% | 148.5 ± 0.4% | 0.47 |
| canterbury/alice29.txt | 152089 | 3 | 212.7 ± 0.3% | 123.8 ± 0.2% | 0.58 |
| canterbury/asyoulik.txt | 125179 | 1 | 349.0 ± 0.2% | 141.7 ± 0.1% | 0.41 |
| canterbury/asyoulik.txt | 125179 | 3 | 220.6 ± 0.2% | 115.1 ± 0.8% | 0.52 |
| canterbury/cp.html | 24603 | 1 | 497.0 ± 0.6% | 211.4 ± 0.4% | 0.43 |
| canterbury/cp.html | 24603 | 3 | 349.1 ± 0.7% | 181.7 ± 0.3% | 0.52 |
| canterbury/fields.c | 11150 | 1 | 392.0 ± 0.9% | 200.5 ± 0.5% | 0.51 |
| canterbury/fields.c | 11150 | 3 | 364.7 ± 0.4% | 195.7 ± 0.3% | 0.54 |
| canterbury/grammar.lsp | 3721 | 1 | 358.3 ± 0.3% | 168.4 ± 0.3% | 0.47 |
| canterbury/grammar.lsp | 3721 | 3 | 317.5 ± 0.4% | 158.3 ± 0.3% | 0.50 |
| canterbury/kennedy.xls | 1029744 | 1 | 561.8 ± 0.3% | 226.4 ± 0.6% | 0.40 |
| canterbury/kennedy.xls | 1029744 | 3 | 375.6 ± 0.4% | 155.5 ± 0.5% | 0.41 |
| canterbury/lcet10.txt | 426754 | 1 | 342.8 ± 0.1% | 154.7 ± 1.1% | 0.45 |
| canterbury/lcet10.txt | 426754 | 3 | 193.5 ± 0.5% | 122.4 ± 0.4% | 0.63 |
| canterbury/plrabn12.txt | 481861 | 1 | 326.0 ± 0.2% | 132.8 ± 0.2% | 0.41 |
| canterbury/plrabn12.txt | 481861 | 3 | 154.3 ± 0.7% | 102.4 ± 0.3% | 0.66 |
| canterbury/ptt5 | 513216 | 1 | 1086.4 ± 0.2% | 443.8 ± 0.1% | 0.41 |
| canterbury/ptt5 | 513216 | 3 | 654.4 ± 0.4% | 338.5 ± 0.5% | 0.52 |
| canterbury/sum | 38240 | 1 | 527.8 ± 0.8% | 201.2 ± 0.4% | 0.38 |
| canterbury/sum | 38240 | 3 | 372.9 ± 0.9% | 165.3 ± 1.1% | 0.44 |
| canterbury/xargs.1 | 4227 | 1 | 341.1 ± 0.7% | 162.6 ± 0.4% | 0.48 |
| canterbury/xargs.1 | 4227 | 3 | 278.8 ± 0.2% | 147.9 ± 0.5% | 0.53 |
| canterbury-large/E.coli | 4638690 | 1 | 325.3 ± 0.1% | 153.0 ± 0.4% | 0.47 |
| canterbury-large/E.coli | 4638690 | 3 | 205.2 ± 0.5% | 137.1 ± 0.5% | 0.67 |
| canterbury-large/bible.txt | 4047392 | 1 | 345.6 ± 0.1% | 162.6 ± 0.1% | 0.47 |
| canterbury-large/bible.txt | 4047392 | 3 | 172.6 ± 0.7% | 113.1 ± 2.4% | 0.66 |
| canterbury-large/world192.txt | 2473400 | 1 | 413.3 ± 0.2% | 177.3 ± 0.5% | 0.43 |
| canterbury-large/world192.txt | 2473400 | 3 | 202.6 ± 0.5% | 125.2 ± 0.6% | 0.62 |
| http/html-1kx1024 | 1048576 | 1 | 198.7 ± 0.1% | 94.2 ± 0.3% | 0.47 |
| http/html-1kx1024 | 1048576 | 3 | 178.0 ± 0.1% | 87.4 ± 0.3% | 0.49 |
| http/html-16kx64 | 1048576 | 1 | 438.4 ± 0.1% | 238.0 ± 0.1% | 0.54 |
| http/html-16kx64 | 1048576 | 3 | 384.0 ± 0.2% | 217.2 ± 0.3% | 0.57 |
| http/html-1m | 1048576 | 1 | 539.2 ± 0.1% | 257.5 ± 0.3% | 0.48 |
| http/html-1m | 1048576 | 3 | 339.4 ± 0.2% | 202.6 ± 0.1% | 0.60 |
| http/json-1kx1024 | 1048576 | 1 | 237.5 ± 0.5% | 114.4 ± 0.4% | 0.48 |
| http/json-1kx1024 | 1048576 | 3 | 229.7 ± 0.1% | 108.6 ± 0.2% | 0.47 |
| http/json-16kx64 | 1048576 | 1 | 708.0 ± 0.2% | 348.2 ± 0.1% | 0.49 |
| http/json-16kx64 | 1048576 | 3 | 632.5 ± 0.1% | 313.5 ± 0.4% | 0.50 |
| http/json-1m | 1048576 | 1 | 833.9 ± 0.2% | 369.6 ± 0.2% | 0.44 |
| http/json-1m | 1048576 | 3 | 514.6 ± 0.6% | 280.9 ± 0.2% | 0.55 |
| http/js-1kx1024 | 1048576 | 1 | 182.9 ± 0.1% | 84.5 ± 0.3% | 0.46 |
| http/js-1kx1024 | 1048576 | 3 | 158.4 ± 0.0% | 78.7 ± 0.5% | 0.50 |
| http/js-16kx64 | 1048576 | 1 | 381.8 ± 0.3% | 202.4 ± 0.3% | 0.53 |
| http/js-16kx64 | 1048576 | 3 | 335.1 ± 0.1% | 185.1 ± 0.8% | 0.55 |
| http/js-1m | 1048576 | 1 | 514.3 ± 0.2% | 238.4 ± 0.6% | 0.46 |
| http/js-1m | 1048576 | 3 | 317.9 ± 0.7% | 188.2 ± 0.4% | 0.59 |
| http/css-1kx1024 | 1048576 | 1 | 218.0 ± 0.1% | 104.6 ± 0.4% | 0.48 |
| http/css-1kx1024 | 1048576 | 3 | 203.9 ± 0.1% | 98.8 ± 0.5% | 0.48 |
| http/css-16kx64 | 1048576 | 1 | 552.0 ± 0.1% | 272.2 ± 0.5% | 0.49 |
| http/css-16kx64 | 1048576 | 3 | 513.9 ± 0.3% | 255.5 ± 0.9% | 0.50 |
| http/css-1m | 1048576 | 1 | 2281.9 ± 0.5% | 839.6 ± 0.4% | 0.37 |
| http/css-1m | 1048576 | 3 | 1677.3 ± 0.4% | 828.5 ± 0.1% | 0.49 |
| shuffled/dickens-1m | 1048576 | 1 | 956.8 ± 0.1% | 364.8 ± 0.2% | 0.38 |
| shuffled/dickens-1m | 1048576 | 3 | 107.6 ± 0.6% | 152.6 ± 0.5% | 1.42 |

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
| silesia/dickens | 10192446 | 35.9 | 934.5 ±1.5% | 889.8 ±0.3% | 0.95 |
| silesia/mozilla | 51220480 | 35.6 | 1174.1 ±0.3% | 1175.5 ±0.9% | 1.00 |
| silesia/mr | 9970564 | 35.6 | 1104.8 ±0.4% | 1063.5 ±1.4% | 0.96 |
| silesia/nci | 33553445 | 8.4 | 1960.4 ±3.5% | 1955.5 ±8.5% | 1.00 |
| silesia/ooffice | 6152192 | 50.8 | 994.5 ±0.2% | 1000.4 ±0.1% | 1.01 |
| silesia/osdb | 10085684 | 34.7 | 1389.0 ±0.4% | 1352.5 ±0.5% | 0.97 |
| silesia/reymont | 6627202 | 29.2 | 1015.7 ±0.4% | 969.9 ±0.1% | 0.95 |
| silesia/samba | 21606400 | 22.9 | 1566.9 ±2.4% | 1541.2 ±3.0% | 0.98 |
| silesia/sao | 7251944 | 76.2 | 896.3 ±0.3% | 956.1 ±0.5% | 1.07 |
| silesia/webster | 41458703 | 29.2 | 987.9 ±2.2% | 953.3 ±2.3% | 0.96 |
| silesia/x-ray | 8474240 | 71.8 | 850.8 ±1.4% | 929.9 ±1.2% | 1.09 |
| silesia/xml | 5345280 | 11.9 | 2116.7 ±0.2% | 2182.5 ±0.3% | 1.03 |
| canterbury/alice29.txt | 152089 | 37.5 | 1027.8 ±0.1% | 1023.3 ±0.1% | 1.00 |
| canterbury/asyoulik.txt | 125179 | 40.2 | 1150.5 ±0.1% | 1135.2 ±0.1% | 0.99 |
| canterbury/cp.html | 24603 | 34.4 | 1293.1 ±0.4% | 1330.2 ±0.1% | 1.03 |
| canterbury/fields.c | 11150 | 30.3 | 1093.0 ±0.3% | 1117.6 ±0.0% | 1.02 |
| canterbury/grammar.lsp | 3721 | 34.8 | 813.8 ±0.2% | 822.8 ±0.1% | 1.01 |
| canterbury/kennedy.xls | 1029744 | 10.9 | 1340.7 ±0.1% | 1265.4 ±0.1% | 0.94 |
| canterbury/lcet10.txt | 426754 | 33.0 | 1255.5 ±0.3% | 1251.5 ±0.6% | 1.00 |
| canterbury/plrabn12.txt | 481861 | 39.8 | 1097.9 ±0.3% | 1063.9 ±0.1% | 0.97 |
| canterbury/ptt5 | 513216 | 10.6 | 2328.9 ±0.2% | 2513.9 ±1.8% | 1.08 |
| canterbury/sum | 38240 | 35.0 | 1302.8 ±0.2% | 1290.6 ±0.1% | 0.99 |
| canterbury/xargs.1 | 4227 | 42.7 | 804.3 ±0.1% | 798.1 ±0.1% | 0.99 |
| canterbury-large/E.coli | 4638690 | 30.0 | 1105.4 ±1.1% | 1040.5 ±0.3% | 0.94 |
| canterbury-large/bible.txt | 4047392 | 28.9 | 1099.2 ±0.2% | 1055.4 ±0.1% | 0.96 |
| canterbury-large/world192.txt | 2473400 | 26.5 | 1267.1 ±0.2% | 1240.3 ±0.1% | 0.98 |
| http/html-1kx1024 | 1048576 | 39.3 | 466.8 ±0.0% | 475.7 ±0.1% | 1.02 |
| http/html-16kx64 | 1048576 | 21.9 | 1263.9 ±0.2% | 1272.7 ±0.2% | 1.01 |
| http/html-1m | 1048576 | 17.7 | 1648.1 ±0.2% | 1646.1 ±0.3% | 1.00 |
| http/json-1kx1024 | 1048576 | 21.9 | 540.8 ±0.1% | 569.1 ±0.2% | 1.05 |
| http/json-16kx64 | 1048576 | 12.6 | 1645.1 ±0.1% | 1692.8 ±0.1% | 1.03 |
| http/json-1m | 1048576 | 12.2 | 1925.7 ±0.1% | 2070.9 ±0.3% | 1.08 |
| http/js-1kx1024 | 1048576 | 44.5 | 407.2 ±0.5% | 388.9 ±0.1% | 0.95 |
| http/js-16kx64 | 1048576 | 26.0 | 1155.3 ±0.2% | 1145.5 ±0.2% | 0.99 |
| http/js-1m | 1048576 | 19.0 | 1635.8 ±0.2% | 1598.9 ±0.2% | 0.98 |
| http/css-1kx1024 | 1048576 | 29.5 | 493.4 ±0.0% | 516.9 ±0.1% | 1.05 |
| http/css-16kx64 | 1048576 | 15.9 | 1510.5 ±0.1% | 1505.4 ±0.1% | 1.00 |
| http/css-1m | 1048576 | 3.6 | 5060.0 ±0.2% | 4792.9 ±0.8% | 0.95 |
| shuffled/dickens-1m | 1048576 | 58.8 | 1212.3 ±0.2% | 1222.3 ±0.2% | 1.01 |
