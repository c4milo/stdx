# bench-log

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |

## Decision 91's loop: one record for each 16 KiB body that gzip decodes

Each row decodes the slices of 16 KiB of its payload, each a gzip stream that stdx encoded at level 6, and logs one record after each. `no call` is µs a pass; each other strategy is its time as a ratio of that of `no call`. A drain thread formats the captures and writes them to /dev/null, and pauses for the time that its column names when the ring is empty. `std.log` writes its line to /dev/null. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Row | no call | level off | capture, drain each 1 ms | capture, drain each 100 µs | into a buffer | flush each record | flush when full | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 776.3 ± 0.8% | 1.0010 ± 0.9% | 1.0020 ± 0.7% | 1.0038 ± 0.1% | 1.0112 ± 0.1% | 1.0373 ± 0.5% | 1.0123 ± 0.1% | 1.0293 ± 0.1% | 1.0692 ± 0.2% |
| http/json-16kx64 | 528.1 ± 0.4% | 1.0014 ± 0.2% | 1.0032 ± 0.2% | 1.0057 ± 0.3% | 1.0174 ± 0.3% | 1.0563 ± 0.2% | 1.0191 ± 0.1% | 1.0449 ± 0.1% | 1.1010 ± 0.5% |
| http/js-16kx64 | 926.8 ± 0.3% | 1.0005 ± 0.5% | 1.0012 ± 0.1% | 1.0030 ± 0.4% | 1.0099 ± 0.3% | 1.0321 ± 0.2% | 1.0107 ± 0.1% | 1.0249 ± 0.3% | 1.0579 ± 0.5% |
| http/css-16kx64 | 517.0 ± 0.3% | 1.0007 ± 0.2% | 1.0032 ± 0.3% | 1.0044 ± 0.2% | 1.0197 ± 0.5% | 1.0569 ± 0.5% | 1.0195 ± 0.2% | 1.0444 ± 0.2% | 1.1037 ± 0.3% |

The drain wrote 0 records of dropped records: each one follows a drop.

## The cost of one record in decision 91's loop, ns

The time of each strategy less that of `no call`, over the bodies of a pass.

| Row | level off | capture, drain each 1 ms | capture, drain each 100 µs | into a buffer | flush each record | flush when full | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 11.6 | 24.2 | 46.1 | 136.0 | 452.8 | 149.3 | 355.1 | 839.2 |
| http/json-16kx64 | 11.6 | 26.8 | 47.1 | 143.9 | 464.8 | 157.9 | 370.5 | 833.5 |
| http/js-16kx64 | 7.0 | 17.7 | 43.7 | 143.2 | 464.8 | 154.6 | 361.1 | 837.9 |
| http/css-16kx64 | 5.5 | 26.1 | 35.3 | 159.3 | 459.6 | 157.6 | 358.6 | 838.0 |

## One record alone, ns

64 records a run with nothing between them. The captures go into a ring that each run starts anew, so no record drops and no drain runs.

| Strategy | ns a record | / capture |
|---|---|---|
| level off | 12.0 ± 0.1% | 0.72 |
| capture | 16.8 ± 0.1% | 1.00 |
| into a buffer | 116.5 ± 0.2% | 6.94 |
| flush each record | 385.8 ± 0.2% | 23.00 |
| flush when full | 126.2 ± 0.1% | 7.52 |
| std.fmt | 339.1 ± 0.3% | 20.21 |
| std.log | 414.8 ± 0.2% | 24.72 |

## A capture while a drain thread empties the ring, ns a record

