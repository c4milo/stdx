# bench-template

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
| askama | 0.16.1, rustc 1.100.0 |
| MiniJinja | 3.1.0, rustc 1.100.0 |
| Handlebars | 6.4.4, rustc 1.100.0 |
| Go html/template | 1.27.4 |
| templ | 0.3.1118, Go 1.27.4 |
| quicktemplate | 1.8.0, Go 1.27.4 |
| zt | 061e59d |
| zmpl | 0cb5ef8 |
| ztl | ab5782e |

## One page, µs

| Page | Bytes | stdx | zt | zmpl | ztl | askama | MiniJinja | Handlebars | Go html/template | templ | quicktemplate | std print | one copy |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| table | 139342 | 46.508 ± 0.7% | 51.205 ± 1.5% | 1280.486 ± 0.2% | 526.480 ± 0.4% | 52.163 ± 1.7% | 637.191 ± 1.2% | 1708.842 ± 0.7% | 4699.560 ± 2.7% | 672.955 ± 2.0% | 170.136 ± 0.6% | 157.137 ± 1.0% | 2.296 ± 0.3% |
| text | 66863 | 6.247 ± 1.4% | 10.182 ± 0.5% | 384.488 ± 0.3% | 47.819 ± 0.3% | 35.277 ± 5.6% | 32.307 ± 1.2% | 111.710 ± 1.2% | 117.903 ± 2.2% | 92.166 ± 1.2% | 59.171 ± 6.0% | 122.777 ± 18.7% | 0.838 ± 0.5% |
| order | 1026 | 0.155 ± 0.6% | 0.170 ± 0.7% | 6.192 ± 0.3% | 2.603 ± 0.3% | 0.170 ± 0.6% | 2.701 ± 0.4% | 9.732 ± 1.0% | 17.214 ± 2.2% | 2.678 ± 2.5% | 0.659 ± 0.3% | 0.482 ± 2.1% | 0.018 ± 0.1% |
