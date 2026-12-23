# bench-template

| Field | Value |
|---|---|
| Commit | ac0c9be8 |
| Version | v0.13.0+20 |
| Runner label | ubuntu-26.04-arm |
| Image version | 20261213.214.1 |
| CPU model | Neoverse-V3 |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51436140855 |
| Date | 2026-12-23 |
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
| table | 139342 | 36.110 ± 0.1% | 38.226 ± 0.9% | 1163.761 ± 0.8% | 373.090 ± 0.1% | 37.995 ± 1.6% | 569.799 ± 0.4% | 1313.759 ± 1.2% | 3592.072 ± 1.6% | 464.693 ± 2.1% | 124.669 ± 1.4% | 143.322 ± 0.5% | 1.604 ± 0.3% |
| text | 66863 | 6.711 ± 0.2% | 9.667 ± 0.6% | 372.351 ± 0.3% | 36.151 ± 13.3% | 34.575 ± 1.5% | 27.860 ± 5.7% | 142.147 ± 3.7% | 91.745 ± 2.0% | 74.678 ± 8.1% | 51.316 ± 2.7% | 126.703 ± 0.5% | 0.726 ± 0.3% |
| order | 1026 | 0.127 ± 0.9% | 0.134 ± 3.3% | 5.521 ± 0.1% | 2.016 ± 0.0% | 0.122 ± 5.2% | 2.247 ± 1.4% | 8.355 ± 0.0% | 12.627 ± 1.8% | 1.899 ± 2.2% | 0.507 ± 1.2% | 0.390 ± 1.1% | 0.014 ± 0.1% |
