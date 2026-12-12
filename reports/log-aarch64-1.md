# bench-log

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

## Decision 91's loop: one record for each 16 KiB body that gzip decodes

Each row decodes the slices of 16 KiB of its payload, each a gzip stream that stdx encoded at level 6, and logs one record after each. `no call` is µs a pass; each other strategy is its time as a ratio of that of `no call`. A drain thread formats the captures and writes them to /dev/null, and pauses for the time that its column names when the ring is empty. `std.log` writes its line to /dev/null. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Row | no call | level off | capture, drain each 1 ms | capture, drain each 100 µs | into a buffer | flush each record | flush when full | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 781.8 ± 0.2% | 1.0020 ± 2.2% | 1.0053 ± 1.8% | 1.0049 ± 0.2% | 1.0123 ± 0.4% | 1.0383 ± 0.4% | 1.0141 ± 0.3% | 1.0308 ± 0.3% | 1.0699 ± 0.3% |
| http/json-16kx64 | 528.7 ± 0.5% | 1.0025 ± 0.2% | 1.0053 ± 0.2% | 1.0071 ± 0.1% | 1.0185 ± 0.1% | 1.0564 ± 0.1% | 1.0207 ± 0.2% | 1.0449 ± 0.2% | 1.1029 ± 0.2% |
| http/js-16kx64 | 925.2 ± 0.3% | 1.0004 ± 0.3% | 1.0020 ± 0.5% | 1.0046 ± 0.2% | 1.0114 ± 0.2% | 1.0355 ± 0.2% | 1.0111 ± 0.4% | 1.0248 ± 0.3% | 1.0606 ± 0.1% |
| http/css-16kx64 | 517.4 ± 0.4% | 1.0024 ± 0.2% | 1.0046 ± 0.1% | 1.0064 ± 0.1% | 1.0201 ± 0.0% | 1.0601 ± 0.1% | 1.0229 ± 0.2% | 1.0465 ± 0.1% | 1.1048 ± 0.1% |

The drain wrote 0 records of dropped records: each one follows a drop.

## The cost of one record in decision 91's loop, ns

The time of each strategy less that of `no call`, over the bodies of a pass.

| Row | level off | capture, drain each 1 ms | capture, drain each 100 µs | into a buffer | flush each record | flush when full | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 24.6 | 65.2 | 60.3 | 150.0 | 467.6 | 171.9 | 376.1 | 853.7 |
| http/json-16kx64 | 20.8 | 43.8 | 58.6 | 153.0 | 465.9 | 171.1 | 371.2 | 850.3 |
| http/js-16kx64 | 5.9 | 28.8 | 66.9 | 165.3 | 512.6 | 161.0 | 358.7 | 876.6 |
| http/css-16kx64 | 19.4 | 37.2 | 51.6 | 162.3 | 485.8 | 185.3 | 375.6 | 847.6 |

## One record alone, ns

64 records a run with nothing between them. The captures go into a ring that each run starts anew, so no record drops and no drain runs.

| Strategy | ns a record | / capture |
|---|---|---|
| level off | 12.1 ± 0.5% | 0.69 |
| capture | 17.5 ± 0.1% | 1.00 |
| into a buffer | 116.9 ± 0.4% | 6.68 |
| flush each record | 388.8 ± 1.1% | 22.23 |
| flush when full | 126.3 ± 0.1% | 7.22 |
| std.fmt | 342.3 ± 0.1% | 19.57 |
| std.log | 415.3 ± 0.3% | 23.74 |

## A capture while a drain thread empties the ring, ns a record

