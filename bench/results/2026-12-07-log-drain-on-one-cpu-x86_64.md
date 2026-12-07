# bench-log

| Field | Value |
|---|---|
| Commit | e40a1a6 |
| Version | v0.6.1+38 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47895800199 |
| Date | 2026-12-07 |

## Decision 91's loop: one record for each 16 KiB body that gzip decodes

Each row decodes the slices of 16 KiB of its payload, each a gzip stream that stdx encoded at level 6, and logs one record after each. `no call` is µs a pass; each other way is its time as a ratio of that of `no call`. A drain thread formats the captures and writes them to /dev/null, and pauses for the time that its column names when the ring is empty. `std.log` writes its line to /dev/null. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Row | no call | level off | capture, drain each 1 ms | capture, drain each 100 µs | format | format and write | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 948.4 ± 1.5% | 0.9992 ± 1.6% | 1.0016 ± 1.4% | 1.0046 ± 0.2% | 1.0102 ± 1.0% | 1.0504 ± 0.8% | 1.0256 ± 0.2% | 1.1214 ± 0.1% |
| http/json-16kx64 | 618.8 ± 2.3% | 1.0018 ± 0.3% | 1.0045 ± 0.5% | 1.0069 ± 0.9% | 1.0174 ± 0.2% | 1.0808 ± 0.4% | 1.0456 ± 0.1% | 1.1906 ± 0.6% |
| http/js-16kx64 | 1127.5 ± 0.5% | 1.0018 ± 0.8% | 1.0034 ± 0.2% | 1.0062 ± 0.5% | 1.0104 ± 0.6% | 1.0459 ± 0.2% | 1.0245 ± 2.2% | 1.1043 ± 0.8% |
| http/css-16kx64 | 597.2 ± 0.4% | 1.0053 ± 6.7% | 1.0085 ± 1.9% | 1.0092 ± 8.8% | 1.0199 ± 0.4% | 1.0864 ± 0.2% | 1.0454 ± 3.1% | 1.1957 ± 3.9% |

The drain wrote 0 records of dropped records: each one follows a drop.

## The cost of one record in decision 91's loop, ns

The time of each way less that of `no call`, over the bodies of a pass.

| Row | level off | capture, drain each 1 ms | capture, drain each 100 µs | format | format and write | std.fmt | std.log |
|---|---|---|---|---|---|---|---|
| http/html-16kx64 | -12.3 | 23.3 | 68.3 | 150.9 | 746.8 | 378.8 | 1798.3 |
| http/json-16kx64 | 17.4 | 43.6 | 67.1 | 168.2 | 781.0 | 441.0 | 1842.4 |
| http/js-16kx64 | 31.2 | 59.5 | 109.8 | 182.5 | 809.3 | 431.0 | 1836.7 |
| http/css-16kx64 | 49.6 | 79.4 | 85.8 | 186.0 | 805.7 | 423.5 | 1825.8 |

## One record alone, ns

64 records a run with nothing between them. The captures go into a ring that each run starts anew, so no record drops and no drain runs.

| Way | ns a record | / capture |
|---|---|---|
| level off | 10.1 ± 7.7% | 0.62 |
| capture | 16.3 ± 6.1% | 1.00 |
| format | 105.5 ± 3.8% | 6.49 |
| format and write | 549.5 ± 0.2% | 33.80 |
| std.fmt | 364.9 ± 0.2% | 22.44 |
| std.log | 763.1 ± 0.8% | 46.93 |

## Claims L1 to L4: a record of 8 fields under a context of 3, ns a record

Each claim off against all on, 64 records a run, with `format` into a buffer. `L2 off` passes the context's fields in each call, with no `init_with`. A ratio above 1 is the claim's gain.

| Format | all on | L1 off | L2 off | L3 off | L4 off | all off | L1 off / all on | L2 off / all on | L3 off / all on | L4 off / all on | all off / all on |
|---|---|---|---|---|---|---|---|---|---|---|---|
| logfmt | 133.8 ± 0.7% | 195.0 ± 0.5% | 169.6 ± 0.8% | 168.6 ± 0.5% | 152.0 ± 3.4% | 354.2 ± 26.1% | 1.457 | 1.267 | 1.260 | 1.136 | 2.647 |
| json | 411.9 ± 3.2% | 473.4 ± 0.4% | 576.3 ± 0.3% | 447.7 ± 0.6% | 606.8 ± 0.5% | 1048.5 ± 0.3% | 1.149 | 1.399 | 1.087 | 1.473 | 2.546 |

## Claim L4: a value of text, MB/s of values

Each corpus file's first MiB, as far as it is UTF-8 and when that holds 64 KiB or more, cut into values of 1024 bytes at the start of a character, one record a value. A ratio above 1 is the claim's gain.

