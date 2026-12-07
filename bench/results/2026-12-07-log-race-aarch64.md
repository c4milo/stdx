# bench-log

| Field | Value |
|---|---|
| Commit | 1fa826e |
| Version | v0.6.1+44 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47901438481 |
| Date | 2026-12-07 |

## Decision 91's loop: one record for each 16 KiB body that gzip decodes

Each row decodes the slices of 16 KiB of its payload, each a gzip stream that stdx encoded at level 6, and logs one record after each. `no call` is µs a pass; each other way is its time as a ratio of that of `no call`. A drain thread formats the captures and writes them to /dev/null, and pauses for the time that its column names when the ring is empty. `std.log` writes its line to /dev/null. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Row | no call | level off | capture, drain each 1 ms | capture, drain each 100 µs | format | format and write | format, write each 4 KiB | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 775.9 ± 0.8% | 0.9993 ± 0.7% | 1.0006 ± 0.6% | 1.0021 ± 0.1% | 1.0087 ± 0.2% | 1.0334 ± 0.2% | 1.0094 ± 0.1% | 1.0292 ± 0.5% | 1.0708 ± 0.6% |
| http/json-16kx64 | 527.4 ± 0.4% | 1.0017 ± 0.1% | 1.0039 ± 0.1% | 1.0055 ± 0.1% | 1.0142 ± 0.0% | 1.0523 ± 0.2% | 1.0174 ± 0.2% | 1.0465 ± 0.1% | 1.1010 ± 0.1% |
| http/js-16kx64 | 925.4 ± 0.2% | 1.0009 ± 0.0% | 1.0023 ± 0.3% | 1.0035 ± 0.3% | 1.0087 ± 0.4% | 1.0310 ± 0.1% | 1.0106 ± 0.1% | 1.0262 ± 0.3% | 1.0591 ± 0.1% |
| http/css-16kx64 | 516.1 ± 0.4% | 1.0018 ± 0.3% | 1.0038 ± 0.3% | 1.0043 ± 0.3% | 1.0150 ± 0.3% | 1.0551 ± 0.4% | 1.0192 ± 0.3% | 1.0468 ± 0.3% | 1.1035 ± 0.3% |

The drain wrote 0 records of dropped records: each one follows a drop.

## The cost of one record in decision 91's loop, ns

The time of each way less that of `no call`, over the bodies of a pass.

| Row | level off | capture, drain each 1 ms | capture, drain each 100 µs | format | format and write | format, write each 4 KiB | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | -8.0 | 6.8 | 26.0 | 105.3 | 404.4 | 113.6 | 353.6 | 858.6 |
| http/json-16kx64 | 14.1 | 31.8 | 45.2 | 116.9 | 431.1 | 143.1 | 383.5 | 832.7 |
| http/js-16kx64 | 13.2 | 33.6 | 50.1 | 125.8 | 448.9 | 152.7 | 378.7 | 854.5 |
| http/css-16kx64 | 14.6 | 30.9 | 34.8 | 121.3 | 444.4 | 154.7 | 377.6 | 834.3 |

## One record alone, ns

64 records a run with nothing between them. The captures go into a ring that each run starts anew, so no record drops and no drain runs.

| Way | ns a record | / capture |
|---|---|---|
| level off | 11.5 ± 0.1% | 0.65 |
| capture | 17.7 ± 0.2% | 1.00 |
| format | 107.5 ± 0.0% | 6.06 |
| format and write | 360.0 ± 0.3% | 20.31 |
| format, write each 4 KiB | 119.7 ± 0.3% | 6.76 |
| std.fmt | 350.6 ± 0.1% | 19.78 |
| std.log | 416.3 ± 0.1% | 23.49 |

## Claims L1 to L4: a record of 8 fields under a context of 3, ns a record

Each claim off against all on, 64 records a run, with `format` into a buffer. `L2 off` passes the context's fields in each call, with no `init_with`. A ratio above 1 is the claim's gain.

| Format | all on | L1 off | L2 off | L3 off | L4 off | all off | L1 off / all on | L2 off / all on | L3 off / all on | L4 off / all on | all off / all on |
|---|---|---|---|---|---|---|---|---|---|---|---|
| logfmt | 146.9 ± 0.1% | 215.8 ± 0.4% | 190.3 ± 0.2% | 187.5 ± 0.1% | 154.5 ± 0.4% | 394.8 ± 0.3% | 1.469 | 1.295 | 1.276 | 1.052 | 2.687 |
| json | 506.0 ± 1.0% | 581.7 ± 0.4% | 704.1 ± 0.8% | 567.4 ± 0.1% | 733.2 ± 0.2% | 1295.1 ± 0.4% | 1.150 | 1.391 | 1.121 | 1.449 | 2.559 |

## Claim L4: a value of text, MB/s of values

Each corpus file's first MiB, as far as it is UTF-8 and when that holds 64 KiB or more, cut into values of 1024 bytes at the start of a character, one record a value. A ratio above 1 is the claim's gain.