Each run captures 32768 records in bursts of the records that `burst` gives, with nothing between the records of a burst, and the clock times each burst. Before each burst, the thread that logs waits until the drain thread empties the ring of 1024 KiB. The clock does not time the wait. `capture, no drain` starts its ring anew before each burst, as the table of one record alone does. The drain thread formats each record, writes it to /dev/null, and pauses for the time that its column names when the ring is empty. `a wake` gives the records that each pass of the drain with a record wrote. Its CPU ns come from its thread's CPU clock, over the records that it wrote. `both` adds the two medians. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Strategy | burst | capture, ns a record | / no drain | a wake | drain thread, CPU ns a record | both, ns a record |
|---|---|---|---|---|---|---|
| capture, no drain | 64 | 18.6 ± 2.6% | 1.00 | – | – | 18.6 |
| capture, drain each 1 ms | 64 | 39.8 ± 3.8% | 2.13 | 64.0 | 217.2 ± 4.2% | 257.0 |
| capture, drain each 100 µs | 64 | 41.4 ± 4.8% | 2.22 | 64.0 | 200.0 ± 1.9% | 241.4 |
| capture of 1,024, drain each 1 ms | 1024 | 39.4 ± 3.1% | 2.11 | 1024.0 | 166.7 ± 1.3% | 206.0 |

The drain threads wrote 0 records of dropped records.

## Claims L1 to L4: a record of 8 fields under a context of 3, ns a record

Each claim off against all on, 64 records a run, with a logger whose writer is a buffer. `L2 off` passes the context's fields in each call, with no `init_with`. A ratio above 1 is the claim's gain.

| Format | all on | L1 off | L2 off | L3 off | L4 off | all off | L1 off / all on | L2 off / all on | L3 off / all on | L4 off / all on | all off / all on |
|---|---|---|---|---|---|---|---|---|---|---|---|
| logfmt | 158.8 ± 0.1% | 240.3 ± 0.1% | 207.1 ± 0.2% | 209.7 ± 0.2% | 171.8 ± 0.2% | 402.3 ± 0.1% | 1.513 | 1.304 | 1.320 | 1.082 | 2.533 |
| json | 518.1 ± 0.0% | 622.3 ± 0.1% | 723.6 ± 0.2% | 590.5 ± 0.0% | 763.5 ± 0.5% | 1313.3 ± 0.5% | 1.201 | 1.397 | 1.140 | 1.474 | 2.535 |

## Claim L4: a value of text, MB/s of values

Each corpus file's first MiB, as far as it is UTF-8 and when that holds 64 KiB or more, cut into values of 1024 bytes at the start of a character, one record a value. A ratio above 1 is the claim's gain.

| Row | Values | logfmt | logfmt, L4 off | JSON | JSON, L4 off | logfmt: on / off | JSON: on / off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 163 | 1695.3 ± 0.9% | 175.2 ± 0.2% | 640.3 ± 0.2% | 77.4 ± 0.7% | 9.675 | 8.276 |
| silesia/nci | 1024 | 2139.7 ± 1.0% | 242.9 ± 0.2% | 788.4 ± 0.1% | 77.1 ± 1.2% | 8.811 | 10.226 |
| silesia/reymont | 1024 | 1500.1 ± 0.2% | 160.5 ± 0.6% | 654.1 ± 0.5% | 77.9 ± 0.6% | 9.348 | 8.396 |
| silesia/samba | 65 | 473.7 ± 0.2% | 163.8 ± 0.3% | 271.3 ± 0.2% | 76.7 ± 0.2% | 2.892 | 3.538 |
| silesia/webster | 1024 | 1292.4 ± 0.3% | 153.8 ± 0.4% | 499.8 ± 0.3% | 77.6 ± 1.3% | 8.404 | 6.443 |
| silesia/xml | 1024 | 2024.1 ± 0.7% | 172.9 ± 0.3% | 784.3 ± 0.1% | 77.8 ± 0.7% | 11.706 | 10.081 |
| canterbury/alice29.txt | 149 | 1344.1 ± 0.1% | 173.3 ± 0.8% | 513.0 ± 0.3% | 77.5 ± 0.3% | 7.755 | 6.616 |
| canterbury/asyoulik.txt | 123 | 1178.3 ± 0.3% | 175.2 ± 0.3% | 439.4 ± 0.1% | 76.7 ± 1.0% | 6.727 | 5.726 |
| canterbury/lcet10.txt | 417 | 1662.7 ± 0.1% | 182.1 ± 0.1% | 623.5 ± 0.1% | 78.0 ± 0.4% | 9.128 | 7.990 |
| canterbury/plrabn12.txt | 471 | 1572.5 ± 0.1% | 178.8 ± 0.2% | 538.0 ± 0.2% | 77.7 ± 0.6% | 8.797 | 6.922 |
| canterbury-large/E.coli | 1024 | 5764.6 ± 0.5% | 283.9 ± 0.4% | 1820.8 ± 0.2% | 78.1 ± 0.1% | 20.302 | 23.319 |
| canterbury-large/bible.txt | 1024 | 2940.4 ± 0.4% | 177.9 ± 0.3% | 1150.8 ± 0.1% | 78.5 ± 0.2% | 16.526 | 14.665 |
| canterbury-large/world192.txt | 1024 | 1195.6 ± 0.1% | 165.9 ± 0.2% | 464.6 ± 0.2% | 77.5 ± 0.1% | 7.205 | 5.991 |
| http/html-1m | 1024 | 2607.3 ± 0.8% | 170.5 ± 0.2% | 1051.7 ± 0.0% | 78.4 ± 0.2% | 15.293 | 13.421 |
| http/json-1m | 1024 | 657.0 ± 0.5% | 226.7 ± 0.6% | 255.8 ± 0.2% | 73.2 ± 1.2% | 2.898 | 3.494 |
| http/js-1m | 1024 | 734.2 ± 0.1% | 172.1 ± 0.2% | 301.5 ± 0.3% | 76.1 ± 0.5% | 4.265 | 3.959 |
| http/css-1m | 1024 | 1279.9 ± 0.2% | 182.0 ± 0.2% | 475.2 ± 0.3% | 76.8 ± 0.7% | 7.033 | 6.191 |

