# bench-template

| Field | Value |
|---|---|
| Commit | 30877fcf |
| Version | v0.14.0 |
| Runner label | ubuntu-26.04 |
| Image version | 20261214.36.1 |
| CPU model | Intel(R) Xeon(R) 6975P-C |
| Virtual CPUs | 4 |
| Kernel | 7.0.0-1021-aws |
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
| table | 139342 | 30.414 ± 2.8% | 41.247 ± 1.4% | 1090.378 ± 1.1% | 406.386 ± 1.2% | 48.897 ± 0.6% | 477.069 ± 1.1% | 1205.634 ± 1.0% | 3572.838 ± 1.9% | 507.018 ± 2.5% | 147.779 ± 1.9% | 176.984 ± 5.9% | 3.613 ± 0.6% |
| text | 66863 | 6.367 ± 0.9% | 5.948 ± 0.9% | 252.683 ± 0.8% | 27.072 ± 1.3% | 23.957 ± 0.7% | 6.413 ± 0.6% | 65.129 ± 1.0% | 103.260 ± 0.8% | 63.773 ± 1.2% | 57.130 ± 2.5% | 57.788 ± 2.7% | 1.741 ± 0.9% |
| order | 1026 | 0.102 ± 3.8% | 0.140 ± 2.0% | 5.206 ± 1.1% | 2.020 ± 0.7% | 0.156 ± 0.8% | 1.909 ± 0.8% | 6.801 ± 2.3% | 12.620 ± 4.6% | 2.025 ± 2.0% | 0.544 ± 1.1% | 0.430 ± 2.3% | 0.020 ± 0.7% |