| Row | Values | logfmt | logfmt, L4 off | JSON | JSON, L4 off | logfmt: on / off | JSON: on / off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 163 | 1741.6 ± 0.4% | 176.1 ± 0.3% | 642.0 ± 0.4% | 78.0 ± 1.5% | 9.887 | 8.227 |
| silesia/nci | 1024 | 2206.8 ± 0.4% | 251.8 ± 0.4% | 789.2 ± 0.2% | 77.7 ± 0.1% | 8.764 | 10.157 |
| silesia/reymont | 1024 | 1526.3 ± 0.3% | 163.6 ± 0.4% | 652.7 ± 0.2% | 78.2 ± 0.1% | 9.332 | 8.343 |
| silesia/samba | 65 | 484.8 ± 0.3% | 165.0 ± 0.2% | 270.8 ± 0.2% | 76.9 ± 0.2% | 2.938 | 3.520 |
| silesia/webster | 1024 | 1320.4 ± 0.3% | 154.7 ± 0.3% | 499.2 ± 0.4% | 77.8 ± 0.2% | 8.535 | 6.412 |
| silesia/xml | 1024 | 2086.1 ± 0.3% | 172.0 ± 0.6% | 785.9 ± 0.1% | 78.1 ± 0.6% | 12.127 | 10.068 |
| canterbury/alice29.txt | 149 | 1376.3 ± 0.5% | 174.2 ± 0.2% | 511.9 ± 0.4% | 77.7 ± 0.1% | 7.902 | 6.587 |
| canterbury/asyoulik.txt | 123 | 1199.8 ± 0.3% | 175.1 ± 0.2% | 438.8 ± 0.4% | 76.8 ± 0.4% | 6.854 | 5.713 |
| canterbury/lcet10.txt | 417 | 1703.2 ± 0.2% | 183.1 ± 0.3% | 622.3 ± 0.1% | 78.0 ± 0.7% | 9.304 | 7.974 |
| canterbury/plrabn12.txt | 471 | 1625.7 ± 0.5% | 178.9 ± 0.1% | 537.5 ± 0.2% | 77.8 ± 1.7% | 9.089 | 6.914 |
| canterbury-large/E.coli | 1024 | 6020.2 ± 0.4% | 284.6 ± 0.1% | 1854.6 ± 0.1% | 77.4 ± 1.6% | 21.157 | 23.946 |
| canterbury-large/bible.txt | 1024 | 3036.1 ± 0.2% | 177.7 ± 0.4% | 1155.9 ± 0.1% | 78.6 ± 0.3% | 17.082 | 14.704 |
| canterbury-large/world192.txt | 1024 | 1219.5 ± 0.1% | 166.2 ± 0.3% | 464.5 ± 0.3% | 77.6 ± 0.7% | 7.339 | 5.987 |
| http/html-1m | 1024 | 2679.1 ± 0.2% | 171.2 ± 0.3% | 1053.1 ± 0.2% | 78.5 ± 0.5% | 15.645 | 13.420 |
| http/json-1m | 1024 | 672.3 ± 0.2% | 232.0 ± 0.7% | 255.2 ± 0.5% | 73.8 ± 0.5% | 2.898 | 3.457 |
| http/js-1m | 1024 | 744.7 ± 0.2% | 173.1 ± 0.1% | 301.8 ± 0.1% | 76.6 ± 0.1% | 4.303 | 3.941 |
| http/css-1m | 1024 | 1305.7 ± 0.2% | 182.6 ± 0.2% | 474.6 ± 0.2% | 77.2 ± 1.4% | 7.150 | 6.150 |

## The ring under load: a trace of http/html-16kx64

Each way logs one record for each of 1024 bodies that gzip decodes, then 8192 records with nothing between them, then 1024 bodies again. Each row is a point of the trace, after the records of its row. Each time is ms since the start of the run whose total time is the median of 5. The capture's ring holds 1024 KiB, and its drain thread pauses for 1 ms when the ring is empty. `ring KiB` is what the ring holds, and `dropped` counts the captures that dropped since the start.

