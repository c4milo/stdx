# bench-log

| Field | Value |
|---|---|
| Commit | e40a1a6 |
| Version | v0.6.1+38 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47895800199 |
| Date | 2026-12-07 |

## Decision 91's loop: one record for each 16 KiB body that gzip decodes

Each row decodes the slices of 16 KiB of its payload, each a gzip stream that stdx encoded at level 6, and logs one record after each. `no call` is µs a pass; each other way is its time as a ratio of that of `no call`. A drain thread formats the captures and writes them to /dev/null, and pauses for the time that its column names when the ring is empty. `std.log` writes its line to /dev/null. The thread that logs runs on CPU 1, and the drain thread on CPU 2.

| Row | no call | level off | capture, drain each 1 ms | capture, drain each 100 µs | format | format and write | std.fmt | std.log |
|---|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 775.0 ± 1.2% | 1.0016 ± 0.8% | 1.0018 ± 0.5% | 1.0026 ± 0.5% | 1.0092 ± 0.7% | 1.0365 ± 0.9% | 1.0295 ± 0.9% | 1.0698 ± 0.7% |
| http/json-16kx64 | 528.1 ± 0.4% | 1.0006 ± 0.4% | 1.0026 ± 0.2% | 1.0037 ± 0.2% | 1.0146 ± 0.3% | 1.0539 ± 0.2% | 1.0449 ± 0.2% | 1.1013 ± 0.2% |
| http/js-16kx64 | 925.5 ± 0.5% | 0.9952 ± 1.0% | 0.9970 ± 0.6% | 1.0035 ± 0.5% | 1.0104 ± 0.1% | 1.0331 ± 0.5% | 1.0254 ± 0.5% | 1.0607 ± 0.6% |
| http/css-16kx64 | 516.4 ± 0.5% | 1.0009 ± 0.4% | 1.0034 ± 0.2% | 1.0046 ± 0.2% | 1.0155 ± 0.2% | 1.0565 ± 0.3% | 1.0449 ± 0.3% | 1.1037 ± 0.2% |

The drain wrote 0 records of dropped records: each one follows a drop.

## The cost of one record in decision 91's loop, ns

The time of each way less that of `no call`, over the bodies of a pass.

| Row | level off | capture, drain each 1 ms | capture, drain each 100 µs | format | format and write | std.fmt | std.log |
|---|---|---|---|---|---|---|---|
| http/html-16kx64 | 19.8 | 21.5 | 31.9 | 111.9 | 441.9 | 357.4 | 845.4 |
| http/json-16kx64 | 5.4 | 21.7 | 30.6 | 120.2 | 444.4 | 370.7 | 835.6 |
| http/js-16kx64 | -69.0 | -43.5 | 50.4 | 150.1 | 478.7 | 367.5 | 877.4 |
| http/css-16kx64 | 7.3 | 27.3 | 37.3 | 125.2 | 455.9 | 362.1 | 837.1 |

## One record alone, ns

64 records a run with nothing between them. The captures go into a ring that each run starts anew, so no record drops and no drain runs.

| Way | ns a record | / capture |
|---|---|---|
| level off | 11.7 ± 0.1% | 0.70 |
| capture | 16.8 ± 0.1% | 1.00 |
| format | 107.2 ± 0.1% | 6.40 |
| format and write | 360.5 ± 0.1% | 21.52 |
| std.fmt | 342.3 ± 0.1% | 20.43 |
| std.log | 395.7 ± 0.1% | 23.62 |

## Claims L1 to L4: a record of 8 fields under a context of 3, ns a record

Each claim off against all on, 64 records a run, with `format` into a buffer. `L2 off` passes the context's fields in each call, with no `init_with`. A ratio above 1 is the claim's gain.

| Format | all on | L1 off | L2 off | L3 off | L4 off | all off | L1 off / all on | L2 off / all on | L3 off / all on | L4 off / all on | all off / all on |
|---|---|---|---|---|---|---|---|---|---|---|---|
| logfmt | 147.2 ± 0.3% | 207.5 ± 0.2% | 188.3 ± 0.3% | 183.3 ± 0.8% | 150.3 ± 0.7% | 388.7 ± 0.3% | 1.410 | 1.279 | 1.245 | 1.021 | 2.641 |
| json | 516.1 ± 0.4% | 586.6 ± 0.2% | 701.1 ± 0.4% | 565.2 ± 0.1% | 731.0 ± 0.5% | 1284.8 ± 0.6% | 1.137 | 1.358 | 1.095 | 1.416 | 2.489 |

## Claim L4: a value of text, MB/s of values

Each corpus file's first MiB, as far as it is UTF-8 and when that holds 64 KiB or more, cut into values of 1024 bytes at the start of a character, one record a value. A ratio above 1 is the claim's gain.

