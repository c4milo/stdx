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
| table | 139342 | 30.571 ± 2.4% | 40.934 ± 2.0% | 1083.186 ± 0.7% | 402.063 ± 0.9% | 48.893 ± 5.2% | 477.533 ± 0.5% | 1204.960 ± 1.0% | 3573.139 ± 1.7% | 508.280 ± 0.4% | 146.344 ± 1.4% | 181.130 ± 3.9% | 3.611 ± 0.4% |
| text | 66863 | 6.330 ± 0.3% | 5.946 ± 0.5% | 253.126 ± 0.7% | 27.114 ± 0.8% | 23.958 ± 1.3% | 6.489 ± 15.4% | 65.396 ± 0.7% | 102.870 ± 1.8% | 62.952 ± 0.9% | 56.971 ± 10.0% | 57.170 ± 1.0% | 1.745 ± 0.2% |
| order | 1026 | 0.099 ± 3.6% | 0.139 ± 0.4% | 5.173 ± 0.5% | 2.045 ± 0.9% | 0.155 ± 0.6% | 1.899 ± 0.5% | 6.807 ± 1.4% | 12.567 ± 2.5% | 2.010 ± 1.9% | 0.538 ± 4.0% | 0.413 ± 1.9% | 0.019 ± 0.5% |
