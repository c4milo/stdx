# bench-log

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |

## Decision 91's loop: one record for each 16 KiB body that gzip decodes

Each row decodes the slices of 16 KiB of its payload, each a gzip stream that stdx encoded at level 6, and logs one record after each. `no call` is µs a pass; each other strategy is its time as a ratio of that of `no call`. A drain thread formats the captures and writes them to /dev/null, and pauses for the time that its column names when the ring is empty. `std.log` writes its line to /dev/null. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Row | no call | level off | capture, drain each 1 ms | capture, drain each 100 µs | into a buffer | flush each record | flush when full | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 779.7 ± 0.8% | 1.0001 ± 0.8% | 1.0032 ± 1.2% | 1.0048 ± 0.9% | 1.0113 ± 0.8% | 1.0382 ± 0.9% | 1.0103 ± 0.9% | 1.0284 ± 0.7% | 1.0664 ± 0.8% |
| http/json-16kx64 | 529.7 ± 0.3% | 1.0011 ± 0.2% | 1.0037 ± 0.2% | 1.0060 ± 0.2% | 1.0178 ± 0.2% | 1.0553 ± 0.2% | 1.0186 ± 0.1% | 1.0452 ± 0.3% | 1.1003 ± 0.4% |
| http/js-16kx64 | 927.0 ± 0.1% | 1.0009 ± 0.1% | 1.0025 ± 0.1% | 1.0043 ± 0.1% | 1.0114 ± 0.2% | 1.0336 ± 0.1% | 1.0122 ± 0.2% | 1.0256 ± 0.1% | 1.0580 ± 0.1% |
| http/css-16kx64 | 516.8 ± 0.5% | 1.0003 ± 0.1% | 1.0029 ± 0.5% | 1.0036 ± 0.3% | 1.0188 ± 0.4% | 1.0568 ± 0.4% | 1.0187 ± 0.3% | 1.0435 ± 0.4% | 1.1013 ± 0.4% |

The drain wrote 0 records of dropped records: each one follows a drop.

## The cost of one record in decision 91's loop, ns

The time of each strategy less that of `no call`, over the bodies of a pass.

| Row | level off | capture, drain each 1 ms | capture, drain each 100 µs | into a buffer | flush each record | flush when full | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 1.0 | 38.4 | 58.1 | 137.5 | 465.3 | 125.9 | 346.4 | 809.0 |
| http/json-16kx64 | 9.5 | 30.9 | 49.3 | 147.7 | 457.8 | 154.0 | 373.7 | 830.5 |
| http/js-16kx64 | 13.5 | 35.7 | 62.7 | 165.8 | 486.7 | 177.2 | 371.4 | 840.6 |
| http/css-16kx64 | 2.5 | 23.1 | 28.8 | 151.5 | 458.6 | 151.1 | 351.0 | 817.7 |

## One record alone, ns

64 records a run with nothing between them. The captures go into a ring that each run starts anew, so no record drops and no drain runs.

| Strategy | ns a record | / capture |
|---|---|---|
| level off | 11.9 ± 0.3% | 0.70 |
| capture | 17.0 ± 0.1% | 1.00 |
| into a buffer | 118.6 ± 0.3% | 6.96 |
| flush each record | 381.5 ± 0.1% | 22.40 |
| flush when full | 128.1 ± 0.2% | 7.52 |
| std.fmt | 343.1 ± 0.2% | 20.14 |
| std.log | 416.3 ± 0.2% | 24.43 |

## A capture while a drain thread empties the ring, ns a record