| Row | Values | logfmt | logfmt, L4 off | JSON | JSON, L4 off | logfmt: on / off | JSON: on / off |
|---|---|---|---|---|---|---|---|
| silesia/dickens | 163 | 1761.3 ± 0.2% | 176.4 ± 0.3% | 646.0 ± 0.2% | 77.3 ± 1.7% | 9.987 | 8.360 |
| silesia/nci | 1024 | 2224.3 ± 0.5% | 241.4 ± 0.1% | 792.0 ± 0.4% | 77.0 ± 1.2% | 9.214 | 10.287 |
| silesia/reymont | 1024 | 1532.3 ± 0.3% | 163.2 ± 0.4% | 668.4 ± 0.2% | 77.9 ± 0.2% | 9.391 | 8.583 |
| silesia/samba | 65 | 484.5 ± 0.2% | 165.0 ± 0.2% | 274.1 ± 0.2% | 76.2 ± 0.9% | 2.937 | 3.596 |
| silesia/webster | 1024 | 1328.6 ± 0.2% | 154.7 ± 0.4% | 505.6 ± 0.1% | 77.1 ± 1.0% | 8.587 | 6.559 |
| silesia/xml | 1024 | 2108.7 ± 0.2% | 173.4 ± 1.6% | 796.3 ± 0.1% | 77.9 ± 0.1% | 12.161 | 10.225 |
| canterbury/alice29.txt | 149 | 1384.2 ± 0.2% | 174.6 ± 0.1% | 516.8 ± 0.1% | 77.7 ± 0.6% | 7.928 | 6.655 |
| canterbury/asyoulik.txt | 123 | 1213.6 ± 0.1% | 175.6 ± 0.7% | 444.0 ± 0.5% | 76.7 ± 0.4% | 6.912 | 5.790 |
| canterbury/lcet10.txt | 417 | 1710.9 ± 0.1% | 182.8 ± 0.4% | 628.3 ± 0.3% | 78.1 ± 0.1% | 9.359 | 8.048 |
| canterbury/plrabn12.txt | 471 | 1638.6 ± 0.1% | 179.5 ± 0.3% | 542.5 ± 0.3% | 77.7 ± 0.1% | 9.128 | 6.980 |
| canterbury-large/E.coli | 1024 | 6053.7 ± 0.4% | 284.6 ± 0.1% | 1867.8 ± 0.2% | 79.0 ± 0.1% | 21.271 | 23.656 |
| canterbury-large/bible.txt | 1024 | 3077.4 ± 0.2% | 178.1 ± 0.4% | 1177.0 ± 0.2% | 78.5 ± 0.9% | 17.283 | 14.994 |
| canterbury-large/world192.txt | 1024 | 1225.6 ± 0.3% | 166.9 ± 0.3% | 471.2 ± 0.2% | 77.4 ± 1.8% | 7.343 | 6.084 |
| http/html-1m | 1024 | 2713.2 ± 0.2% | 171.5 ± 0.1% | 1073.1 ± 0.1% | 77.6 ± 0.4% | 15.821 | 13.827 |
| http/json-1m | 1024 | 671.8 ± 0.5% | 227.9 ± 0.6% | 258.5 ± 0.1% | 73.0 ± 0.4% | 2.948 | 3.542 |
| http/js-1m | 1024 | 747.5 ± 0.1% | 173.2 ± 0.2% | 305.2 ± 0.1% | 75.4 ± 0.7% | 4.314 | 4.048 |
| http/css-1m | 1024 | 1317.8 ± 0.3% | 182.9 ± 0.2% | 482.1 ± 0.1% | 76.0 ± 0.9% | 7.204 | 6.345 |

## The ring under load: a trace of http/html-16kx64

Each way logs one record for each of 1024 bodies that gzip decodes, then 8192 records with nothing between them, then 1024 bodies again. Each row is a point of the trace, after the records of its row. Each time is ms since the start of the run whose total time is the median of 5. The capture's ring holds 1024 KiB, and its drain thread pauses for 1 ms when the ring is empty. `ring KiB` is what the ring holds, and `dropped` counts the captures that dropped since the start.

