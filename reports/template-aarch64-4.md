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
| table | 139342 | 46.438 ± 0.3% | 51.132 ± 1.5% | 1322.401 ± 0.5% | 531.839 ± 1.0% | 51.968 ± 0.7% | 638.268 ± 0.5% | 1708.956 ± 0.6% | 4711.485 ± 3.2% | 667.970 ± 4.0% | 169.034 ± 0.8% | 157.136 ± 1.0% | 2.297 ± 0.5% |
| text | 66863 | 6.264 ± 1.3% | 10.213 ± 0.3% | 378.627 ± 0.3% | 47.842 ± 0.3% | 35.244 ± 0.1% | 32.233 ± 0.7% | 111.708 ± 0.5% | 117.468 ± 2.0% | 92.470 ± 0.3% | 59.267 ± 3.7% | 122.604 ± 0.7% | 0.827 ± 0.6% |
| order | 1026 | 0.155 ± 0.2% | 0.170 ± 0.6% | 6.229 ± 0.4% | 2.591 ± 0.6% | 0.170 ± 0.6% | 2.702 ± 0.6% | 9.733 ± 1.1% | 16.925 ± 2.8% | 2.616 ± 3.7% | 0.658 ± 1.3% | 0.480 ± 0.8% | 0.019 ± 0.6% |
