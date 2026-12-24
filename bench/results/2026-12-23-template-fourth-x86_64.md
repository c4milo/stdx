# bench-template

| Field | Value |
|---|---|
| Commit | ac0c9be8 |
| Version | v0.13.0+20 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | AMD EPYC 9V74 80-Core Processor |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1024-azure |
| Zig version | 0.16.0 |
| Run URL | https://github.com/c4milo/stdx/actions/runs/51436144457 |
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
| table | 139342 | 35.810 ± 0.2% | 44.791 ± 0.4% | 920.723 ± 0.7% | 457.843 ± 0.8% | 50.525 ± 2.0% | 440.246 ± 0.7% | 1232.457 ± 1.1% | 4352.942 ± 2.9% | 537.718 ± 4.0% | 146.147 ± 4.3% | 149.628 ± 0.2% | 2.834 ± 0.2% |
| text | 66863 | 5.180 ± 31.5% | 5.394 ± 1.6% | 318.051 ± 2.6% | 26.833 ± 1.0% | 37.253 ± 0.4% | 6.948 ± 2.1% | 97.819 ± 0.2% | 103.168 ± 1.9% | 71.689 ± 0.7% | 62.408 ± 6.3% | 84.549 ± 34.6% | 1.377 ± 7.3% |
| order | 1026 | 0.128 ± 0.6% | 0.158 ± 0.9% | 4.226 ± 2.7% | 2.092 ± 6.0% | 0.163 ± 1.1% | 1.893 ± 2.7% | 6.407 ± 1.3% | 15.933 ± 10.7% | 2.159 ± 3.6% | 0.602 ± 2.2% | 0.380 ± 0.7% | 0.021 ± 0.9% |
