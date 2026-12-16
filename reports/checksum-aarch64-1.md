# bench-checksum

| Field | Value |
|---|---|
| Commit | 7afb4cd |
| Version | v0.12.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261207.209.1 |
| CPU model | Neoverse-N2 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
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

| Octets | stdx table | stdx armv8 | stdx pmull | zlib | Wuffs | libdeflate | zlib-ng | stdx pmull / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 3.01 ± 0.2% | 7.49 ± 0.1% | 9.87 ± 0.1% | 0.67 ± 0.1% | 3.16 ± 0.6% | 13.62 ± 6.3% | 10.34 ± 15.7% | 0.72 (libdeflate) |
| 1024 | 2.61 ± 0.1% | 11.63 ± 4.1% | 28.53 ± 0.4% | 3.28 ± 0.2% | 4.40 ± 0.3% | 23.98 ± 0.5% | 22.36 ± 11.8% | 1.19 (libdeflate) |
| 16384 | 2.55 ± 0.2% | 11.52 ± 11.5% | 45.23 ± 0.1% | 4.97 ± 0.6% | 4.38 ± 0.0% | 26.92 ± 0.0% | 25.84 ± 4.5% | 1.68 (libdeflate) |
| 1048576 | 2.54 ± 0.7% | 11.40 ± 1.2% | 36.88 ± 4.8% | 5.08 ± 0.2% | 4.35 ± 0.2% | 26.84 ± 2.0% | 23.77 ± 4.3% | 1.37 (libdeflate) |

## Adler-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx scalar | stdx vector | stdx udot | zlib | Wuffs | libdeflate | zlib-ng | stdx udot / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 1.68 ± 0.0% | 4.84 ± 0.0% | 5.71 ± 0.1% | 2.98 ± 0.2% | 2.53 ± 0.1% | 8.35 ± 0.2% | 2.82 ± 0.4% | 0.68 (libdeflate) |
| 1024 | 1.83 ± 0.1% | 18.25 ± 0.1% | 30.95 ± 0.4% | 3.27 ± 0.1% | 15.04 ± 0.2% | 32.28 ± 0.0% | 15.78 ± 0.0% | 0.96 (libdeflate) |
| 16384 | 1.85 ± 0.5% | 21.37 ± 0.1% | 46.63 ± 0.1% | 3.32 ± 0.1% | 22.58 ± 0.1% | 35.56 ± 0.1% | 23.34 ± 0.2% | 1.31 (libdeflate) |
| 1048576 | 1.84 ± 0.1% | 21.02 ± 0.4% | 40.65 ± 0.8% | 3.32 ± 0.2% | 22.54 ± 1.1% | 32.74 ± 4.8% | 23.18 ± 1.0% | 1.24 (libdeflate) |

## CRC-32C, GB/s

std's `std.hash.crc.Crc32Iscsi` is built into this program as stdx is, ReleaseSafe for the architecture's baseline CPU (decision 75).

| Octets | stdx table | stdx armv8 | std | stdx armv8 / fastest baseline |
|---|---|---|---|---|
| 64 | 2.97 ± 0.2% | 8.69 ± 0.2% | 0.60 ± 0.1% | 14.43 (std) |
| 1024 | 2.62 ± 0.0% | 21.00 ± 0.2% | 0.49 ± 0.1% | 42.91 (std) |
| 16384 | 2.56 ± 0.2% | 26.25 ± 0.1% | 0.48 ± 0.1% | 54.19 (std) |
| 1048576 | 2.53 ± 0.3% | 24.25 ± 0.8% | 0.48 ± 0.0% | 50.25 (std) |

## XXH64, GB/s

| Octets | stdx scalar | stdx aarch64 | libzstd | CRC-32 by stdx pmull | scalar / scalar | scalar / libzstd | scalar / CRC-32 |
|---|---|---|---|---|---|---|---|
| 64 | 5.64 ± 0.2% | 5.02 ± 0.2% | 6.58 ± 0.1% | 9.87 ± 0.0% | 1.00 | 0.86 | 0.57 |
| 1024 | 17.44 ± 0.2% | 16.44 ± 0.1% | 17.47 ± 0.1% | 28.55 ± 0.4% | 1.00 | 1.00 | 0.61 |
| 16384 | 19.62 ± 1.1% | 19.17 ± 0.0% | 19.07 ± 0.2% | 45.23 ± 0.1% | 1.00 | 1.03 | 0.43 |
| 1048576 | 18.74 ± 0.6% | 18.53 ± 0.7% | 18.59 ± 1.9% | 36.88 ± 2.0% | 1.00 | 1.01 | 0.51 |

