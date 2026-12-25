# bench-checksum

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1021-aws |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
| zlib | 1.3.2 |
| zlib-ng | 2.3.3 |
| libdeflate | 1.26 |
| Wuffs | 7411f48 |
| libzstd | 1.5.7 |

## CRC-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx table | stdx pclmul | stdx vpclmul | stdx avx512 | zlib | Wuffs | libdeflate | zlib-ng | stdx avx512 / fastest baseline |
|---|---|---|---|---|---|---|---|---|---|
| 64 | 3.32 ± 0.4% | 9.45 ± 1.1% | 9.93 ± 1.7% | 9.96 ± 0.4% | 0.90 ± 0.5% | 0.03 ± 0.6% | 12.78 ± 2.1% | 3.38 ± 0.4% | 0.78 (libdeflate) |
| 1024 | 2.01 ± 0.6% | 30.63 ± 0.9% | 55.74 ± 0.5% | 69.42 ± 0.4% | 3.48 ± 1.7% | 0.53 ± 0.5% | 85.99 ± 4.0% | 37.73 ± 0.3% | 0.81 (libdeflate) |
| 16384 | 1.93 ± 0.3% | 30.62 ± 0.3% | 60.59 ± 0.4% | 110.05 ± 0.4% | 5.56 ± 0.3% | 6.71 ± 0.5% | 115.65 ± 0.5% | 105.94 ± 0.2% | 0.95 (libdeflate) |
| 1048576 | 1.93 ± 0.4% | 30.73 ± 0.3% | 61.03 ± 0.2% | 92.98 ± 0.9% | 5.76 ± 0.1% | 29.10 ± 0.2% | 122.99 ± 0.2% | 93.60 ± 0.2% | 0.76 (libdeflate) |

## Adler-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx scalar | stdx vector | stdx avx2 | stdx avx512 | stdx vnni | zlib | Wuffs | libdeflate | zlib-ng | stdx vnni / fastest baseline |
|---|---|---|---|---|---|---|---|---|---|---|
| 64 | 1.69 ± 0.1% | 5.26 ± 2.1% | 6.31 ± 0.1% | 6.33 ± 0.1% | 5.86 ± 0.2% | 4.08 ± 0.8% | 0.03 ± 0.3% | 10.73 ± 0.3% | 11.45 ± 0.9% | 0.51 (zlib-ng) |
| 1024 | 2.49 ± 0.4% | 18.80 ± 0.5% | 43.24 ± 0.7% | 48.52 ± 0.5% | 48.24 ± 0.4% | 3.78 ± 0.3% | 0.54 ± 0.4% | 77.89 ± 1.8% | 74.87 ± 3.3% | 0.62 (libdeflate) |
| 16384 | 2.55 ± 0.2% | 22.38 ± 0.1% | 63.68 ± 0.4% | 86.28 ± 1.2% | 111.84 ± 0.6% | 3.77 ± 0.3% | 6.56 ± 0.2% | 115.36 ± 0.8% | 84.82 ± 0.5% | 0.97 (libdeflate) |
| 1048576 | 2.55 ± 0.5% | 22.53 ± 0.4% | 54.70 ± 0.6% | 72.61 ± 0.8% | 89.78 ± 0.6% | 3.75 ± 0.3% | 23.59 ± 0.8% | 123.16 ± 0.4% | 77.04 ± 0.5% | 0.73 (libdeflate) |

## CRC-32C, GB/s

std's `std.hash.crc.Crc32Iscsi` is built into this program as stdx is, ReleaseSafe for the architecture's baseline CPU (decision 75).

| Octets | stdx table | stdx sse4_2 | std | stdx sse4_2 / fastest baseline |
|---|---|---|---|---|
| 64 | 3.39 ± 1.4% | 7.21 ± 12.0% | 0.73 ± 0.3% | 9.93 (std) |
| 1024 | 1.99 ± 0.2% | 18.53 ± 1.0% | 0.49 ± 0.4% | 38.00 (std) |
| 16384 | 1.93 ± 0.3% | 21.52 ± 0.6% | 0.48 ± 0.3% | 44.80 (std) |
| 1048576 | 1.93 ± 0.2% | 21.68 ± 0.2% | 0.48 ± 0.4% | 45.22 (std) |

## XXH64, GB/s

| Octets | stdx scalar | stdx avx512 | libzstd | CRC-32 by stdx avx512 | scalar / scalar | scalar / libzstd | scalar / CRC-32 |
|---|---|---|---|---|---|---|---|
| 64 | 6.90 ± 0.4% | 6.87 ± 1.5% | 8.17 ± 0.3% | 9.92 ± 0.9% | 1.00 | 0.84 | 0.70 |
| 1024 | 14.07 ± 1.2% | 6.34 ± 0.3% | 14.39 ± 1.3% | 69.41 ± 1.5% | 1.00 | 0.98 | 0.20 |
| 16384 | 15.32 ± 0.3% | 7.19 ± 0.5% | 15.20 ± 0.5% | 109.81 ± 0.6% | 1.00 | 1.01 | 0.14 |
| 1048576 | 15.36 ± 0.2% | 7.23 ± 0.3% | 15.36 ± 0.8% | 92.75 ± 0.6% | 1.00 | 1.00 | 0.17 |

