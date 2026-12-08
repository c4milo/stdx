# bench-log

| Field | Value |
|---|---|
| Commit | 138d3fd |
| Version | v0.7.0+8 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47975857652 |
| Date | 2026-12-08 |

## Decision 91's loop: one record for each 16 KiB body that gzip decodes

Each row decodes the slices of 16 KiB of its payload, each a gzip stream that stdx encoded at level 6, and logs one record after each. `no call` is µs a pass; each other way is its time as a ratio of that of `no call`. A drain thread formats the captures and writes them to /dev/null, and pauses for the time that its column names when the ring is empty. `std.log` writes its line to /dev/null. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Row | no call | level off | capture, drain each 1 ms | capture, drain each 100 µs | format | format and write | format, write each 4 KiB | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 778.4 ± 0.8% | 1.0006 ± 0.9% | 1.0002 ± 0.9% | 1.0027 ± 0.8% | 1.0076 ± 0.9% | 1.0337 ± 0.8% | 1.0103 ± 0.7% | 1.0278 ± 0.9% | 1.0700 ± 0.7% |
| http/json-16kx64 | 528.0 ± 0.3% | 1.0021 ± 0.2% | 1.0038 ± 0.2% | 1.0056 ± 0.3% | 1.0142 ± 0.3% | 1.0532 ± 0.2% | 1.0183 ± 0.2% | 1.0461 ± 0.1% | 1.1050 ± 0.2% |
| http/js-16kx64 | 925.6 ± 0.2% | 1.0005 ± 0.2% | 1.0015 ± 0.1% | 1.0037 ± 0.1% | 1.0084 ± 0.2% | 1.0321 ± 0.3% | 1.0114 ± 0.1% | 1.0260 ± 0.1% | 1.0605 ± 0.1% |
| http/css-16kx64 | 515.9 ± 0.3% | 1.0013 ± 0.3% | 1.0033 ± 0.3% | 1.0051 ± 0.2% | 1.0153 ± 0.2% | 1.0569 ± 0.2% | 1.0193 ± 0.3% | 1.0470 ± 0.1% | 1.1075 ± 0.2% |

The drain wrote 0 records of dropped records: each one follows a drop.

## The cost of one record in decision 91's loop, ns

The time of each way less that of `no call`, over the bodies of a pass.

| Row | level off | capture, drain each 1 ms | capture, drain each 100 µs | format | format and write | format, write each 4 KiB | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 7.1 | 2.5 | 32.9 | 92.5 | 410.0 | 125.3 | 337.5 | 851.5 |
| http/json-16kx64 | 17.5 | 31.4 | 46.1 | 117.5 | 438.9 | 150.7 | 379.9 | 866.1 |
| http/js-16kx64 | 7.6 | 21.8 | 53.6 | 121.4 | 464.2 | 164.6 | 375.7 | 875.2 |
| http/css-16kx64 | 10.4 | 26.9 | 40.7 | 123.2 | 458.4 | 155.8 | 378.5 | 866.7 |

## One record alone, ns

64 records a run with nothing between them. The captures go into a ring that each run starts anew, so no record drops and no drain runs.

| Way | ns a record | / capture |
|---|---|---|
| level off | 11.5 ± 0.2% | 0.65 |
| capture | 17.7 ± 0.1% | 1.00 |
| format | 107.5 ± 0.3% | 6.08 |
| format and write | 362.1 ± 0.0% | 20.47 |
| format, write each 4 KiB | 119.3 ± 0.1% | 6.74 |
| std.fmt | 348.2 ± 0.5% | 19.69 |
| std.log | 416.2 ± 0.1% | 23.54 |

## A capture while a drain thread empties the ring, ns a record