Each run captures 32768 records in bursts of the records that `burst` gives, with nothing between the records of a burst, and the clock times each burst. Before each burst, the thread that logs waits until the drain thread empties the ring of 1024 KiB. The clock does not time the wait. `capture, no drain` starts its ring anew before each burst, as the table of one record alone does. The drain thread formats each record, writes it to /dev/null, and pauses for the time that its column names when the ring is empty. `a wake` gives the records that each pass of the drain with a record wrote. Its CPU ns come from its thread's CPU clock, over the records that it wrote. `both` adds the two medians. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Strategy | burst | capture, ns a record | / no drain | a wake | drain thread, CPU ns a record | both, ns a record |
|---|---|---|---|---|---|---|
| capture, no drain | 64 | 18.5 ± 0.7% | 1.00 | – | – | 18.5 |
| capture, drain each 1 ms | 64 | 37.8 ± 2.3% | 2.04 | 64.0 | 205.1 ± 2.4% | 242.8 |
| capture, drain each 100 µs | 64 | 38.6 ± 4.5% | 2.08 | 64.0 | 199.8 ± 1.7% | 238.4 |
| capture of 1,024, drain each 1 ms | 1024 | 37.7 ± 1.3% | 2.04 | 1024.0 | 165.9 ± 0.6% | 203.7 |

The drain threads wrote 0 records of dropped records.

## Claims L1 to L4: a record of 8 fields under a context of 3, ns a record

Each claim off against all on, 64 records a run, with a logger whose writer is a buffer. `L2 off` passes the context's fields in each call, with no `init_with`. A ratio above 1 is the claim's gain.

| Format | all on | L1 off | L2 off | L3 off | L4 off | all off | L1 off / all on | L2 off / all on | L3 off / all on | L4 off / all on | all off / all on |
|---|---|---|---|---|---|---|---|---|---|---|---|
| logfmt | 157.8 ± 0.3% | 239.6 ± 0.2% | 207.2 ± 0.1% | 207.0 ± 0.2% | 176.3 ± 0.1% | 406.5 ± 0.1% | 1.519 | 1.313 | 1.312 | 1.117 | 2.576 |
| json | 515.6 ± 0.1% | 613.2 ± 0.4% | 711.0 ± 0.1% | 577.7 ± 0.1% | 763.6 ± 0.4% | 1309.0 ± 0.6% | 1.189 | 1.379 | 1.121 | 1.481 | 2.539 |

## Claim L4: a value of text, MB/s of values

Each corpus file's first MiB, as far as it is UTF-8 and when that holds 64 KiB or more, cut into values of 1024 bytes at the start of a character, one record a value. A ratio above 1 is the claim's gain.

| Row | Values | logfmt | logfmt, L4 off | JSON | JSON, L4 off | logfmt: on / off | JSON: on / off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 163 | 1710.1 ± 0.1% | 176.8 ± 0.3% | 638.1 ± 0.2% | 77.0 ± 1.7% | 9.674 | 8.290 |
| silesia/nci | 1024 | 2161.2 ± 0.2% | 255.1 ± 0.2% | 784.4 ± 0.2% | 76.9 ± 1.5% | 8.472 | 10.206 |
| silesia/reymont | 1024 | 1509.4 ± 0.7% | 161.6 ± 0.8% | 655.6 ± 0.3% | 77.9 ± 1.3% | 9.340 | 8.419 |
| silesia/samba | 65 | 476.6 ± 0.4% | 165.2 ± 0.3% | 272.1 ± 0.1% | 76.5 ± 0.6% | 2.886 | 3.557 |
| silesia/webster | 1024 | 1298.0 ± 0.4% | 155.2 ± 0.2% | 498.7 ± 0.2% | 77.8 ± 1.9% | 8.363 | 6.412 |
| silesia/xml | 1024 | 2028.3 ± 0.2% | 174.0 ± 0.3% | 781.9 ± 0.3% | 77.1 ± 1.4% | 11.656 | 10.137 |
| canterbury/alice29.txt | 149 | 1347.7 ± 0.6% | 175.1 ± 0.1% | 511.2 ± 0.5% | 77.5 ± 0.7% | 7.697 | 6.598 |
| canterbury/asyoulik.txt | 123 | 1179.5 ± 0.3% | 176.5 ± 0.2% | 438.3 ± 0.1% | 76.7 ± 1.6% | 6.682 | 5.714 |
| canterbury/lcet10.txt | 417 | 1673.7 ± 0.3% | 183.7 ± 0.4% | 621.5 ± 0.2% | 78.2 ± 0.5% | 9.111 | 7.951 |
| canterbury/plrabn12.txt | 471 | 1587.2 ± 0.2% | 180.4 ± 1.1% | 536.6 ± 0.1% | 78.0 ± 1.0% | 8.799 | 6.880 |
| canterbury-large/E.coli | 1024 | 5747.3 ± 0.3% | 284.7 ± 0.2% | 1807.3 ± 0.3% | 77.8 ± 1.4% | 20.188 | 23.234 |
| canterbury-large/bible.txt | 1024 | 2964.7 ± 0.2% | 179.0 ± 0.2% | 1152.6 ± 0.2% | 77.6 ± 2.4% | 16.560 | 14.859 |
| canterbury-large/world192.txt | 1024 | 1201.5 ± 0.5% | 167.4 ± 0.2% | 463.7 ± 0.3% | 77.8 ± 0.1% | 7.179 | 5.963 |
| http/html-1m | 1024 | 2630.6 ± 0.3% | 172.4 ± 0.5% | 1053.1 ± 0.2% | 77.7 ± 0.8% | 15.261 | 13.549 |
| http/json-1m | 1024 | 661.6 ± 0.6% | 233.8 ± 0.7% | 254.5 ± 0.2% | 73.6 ± 0.9% | 2.829 | 3.456 |
| http/js-1m | 1024 | 735.5 ± 0.2% | 173.7 ± 0.3% | 301.5 ± 0.2% | 76.4 ± 0.5% | 4.233 | 3.945 |
| http/css-1m | 1024 | 1279.2 ± 0.3% | 183.3 ± 0.3% | 473.9 ± 0.6% | 77.0 ± 0.6% | 6.978 | 6.153 |