| Row | Values | logfmt | logfmt, L4 off | JSON | JSON, L4 off | logfmt: on / off | JSON: on / off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 163 | 2287.7 ± 0.4% | 183.4 ± 2.7% | 846.5 ± 4.5% | 86.9 ± 0.2% | 12.476 | 9.736 |
| silesia/nci | 1024 | 2652.6 ± 0.4% | 277.0 ± 8.9% | 1023.0 ± 0.4% | 87.2 ± 3.1% | 9.577 | 11.729 |
| silesia/reymont | 1024 | 1577.1 ± 1.4% | 183.2 ± 0.5% | 715.6 ± 0.3% | 86.7 ± 7.5% | 8.609 | 8.257 |
| silesia/samba | 65 | 572.4 ± 0.7% | 186.9 ± 4.5% | 371.2 ± 1.3% | 85.3 ± 0.6% | 3.063 | 4.352 |
| silesia/webster | 1024 | 1430.8 ± 0.2% | 197.8 ± 0.9% | 599.0 ± 0.3% | 86.3 ± 0.8% | 7.234 | 6.937 |
| silesia/xml | 1024 | 2503.1 ± 3.4% | 242.4 ± 2.0% | 979.4 ± 0.6% | 87.1 ± 0.7% | 10.326 | 11.250 |
| canterbury/alice29.txt | 149 | 1845.6 ± 0.2% | 178.4 ± 0.5% | 677.8 ± 1.3% | 85.5 ± 1.9% | 10.345 | 7.931 |
| canterbury/asyoulik.txt | 123 | 1501.0 ± 6.2% | 181.6 ± 4.5% | 591.1 ± 2.0% | 85.9 ± 0.1% | 8.266 | 6.883 |
| canterbury/lcet10.txt | 417 | 2230.1 ± 0.6% | 191.3 ± 0.9% | 763.6 ± 0.6% | 87.0 ± 0.2% | 11.657 | 8.779 |
| canterbury/plrabn12.txt | 471 | 1879.4 ± 0.2% | 185.9 ± 1.7% | 645.5 ± 7.2% | 86.6 ± 4.2% | 10.112 | 7.455 |
| canterbury-large/E.coli | 1024 | 7193.2 ± 0.6% | 292.3 ± 0.1% | 2520.2 ± 0.1% | 88.1 ± 0.3% | 24.609 | 28.597 |
| canterbury-large/bible.txt | 1024 | 3608.5 ± 4.5% | 189.1 ± 11.7% | 1359.8 ± 4.2% | 87.6 ± 0.5% | 19.078 | 15.517 |
| canterbury-large/world192.txt | 1024 | 1360.1 ± 0.1% | 197.4 ± 1.5% | 545.8 ± 0.5% | 86.4 ± 0.2% | 6.891 | 6.315 |
| http/html-1m | 1024 | 3170.3 ± 5.2% | 216.8 ± 0.8% | 1253.8 ± 3.7% | 87.6 ± 31.9% | 14.625 | 14.318 |
| http/json-1m | 1024 | 594.2 ± 0.8% | 255.3 ± 4.5% | 336.6 ± 0.2% | 87.9 ± 0.2% | 2.328 | 3.827 |
| http/js-1m | 1024 | 761.9 ± 0.4% | 197.4 ± 0.8% | 374.1 ± 0.3% | 85.1 ± 0.2% | 3.859 | 4.395 |
| http/css-1m | 1024 | 1568.6 ± 0.9% | 238.4 ± 7.9% | 581.6 ± 0.6% | 85.8 ± 2.2% | 6.579 | 6.782 |

## The ring under load: a trace of http/html-16kx64

Each way logs one record for each of 1024 bodies that gzip decodes, then 8192 records with nothing between them, then 1024 bodies again. Each row is a point of the trace, after the records of its row. Each time is ms since the start of the run whose total time is the median of 5. The capture's ring holds 1024 KiB, and its drain thread pauses for 1 ms when the ring is empty. `ring KiB` is what the ring holds, and `dropped` counts the captures that dropped since the start.

