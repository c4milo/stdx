# bench-checksum

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04 |
| Image version | 20261122.9.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/47290499140 |
| Date | 2026-12-04 |
| zlib | 1.3.2 |
| zlib-ng | 2.3.3 |
| libdeflate | 1.26 |
| Wuffs | 7411f48 |
| libzstd | 1.5.7 |

## CRC-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx table | stdx pclmul | stdx vpclmul | stdx avx512 | zlib | Wuffs | libdeflate | zlib-ng | stdx avx512 / fastest baseline |
|---|---|---|---|---|---|---|---|---|---|
| 64 | 3.52 ± 16.3% | 9.20 ± 41.2% | 9.44 ± 10.9% | 9.51 ± 11.2% | 0.74 ± 27.4% | 0.05 ± 9.2% | 11.99 ± 12.5% | 2.68 ± 4.8% | 0.79 (libdeflate) |
| 1024 | 2.41 ± 2.7% | 15.86 ± 6.5% | 29.52 ± 2.0% | 48.90 ± 5.8% | 3.93 ± 23.3% | 0.79 ± 38.9% | 54.37 ± 4.6% | 26.96 ± 1.6% | 0.90 (libdeflate) |
| 16384 | 2.38 ± 1.9% | 16.38 ± 2.1% | 33.38 ± 2.1% | 65.38 ± 1.5% | 6.17 ± 2.2% | 7.37 ± 3.1% | 65.82 ± 2.3% | 61.12 ± 12.0% | 0.99 (libdeflate) |
| 1048576 | 2.37 ± 2.4% | 16.70 ± 2.8% | 33.57 ± 3.1% | 66.08 ± 3.4% | 6.44 ± 3.3% | 16.06 ± 1.8% | 65.81 ± 2.2% | 65.86 ± 0.9% | 1.00 (zlib-ng) |

## Adler-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx scalar | stdx vector | stdx avx2 | stdx avx512 | stdx vnni | zlib | Wuffs | libdeflate | zlib-ng | stdx vnni / fastest baseline |
|---|---|---|---|---|---|---|---|---|---|---|
| 64 | 3.39 ± 2.2% | 7.41 ± 2.4% | 8.39 ± 2.1% | 8.45 ± 1.1% | 7.64 ± 1.3% | 4.57 ± 2.0% | 0.05 ± 1.9% | 15.16 ± 3.5% | 15.49 ± 2.4% | 0.49 (zlib-ng) |
| 1024 | 3.82 ± 4.1% | 28.85 ± 0.9% | 62.63 ± 1.2% | 79.29 ± 1.5% | 78.39 ± 2.2% | 4.24 ± 1.6% | 0.86 ± 1.7% | 122.41 ± 3.6% | 120.98 ± 2.2% | 0.64 (libdeflate) |
| 16384 | 4.09 ± 2.8% | 31.43 ± 1.9% | 81.34 ± 1.8% | 126.24 ± 0.6% | 220.66 ± 1.3% | 4.17 ± 1.9% | 9.38 ± 1.9% | 214.36 ± 7.2% | 113.57 ± 27.4% | 1.03 (libdeflate) |
| 1048576 | 4.09 ± 2.7% | 32.20 ± 1.9% | 77.13 ± 3.0% | 115.67 ± 2.6% | 141.81 ± 2.4% | 4.20 ± 1.9% | 27.99 ± 2.1% | 147.24 ± 1.5% | 100.97 ± 1.6% | 0.96 (libdeflate) |

## XXH64, GB/s

| Octets | stdx scalar | stdx avx512 | libzstd | CRC-32 by stdx avx512 | avx512 / scalar | avx512 / libzstd | avx512 / CRC-32 |
|---|---|---|---|---|---|---|---|
| 64 | 7.21 ± 6.9% | 6.82 ± 8.9% | 8.25 ± 10.1% | 8.89 ± 40.8% | 0.95 | 0.83 | 0.77 |
| 1024 | 20.69 ± 0.3% | 14.48 ± 1.0% | 21.63 ± 2.5% | 48.68 ± 7.0% | 0.70 | 0.67 | 0.30 |
| 16384 | 23.36 ± 3.9% | 18.86 ± 4.8% | 23.26 ± 5.8% | 66.00 ± 8.9% | 0.81 | 0.81 | 0.29 |
| 1048576 | 23.60 ± 4.9% | 19.21 ± 5.5% | 23.46 ± 3.0% | 66.91 ± 1.3% | 0.81 | 0.82 | 0.29 |