## The ring under load: a trace of http/html-16kx64

Each strategy logs one record for each of 1024 bodies that gzip decodes, then 8192 records with nothing between them, then 1024 bodies again. Each row is a point of the trace, after the records of its row. Each time is ms since the start of the run whose total time is the median of 5. The capture's ring holds 1024 KiB, and its drain thread pauses for 1 ms when the ring is empty. `ring KiB` is what the ring holds, and `dropped` counts the captures that dropped since the start.

| Phase | Records | capture, ms | ring KiB | dropped | into a buffer, ms | flush each record, ms | flush when full, ms | std.log, ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| steady | 0 | 0.000 | 0.0 | 0 | 0.000 | 0.000 | 0.000 | 0.000 |
| steady | 64 | 0.779 | 8.6 | 0 | 0.793 | 0.812 | 0.792 | 0.841 |
| steady | 128 | 1.557 | 5.0 | 0 | 1.580 | 1.639 | 1.587 | 1.677 |
| steady | 192 | 2.335 | 0.9 | 0 | 2.363 | 2.442 | 2.380 | 2.512 |
| steady | 256 | 3.112 | 10.9 | 0 | 3.152 | 3.249 | 3.188 | 3.348 |
| steady | 320 | 3.896 | 7.7 | 0 | 3.937 | 4.054 | 3.980 | 4.197 |
| steady | 384 | 4.694 | 3.9 | 0 | 4.723 | 4.859 | 4.771 | 5.032 |
| steady | 448 | 5.472 | 13.9 | 0 | 5.508 | 5.665 | 5.565 | 5.869 |
| steady | 512 | 6.246 | 9.8 | 0 | 6.291 | 6.470 | 6.358 | 6.705 |
| steady | 576 | 7.025 | 6.6 | 0 | 7.077 | 7.285 | 7.153 | 7.541 |
| steady | 640 | 7.803 | 2.7 | 0 | 7.864 | 8.097 | 7.949 | 8.377 |
| steady | 704 | 8.585 | 12.7 | 0 | 8.670 | 8.910 | 8.740 | 9.213 |
| steady | 768 | 9.362 | 8.8 | 0 | 9.456 | 9.721 | 9.534 | 10.048 |
| steady | 832 | 10.138 | 5.2 | 0 | 10.239 | 10.531 | 10.324 | 10.882 |
| steady | 896 | 10.917 | 1.1 | 0 | 11.026 | 11.357 | 11.117 | 11.718 |
| steady | 960 | 11.696 | 11.1 | 0 | 11.811 | 12.171 | 11.903 | 12.552 |
| steady | 1024 | 12.474 | 7.7 | 0 | 12.597 | 12.983 | 12.700 | 13.388 |
| burst | 1536 | 12.498 | 87.7 | 0 | 12.652 | 13.191 | 12.762 | 13.795 |
| burst | 2048 | 12.522 | 167.7 | 0 | 12.707 | 13.399 | 12.828 | 14.193 |
| burst | 2560 | 12.547 | 247.7 | 0 | 12.763 | 13.612 | 12.891 | 14.595 |
| burst | 3072 | 12.570 | 327.7 | 0 | 12.819 | 13.819 | 12.953 | 14.996 |
| burst | 3584 | 12.592 | 407.7 | 0 | 12.875 | 14.027 | 13.016 | 15.401 |
| burst | 4096 | 12.616 | 487.7 | 0 | 12.930 | 14.235 | 13.079 | 15.802 |
| burst | 4608 | 12.639 | 567.7 | 0 | 12.986 | 14.443 | 13.142 | 16.207 |
| burst | 5120 | 12.663 | 647.7 | 0 | 13.042 | 14.654 | 13.205 | 16.609 |
| burst | 5632 | 12.687 | 727.7 | 0 | 13.098 | 14.862 | 13.268 | 17.011 |
| burst | 6144 | 12.709 | 807.8 | 0 | 13.155 | 15.069 | 13.330 | 17.419 |
| burst | 6656 | 12.732 | 887.8 | 0 | 13.211 | 15.277 | 13.393 | 17.820 |
| burst | 7168 | 12.757 | 967.8 | 0 | 13.267 | 15.485 | 13.456 | 18.224 |
| burst | 7680 | 12.778 | 1024.0 | 152 | 13.322 | 15.696 | 13.519 | 18.625 |
| burst | 8192 | 12.784 | 1024.0 | 664 | 13.381 | 15.904 | 13.581 | 19.026 |
| burst | 8704 | 12.791 | 1024.0 | 1176 | 13.437 | 16.112 | 13.644 | 19.430 |
| burst | 9216 | 12.797 | 1024.0 | 1688 | 13.493 | 16.320 | 13.707 | 19.833 |
| steady again | 9280 | 13.579 | 438.4 | 1704 | 14.276 | 17.131 | 14.496 | 20.668 |
| steady again | 9344 | 14.383 | 17.5 | 1704 | 15.068 | 17.959 | 15.283 | 21.504 |
| steady again | 9408 | 15.159 | 0.6 | 1704 | 15.861 | 18.765 | 16.070 | 22.342 |
| steady again | 9472 | 15.944 | 10.6 | 1704 | 16.654 | 19.568 | 16.856 | 23.178 |
| steady again | 9536 | 16.724 | 7.3 | 1704 | 17.448 | 20.373 | 17.642 | 24.024 |
| steady again | 9600 | 17.509 | 3.4 | 1704 | 18.248 | 21.179 | 18.429 | 24.862 |
| steady again | 9664 | 18.341 | 0.2 | 1704 | 19.042 | 22.013 | 19.216 | 25.699 |
| steady again | 9728 | 19.131 | 10.2 | 1704 | 19.835 | 22.826 | 20.004 | 26.535 |
| steady again | 9792 | 19.919 | 7.8 | 1704 | 20.627 | 23.640 | 20.789 | 27.371 |
| steady again | 9856 | 20.709 | 4.1 | 1704 | 21.420 | 24.449 | 21.581 | 28.206 |
| steady again | 9920 | 21.495 | 14.1 | 1704 | 22.211 | 25.262 | 22.370 | 29.039 |
| steady again | 9984 | 22.278 | 10.0 | 1704 | 23.004 | 26.074 | 23.172 | 29.876 |
| steady again | 10048 | 23.064 | 7.0 | 1704 | 23.798 | 26.889 | 23.960 | 30.711 |
| steady again | 10112 | 23.849 | 3.1 | 1704 | 24.595 | 27.701 | 24.743 | 31.545 |
| steady again | 10176 | 24.653 | 13.1 | 1704 | 25.389 | 28.509 | 25.530 | 32.382 |
| steady again | 10240 | 25.435 | 9.5 | 1704 | 26.179 | 29.321 | 26.316 | 33.217 |

