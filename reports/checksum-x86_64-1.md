# bench-checksum

| Field | Value |
|---|---|
| Commit | 793beb4 |
| Version | v0.10.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261129.15.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1020-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/48990963291 |
| Date | 2026-12-12 |
| zlib | 1.3.2 |
| zlib-ng | 2.3.3 |
| libdeflate | 1.26 |
| Wuffs | 7411f48 |
| libzstd | 1.5.7 |

## CRC-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx table | stdx pclmul | stdx vpclmul | zlib | Wuffs | libdeflate | zlib-ng | stdx vpclmul / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 2.08 ± 0.4% | 4.72 ± 0.5% | 4.88 ± 1.7% | 0.52 ± 0.3% | 0.04 ± 0.1% | 7.34 ± 0.2% | 2.14 ± 4.6% | 0.66 (libdeflate) |
| 1024 | 1.74 ± 0.2% | 11.88 ± 3.4% | 21.22 ± 1.7% | 2.46 ± 0.6% | 0.61 ± 35.0% | 22.65 ± 22.3% | 11.00 ± 1.2% | 0.94 (libdeflate) |
| 16384 | 1.74 ± 0.3% | 12.71 ± 0.3% | 25.07 ± 36.1% | 3.44 ± 0.3% | 5.67 ± 0.3% | 25.52 ± 0.7% | 14.77 ± 2.1% | 0.98 (libdeflate) |
| 1048576 | 1.73 ± 0.1% | 12.78 ± 0.2% | 25.48 ± 0.9% | 3.48 ± 4.5% | 12.45 ± 0.3% | 25.46 ± 5.6% | 14.91 ± 0.3% | 1.00 (libdeflate) |

## Adler-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx scalar | stdx vector | stdx avx2 | zlib | Wuffs | libdeflate | zlib-ng | stdx avx2 / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 1.60 ± 0.1% | 4.19 ± 6.0% | 4.90 ± 0.3% | 3.08 ± 0.2% | 0.04 ± 5.6% | 6.85 ± 1.2% | 8.23 ± 8.8% | 0.60 (zlib-ng) |
| 1024 | 1.60 ± 0.8% | 18.37 ± 1.4% | 31.94 ± 0.3% | 3.22 ± 0.2% | 0.64 ± 0.2% | 36.13 ± 0.2% | 39.51 ± 0.2% | 0.81 (zlib-ng) |
| 16384 | 1.61 ± 0.3% | 22.48 ± 8.6% | 63.25 ± 0.4% | 3.17 ± 0.1% | 7.54 ± 0.2% | 53.07 ± 0.8% | 53.37 ± 1.5% | 1.19 (zlib-ng) |
| 1048576 | 1.60 ± 0.2% | 22.65 ± 0.2% | 56.26 ± 1.0% | 3.20 ± 0.1% | 25.48 ± 2.2% | 52.07 ± 0.5% | 49.57 ± 1.3% | 1.08 (libdeflate) |

## XXH64, GB/s

| Octets | stdx scalar | libzstd | CRC-32 by stdx vpclmul | scalar / scalar | scalar / libzstd | scalar / CRC-32 |
|---|---|---|---|---|---|---|
| 64 | 4.20 ± 0.3% | 5.05 ± 0.8% | 4.88 ± 0.3% | 1.00 | 0.83 | 0.86 |
| 1024 | 11.37 ± 0.2% | 11.67 ± 0.2% | 21.23 ± 1.9% | 1.00 | 0.97 | 0.54 |
| 16384 | 12.73 ± 1.4% | 12.75 ± 0.1% | 25.10 ± 2.6% | 1.00 | 1.00 | 0.51 |
| 1048576 | 12.78 ± 0.3% | 12.81 ± 0.4% | 25.52 ± 0.2% | 1.00 | 1.00 | 0.50 |

