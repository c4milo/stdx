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
| table | 139342 | 46.321 ± 0.7% | 51.131 ± 0.6% | 1283.408 ± 0.5% | 534.409 ± 0.4% | 52.354 ± 0.7% | 639.738 ± 0.8% | 1724.225 ± 1.0% | 4739.481 ± 3.6% | 674.000 ± 3.4% | 169.807 ± 1.8% | 157.378 ± 1.3% | 2.296 ± 0.1% |
| text | 66863 | 6.243 ± 0.4% | 10.197 ± 0.7% | 383.542 ± 0.1% | 47.594 ± 0.1% | 35.238 ± 0.4% | 31.942 ± 0.1% | 112.295 ± 13.7% | 117.386 ± 1.1% | 92.741 ± 1.1% | 60.542 ± 4.2% | 122.812 ± 0.4% | 0.832 ± 0.7% |
| order | 1026 | 0.155 ± 0.5% | 0.171 ± 0.5% | 6.171 ± 0.3% | 2.595 ± 0.4% | 0.169 ± 0.5% | 2.708 ± 0.5% | 9.711 ± 1.0% | 16.822 ± 2.8% | 2.667 ± 4.7% | 0.663 ± 1.9% | 0.480 ± 0.5% | 0.018 ± 0.2% |
