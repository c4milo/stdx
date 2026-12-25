# bench-checksum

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
| zlib | 1.3.2 |
| zlib-ng | 2.3.3 |
| libdeflate | 1.26 |
| Wuffs | 7411f48 |
| libzstd | 1.5.7 |

## CRC-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx table | stdx armv8 | stdx pmull | zlib | Wuffs | libdeflate | zlib-ng | stdx pmull / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 3.02 ± 0.2% | 7.49 ± 0.4% | 9.87 ± 0.1% | 0.67 ± 0.3% | 3.15 ± 1.2% | 14.48 ± 0.3% | 12.76 ± 23.4% | 0.68 (libdeflate) |
| 1024 | 2.61 ± 0.1% | 11.66 ± 0.5% | 28.48 ± 0.6% | 3.28 ± 0.1% | 4.39 ± 0.3% | 23.68 ± 0.3% | 21.72 ± 1.1% | 1.20 (libdeflate) |
| 16384 | 2.56 ± 0.1% | 11.98 ± 0.1% | 45.25 ± 0.2% | 4.96 ± 0.2% | 4.42 ± 0.3% | 26.91 ± 0.3% | 24.04 ± 1.4% | 1.68 (libdeflate) |
| 1048576 | 2.53 ± 0.6% | 11.50 ± 0.7% | 36.64 ± 1.4% | 5.09 ± 0.3% | 4.35 ± 0.3% | 26.89 ± 0.3% | 23.99 ± 1.1% | 1.36 (libdeflate) |

## Adler-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx scalar | stdx vector | stdx udot | zlib | Wuffs | libdeflate | zlib-ng | stdx udot / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 1.68 ± 0.4% | 4.84 ± 0.1% | 5.71 ± 0.3% | 2.98 ± 0.2% | 2.46 ± 0.1% | 8.35 ± 0.5% | 2.81 ± 0.3% | 0.68 (libdeflate) |
| 1024 | 1.83 ± 0.0% | 18.25 ± 0.1% | 30.95 ± 0.3% | 3.26 ± 0.2% | 14.69 ± 0.1% | 32.25 ± 0.1% | 15.64 ± 0.3% | 0.96 (libdeflate) |
| 16384 | 1.85 ± 0.0% | 21.36 ± 0.0% | 46.63 ± 0.2% | 3.32 ± 0.1% | 22.42 ± 0.1% | 35.56 ± 0.0% | 23.30 ± 0.0% | 1.31 (libdeflate) |
| 1048576 | 1.84 ± 0.4% | 21.11 ± 1.0% | 43.20 ± 12.9% | 3.32 ± 0.4% | 22.62 ± 0.9% | 33.93 ± 3.7% | 23.27 ± 1.3% | 1.27 (libdeflate) |

## CRC-32C, GB/s

std's `std.hash.crc.Crc32Iscsi` is built into this program as stdx is, ReleaseSafe for the architecture's baseline CPU (decision 75).

| Octets | stdx table | stdx armv8 | std | stdx armv8 / fastest baseline |
|---|---|---|---|---|
| 64 | 2.96 ± 0.3% | 8.69 ± 0.1% | 0.60 ± 0.2% | 14.46 (std) |
| 1024 | 2.62 ± 0.1% | 21.05 ± 0.2% | 0.49 ± 0.1% | 43.01 (std) |
| 16384 | 2.56 ± 0.3% | 26.25 ± 0.1% | 0.48 ± 0.1% | 54.21 (std) |
| 1048576 | 2.53 ± 0.4% | 24.40 ± 0.5% | 0.48 ± 0.1% | 50.55 (std) |

## XXH64, GB/s

| Octets | stdx scalar | stdx aarch64 | libzstd | CRC-32 by stdx pmull | scalar / scalar | scalar / libzstd | scalar / CRC-32 |
|---|---|---|---|---|---|---|---|
| 64 | 5.64 ± 0.1% | 5.02 ± 0.2% | 6.58 ± 0.1% | 9.87 ± 0.0% | 1.00 | 0.86 | 0.57 |
| 1024 | 17.40 ± 0.4% | 16.44 ± 0.0% | 17.46 ± 0.4% | 28.60 ± 0.4% | 1.00 | 1.00 | 0.61 |
| 16384 | 19.71 ± 0.8% | 19.18 ± 0.0% | 19.09 ± 0.3% | 45.26 ± 0.1% | 1.00 | 1.03 | 0.44 |
| 1048576 | 18.87 ± 0.8% | 18.54 ± 1.0% | 18.61 ± 1.2% | 36.36 ± 1.8% | 1.00 | 1.01 | 0.52 |