| Phase | Records | capture, ms | ring KiB | dropped | format, ms | format and write, ms | std.log, ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| steady | 0 | 0.000 | 0.0 | 0 | 0.000 | 0.000 | 0.000 |
| steady | 64 | 0.963 | 9.8 | 0 | 0.961 | 1.014 | 1.075 |
| steady | 128 | 1.934 | 8.8 | 0 | 1.929 | 2.018 | 2.147 |
| steady | 192 | 2.905 | 8.1 | 0 | 2.898 | 3.018 | 3.218 |
| steady | 256 | 3.877 | 7.3 | 0 | 3.864 | 4.013 | 4.297 |
| steady | 320 | 4.841 | 6.1 | 0 | 4.831 | 5.017 | 5.368 |
| steady | 384 | 5.810 | 5.0 | 0 | 5.796 | 6.023 | 6.440 |
| steady | 448 | 6.781 | 4.2 | 0 | 6.763 | 7.031 | 7.508 |
| steady | 512 | 7.750 | 3.1 | 0 | 7.724 | 8.035 | 8.578 |
| steady | 576 | 8.721 | 1.9 | 0 | 8.695 | 9.049 | 9.648 |
| steady | 640 | 9.690 | 0.6 | 0 | 9.659 | 10.054 | 10.725 |
| steady | 704 | 10.641 | 10.6 | 0 | 10.625 | 11.060 | 11.795 |
| steady | 768 | 11.614 | 9.7 | 0 | 11.583 | 12.064 | 12.865 |
| steady | 832 | 12.587 | 8.8 | 0 | 12.551 | 13.069 | 13.938 |
| steady | 896 | 13.557 | 8.0 | 0 | 13.516 | 14.073 | 15.018 |
| steady | 960 | 14.521 | 7.5 | 0 | 14.482 | 15.078 | 16.088 |
| steady | 1024 | 15.490 | 6.4 | 0 | 15.450 | 16.081 | 17.158 |
| burst | 1536 | 15.501 | 86.5 | 0 | 15.500 | 16.370 | 17.936 |
| burst | 2048 | 15.511 | 166.5 | 0 | 15.551 | 16.658 | 18.708 |
| burst | 2560 | 15.520 | 246.5 | 0 | 15.602 | 16.956 | 19.476 |
| burst | 3072 | 15.530 | 326.5 | 0 | 15.653 | 17.251 | 20.249 |
| burst | 3584 | 15.540 | 406.5 | 0 | 15.704 | 17.540 | 21.018 |
| burst | 4096 | 15.550 | 486.5 | 0 | 15.754 | 17.838 | 21.794 |
| burst | 4608 | 15.559 | 566.5 | 0 | 15.805 | 18.132 | 22.565 |
| burst | 5120 | 15.569 | 646.5 | 0 | 15.865 | 18.423 | 23.350 |
| burst | 5632 | 15.579 | 726.5 | 0 | 15.916 | 18.710 | 24.121 |
| burst | 6144 | 15.589 | 806.5 | 0 | 15.967 | 19.013 | 24.896 |
| burst | 6656 | 15.598 | 886.5 | 0 | 16.018 | 19.302 | 25.669 |
| burst | 7168 | 15.608 | 966.5 | 0 | 16.069 | 19.591 | 26.448 |
| burst | 7680 | 15.617 | 1024.0 | 144 | 16.120 | 19.880 | 27.218 |
| burst | 8192 | 15.622 | 1024.0 | 656 | 16.170 | 20.184 | 28.003 |
| burst | 8704 | 15.628 | 1024.0 | 1168 | 16.221 | 20.472 | 28.780 |
| burst | 9216 | 15.633 | 1024.0 | 1680 | 16.272 | 20.760 | 29.548 |
| steady again | 9280 | 17.672 | 7.0 | 1699 | 17.247 | 21.787 | 30.627 |
| steady again | 9344 | 18.647 | 6.1 | 1699 | 18.228 | 22.799 | 31.706 |
| steady again | 9408 | 19.619 | 4.8 | 1699 | 19.196 | 23.807 | 32.779 |
| steady again | 9472 | 20.590 | 3.8 | 1699 | 20.163 | 24.813 | 33.850 |
| steady again | 9536 | 21.559 | 2.8 | 1699 | 21.121 | 25.826 | 34.923 |
| steady again | 9600 | 22.544 | 1.7 | 1699 | 22.091 | 26.831 | 35.991 |
| steady again | 9664 | 23.519 | 0.6 | 1699 | 23.066 | 27.840 | 37.063 |
| steady again | 9728 | 24.470 | 10.6 | 1699 | 24.032 | 28.847 | 38.149 |
| steady again | 9792 | 25.440 | 9.5 | 1699 | 25.010 | 29.855 | 39.228 |
| steady again | 9856 | 26.411 | 8.6 | 1699 | 25.976 | 30.860 | 40.312 |
| steady again | 9920 | 27.379 | 7.8 | 1699 | 26.939 | 31.872 | 41.382 |
| steady again | 9984 | 28.348 | 6.9 | 1699 | 27.908 | 32.884 | 42.465 |
| steady again | 10048 | 29.318 | 5.6 | 1699 | 28.879 | 33.889 | 43.540 |
| steady again | 10112 | 30.284 | 4.8 | 1699 | 29.845 | 34.894 | 44.613 |
| steady again | 10176 | 31.264 | 3.8 | 1699 | 30.813 | 35.899 | 45.692 |
| steady again | 10240 | 32.234 | 2.7 | 1699 | 31.781 | 36.904 | 46.762 |