| Phase | Records | capture, ms | ring KiB | dropped | format, ms | format and write, ms | std.log, ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| steady | 0 | 0.000 | 0.0 | 0 | 0.000 | 0.000 | 0.000 |
| steady | 64 | 0.790 | 3.6 | 0 | 0.787 | 0.809 | 0.847 |
| steady | 128 | 1.567 | 13.6 | 0 | 1.574 | 1.617 | 1.676 |
| steady | 192 | 2.362 | 9.8 | 0 | 2.361 | 2.424 | 2.508 |
| steady | 256 | 3.154 | 6.9 | 0 | 3.147 | 3.226 | 3.342 |
| steady | 320 | 3.952 | 3.1 | 0 | 3.926 | 4.031 | 4.173 |
| steady | 384 | 4.729 | 13.1 | 0 | 4.711 | 4.839 | 5.004 |
| steady | 448 | 5.524 | 9.4 | 0 | 5.496 | 5.645 | 5.831 |
| steady | 512 | 6.319 | 6.3 | 0 | 6.280 | 6.449 | 6.662 |
| steady | 576 | 7.112 | 2.5 | 0 | 7.060 | 7.258 | 7.492 |
| steady | 640 | 7.888 | 12.5 | 0 | 7.848 | 8.063 | 8.324 |
| steady | 704 | 8.686 | 8.8 | 0 | 8.633 | 8.877 | 9.157 |
| steady | 768 | 9.480 | 5.6 | 0 | 9.414 | 9.686 | 9.982 |
| steady | 832 | 10.276 | 1.9 | 0 | 10.200 | 10.499 | 10.816 |
| steady | 896 | 11.050 | 11.9 | 0 | 10.983 | 11.311 | 11.648 |
| steady | 960 | 11.849 | 8.4 | 0 | 11.768 | 12.122 | 12.480 |
| steady | 1024 | 12.646 | 5.0 | 0 | 12.558 | 12.934 | 13.312 |
| burst | 1536 | 12.662 | 85.0 | 0 | 12.612 | 13.133 | 13.704 |
| burst | 2048 | 12.677 | 165.1 | 0 | 12.662 | 13.329 | 14.097 |
| burst | 2560 | 12.692 | 245.1 | 0 | 12.712 | 13.526 | 14.491 |
| burst | 3072 | 12.705 | 325.1 | 0 | 12.762 | 13.722 | 14.882 |
| burst | 3584 | 12.720 | 405.1 | 0 | 12.812 | 13.918 | 15.275 |
| burst | 4096 | 12.735 | 485.1 | 0 | 12.862 | 14.120 | 15.670 |
| burst | 4608 | 12.749 | 565.1 | 0 | 12.912 | 14.318 | 16.063 |
| burst | 5120 | 12.763 | 645.1 | 0 | 12.962 | 14.514 | 16.455 |
| burst | 5632 | 12.778 | 725.1 | 0 | 13.012 | 14.711 | 16.850 |
| burst | 6144 | 12.791 | 805.1 | 0 | 13.062 | 14.907 | 17.242 |
| burst | 6656 | 12.803 | 885.1 | 0 | 13.112 | 15.107 | 17.640 |
| burst | 7168 | 12.813 | 965.1 | 0 | 13.170 | 15.305 | 18.031 |
| burst | 7680 | 12.821 | 1024.0 | 135 | 13.219 | 15.502 | 18.423 |
| burst | 8192 | 12.827 | 1024.0 | 647 | 13.270 | 15.699 | 18.819 |
| burst | 8704 | 12.833 | 1024.0 | 1159 | 13.319 | 15.895 | 19.213 |
| burst | 9216 | 12.839 | 1024.0 | 1671 | 13.369 | 16.095 | 19.604 |
| steady again | 9280 | 14.678 | 4.1 | 1709 | 14.162 | 16.904 | 20.437 |
| steady again | 9344 | 15.479 | 0.5 | 1709 | 14.953 | 17.709 | 21.271 |
| steady again | 9408 | 16.256 | 10.5 | 1709 | 15.742 | 18.515 | 22.110 |
| steady again | 9472 | 17.055 | 7.5 | 1709 | 16.529 | 19.322 | 22.949 |
| steady again | 9536 | 17.855 | 3.8 | 1709 | 17.314 | 20.122 | 23.784 |
| steady again | 9600 | 18.631 | 13.8 | 1709 | 18.098 | 20.931 | 24.622 |
| steady again | 9664 | 19.428 | 10.0 | 1709 | 18.892 | 21.737 | 25.461 |
| steady again | 9728 | 20.226 | 7.0 | 1709 | 19.685 | 22.544 | 26.297 |
| steady again | 9792 | 21.025 | 3.4 | 1709 | 20.476 | 23.348 | 27.127 |
| steady again | 9856 | 21.808 | 13.4 | 1709 | 21.268 | 24.162 | 27.953 |
| steady again | 9920 | 22.609 | 9.7 | 1709 | 22.053 | 24.972 | 28.785 |
| steady again | 9984 | 23.412 | 6.8 | 1709 | 22.847 | 25.790 | 29.617 |
| steady again | 10048 | 24.218 | 3.3 | 1709 | 23.637 | 26.597 | 30.448 |
| steady again | 10112 | 24.999 | 13.3 | 1709 | 24.428 | 27.407 | 31.285 |
| steady again | 10176 | 25.801 | 9.5 | 1709 | 25.209 | 28.215 | 32.114 |
| steady again | 10240 | 26.602 | 6.6 | 1709 | 25.991 | 29.020 | 32.947 |

