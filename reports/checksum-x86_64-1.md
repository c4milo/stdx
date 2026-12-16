# bench-checksum

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/49892012034 |
| Date | 2026-12-16 |
| zlib | 1.3.2 |
| zlib-ng | 2.3.3 |
| libdeflate | 1.26 |
| Wuffs | 7411f48 |
| libzstd | 1.5.7 |

## CRC-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx table | stdx pclmul | stdx vpclmul | stdx avx512 | zlib | Wuffs | libdeflate | zlib-ng | stdx avx512 / fastest baseline |
|---|---|---|---|---|---|---|---|---|---|
| 64 | 2.42 ± 13.5% | 5.48 ± 7.0% | 5.53 ± 18.5% | 5.47 ± 1.0% | 0.60 ± 0.2% | 0.05 ± 0.2% | 10.19 ± 0.2% | 2.54 ± 0.8% | 0.54 (libdeflate) |
| 1024 | 2.00 ± 2.6% | 13.49 ± 0.8% | 23.60 ± 2.4% | 33.73 ± 1.6% | 2.79 ± 1.7% | 0.78 ± 0.3% | 45.71 ± 0.3% | 22.47 ± 1.4% | 0.74 (libdeflate) |
| 16384 | 1.98 ± 0.1% | 14.49 ± 0.3% | 28.79 ± 12.7% | 55.78 ± 13.2% | 3.93 ± 0.3% | 6.91 ± 2.1% | 57.62 ± 0.1% | 53.26 ± 0.2% | 0.97 (libdeflate) |
| 1048576 | 1.98 ± 0.2% | 14.58 ± 1.4% | 29.17 ± 0.4% | 57.24 ± 1.2% | 4.04 ± 25.3% | 14.30 ± 5.7% | 57.71 ± 1.1% | 57.99 ± 0.2% | 0.99 (zlib-ng) |

## Adler-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx scalar | stdx vector | stdx avx2 | stdx avx512 | stdx vnni | zlib | Wuffs | libdeflate | zlib-ng | stdx vnni / fastest baseline |
|---|---|---|---|---|---|---|---|---|---|---|
| 64 | 1.88 ± 3.3% | 5.09 ± 0.4% | 6.17 ± 0.2% | 6.17 ± 0.1% | 5.72 ± 0.2% | 3.56 ± 0.2% | 0.05 ± 0.4% | 10.19 ± 3.5% | 10.62 ± 1.2% | 0.54 (zlib-ng) |
| 1024 | 1.82 ± 3.2% | 21.19 ± 31.7% | 42.24 ± 1.1% | 46.72 ± 0.7% | 48.95 ± 16.8% | 3.54 ± 2.9% | 0.84 ± 5.2% | 67.24 ± 1.9% | 66.33 ± 1.2% | 0.73 (libdeflate) |
| 16384 | 1.83 ± 0.2% | 26.32 ± 0.3% | 73.99 ± 0.4% | 75.38 ± 0.5% | 106.70 ± 0.2% | 3.61 ± 0.2% | 9.57 ± 0.4% | 102.71 ± 2.4% | 76.12 ± 0.5% | 1.04 (libdeflate) |
| 1048576 | 1.83 ± 0.4% | 26.30 ± 1.5% | 66.41 ± 0.7% | 74.14 ± 0.7% | 85.71 ± 0.4% | 3.65 ± 1.1% | 29.87 ± 28.4% | 87.90 ± 0.3% | 70.16 ± 1.0% | 0.98 (libdeflate) |

## CRC-32C, GB/s

std's `std.hash.crc.Crc32Iscsi` is built into this program as stdx is, ReleaseSafe for the architecture's baseline CPU (decision 75).

| Octets | stdx table | stdx sse4_2 | std | stdx sse4_2 / fastest baseline |
|---|---|---|---|---|
| 64 | 2.36 ± 1.1% | 8.22 ± 0.7% | 0.56 ± 0.8% | 14.68 (std) |
| 1024 | 2.01 ± 0.3% | 16.64 ± 0.9% | 0.46 ± 0.4% | 36.03 (std) |
| 16384 | 1.98 ± 0.3% | 26.45 ± 3.7% | 0.46 ± 10.3% | 57.93 (std) |
| 1048576 | 1.98 ± 0.1% | 25.70 ± 0.4% | 0.46 ± 0.2% | 56.23 (std) |

## XXH64, GB/s

| Octets | stdx scalar | stdx avx512 | libzstd | CRC-32 by stdx avx512 | avx512 / scalar | avx512 / libzstd | avx512 / CRC-32 |
|---|---|---|---|---|---|---|---|
| 64 | 5.21 ± 0.8% | 5.38 ± 1.3% | 5.86 ± 2.3% | 5.43 ± 0.6% | 1.03 | 0.92 | 0.99 |
| 1024 | 13.15 ± 2.0% | 13.56 ± 0.1% | 13.39 ± 0.1% | 33.79 ± 0.3% | 1.03 | 1.01 | 0.40 |
| 16384 | 14.49 ± 0.3% | 18.27 ± 3.8% | 14.55 ± 0.8% | 56.01 ± 0.3% | 1.26 | 1.26 | 0.33 |
| 1048576 | 14.59 ± 0.7% | 18.54 ± 0.1% | 14.61 ± 0.2% | 57.28 ± 0.9% | 1.27 | 1.27 | 0.32 |

