# bench-base64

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
| Rust base64 | 0.23.1, rustc 1.100.0 |
| Go encoding/base64 | 1.27.3 |
| std.base64 | 0.16.0 |

## base 64 encode, GB/s of octets

| Octets | Rust base64 | Go encoding/base64 | std.base64 | stdx | stdx, checked path | stdx / fastest of Rust and Go | stdx / std.base64 | stdx / checked path |
|---|---|---|---|---|---|---|---|---|
| 60 | 1.93 ± 0.4% | 0.55 ± 0.6% | 1.25 ± 0.1% | 1.64 ± 0.2% | 1.25 ± 0.7% | 0.85 | 1.31 | 1.32 |
| 1024 | 2.74 ± 0.7% | 1.35 ± 1.2% | 1.48 ± 0.1% | 3.06 ± 0.1% | 1.64 ± 0.4% | 1.12 | 2.07 | 1.87 |
| 6144 | 2.84 ± 0.3% | 1.46 ± 0.4% | 1.50 ± 0.5% | 3.36 ± 0.1% | 1.71 ± 0.2% | 1.19 | 2.24 | 1.96 |
| 65536 | 2.85 ± 0.2% | 1.48 ± 0.5% | 1.50 ± 0.4% | 3.38 ± 0.0% | 1.72 ± 0.3% | 1.19 | 2.25 | 1.97 |
| 1048576 | 2.83 ± 1.2% | 1.47 ± 0.3% | 1.49 ± 0.6% | 3.35 ± 0.3% | 1.70 ± 0.6% | 1.19 | 2.25 | 1.97 |

## base 64 decode, GB/s of octets

| Octets | Rust base64 | Go encoding/base64 | std.base64 | stdx | stdx, checked path | stdx / fastest of Rust and Go | stdx / std.base64 | stdx / checked path |
|---|---|---|---|---|---|---|---|---|
| 60 | 1.44 ± 0.2% | 0.51 ± 1.0% | 1.12 ± 0.6% | 1.21 ± 0.5% | 0.22 ± 0.3% | 0.84 | 1.08 | 5.51 |
| 1024 | 2.02 ± 0.1% | 1.30 ± 0.5% | 1.65 ± 0.4% | 2.99 ± 0.1% | 0.22 ± 0.6% | 1.48 | 1.81 | 13.37 |
| 6144 | 2.07 ± 0.1% | 1.49 ± 0.2% | 1.68 ± 0.2% | 3.48 ± 0.0% | 0.23 ± 0.3% | 1.68 | 2.07 | 15.33 |
| 65536 | 2.08 ± 0.4% | 1.51 ± 0.3% | 1.69 ± 0.1% | 3.52 ± 0.2% | 0.23 ± 0.5% | 1.69 | 2.08 | 15.50 |
| 1048576 | 2.07 ± 0.2% | 1.50 ± 0.5% | 1.68 ± 0.4% | 3.50 ± 0.3% | 0.23 ± 0.5% | 1.69 | 2.08 | 15.50 |