Each run captures 32768 records in bursts of the records that `burst` gives, with nothing between the records of a burst, and the clock times each burst. Before each burst, the thread that logs waits until the drain thread empties the ring of 1024 KiB. The clock does not time the wait. `capture, no drain` starts its ring anew before each burst, as the table of one record alone does. The drain thread formats each record, writes it to /dev/null, and pauses for the time that its column names when the ring is empty. `a wake` gives the records that each pass of the drain with a record wrote. Its CPU ns come from its thread's CPU clock, over the records that it wrote. `both` adds the two medians. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Way | burst | capture, ns a record | / no drain | a wake | drain thread, CPU ns a record | both, ns a record |
|---|---|---|---|---|---|---|
| capture, no drain | 64 | 16.9 ± 1.4% | 1.00 | – | – | 16.9 |
| capture, drain each 1 ms | 64 | 32.7 ± 3.9% | 1.94 | 64.0 | 208.8 ± 1.7% | 241.5 |
| capture, drain each 100 µs | 64 | 34.6 ± 5.7% | 2.05 | 64.0 | 200.3 ± 0.7% | 234.9 |
| capture of 1,024, drain each 1 ms | 1024 | 34.2 ± 3.7% | 2.03 | 1024.0 | 167.2 ± 1.1% | 201.4 |

The drain threads wrote 0 records of dropped records.

## Claims L1 to L4: a record of 8 fields under a context of 3, ns a record

Each claim off against all on, 64 records a run, with `format` into a buffer. `L2 off` passes the context's fields in each call, with no `init_with`. A ratio above 1 is the claim's gain.

| Format | all on | L1 off | L2 off | L3 off | L4 off | all off | L1 off / all on | L2 off / all on | L3 off / all on | L4 off / all on | all off / all on |
|---|---|---|---|---|---|---|---|---|---|---|---|
| logfmt | 148.8 ± 0.3% | 213.5 ± 0.4% | 189.6 ± 0.2% | 185.4 ± 0.3% | 153.5 ± 0.2% | 396.6 ± 0.5% | 1.435 | 1.274 | 1.245 | 1.031 | 2.665 |
| json | 511.2 ± 0.1% | 590.4 ± 0.2% | 705.9 ± 0.3% | 560.0 ± 0.1% | 736.7 ± 0.1% | 1302.4 ± 0.2% | 1.155 | 1.381 | 1.096 | 1.441 | 2.548 |

## Claim L4: a value of text, MB/s of values

Each corpus file's first MiB, as far as it is UTF-8 and when that holds 64 KiB or more, cut into values of 1024 bytes at the start of a character, one record a value. A ratio above 1 is the claim's gain.

| Row | Values | logfmt | logfmt, L4 off | JSON | JSON, L4 off | logfmt: on / off | JSON: on / off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 163 | 1740.1 ± 0.3% | 175.5 ± 0.4% | 646.7 ± 0.2% | 77.9 ± 0.3% | 9.913 | 8.305 |
| silesia/nci | 1024 | 2209.7 ± 0.5% | 251.5 ± 0.3% | 798.4 ± 0.2% | 77.0 ± 1.0% | 8.787 | 10.365 |
| silesia/reymont | 1024 | 1527.0 ± 0.3% | 163.2 ± 0.3% | 669.4 ± 0.2% | 77.6 ± 1.8% | 9.357 | 8.631 |
| silesia/samba | 65 | 484.4 ± 0.5% | 164.6 ± 0.3% | 274.2 ± 0.1% | 76.6 ± 1.1% | 2.943 | 3.578 |
| silesia/webster | 1024 | 1323.3 ± 0.2% | 154.3 ± 0.2% | 506.6 ± 0.3% | 76.6 ± 1.4% | 8.578 | 6.613 |
| silesia/xml | 1024 | 2097.0 ± 0.4% | 172.1 ± 0.4% | 798.5 ± 0.2% | 77.5 ± 1.0% | 12.186 | 10.300 |
| canterbury/alice29.txt | 149 | 1379.7 ± 0.2% | 173.4 ± 0.3% | 517.7 ± 0.3% | 77.5 ± 0.8% | 7.957 | 6.678 |
| canterbury/asyoulik.txt | 123 | 1208.3 ± 0.2% | 174.9 ± 0.6% | 444.3 ± 0.3% | 76.6 ± 0.1% | 6.908 | 5.802 |
| canterbury/lcet10.txt | 417 | 1708.2 ± 0.1% | 182.6 ± 0.1% | 629.4 ± 0.3% | 77.0 ± 0.6% | 9.355 | 8.176 |
| canterbury/plrabn12.txt | 471 | 1627.8 ± 0.1% | 178.6 ± 0.1% | 542.4 ± 0.2% | 76.7 ± 1.7% | 9.112 | 7.070 |
| canterbury-large/E.coli | 1024 | 6026.3 ± 0.6% | 284.2 ± 0.4% | 1881.2 ± 0.1% | 78.5 ± 1.0% | 21.204 | 23.969 |
| canterbury-large/bible.txt | 1024 | 3049.8 ± 0.2% | 177.4 ± 0.1% | 1180.1 ± 0.1% | 78.2 ± 0.1% | 17.188 | 15.083 |
| canterbury-large/world192.txt | 1024 | 1222.1 ± 0.2% | 166.0 ± 0.3% | 471.9 ± 0.1% | 76.9 ± 0.9% | 7.361 | 6.134 |
| http/html-1m | 1024 | 2697.0 ± 0.4% | 171.0 ± 0.2% | 1077.7 ± 0.2% | 77.9 ± 1.2% | 15.774 | 13.829 |
| http/json-1m | 1024 | 675.1 ± 0.5% | 232.6 ± 0.6% | 258.6 ± 0.4% | 73.8 ± 0.3% | 2.902 | 3.506 |
| http/js-1m | 1024 | 746.3 ± 0.1% | 172.6 ± 0.1% | 304.6 ± 0.3% | 76.0 ± 0.2% | 4.324 | 4.010 |
| http/css-1m | 1024 | 1310.6 ± 0.2% | 181.7 ± 0.2% | 483.7 ± 0.4% | 76.6 ± 0.6% | 7.214 | 6.315 |

