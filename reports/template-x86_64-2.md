# bench-template

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V45 96-Core Processor |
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
| table | 139342 | 23.021 ± 2.9% | 29.814 ± 3.7% | 875.316 ± 2.9% | 325.906 ± 8.7% | 30.119 ± 90.7% | 413.814 ± 2.5% | 1046.180 ± 3.5% | 3432.668 ± 3.7% | 402.555 ± 3.1% | 123.310 ± 4.0% | 102.783 ± 11.0% | 1.634 ± 2.5% |
| text | 66863 | 4.425 ± 3.7% | 3.817 ± 5.1% | 198.274 ± 5.6% | 21.344 ± 6.1% | 25.082 ± 3.0% | 4.499 ± 2.7% | 54.591 ± 17.5% | 75.914 ± 7.2% | 46.303 ± 7.0% | 41.314 ± 5.3% | 50.153 ± 5.2% | 0.779 ± 4.1% |
| order | 1026 | 0.088 ± 2.6% | 0.111 ± 4.4% | 4.452 ± 29.5% | 1.648 ± 54.4% | 0.104 ± 3.7% | 1.654 ± 2.9% | 6.162 ± 7.9% | 11.880 ± 22.9% | 1.538 ± 19.4% | 0.453 ± 11.2% | 0.267 ± 4.9% | 0.013 ± 3.7% |