Each run captures 32768 records in bursts of the records that `burst` gives, with nothing between the records of a burst, and the clock times each burst. Before each burst, the thread that logs waits until the drain thread empties the ring of 1024 KiB. The clock does not time the wait. `capture, no drain` starts its ring anew before each burst, as the table of one record alone does. The drain thread formats each record, writes it to /dev/null, and pauses for the time that its column names when the ring is empty. `a wake` gives the records that each pass of the drain with a record wrote. Its CPU ns come from its thread's CPU clock, over the records that it wrote. `both` adds the two medians. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Strategy | burst | capture, ns a record | / no drain | a wake | drain thread, CPU ns a record | both, ns a record |
|---|---|---|---|---|---|---|
| capture, no drain | 64 | 18.6 ± 1.3% | 1.00 | – | – | 18.6 |
| capture, drain each 1 ms | 64 | 41.0 ± 3.8% | 2.21 | 64.0 | 205.2 ± 4.0% | 246.3 |
| capture, drain each 100 µs | 64 | 44.4 ± 5.0% | 2.39 | 64.0 | 198.7 ± 1.2% | 243.1 |
| capture of 1,024, drain each 1 ms | 1024 | 41.1 ± 8.3% | 2.21 | 1024.0 | 167.9 ± 1.4% | 209.0 |

The drain threads wrote 0 records of dropped records.

## Claims L1 to L4: a record of 8 fields under a context of 3, ns a record

Each claim off against all on, 64 records a run, with a logger whose writer is a buffer. `L2 off` passes the context's fields in each call, with no `init_with`. A ratio above 1 is the claim's gain.

| Format | all on | L1 off | L2 off | L3 off | L4 off | all off | L1 off / all on | L2 off / all on | L3 off / all on | L4 off / all on | all off / all on |
|---|---|---|---|---|---|---|---|---|---|---|---|
| logfmt | 155.7 ± 0.1% | 232.8 ± 0.1% | 206.3 ± 0.2% | 207.8 ± 0.4% | 172.5 ± 0.3% | 401.5 ± 0.1% | 1.495 | 1.325 | 1.335 | 1.108 | 2.579 |
| json | 510.3 ± 0.2% | 594.5 ± 0.2% | 688.5 ± 0.2% | 564.7 ± 0.1% | 753.2 ± 0.4% | 1300.0 ± 0.0% | 1.165 | 1.349 | 1.107 | 1.476 | 2.548 |

## Claim L4: a value of text, MB/s of values

Each corpus file's first MiB, as far as it is UTF-8 and when that holds 64 KiB or more, cut into values of 1024 bytes at the start of a character, one record a value. A ratio above 1 is the claim's gain.

| Row | Values | logfmt | logfmt, L4 off | JSON | JSON, L4 off | logfmt: on / off | JSON: on / off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 163 | 1707.6 ± 0.5% | 175.0 ± 0.3% | 652.1 ± 0.3% | 78.9 ± 0.9% | 9.759 | 8.268 |
| silesia/nci | 1024 | 2154.2 ± 0.3% | 254.9 ± 0.4% | 801.7 ± 0.1% | 78.4 ± 0.5% | 8.451 | 10.219 |
| silesia/reymont | 1024 | 1502.5 ± 0.2% | 159.6 ± 0.7% | 666.0 ± 0.1% | 78.1 ± 2.1% | 9.413 | 8.526 |
| silesia/samba | 65 | 477.6 ± 0.1% | 164.2 ± 0.5% | 278.1 ± 0.1% | 77.5 ± 0.7% | 2.909 | 3.586 |
| silesia/webster | 1024 | 1295.6 ± 0.2% | 153.0 ± 0.3% | 508.5 ± 0.1% | 78.5 ± 1.3% | 8.470 | 6.475 |
| silesia/xml | 1024 | 2017.5 ± 0.3% | 172.1 ± 0.4% | 796.4 ± 0.3% | 78.6 ± 1.1% | 11.722 | 10.133 |
| canterbury/alice29.txt | 149 | 1347.2 ± 0.3% | 173.1 ± 0.3% | 521.4 ± 0.3% | 78.4 ± 2.1% | 7.783 | 6.648 |
| canterbury/asyoulik.txt | 123 | 1174.6 ± 0.2% | 174.2 ± 0.1% | 446.8 ± 0.0% | 78.1 ± 0.5% | 6.742 | 5.718 |
| canterbury/lcet10.txt | 417 | 1669.8 ± 0.1% | 182.8 ± 0.1% | 633.8 ± 0.1% | 79.5 ± 0.5% | 9.135 | 7.976 |
| canterbury/plrabn12.txt | 471 | 1580.6 ± 0.1% | 179.3 ± 0.5% | 546.1 ± 0.2% | 78.0 ± 1.8% | 8.816 | 7.005 |
| canterbury-large/E.coli | 1024 | 5735.9 ± 0.4% | 285.4 ± 0.7% | 1840.2 ± 0.3% | 80.3 ± 0.2% | 20.100 | 22.912 |
| canterbury-large/bible.txt | 1024 | 2954.7 ± 0.5% | 178.1 ± 0.4% | 1164.5 ± 0.4% | 79.9 ± 1.1% | 16.588 | 14.572 |
| canterbury-large/world192.txt | 1024 | 1197.4 ± 0.4% | 165.6 ± 0.2% | 473.2 ± 0.1% | 79.0 ± 0.3% | 7.230 | 5.992 |
| http/html-1m | 1024 | 2620.4 ± 0.2% | 170.3 ± 0.2% | 1064.6 ± 0.1% | 79.2 ± 1.0% | 15.390 | 13.440 |
| http/json-1m | 1024 | 662.9 ± 0.7% | 234.4 ± 0.4% | 261.0 ± 0.2% | 75.1 ± 1.0% | 2.828 | 3.474 |
| http/js-1m | 1024 | 731.8 ± 0.5% | 172.0 ± 0.0% | 308.1 ± 0.0% | 76.9 ± 1.8% | 4.255 | 4.007 |
| http/css-1m | 1024 | 1283.8 ± 0.2% | 181.7 ± 0.4% | 481.9 ± 0.3% | 77.6 ± 1.1% | 7.067 | 6.211 |

