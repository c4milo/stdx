# bench-checksum

| Field | Value |
|---|---|
| Commit | c6b9eb9 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261129.201.1 |
| CPU model | Neoverse-N2 |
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

| Octets | stdx table | stdx armv8 | stdx pmull | zlib | Wuffs | libdeflate | zlib-ng | stdx pmull / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 2.95 ± 0.4% | 7.48 ± 0.1% | 9.87 ± 0.0% | 0.67 ± 0.1% | 3.15 ± 0.1% | 14.48 ± 0.1% | 10.34 ± 0.1% | 0.68 (libdeflate) |
| 1024 | 2.61 ± 0.1% | 11.69 ± 0.1% | 28.31 ± 0.3% | 3.28 ± 0.1% | 4.40 ± 0.3% | 24.01 ± 0.4% | 24.45 ± 10.3% | 1.16 (zlib-ng) |
| 16384 | 2.56 ± 0.1% | 11.96 ± 0.5% | 45.30 ± 0.0% | 4.96 ± 0.1% | 4.42 ± 0.3% | 26.91 ± 0.1% | 24.88 ± 1.5% | 1.68 (libdeflate) |
| 1048576 | 2.53 ± 0.9% | 11.39 ± 1.3% | 36.02 ± 7.3% | 5.08 ± 0.3% | 4.35 ± 0.2% | 26.85 ± 0.2% | 23.72 ± 4.8% | 1.34 (libdeflate) |

## Adler-32, GB/s

zlib and Wuffs are built for the architecture's baseline CPU, as every candidate is (decision 75). On aarch64 that CPU has no CRC-32 instruction, and zlib and Wuffs take the instruction from the build's CPU alone. On x86-64, Wuffs asks CPUID each time a decoder or a hasher starts, which takes about a microsecond on a virtual machine.

| Octets | stdx scalar | stdx vector | stdx udot | zlib | Wuffs | libdeflate | zlib-ng | stdx udot / fastest baseline |
|---|---|---|---|---|---|---|---|---|
| 64 | 1.68 ± 0.1% | 4.84 ± 0.6% | 5.61 ± 0.1% | 2.98 ± 1.3% | 2.53 ± 0.1% | 8.35 ± 0.2% | 2.82 ± 0.2% | 0.67 (libdeflate) |
| 1024 | 1.83 ± 0.2% | 18.25 ± 0.1% | 30.99 ± 0.1% | 3.26 ± 0.0% | 15.00 ± 0.2% | 32.27 ± 0.2% | 15.80 ± 0.1% | 0.96 (libdeflate) |
| 16384 | 1.85 ± 0.1% | 21.36 ± 0.0% | 46.54 ± 0.1% | 3.32 ± 0.1% | 22.56 ± 0.2% | 35.57 ± 0.0% | 23.34 ± 0.1% | 1.31 (libdeflate) |
| 1048576 | 1.84 ± 0.1% | 20.79 ± 1.8% | 38.84 ± 6.9% | 3.32 ± 0.2% | 22.15 ± 1.8% | 31.36 ± 5.0% | 22.91 ± 1.0% | 1.24 (libdeflate) |

## XXH64, GB/s

| Octets | stdx scalar | stdx aarch64 | libzstd | CRC-32 by stdx pmull | scalar / scalar | scalar / libzstd | scalar / CRC-32 |
|---|---|---|---|---|---|---|---|
| 64 | 5.64 ± 0.0% | 5.03 ± 0.1% | 6.58 ± 0.1% | 9.87 ± 0.0% | 1.00 | 0.86 | 0.57 |
| 1024 | 17.44 ± 0.3% | 16.43 ± 0.0% | 17.47 ± 0.0% | 28.33 ± 0.1% | 1.00 | 1.00 | 0.62 |
| 16384 | 19.63 ± 1.8% | 19.16 ± 0.2% | 19.08 ± 0.3% | 45.30 ± 0.1% | 1.00 | 1.03 | 0.43 |
| 1048576 | 18.55 ± 0.7% | 18.32 ± 0.4% | 18.43 ± 1.2% | 35.22 ± 7.8% | 1.00 | 1.01 | 0.53 |

