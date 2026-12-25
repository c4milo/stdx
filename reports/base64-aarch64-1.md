# bench-base64

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51794278127 |
| Date | 2026-12-25 |
| Rust base64 | 0.23.1, rustc 1.100.0 |
| Go encoding/base64 | 1.27.3 |
| std.base64 | 0.16.0 |

## base 64 encode, GB/s of octets

| Octets | Rust base64 | Go encoding/base64 | std.base64 | stdx | stdx, checked path | stdx / fastest of Rust and Go | stdx / std.base64 | stdx / checked path |
|---|---|---|---|---|---|---|---|---|
| 60 | 2.59 ± 0.3% | 0.72 ± 0.6% | 1.89 ± 0.1% | 2.32 ± 0.8% | 1.79 ± 0.1% | 0.90 | 1.22 | 1.29 |
| 1024 | 3.49 ± 0.2% | 1.94 ± 0.3% | 2.36 ± 0.4% | 3.22 ± 0.3% | 2.47 ± 0.1% | 0.92 | 1.37 | 1.31 |
| 6144 | 3.56 ± 0.1% | 2.13 ± 0.4% | 2.38 ± 0.0% | 3.40 ± 0.1% | 2.60 ± 0.3% | 0.96 | 1.43 | 1.31 |
| 65536 | 3.57 ± 0.0% | 2.19 ± 0.2% | 2.39 ± 0.0% | 3.40 ± 0.0% | 2.60 ± 0.5% | 0.95 | 1.42 | 1.31 |
| 1048576 | 3.54 ± 0.7% | 2.18 ± 0.1% | 2.38 ± 0.2% | 3.40 ± 0.2% | 2.61 ± 0.1% | 0.96 | 1.43 | 1.30 |

## base 64 decode, GB/s of octets

| Octets | Rust base64 | Go encoding/base64 | std.base64 | stdx | stdx, checked path | stdx / fastest of Rust and Go | stdx / std.base64 | stdx / checked path |
|---|---|---|---|---|---|---|---|---|
| 60 | 1.95 ± 0.1% | 0.69 ± 0.5% | 1.57 ± 0.2% | 1.67 ± 0.4% | 0.23 ± 0.3% | 0.86 | 1.07 | 7.22 |
| 1024 | 2.72 ± 0.9% | 1.90 ± 0.0% | 2.61 ± 0.3% | 3.24 ± 0.5% | 0.23 ± 0.3% | 1.19 | 1.24 | 13.93 |
| 6144 | 2.80 ± 1.5% | 2.22 ± 0.1% | 2.67 ± 0.3% | 3.48 ± 0.4% | 0.23 ± 0.0% | 1.24 | 1.30 | 14.97 |
| 65536 | 2.80 ± 0.5% | 2.24 ± 0.7% | 2.68 ± 0.5% | 3.50 ± 0.0% | 0.23 ± 0.1% | 1.25 | 1.31 | 15.21 |
| 1048576 | 2.76 ± 0.8% | 2.22 ± 0.3% | 2.67 ± 0.3% | 3.49 ± 0.1% | 0.23 ± 0.4% | 1.26 | 1.31 | 15.25 |