## The ring under load: a trace of http/html-16kx64

Each way logs one record for each of 1024 bodies that gzip decodes, then 8192 records with nothing between them, then 1024 bodies again. Each row is a point of the trace, after the records of its row. Each time is ms since the start of the run whose total time is the median of 5. The capture's ring holds 1024 KiB, and its drain thread pauses for 1 ms when the ring is empty. `ring KiB` is what the ring holds, and `dropped` counts the captures that dropped since the start.

| Phase | Records | capture, ms | ring KiB | dropped | format, ms | format and write, ms | format, write each 4 KiB, ms | std.log, ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| steady | 0 | 0.000 | 0.0 | 0 | 0.000 | 0.000 | 0.000 | 0.000 |
| steady | 64 | 0.779 | 10.0 | 0 | 0.792 | 0.805 | 0.786 | 0.839 |
| steady | 128 | 1.562 | 8.8 | 0 | 1.576 | 1.610 | 1.570 | 1.673 |
| steady | 192 | 2.339 | 5.3 | 0 | 2.356 | 2.413 | 2.356 | 2.502 |
| steady | 256 | 3.116 | 1.3 | 0 | 3.138 | 3.217 | 3.139 | 3.332 |
| steady | 320 | 3.892 | 11.3 | 0 | 3.920 | 4.021 | 3.921 | 4.168 |
| steady | 384 | 4.669 | 8.0 | 0 | 4.704 | 4.837 | 4.720 | 5.004 |
| steady | 448 | 5.445 | 4.1 | 0 | 5.486 | 5.643 | 5.506 | 5.839 |
| steady | 512 | 6.239 | 14.1 | 0 | 6.266 | 6.448 | 6.293 | 6.675 |
| steady | 576 | 7.022 | 10.2 | 0 | 7.049 | 7.252 | 7.084 | 7.510 |
| steady | 640 | 7.800 | 7.5 | 0 | 7.831 | 8.056 | 7.873 | 8.344 |
| steady | 704 | 8.579 | 3.4 | 0 | 8.614 | 8.858 | 8.667 | 9.193 |
| steady | 768 | 9.357 | 13.4 | 0 | 9.396 | 9.664 | 9.458 | 10.031 |
| steady | 832 | 10.133 | 9.4 | 0 | 10.192 | 10.468 | 10.249 | 10.869 |
| steady | 896 | 10.908 | 6.1 | 0 | 10.975 | 11.272 | 11.037 | 11.701 |
| steady | 960 | 11.684 | 2.0 | 0 | 11.757 | 12.078 | 11.828 | 12.536 |
| steady | 1024 | 12.459 | 12.0 | 0 | 12.540 | 12.878 | 12.620 | 13.370 |
| burst | 1536 | 12.473 | 92.0 | 0 | 12.589 | 13.082 | 12.676 | 13.768 |
| burst | 2048 | 12.487 | 172.0 | 0 | 12.639 | 13.281 | 12.732 | 14.167 |
| burst | 2560 | 12.502 | 252.0 | 0 | 12.689 | 13.483 | 12.788 | 14.568 |
| burst | 3072 | 12.516 | 332.0 | 0 | 12.739 | 13.684 | 12.845 | 14.965 |
| burst | 3584 | 12.531 | 412.0 | 0 | 12.789 | 13.885 | 12.901 | 15.364 |
| burst | 4096 | 12.545 | 492.0 | 0 | 12.838 | 14.089 | 12.958 | 15.762 |
| burst | 4608 | 12.558 | 572.0 | 0 | 12.888 | 14.306 | 13.014 | 16.160 |
| burst | 5120 | 12.574 | 652.1 | 0 | 12.938 | 14.507 | 13.072 | 16.559 |
| burst | 5632 | 12.589 | 732.1 | 0 | 12.988 | 14.709 | 13.128 | 16.956 |
| burst | 6144 | 12.603 | 812.1 | 0 | 13.038 | 14.910 | 13.185 | 17.361 |
| burst | 6656 | 12.618 | 892.1 | 0 | 13.088 | 15.115 | 13.241 | 17.758 |
| burst | 7168 | 12.637 | 972.1 | 0 | 13.138 | 15.316 | 13.297 | 18.155 |
| burst | 7680 | 12.654 | 1024.0 | 180 | 13.188 | 15.518 | 13.354 | 18.553 |
| burst | 8192 | 12.660 | 1024.0 | 692 | 13.238 | 15.718 | 13.410 | 18.968 |
| burst | 8704 | 12.666 | 1024.0 | 1204 | 13.288 | 15.919 | 13.466 | 19.368 |
| burst | 9216 | 12.673 | 940.4 | 1706 | 13.338 | 16.123 | 13.522 | 19.765 |
| steady again | 9280 | 13.459 | 188.8 | 1706 | 14.123 | 16.930 | 14.329 | 20.597 |
| steady again | 9344 | 14.241 | 156.1 | 1706 | 14.905 | 17.734 | 15.123 | 21.427 |
| steady again | 9408 | 15.026 | 6.1 | 1706 | 15.687 | 18.537 | 15.905 | 22.258 |
| steady again | 9472 | 15.834 | 0.5 | 1706 | 16.470 | 19.342 | 16.691 | 23.091 |
| steady again | 9536 | 16.620 | 10.5 | 1706 | 17.250 | 20.146 | 17.475 | 23.918 |
| steady again | 9600 | 17.404 | 7.3 | 1706 | 18.038 | 20.946 | 18.259 | 24.757 |
| steady again | 9664 | 18.186 | 3.4 | 1706 | 18.827 | 21.748 | 19.046 | 25.589 |
| steady again | 9728 | 18.971 | 13.4 | 1706 | 19.628 | 22.551 | 19.829 | 26.420 |
| steady again | 9792 | 19.755 | 9.5 | 1706 | 20.418 | 23.355 | 20.614 | 27.247 |
| steady again | 9856 | 20.542 | 6.4 | 1706 | 21.205 | 24.169 | 21.398 | 28.075 |
| steady again | 9920 | 21.326 | 2.5 | 1706 | 21.994 | 24.989 | 22.190 | 28.922 |
| steady again | 9984 | 22.107 | 12.5 | 1706 | 22.782 | 25.789 | 22.973 | 29.757 |
| steady again | 10048 | 22.892 | 8.8 | 1706 | 23.571 | 26.592 | 23.757 | 30.588 |
| steady again | 10112 | 23.675 | 5.3 | 1706 | 24.361 | 27.394 | 24.560 | 31.420 |
| steady again | 10176 | 24.459 | 1.4 | 1706 | 25.148 | 28.198 | 25.350 | 32.246 |
| steady again | 10240 | 25.239 | 11.4 | 1706 | 25.937 | 29.000 | 26.135 | 33.078 |