## The ring under load: a trace of http/html-16kx64

Each strategy logs one record for each of 1024 bodies that gzip decodes, then 8192 records with nothing between them, then 1024 bodies again. Each row is a point of the trace, after the records of its row. Each time is ms since the start of the run whose total time is the median of 5. The capture's ring holds 1024 KiB, and its drain thread pauses for 1 ms when the ring is empty. `ring KiB` is what the ring holds, and `dropped` counts the captures that dropped since the start.

| Phase | Records | capture, ms | ring KiB | dropped | into a buffer, ms | flush each record, ms | flush when full, ms | std.log, ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| steady | 0 | 0.000 | 0.0 | 0 | 0.000 | 0.000 | 0.000 | 0.000 |
| steady | 64 | 0.788 | 10.0 | 0 | 0.797 | 0.813 | 0.792 | 0.839 |
| steady | 128 | 1.571 | 7.2 | 0 | 1.589 | 1.620 | 1.585 | 1.671 |
| steady | 192 | 2.357 | 3.3 | 0 | 2.380 | 2.428 | 2.378 | 2.506 |
| steady | 256 | 3.142 | 13.3 | 0 | 3.173 | 3.235 | 3.168 | 3.342 |
| steady | 320 | 3.927 | 9.4 | 0 | 3.962 | 4.039 | 3.964 | 4.177 |
| steady | 384 | 4.711 | 6.1 | 0 | 4.755 | 4.847 | 4.757 | 5.011 |
| steady | 448 | 5.495 | 2.2 | 0 | 5.542 | 5.655 | 5.550 | 5.846 |
| steady | 512 | 6.281 | 12.2 | 0 | 6.330 | 6.461 | 6.342 | 6.680 |
| steady | 576 | 7.068 | 8.6 | 0 | 7.119 | 7.267 | 7.132 | 7.515 |
| steady | 640 | 7.854 | 5.2 | 0 | 7.910 | 8.075 | 7.925 | 8.351 |
| steady | 704 | 8.637 | 1.3 | 0 | 8.701 | 8.888 | 8.717 | 9.186 |
| steady | 768 | 9.422 | 11.3 | 0 | 9.491 | 9.700 | 9.509 | 10.022 |
| steady | 832 | 10.207 | 8.0 | 0 | 10.280 | 10.516 | 10.301 | 10.857 |
| steady | 896 | 10.995 | 4.4 | 0 | 11.068 | 11.329 | 11.092 | 11.691 |
| steady | 960 | 11.781 | 1.3 | 0 | 11.859 | 12.142 | 11.884 | 12.526 |
| steady | 1024 | 12.563 | 11.3 | 0 | 12.649 | 12.953 | 12.676 | 13.361 |
| burst | 1536 | 12.583 | 91.3 | 0 | 12.705 | 13.162 | 12.738 | 13.757 |
| burst | 2048 | 12.605 | 171.3 | 0 | 12.761 | 13.369 | 12.800 | 14.149 |
| burst | 2560 | 12.625 | 251.3 | 0 | 12.818 | 13.576 | 12.864 | 14.542 |
| burst | 3072 | 12.645 | 331.3 | 0 | 12.874 | 13.784 | 12.927 | 14.936 |
| burst | 3584 | 12.665 | 411.3 | 0 | 12.930 | 13.991 | 12.990 | 15.328 |
| burst | 4096 | 12.684 | 491.3 | 0 | 12.986 | 14.200 | 13.054 | 15.725 |
| burst | 4608 | 12.710 | 571.3 | 0 | 13.042 | 14.407 | 13.117 | 16.119 |
| burst | 5120 | 12.732 | 651.3 | 0 | 13.098 | 14.614 | 13.181 | 16.513 |
| burst | 5632 | 12.753 | 731.3 | 0 | 13.156 | 14.820 | 13.244 | 16.906 |
| burst | 6144 | 12.775 | 811.3 | 0 | 13.212 | 15.027 | 13.307 | 17.295 |
| burst | 6656 | 12.798 | 891.3 | 0 | 13.269 | 15.238 | 13.373 | 17.683 |
| burst | 7168 | 12.821 | 971.3 | 0 | 13.325 | 15.444 | 13.436 | 18.075 |
| burst | 7680 | 12.845 | 966.2 | 0 | 13.382 | 15.651 | 13.499 | 18.467 |
| burst | 8192 | 12.865 | 1024.0 | 142 | 13.438 | 15.859 | 13.562 | 18.862 |
| burst | 8704 | 12.871 | 1024.0 | 654 | 13.494 | 16.066 | 13.625 | 19.255 |
| burst | 9216 | 12.878 | 1024.0 | 1166 | 13.551 | 16.279 | 13.689 | 19.646 |
| steady again | 9280 | 13.666 | 334.2 | 1167 | 14.341 | 17.091 | 14.481 | 20.482 |
| steady again | 9344 | 14.457 | 344.2 | 1167 | 15.134 | 17.903 | 15.271 | 21.318 |
| steady again | 9408 | 15.244 | 8.3 | 1167 | 15.918 | 18.717 | 16.059 | 22.153 |
| steady again | 9472 | 16.031 | 18.3 | 1167 | 16.710 | 19.541 | 16.850 | 22.987 |
| steady again | 9536 | 16.823 | 10.2 | 1167 | 17.501 | 20.356 | 17.642 | 23.824 |
| steady again | 9600 | 17.608 | 7.2 | 1167 | 18.291 | 21.170 | 18.434 | 24.657 |
| steady again | 9664 | 18.395 | 3.3 | 1167 | 19.081 | 21.980 | 19.224 | 25.493 |
| steady again | 9728 | 19.182 | 13.3 | 1167 | 19.872 | 22.795 | 20.024 | 26.329 |
| steady again | 9792 | 19.969 | 9.4 | 1167 | 20.664 | 23.609 | 20.816 | 27.163 |
| steady again | 9856 | 20.759 | 6.3 | 1167 | 21.456 | 24.423 | 21.612 | 27.998 |
| steady again | 9920 | 21.543 | 2.5 | 1167 | 22.248 | 25.237 | 22.404 | 28.832 |
| steady again | 9984 | 22.329 | 12.5 | 1167 | 23.037 | 26.048 | 23.194 | 29.664 |
| steady again | 10048 | 23.115 | 8.8 | 1167 | 23.829 | 26.861 | 23.987 | 30.498 |
| steady again | 10112 | 23.901 | 5.3 | 1167 | 24.620 | 27.676 | 24.779 | 31.336 |
| steady again | 10176 | 24.685 | 1.6 | 1167 | 25.413 | 28.488 | 25.572 | 32.170 |
| steady again | 10240 | 25.471 | 11.6 | 1167 | 26.205 | 29.302 | 26.365 | 33.005 |

