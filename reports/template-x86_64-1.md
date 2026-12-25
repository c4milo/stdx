# bench-template

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 7763 64-Core Processor |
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
| table | 139342 | 51.369 ± 0.7% | 57.843 ± 0.3% | 1151.701 ± 0.5% | 571.137 ± 1.2% | 67.621 ± 1.8% | 580.387 ± 5.3% | 1656.134 ± 1.2% | 5990.645 ± 3.3% | 733.536 ± 4.1% | 219.098 ± 2.0% | 203.201 ± 0.2% | 3.463 ± 1.8% |
| text | 66863 | 6.243 ± 6.7% | 6.916 ± 1.3% | 425.960 ± 7.1% | 33.991 ± 1.2% | 44.982 ± 0.3% | 8.697 ± 0.1% | 116.785 ± 1.3% | 129.816 ± 2.0% | 78.030 ± 6.6% | 69.541 ± 0.6% | 99.069 ± 0.6% | 1.554 ± 0.2% |
| order | 1026 | 0.228 ± 0.9% | 0.218 ± 1.8% | 5.410 ± 1.1% | 2.712 ± 0.7% | 0.204 ± 1.8% | 2.524 ± 1.0% | 8.668 ± 0.7% | 21.100 ± 4.2% | 2.860 ± 9.2% | 0.810 ± 0.9% | 0.477 ± 3.2% | 0.024 ± 0.7% |
