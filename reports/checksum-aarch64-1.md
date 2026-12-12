# bench-checksum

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
| zlib | 1.3.2 |
| zlib-ng | 2.3.3 |
| libdeflate | 1.26 |
| Wuffs | 7411f48 |
| libzstd | 1.5.7 |

## CRC-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx table | stdx armv8 | stdx pmull | zlib | Wuffs | libdeflate | zlib-ng | stdx pmull / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 2.83 ± 0.2% | 7.49 ± 0.1% | 9.87 ± 0.0% | 0.67 ± 0.1% | 3.16 ± 0.6% | 14.48 ± 0.1% | 12.77 ± 0.2% | 0.68 (libdeflate) |
| 1024 | 2.60 ± 0.0% | 11.69 ± 0.1% | 28.48 ± 0.5% | 3.28 ± 0.1% | 4.40 ± 0.1% | 23.81 ± 0.2% | 22.09 ± 0.6% | 1.20 (libdeflate) |
| 16384 | 2.56 ± 0.1% | 11.99 ± 0.3% | 45.27 ± 0.1% | 4.96 ± 0.3% | 4.40 ± 0.3% | 26.92 ± 0.1% | 24.63 ± 1.4% | 1.68 (libdeflate) |
| 1048576 | 2.53 ± 0.4% | 11.42 ± 1.2% | 34.14 ± 3.5% | 5.10 ± 0.2% | 4.36 ± 0.1% | 26.91 ± 0.2% | 24.61 ± 1.6% | 1.27 (libdeflate) |

## Adler-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx scalar | stdx vector | stdx udot | zlib | Wuffs | libdeflate | zlib-ng | stdx udot / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 1.68 ± 0.1% | 4.84 ± 0.1% | 5.61 ± 0.1% | 2.99 ± 0.0% | 2.53 ± 0.1% | 8.35 ± 0.1% | 2.82 ± 0.2% | 0.67 (libdeflate) |
| 1024 | 1.83 ± 0.1% | 18.24 ± 0.1% | 30.98 ± 0.1% | 3.26 ± 0.2% | 15.04 ± 0.7% | 32.28 ± 0.0% | 15.79 ± 0.1% | 0.96 (libdeflate) |
| 16384 | 1.85 ± 0.0% | 21.36 ± 0.1% | 46.65 ± 0.1% | 3.32 ± 0.2% | 22.54 ± 0.1% | 35.55 ± 0.0% | 23.33 ± 0.1% | 1.31 (libdeflate) |
| 1048576 | 1.84 ± 0.5% | 21.03 ± 1.0% | 40.79 ± 4.1% | 3.33 ± 0.2% | 22.60 ± 1.4% | 32.84 ± 1.8% | 23.16 ± 1.1% | 1.24 (libdeflate) |

## XXH64, GB/s

| Octets | stdx scalar | stdx aarch64 | libzstd | CRC-32 by stdx pmull | scalar / scalar | scalar / libzstd | scalar / CRC-32 |
|---|---|---|---|---|---|---|---|
| 64 | 5.64 ± 0.1% | 5.03 ± 0.1% | 6.58 ± 0.2% | 9.87 ± 0.1% | 1.00 | 0.86 | 0.57 |
| 1024 | 17.44 ± 0.5% | 16.43 ± 0.0% | 17.47 ± 0.3% | 28.49 ± 0.3% | 1.00 | 1.00 | 0.61 |
| 16384 | 19.50 ± 1.4% | 19.17 ± 0.1% | 19.09 ± 0.3% | 45.27 ± 0.2% | 1.00 | 1.02 | 0.43 |
| 1048576 | 18.58 ± 1.2% | 18.44 ± 0.8% | 18.36 ± 1.2% | 34.23 ± 2.4% | 1.00 | 1.01 | 0.54 |