## The ring under load: a trace of http/html-16kx64

Each strategy logs one record for each of 1024 bodies that gzip decodes, then 8192 records with nothing between them, then 1024 bodies again. Each row is a point of the trace, after the records of its row. Each time is ms since the start of the run whose total time is the median of 5. The capture's ring holds 1024 KiB, and its drain thread pauses for 1 ms when the ring is empty. `ring KiB` is what the ring holds, and `dropped` counts the captures that dropped since the start.

| Phase | Records | capture, ms | ring KiB | dropped | into a buffer, ms | flush each record, ms | flush when full, ms | std.log, ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| steady | 0 | 0.000 | 0.0 | 0 | 0.000 | 0.000 | 0.000 | 0.000 |
| steady | 64 | 0.781 | 10.0 | 0 | 0.799 | 0.813 | 0.788 | 0.839 |
| steady | 128 | 1.561 | 8.8 | 0 | 1.589 | 1.627 | 1.575 | 1.671 |
| steady | 192 | 2.341 | 5.3 | 0 | 2.375 | 2.435 | 2.361 | 2.499 |
| steady | 256 | 3.125 | 1.4 | 0 | 3.162 | 3.244 | 3.148 | 3.330 |
| steady | 320 | 3.902 | 11.4 | 0 | 3.946 | 4.052 | 3.932 | 4.161 |
| steady | 384 | 4.681 | 8.0 | 0 | 4.732 | 4.859 | 4.720 | 4.994 |
| steady | 448 | 5.463 | 4.1 | 0 | 5.519 | 5.668 | 5.507 | 5.825 |
| steady | 512 | 6.243 | 14.1 | 0 | 6.305 | 6.476 | 6.294 | 6.657 |
| steady | 576 | 7.022 | 10.2 | 0 | 7.092 | 7.284 | 7.079 | 7.487 |
| steady | 640 | 7.799 | 6.9 | 0 | 7.883 | 8.091 | 7.866 | 8.319 |
| steady | 704 | 8.579 | 3.1 | 0 | 8.677 | 8.897 | 8.653 | 9.152 |
| steady | 768 | 9.359 | 13.1 | 0 | 9.471 | 9.704 | 9.440 | 9.983 |
| steady | 832 | 10.138 | 9.1 | 0 | 10.266 | 10.512 | 10.227 | 10.814 |
| steady | 896 | 10.914 | 5.6 | 0 | 11.060 | 11.320 | 11.011 | 11.646 |
| steady | 960 | 11.693 | 1.6 | 0 | 11.851 | 12.128 | 11.798 | 12.476 |
| steady | 1024 | 12.472 | 11.6 | 0 | 12.645 | 12.933 | 12.584 | 13.307 |
| burst | 1536 | 12.492 | 91.6 | 0 | 12.700 | 13.145 | 12.646 | 13.702 |
| burst | 2048 | 12.516 | 171.6 | 0 | 12.756 | 13.352 | 12.707 | 14.096 |
| burst | 2560 | 12.542 | 251.6 | 0 | 12.811 | 13.558 | 12.769 | 14.496 |
| burst | 3072 | 12.566 | 331.6 | 0 | 12.867 | 13.765 | 12.831 | 14.893 |
| burst | 3584 | 12.591 | 411.6 | 0 | 12.923 | 13.972 | 12.894 | 15.284 |
| burst | 4096 | 12.615 | 491.6 | 0 | 12.979 | 14.183 | 12.956 | 15.679 |
| burst | 4608 | 12.641 | 571.7 | 0 | 13.037 | 14.389 | 13.018 | 16.071 |
| burst | 5120 | 12.664 | 651.7 | 0 | 13.092 | 14.596 | 13.080 | 16.462 |
| burst | 5632 | 12.688 | 731.7 | 0 | 13.148 | 14.802 | 13.145 | 16.858 |
| burst | 6144 | 12.713 | 726.5 | 0 | 13.203 | 15.009 | 13.208 | 17.252 |
| burst | 6656 | 12.740 | 806.5 | 0 | 13.259 | 15.218 | 13.270 | 17.652 |
| burst | 7168 | 12.764 | 886.5 | 0 | 13.314 | 15.425 | 13.332 | 18.045 |
| burst | 7680 | 12.790 | 881.3 | 0 | 13.369 | 15.632 | 13.394 | 18.441 |
| burst | 8192 | 12.816 | 961.3 | 0 | 13.425 | 15.838 | 13.456 | 18.837 |
| burst | 8704 | 12.840 | 1024.0 | 111 | 13.480 | 16.047 | 13.519 | 19.231 |
| burst | 9216 | 12.846 | 1024.0 | 623 | 13.536 | 16.254 | 13.581 | 19.625 |
| steady again | 9280 | 13.638 | 598.4 | 624 | 14.328 | 17.066 | 14.368 | 20.458 |
| steady again | 9344 | 14.420 | 523.9 | 624 | 15.122 | 17.872 | 15.158 | 21.289 |
| steady again | 9408 | 15.208 | 11.4 | 624 | 15.912 | 18.681 | 15.942 | 22.121 |
| steady again | 9472 | 15.986 | 21.4 | 624 | 16.705 | 19.489 | 16.730 | 22.955 |
| steady again | 9536 | 16.766 | 9.8 | 624 | 17.498 | 20.297 | 17.517 | 23.787 |
| steady again | 9600 | 17.547 | 6.6 | 624 | 18.290 | 21.105 | 18.304 | 24.615 |
| steady again | 9664 | 18.329 | 2.5 | 624 | 19.083 | 21.909 | 19.090 | 25.446 |
| steady again | 9728 | 19.110 | 12.5 | 624 | 19.874 | 22.718 | 19.875 | 26.277 |
| steady again | 9792 | 19.888 | 8.8 | 624 | 20.669 | 23.527 | 20.663 | 27.109 |
| steady again | 9856 | 20.670 | 5.2 | 624 | 21.465 | 24.338 | 21.450 | 27.940 |
| steady again | 9920 | 21.451 | 1.3 | 624 | 22.258 | 25.146 | 22.237 | 28.773 |
| steady again | 9984 | 22.232 | 11.3 | 624 | 23.051 | 25.952 | 23.022 | 29.602 |
| steady again | 10048 | 23.013 | 8.0 | 624 | 23.841 | 26.760 | 23.823 | 30.433 |
| steady again | 10112 | 23.792 | 4.1 | 624 | 24.636 | 27.568 | 24.609 | 31.264 |
| steady again | 10176 | 24.573 | 14.1 | 624 | 25.430 | 28.376 | 25.398 | 32.095 |
| steady again | 10240 | 25.356 | 10.2 | 624 | 26.224 | 29.184 | 26.192 | 32.925 |