| Phase | Records | capture, ms | ring KiB | dropped | format, ms | format and write, ms | format, write each 4 KiB, ms | std.log, ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| steady | 0 | 0.000 | 0.0 | 0 | 0.000 | 0.000 | 0.000 | 0.000 |
| steady | 64 | 0.786 | 0.6 | 0 | 0.789 | 0.805 | 0.792 | 0.840 |
| steady | 128 | 1.570 | 10.6 | 0 | 1.581 | 1.608 | 1.582 | 1.682 |
| steady | 192 | 2.352 | 7.5 | 0 | 2.370 | 2.408 | 2.369 | 2.515 |
| steady | 256 | 3.132 | 3.8 | 0 | 3.160 | 3.209 | 3.158 | 3.347 |
| steady | 320 | 3.915 | 13.8 | 0 | 3.951 | 4.012 | 3.947 | 4.184 |
| steady | 384 | 4.698 | 9.7 | 0 | 4.735 | 4.814 | 4.736 | 5.019 |
| steady | 448 | 5.480 | 6.6 | 0 | 5.517 | 5.615 | 5.526 | 5.852 |
| steady | 512 | 6.261 | 2.7 | 0 | 6.304 | 6.414 | 6.313 | 6.686 |
| steady | 576 | 7.044 | 12.7 | 0 | 7.093 | 7.221 | 7.104 | 7.518 |
| steady | 640 | 7.826 | 8.8 | 0 | 7.882 | 8.030 | 7.895 | 8.349 |
| steady | 704 | 8.609 | 5.3 | 0 | 8.669 | 8.839 | 8.686 | 9.184 |
| steady | 768 | 9.394 | 1.6 | 0 | 9.458 | 9.649 | 9.472 | 10.017 |
| steady | 832 | 10.174 | 11.6 | 0 | 10.247 | 10.455 | 10.260 | 10.851 |
| steady | 896 | 10.956 | 8.1 | 0 | 11.035 | 11.258 | 11.043 | 11.684 |
| steady | 960 | 11.739 | 4.4 | 0 | 11.824 | 12.064 | 11.825 | 12.518 |
| steady | 1024 | 12.524 | 0.5 | 0 | 12.610 | 12.866 | 12.608 | 13.350 |
| burst | 1536 | 12.540 | 80.5 | 0 | 12.661 | 13.060 | 12.664 | 13.747 |
| burst | 2048 | 12.556 | 160.5 | 0 | 12.711 | 13.254 | 12.720 | 14.144 |
| burst | 2560 | 12.571 | 240.5 | 0 | 12.761 | 13.451 | 12.777 | 14.540 |
| burst | 3072 | 12.589 | 320.5 | 0 | 12.814 | 13.646 | 12.834 | 14.934 |
| burst | 3584 | 12.606 | 400.5 | 0 | 12.865 | 13.840 | 12.890 | 15.330 |
| burst | 4096 | 12.622 | 480.5 | 0 | 12.916 | 14.034 | 12.947 | 15.728 |
| burst | 4608 | 12.641 | 560.5 | 0 | 12.967 | 14.228 | 13.003 | 16.122 |
| burst | 5120 | 12.659 | 640.5 | 0 | 13.018 | 14.423 | 13.059 | 16.516 |
| burst | 5632 | 12.677 | 720.5 | 0 | 13.069 | 14.618 | 13.116 | 16.911 |
| burst | 6144 | 12.693 | 800.5 | 0 | 13.120 | 14.811 | 13.172 | 17.304 |
| burst | 6656 | 12.711 | 880.6 | 0 | 13.171 | 15.004 | 13.228 | 17.701 |
| burst | 7168 | 12.736 | 960.6 | 0 | 13.221 | 15.199 | 13.285 | 18.093 |
| burst | 7680 | 12.758 | 1024.0 | 106 | 13.272 | 15.393 | 13.341 | 18.491 |
| burst | 8192 | 12.764 | 1024.0 | 618 | 13.323 | 15.589 | 13.397 | 18.885 |
| burst | 8704 | 12.771 | 1024.0 | 1130 | 13.374 | 15.783 | 13.454 | 19.279 |
| burst | 9216 | 12.777 | 1024.0 | 1642 | 13.425 | 15.978 | 13.513 | 19.679 |
| steady again | 9280 | 13.563 | 1024.0 | 1706 | 14.225 | 16.787 | 14.301 | 20.518 |
| steady again | 9344 | 14.346 | 271.0 | 1710 | 15.014 | 17.596 | 15.091 | 21.351 |
| steady again | 9408 | 15.127 | 19.4 | 1710 | 15.800 | 18.401 | 15.881 | 22.184 |
| steady again | 9472 | 15.911 | 3.3 | 1710 | 16.589 | 19.213 | 16.671 | 23.018 |
| steady again | 9536 | 16.700 | 13.3 | 1710 | 17.378 | 20.022 | 17.458 | 23.846 |
| steady again | 9600 | 17.485 | 9.2 | 1710 | 18.166 | 20.831 | 18.246 | 24.676 |
| steady again | 9664 | 18.266 | 5.9 | 1710 | 18.954 | 21.643 | 19.036 | 25.503 |
| steady again | 9728 | 19.050 | 2.0 | 1710 | 19.740 | 22.452 | 19.825 | 26.328 |
| steady again | 9792 | 19.836 | 12.0 | 1710 | 20.525 | 23.257 | 20.616 | 27.155 |
| steady again | 9856 | 20.619 | 8.6 | 1710 | 21.307 | 24.067 | 21.403 | 27.982 |
| steady again | 9920 | 21.403 | 5.0 | 1710 | 22.088 | 24.875 | 22.193 | 28.808 |
| steady again | 9984 | 22.184 | 1.1 | 1710 | 22.870 | 25.683 | 22.983 | 29.635 |
| steady again | 10048 | 22.967 | 11.1 | 1710 | 23.648 | 26.491 | 23.772 | 30.462 |
| steady again | 10112 | 23.750 | 7.8 | 1710 | 24.431 | 27.297 | 24.562 | 31.291 |
| steady again | 10176 | 24.532 | 4.1 | 1710 | 25.214 | 28.106 | 25.349 | 32.124 |
| steady again | 10240 | 25.314 | 14.1 | 1710 | 25.996 | 28.915 | 26.140 | 32.958 |

