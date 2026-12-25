# bench-template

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
| table | 139342 | 36.868 ± 0.2% | 38.392 ± 1.1% | 1197.531 ± 0.3% | 378.389 ± 0.1% | 38.241 ± 2.0% | 571.634 ± 0.2% | 1319.247 ± 0.9% | 3596.408 ± 3.5% | 462.461 ± 1.9% | 124.609 ± 1.3% | 143.327 ± 0.5% | 1.605 ± 0.2% |
| text | 66863 | 6.711 ± 0.5% | 9.676 ± 0.1% | 342.919 ± 0.1% | 36.239 ± 8.2% | 34.607 ± 0.3% | 27.870 ± 41.6% | 142.279 ± 0.1% | 92.084 ± 1.6% | 74.714 ± 4.0% | 51.318 ± 0.5% | 141.684 ± 1.2% | 0.725 ± 0.1% |
| order | 1026 | 0.129 ± 0.1% | 0.133 ± 0.9% | 5.445 ± 0.2% | 2.022 ± 0.3% | 0.120 ± 4.1% | 2.263 ± 0.5% | 8.343 ± 0.2% | 12.713 ± 2.6% | 1.896 ± 1.0% | 0.506 ± 1.1% | 0.392 ± 0.9% | 0.013 ± 0.1% |
